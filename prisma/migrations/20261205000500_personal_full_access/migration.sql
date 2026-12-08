BEGIN;
ALTER TABLE usuarios ADD COLUMN acceso_total boolean NOT NULL DEFAULT false;

-- Política explícita para las cuentas autorizadas, sin ampliar los demás roles.
CREATE FUNCTION sincronizar_roles_acceso_total(cuenta uuid) RETURNS void LANGUAGE plpgsql AS $$
DECLARE nuevos integer; reactivados integer;
BEGIN
 PERFORM 1 FROM usuarios WHERE id=cuenta AND acceso_total FOR UPDATE;
 IF NOT FOUND THEN RETURN; END IF;
 UPDATE usuario_roles a SET activo=true FROM roles r
 WHERE a.usuario_id=cuenta AND a.rol_id=r.id AND r.activo AND NOT a.activo;
 GET DIAGNOSTICS reactivados=ROW_COUNT;
 INSERT INTO usuario_roles(id,usuario_id,rol_id,creado_en,activo)
 SELECT gen_random_uuid(),cuenta,r.id,CURRENT_TIMESTAMP,true FROM roles r
 WHERE r.activo AND NOT EXISTS(SELECT 1 FROM usuario_roles a WHERE a.usuario_id=cuenta AND a.rol_id=r.id)
 ON CONFLICT DO NOTHING;
 GET DIAGNOSTICS nuevos=ROW_COUNT;
 IF nuevos+reactivados>0 THEN
  INSERT INTO auditoria(id,usuario_id,accion,entidad,entidad_id,detalle,fecha,resultado)
  VALUES(gen_random_uuid(),NULL,'FULL_ACCESS_ROLE_SYNC','usuarios',cuenta,
   jsonb_build_object('proceso_sistema',true,'roles_asignados',nuevos,'roles_reactivados',reactivados),CURRENT_TIMESTAMP,'SUCCESS');
 END IF;
END $$;

CREATE FUNCTION actualizar_cuenta_acceso_total() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.acceso_total THEN PERFORM sincronizar_roles_acceso_total(NEW.id); END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER cuenta_acceso_total_roles AFTER INSERT OR UPDATE OF acceso_total ON usuarios
 FOR EACH ROW EXECUTE FUNCTION actualizar_cuenta_acceso_total();

CREATE FUNCTION actualizar_roles_acceso_total() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE cuenta uuid;
BEGIN
 IF NEW.activo THEN
  FOR cuenta IN SELECT id FROM usuarios WHERE acceso_total ORDER BY id LOOP
   PERFORM sincronizar_roles_acceso_total(cuenta);
  END LOOP;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER rol_nuevo_acceso_total AFTER INSERT OR UPDATE OF activo ON roles
 FOR EACH ROW EXECUTE FUNCTION actualizar_roles_acceso_total();

-- Los permisos futuros también se incluyen. Una denegación explícita prevalece.
-- El usuario debe estar activo y la sesión/contexto deben ser válidos.
CREATE OR REPLACE VIEW vista_permisos_contexto AS
SELECT c.id contexto_id,s.usuario_id,a.id usuario_rol_id,a.rol_id,a.sede_id,a.laboratorio_id,p.codigo permiso
FROM sesion_contextos c
JOIN sesiones s ON s.id=c.sesion_id
JOIN usuarios u ON u.id=s.usuario_id AND u.activo
JOIN usuario_roles a ON a.id=c.usuario_rol_id AND a.activo
JOIN roles r ON r.id=a.rol_id AND r.activo
JOIN permisos p ON p.activo
LEFT JOIN rol_permisos rp ON rp.rol_id=a.rol_id AND rp.permiso_id=p.id
LEFT JOIN usuario_rol_permisos up ON up.usuario_rol_id=a.id AND up.permiso_id=p.id
WHERE c.fin IS NULL AND s.fin IS NULL AND s.revocada_en IS NULL AND s.expira_en>CURRENT_TIMESTAMP
AND COALESCE(up.permitido,u.acceso_total OR rp.id IS NOT NULL);
COMMIT;
