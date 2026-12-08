BEGIN;

LOCK TABLE "alertas","auditoria","bajas","configuraciones","detalle_prestamos","devoluciones","entregas","eventos_seguridad","lotes_recursos","mantenimientos","movimientos_inventario","notificaciones","novedades","prestamos","recuperaciones_contrasena","sesiones","traslados","usuario_programas","usuario_rol_permisos","usuario_roles","usuarios","vinculaciones_usuario" IN ACCESS EXCLUSIVE MODE;

-- El usuario confirmó que codigo contiene las cédulas reales del sistema anterior.
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM usuarios WHERE coalesce(cedula,btrim(codigo)) !~ '^[0-9]{5,30}$') THEN RAISE EXCEPTION 'Hay identificaciones invalidas'; END IF;
 IF EXISTS(SELECT coalesce(cedula,btrim(codigo)) FROM usuarios GROUP BY 1 HAVING count(*)>1) THEN RAISE EXCEPTION 'Hay cedulas repetidas'; END IF;
 IF EXISTS(SELECT 1 FROM usuarios WHERE cedula IS NOT NULL AND cedula<>btrim(codigo)) THEN RAISE EXCEPTION 'Resolver diferencia entre codigo y cedula antes de migrar'; END IF;
END $$;
CREATE TEMP TABLE equivalencia_usuario(antiguo uuid PRIMARY KEY,cedula varchar(30) NOT NULL UNIQUE) ON COMMIT DROP;
INSERT INTO equivalencia_usuario SELECT id,coalesce(cedula,btrim(codigo)) FROM usuarios;
CREATE TABLE usuarios_identificadores_anteriores(
 uuid_anterior uuid PRIMARY KEY,
 usuario_cedula varchar(30) NOT NULL,
 migrado_en timestamptz(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO usuarios_identificadores_anteriores(uuid_anterior,usuario_cedula) SELECT antiguo,cedula FROM equivalencia_usuario;
CREATE INDEX usuarios_identificadores_anteriores_usuario_cedula_idx ON usuarios_identificadores_anteriores(usuario_cedula);


DROP VIEW "vista_permisos_contexto";

DROP VIEW "vista_prestamos_detalle";

ALTER TABLE "alertas" DISABLE TRIGGER USER;

ALTER TABLE "auditoria" DISABLE TRIGGER USER;

ALTER TABLE "bajas" DISABLE TRIGGER USER;

ALTER TABLE "configuraciones" DISABLE TRIGGER USER;

ALTER TABLE "detalle_prestamos" DISABLE TRIGGER USER;

ALTER TABLE "devoluciones" DISABLE TRIGGER USER;

ALTER TABLE "entregas" DISABLE TRIGGER USER;

ALTER TABLE "eventos_seguridad" DISABLE TRIGGER USER;

ALTER TABLE "lotes_recursos" DISABLE TRIGGER USER;

ALTER TABLE "mantenimientos" DISABLE TRIGGER USER;

ALTER TABLE "movimientos_inventario" DISABLE TRIGGER USER;

ALTER TABLE "notificaciones" DISABLE TRIGGER USER;

ALTER TABLE "novedades" DISABLE TRIGGER USER;

ALTER TABLE "prestamos" DISABLE TRIGGER USER;

ALTER TABLE "recuperaciones_contrasena" DISABLE TRIGGER USER;

ALTER TABLE "sesiones" DISABLE TRIGGER USER;

ALTER TABLE "traslados" DISABLE TRIGGER USER;

ALTER TABLE "usuario_programas" DISABLE TRIGGER USER;

ALTER TABLE "usuario_rol_permisos" DISABLE TRIGGER USER;

ALTER TABLE "usuario_roles" DISABLE TRIGGER USER;

ALTER TABLE "usuarios" DISABLE TRIGGER USER;

ALTER TABLE "vinculaciones_usuario" DISABLE TRIGGER USER;

-- Retirar temporalmente solo las FK hacia usuarios dentro de esta transacción bloqueada.
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT conrelid::regclass tabla,conname FROM pg_constraint WHERE contype='f' AND confrelid='usuarios'::regclass LOOP
  EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I',r.tabla,r.conname);
 END LOOP;
END $$;

ALTER TABLE "alertas" ALTER COLUMN "resuelto_por_id" TYPE text USING "resuelto_por_id"::text;

UPDATE "alertas" r SET "resuelto_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."resuelto_por_id"=m.antiguo::text;

ALTER TABLE "alertas" ALTER COLUMN "resuelto_por_id" TYPE varchar(30) USING "resuelto_por_id"::varchar(30);

ALTER TABLE "alertas" RENAME COLUMN "resuelto_por_id" TO "resuelto_por_cedula";

ALTER TABLE "auditoria" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "auditoria" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "auditoria" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "auditoria" RENAME COLUMN "usuario_id" TO "usuario_cedula";

ALTER TABLE "bajas" ALTER COLUMN "registrado_por_id" TYPE text USING "registrado_por_id"::text;

UPDATE "bajas" r SET "registrado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."registrado_por_id"=m.antiguo::text;

ALTER TABLE "bajas" ALTER COLUMN "registrado_por_id" TYPE varchar(30) USING "registrado_por_id"::varchar(30);

ALTER TABLE "bajas" RENAME COLUMN "registrado_por_id" TO "registrado_por_cedula";

ALTER TABLE "configuraciones" ALTER COLUMN "actualizado_por_id" TYPE text USING "actualizado_por_id"::text;

UPDATE "configuraciones" r SET "actualizado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."actualizado_por_id"=m.antiguo::text;

ALTER TABLE "configuraciones" ALTER COLUMN "actualizado_por_id" TYPE varchar(30) USING "actualizado_por_id"::varchar(30);

ALTER TABLE "configuraciones" RENAME COLUMN "actualizado_por_id" TO "actualizado_por_cedula";

ALTER TABLE "detalle_prestamos" ALTER COLUMN "agregado_por_id" TYPE text USING "agregado_por_id"::text;

UPDATE "detalle_prestamos" r SET "agregado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."agregado_por_id"=m.antiguo::text;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "agregado_por_id" TYPE varchar(30) USING "agregado_por_id"::varchar(30);

ALTER TABLE "detalle_prestamos" RENAME COLUMN "agregado_por_id" TO "agregado_por_cedula";

ALTER TABLE "devoluciones" ALTER COLUMN "devuelto_por_id" TYPE text USING "devuelto_por_id"::text;

UPDATE "devoluciones" r SET "devuelto_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."devuelto_por_id"=m.antiguo::text;

ALTER TABLE "devoluciones" ALTER COLUMN "devuelto_por_id" TYPE varchar(30) USING "devuelto_por_id"::varchar(30);

ALTER TABLE "devoluciones" RENAME COLUMN "devuelto_por_id" TO "devuelto_por_cedula";

ALTER TABLE "devoluciones" ALTER COLUMN "recibido_por_id" TYPE text USING "recibido_por_id"::text;

UPDATE "devoluciones" r SET "recibido_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."recibido_por_id"=m.antiguo::text;

ALTER TABLE "devoluciones" ALTER COLUMN "recibido_por_id" TYPE varchar(30) USING "recibido_por_id"::varchar(30);

ALTER TABLE "devoluciones" RENAME COLUMN "recibido_por_id" TO "recibido_por_cedula";

ALTER TABLE "entregas" ALTER COLUMN "entregado_por_id" TYPE text USING "entregado_por_id"::text;

UPDATE "entregas" r SET "entregado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."entregado_por_id"=m.antiguo::text;

ALTER TABLE "entregas" ALTER COLUMN "entregado_por_id" TYPE varchar(30) USING "entregado_por_id"::varchar(30);

ALTER TABLE "entregas" RENAME COLUMN "entregado_por_id" TO "entregado_por_cedula";

ALTER TABLE "entregas" ALTER COLUMN "recibido_por_id" TYPE text USING "recibido_por_id"::text;

UPDATE "entregas" r SET "recibido_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."recibido_por_id"=m.antiguo::text;

ALTER TABLE "entregas" ALTER COLUMN "recibido_por_id" TYPE varchar(30) USING "recibido_por_id"::varchar(30);

ALTER TABLE "entregas" RENAME COLUMN "recibido_por_id" TO "recibido_por_cedula";

ALTER TABLE "eventos_seguridad" ALTER COLUMN "actor_id" TYPE text USING "actor_id"::text;

UPDATE "eventos_seguridad" r SET "actor_id"=m.cedula FROM equivalencia_usuario m WHERE r."actor_id"=m.antiguo::text;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "actor_id" TYPE varchar(30) USING "actor_id"::varchar(30);

ALTER TABLE "eventos_seguridad" RENAME COLUMN "actor_id" TO "actor_cedula";

ALTER TABLE "eventos_seguridad" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "eventos_seguridad" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "eventos_seguridad" RENAME COLUMN "usuario_id" TO "usuario_cedula";

ALTER TABLE "lotes_recursos" ALTER COLUMN "recibido_por_id" TYPE text USING "recibido_por_id"::text;

UPDATE "lotes_recursos" r SET "recibido_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."recibido_por_id"=m.antiguo::text;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recibido_por_id" TYPE varchar(30) USING "recibido_por_id"::varchar(30);

ALTER TABLE "lotes_recursos" RENAME COLUMN "recibido_por_id" TO "recibido_por_cedula";

ALTER TABLE "mantenimientos" ALTER COLUMN "registrado_por_id" TYPE text USING "registrado_por_id"::text;

UPDATE "mantenimientos" r SET "registrado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."registrado_por_id"=m.antiguo::text;

ALTER TABLE "mantenimientos" ALTER COLUMN "registrado_por_id" TYPE varchar(30) USING "registrado_por_id"::varchar(30);

ALTER TABLE "mantenimientos" RENAME COLUMN "registrado_por_id" TO "registrado_por_cedula";

ALTER TABLE "movimientos_inventario" ALTER COLUMN "actor_id" TYPE text USING "actor_id"::text;

UPDATE "movimientos_inventario" r SET "actor_id"=m.cedula FROM equivalencia_usuario m WHERE r."actor_id"=m.antiguo::text;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "actor_id" TYPE varchar(30) USING "actor_id"::varchar(30);

ALTER TABLE "movimientos_inventario" RENAME COLUMN "actor_id" TO "actor_cedula";

ALTER TABLE "notificaciones" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "notificaciones" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "notificaciones" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "notificaciones" RENAME COLUMN "usuario_id" TO "usuario_cedula";

ALTER TABLE "novedades" ALTER COLUMN "prestatario_id" TYPE text USING "prestatario_id"::text;

UPDATE "novedades" r SET "prestatario_id"=m.cedula FROM equivalencia_usuario m WHERE r."prestatario_id"=m.antiguo::text;

ALTER TABLE "novedades" ALTER COLUMN "prestatario_id" TYPE varchar(30) USING "prestatario_id"::varchar(30);

ALTER TABLE "novedades" RENAME COLUMN "prestatario_id" TO "prestatario_cedula";

ALTER TABLE "novedades" ALTER COLUMN "reportado_por_id" TYPE text USING "reportado_por_id"::text;

UPDATE "novedades" r SET "reportado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."reportado_por_id"=m.antiguo::text;

ALTER TABLE "novedades" ALTER COLUMN "reportado_por_id" TYPE varchar(30) USING "reportado_por_id"::varchar(30);

ALTER TABLE "novedades" RENAME COLUMN "reportado_por_id" TO "reportado_por_cedula";

ALTER TABLE "prestamos" ALTER COLUMN "aprobado_por_id" TYPE text USING "aprobado_por_id"::text;

UPDATE "prestamos" r SET "aprobado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."aprobado_por_id"=m.antiguo::text;

ALTER TABLE "prestamos" ALTER COLUMN "aprobado_por_id" TYPE varchar(30) USING "aprobado_por_id"::varchar(30);

ALTER TABLE "prestamos" RENAME COLUMN "aprobado_por_id" TO "aprobado_por_cedula";

ALTER TABLE "prestamos" ALTER COLUMN "solicitante_id" TYPE text USING "solicitante_id"::text;

UPDATE "prestamos" r SET "solicitante_id"=m.cedula FROM equivalencia_usuario m WHERE r."solicitante_id"=m.antiguo::text;

ALTER TABLE "prestamos" ALTER COLUMN "solicitante_id" TYPE varchar(30) USING "solicitante_id"::varchar(30);

ALTER TABLE "prestamos" RENAME COLUMN "solicitante_id" TO "solicitante_cedula";

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "iniciado_por_id" TYPE text USING "iniciado_por_id"::text;

UPDATE "recuperaciones_contrasena" r SET "iniciado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."iniciado_por_id"=m.antiguo::text;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "iniciado_por_id" TYPE varchar(30) USING "iniciado_por_id"::varchar(30);

ALTER TABLE "recuperaciones_contrasena" RENAME COLUMN "iniciado_por_id" TO "iniciado_por_cedula";

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "recuperaciones_contrasena" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "recuperaciones_contrasena" RENAME COLUMN "usuario_id" TO "usuario_cedula";

ALTER TABLE "sesiones" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "sesiones" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "sesiones" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "sesiones" RENAME COLUMN "usuario_id" TO "usuario_cedula";

ALTER TABLE "traslados" ALTER COLUMN "recibido_por_id" TYPE text USING "recibido_por_id"::text;

UPDATE "traslados" r SET "recibido_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."recibido_por_id"=m.antiguo::text;

ALTER TABLE "traslados" ALTER COLUMN "recibido_por_id" TYPE varchar(30) USING "recibido_por_id"::varchar(30);

ALTER TABLE "traslados" RENAME COLUMN "recibido_por_id" TO "recibido_por_cedula";

ALTER TABLE "traslados" ALTER COLUMN "solicitado_por_id" TYPE text USING "solicitado_por_id"::text;

UPDATE "traslados" r SET "solicitado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."solicitado_por_id"=m.antiguo::text;

ALTER TABLE "traslados" ALTER COLUMN "solicitado_por_id" TYPE varchar(30) USING "solicitado_por_id"::varchar(30);

ALTER TABLE "traslados" RENAME COLUMN "solicitado_por_id" TO "solicitado_por_cedula";

ALTER TABLE "usuario_programas" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "usuario_programas" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "usuario_programas" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "usuario_programas" RENAME COLUMN "usuario_id" TO "usuario_cedula";

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "otorgado_por_id" TYPE text USING "otorgado_por_id"::text;

UPDATE "usuario_rol_permisos" r SET "otorgado_por_id"=m.cedula FROM equivalencia_usuario m WHERE r."otorgado_por_id"=m.antiguo::text;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "otorgado_por_id" TYPE varchar(30) USING "otorgado_por_id"::varchar(30);

ALTER TABLE "usuario_rol_permisos" RENAME COLUMN "otorgado_por_id" TO "otorgado_por_cedula";

ALTER TABLE "usuario_roles" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "usuario_roles" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "usuario_roles" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "usuario_roles" RENAME COLUMN "usuario_id" TO "usuario_cedula";

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "usuario_id" TYPE text USING "usuario_id"::text;

UPDATE "vinculaciones_usuario" r SET "usuario_id"=m.cedula FROM equivalencia_usuario m WHERE r."usuario_id"=m.antiguo::text;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "usuario_id" TYPE varchar(30) USING "usuario_id"::varchar(30);

ALTER TABLE "vinculaciones_usuario" RENAME COLUMN "usuario_id" TO "usuario_cedula";

UPDATE usuarios u SET cedula=m.cedula FROM equivalencia_usuario m WHERE u.id=m.antiguo;
ALTER TABLE usuarios ALTER COLUMN cedula SET NOT NULL;
ALTER TABLE usuarios DROP CONSTRAINT usuarios_pkey;
DROP INDEX usuarios_cedula_key;
ALTER TABLE usuarios DROP COLUMN id, DROP COLUMN codigo;
ALTER TABLE usuarios ADD CONSTRAINT usuarios_pkey PRIMARY KEY(cedula);
ALTER TABLE auditoria ALTER COLUMN entidad_id TYPE varchar(120) USING entidad_id::text;
ALTER TABLE usuarios_identificadores_anteriores ADD CONSTRAINT usuarios_identificadores_anteriores_usuario_cedula_fkey FOREIGN KEY(usuario_cedula) REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_resuelto_por_cedula_fkey" FOREIGN KEY("resuelto_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "alertas_resuelto_por_id_idx" RENAME TO "alertas_resuelto_por_cedula_idx";

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "auditoria_usuario_id_idx" RENAME TO "auditoria_usuario_cedula_idx";

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_registrado_por_cedula_fkey" FOREIGN KEY("registrado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "bajas_registrado_por_id_idx" RENAME TO "bajas_registrado_por_cedula_idx";

ALTER TABLE "configuraciones" ADD CONSTRAINT "configuraciones_actualizado_por_cedula_fkey" FOREIGN KEY("actualizado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "configuraciones_actualizado_por_id_idx" RENAME TO "configuraciones_actualizado_por_cedula_idx";

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_agregado_por_cedula_fkey" FOREIGN KEY("agregado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "detalle_prestamos_agregado_por_id_idx" RENAME TO "detalle_prestamos_agregado_por_cedula_idx";

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_devuelto_por_cedula_fkey" FOREIGN KEY("devuelto_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "devoluciones_devuelto_por_id_idx" RENAME TO "devoluciones_devuelto_por_cedula_idx";

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_recibido_por_cedula_fkey" FOREIGN KEY("recibido_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "devoluciones_recibido_por_id_idx" RENAME TO "devoluciones_recibido_por_cedula_idx";

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_entregado_por_cedula_fkey" FOREIGN KEY("entregado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "entregas_entregado_por_id_idx" RENAME TO "entregas_entregado_por_cedula_idx";

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_recibido_por_cedula_fkey" FOREIGN KEY("recibido_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "entregas_recibido_por_id_idx" RENAME TO "entregas_recibido_por_cedula_idx";

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_actor_cedula_fkey" FOREIGN KEY("actor_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "eventos_seguridad_actor_id_idx" RENAME TO "eventos_seguridad_actor_cedula_idx";

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "eventos_seguridad_usuario_id_idx" RENAME TO "eventos_seguridad_usuario_cedula_idx";

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_recibido_por_cedula_fkey" FOREIGN KEY("recibido_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "lotes_recursos_recibido_por_id_idx" RENAME TO "lotes_recursos_recibido_por_cedula_idx";

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_registrado_por_cedula_fkey" FOREIGN KEY("registrado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "mantenimientos_registrado_por_id_idx" RENAME TO "mantenimientos_registrado_por_cedula_idx";

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_actor_cedula_fkey" FOREIGN KEY("actor_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "movimientos_inventario_actor_id_idx" RENAME TO "movimientos_inventario_actor_cedula_idx";

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "notificaciones_usuario_id_idx" RENAME TO "notificaciones_usuario_cedula_idx";

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_prestatario_cedula_fkey" FOREIGN KEY("prestatario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "novedades_prestatario_id_idx" RENAME TO "novedades_prestatario_cedula_idx";

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_reportado_por_cedula_fkey" FOREIGN KEY("reportado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "novedades_reportado_por_id_idx" RENAME TO "novedades_reportado_por_cedula_idx";

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_aprobado_por_cedula_fkey" FOREIGN KEY("aprobado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "prestamos_aprobado_por_id_idx" RENAME TO "prestamos_aprobado_por_cedula_idx";

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_solicitante_cedula_fkey" FOREIGN KEY("solicitante_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "prestamos_solicitante_id_idx" RENAME TO "prestamos_solicitante_cedula_idx";

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_iniciado_por_cedula_fkey" FOREIGN KEY("iniciado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "recuperaciones_contrasena_iniciado_por_id_idx" RENAME TO "recuperaciones_contrasena_iniciado_por_cedula_idx";

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "recuperaciones_contrasena_usuario_id_idx" RENAME TO "recuperaciones_contrasena_usuario_cedula_idx";

ALTER TABLE "sesiones" ADD CONSTRAINT "sesiones_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "sesiones_usuario_id_idx" RENAME TO "sesiones_usuario_cedula_idx";

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_recibido_por_cedula_fkey" FOREIGN KEY("recibido_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "traslados_recibido_por_id_idx" RENAME TO "traslados_recibido_por_cedula_idx";

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_solicitado_por_cedula_fkey" FOREIGN KEY("solicitado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "traslados_solicitado_por_id_idx" RENAME TO "traslados_solicitado_por_cedula_idx";

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "usuario_programas_usuario_id_idx" RENAME TO "usuario_programas_usuario_cedula_idx";

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_otorgado_por_cedula_fkey" FOREIGN KEY("otorgado_por_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "usuario_rol_permisos_otorgado_por_id_idx" RENAME TO "usuario_rol_permisos_otorgado_por_cedula_idx";

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "usuario_roles_usuario_id_idx" RENAME TO "usuario_roles_usuario_cedula_idx";

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_usuario_cedula_fkey" FOREIGN KEY("usuario_cedula") REFERENCES usuarios(cedula) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER INDEX IF EXISTS "vinculaciones_usuario_usuario_id_idx" RENAME TO "vinculaciones_usuario_usuario_cedula_idx";

ALTER INDEX IF EXISTS auditoria_usuario_id_fecha_idx RENAME TO auditoria_usuario_cedula_fecha_idx;

ALTER INDEX IF EXISTS usuario_programas_usuario_id_programa_id_key RENAME TO usuario_programas_usuario_cedula_programa_id_key;

DROP FUNCTION sincronizar_roles_acceso_total(uuid);

CREATE OR REPLACE FUNCTION public.actualizar_cuenta_acceso_total()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
 IF NEW.acceso_total THEN PERFORM sincronizar_roles_acceso_total(NEW.cedula); END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.actualizar_roles_acceso_total()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE cuenta text;
BEGIN
 IF NEW.activo THEN
  FOR cuenta IN SELECT cedula FROM usuarios WHERE acceso_total ORDER BY cedula LOOP
   PERFORM sincronizar_roles_acceso_total(cuenta);
  END LOOP;
 END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.proteger_asignacion_usada()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
 IF ROW(NEW.usuario_cedula,NEW.rol_id,NEW.sede_id,NEW.laboratorio_id) IS DISTINCT FROM ROW(OLD.usuario_cedula,OLD.rol_id,OLD.sede_id,OLD.laboratorio_id)
 AND EXISTS(SELECT 1 FROM sesion_contextos WHERE usuario_rol_id=OLD.id) THEN
  RAISE EXCEPTION 'Cree otra asignacion; no cambie la identidad de un rol utilizado' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.sincronizar_roles_acceso_total(cuenta text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE nuevos integer; reactivados integer;
BEGIN
 PERFORM 1 FROM usuarios WHERE cedula=cuenta AND acceso_total FOR UPDATE;
 IF NOT FOUND THEN RETURN; END IF;
 UPDATE usuario_roles a SET activo=true FROM roles r
 WHERE a.usuario_cedula=cuenta AND a.rol_id=r.id AND r.activo AND NOT a.activo;
 GET DIAGNOSTICS reactivados=ROW_COUNT;
 INSERT INTO usuario_roles(id,usuario_cedula,rol_id,creado_en,activo)
 SELECT gen_random_uuid(),cuenta,r.id,CURRENT_TIMESTAMP,true FROM roles r
 WHERE r.activo AND NOT EXISTS(SELECT 1 FROM usuario_roles a WHERE a.usuario_cedula=cuenta AND a.rol_id=r.id)
 ON CONFLICT DO NOTHING;
 GET DIAGNOSTICS nuevos=ROW_COUNT;
 IF nuevos+reactivados>0 THEN
  INSERT INTO auditoria(id,usuario_cedula,accion,entidad,entidad_id,detalle,fecha,resultado)
  VALUES(gen_random_uuid(),NULL,'FULL_ACCESS_ROLE_SYNC','usuarios',cuenta,
   jsonb_build_object('proceso_sistema',true,'roles_asignados',nuevos,'roles_reactivados',reactivados),CURRENT_TIMESTAMP,'SUCCESS');
 END IF;
END $function$
;

CREATE OR REPLACE FUNCTION public.validar_contexto_sesion()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE propietario text; asignado text;
BEGIN
 SELECT usuario_cedula INTO propietario FROM sesiones WHERE id=NEW.sesion_id;
 SELECT usuario_cedula INTO asignado FROM usuario_roles WHERE id=NEW.usuario_rol_id AND activo;
 IF propietario IS DISTINCT FROM asignado THEN RAISE EXCEPTION 'El rol no pertenece al usuario de la sesion o esta inactivo' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.validar_entrega()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE solicitante text;
BEGIN
 SELECT solicitante_cedula INTO solicitante FROM prestamos WHERE id=NEW.prestamo_id AND estado IN ('APPROVED','IN_PROGRESS','PARTIALLY_RETURNED') FOR UPDATE;
 IF solicitante IS NULL OR solicitante<>NEW.recibido_por_cedula THEN RAISE EXCEPTION 'La entrega requiere aprobacion y el receptor debe ser el solicitante' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.validar_novedad_prestatario()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
 IF NEW.prestatario_cedula IS DISTINCT FROM (SELECT p.solicitante_cedula FROM detalle_prestamos d JOIN prestamos p ON p.id=d.prestamo_id WHERE d.id=NEW.detalle_prestamo_id) OR
 (NEW.detalle_devolucion_id IS NOT NULL AND NEW.detalle_prestamo_id IS DISTINCT FROM (SELECT e.detalle_prestamo_id FROM detalle_devoluciones d JOIN detalle_entregas e ON e.id=d.detalle_entrega_id WHERE d.id=NEW.detalle_devolucion_id)) THEN
  RAISE EXCEPTION 'La novedad debe corresponder al prestatario y elemento de la devolucion' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.validar_origen_movimiento()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE origen uuid; limite numeric; acumulado numeric; recurso uuid; contexto_usuario text;
BEGIN
 SELECT s.usuario_cedula INTO contexto_usuario FROM sesion_contextos c JOIN sesiones s ON s.id=c.sesion_id WHERE c.id=NEW.contexto_id;
 IF NEW.actor_cedula IS DISTINCT FROM contexto_usuario THEN RAISE EXCEPTION 'El actor no corresponde al contexto de sesion' USING ERRCODE='23514'; END IF;
 IF NEW.detalle_entrega_id IS NOT NULL THEN
  SELECT existencia_id,cantidad INTO origen,limite FROM detalle_entregas WHERE id=NEW.detalle_entrega_id FOR UPDATE;
  SELECT COALESCE(sum(cantidad),0) INTO acumulado FROM movimientos_inventario WHERE detalle_entrega_id=NEW.detalle_entrega_id;
  IF origen<>NEW.existencia_id OR acumulado+NEW.cantidad>limite THEN RAISE EXCEPTION 'Movimiento incompatible con la entrega' USING ERRCODE='23514'; END IF;
 ELSIF NEW.detalle_devolucion_id IS NOT NULL THEN
  SELECT e.existencia_id,d.cantidad INTO origen,limite FROM detalle_devoluciones d JOIN detalle_entregas e ON e.id=d.detalle_entrega_id WHERE d.id=NEW.detalle_devolucion_id FOR UPDATE OF d;
  SELECT COALESCE(sum(cantidad),0) INTO acumulado FROM movimientos_inventario WHERE detalle_devolucion_id=NEW.detalle_devolucion_id;
  IF origen<>NEW.existencia_id OR acumulado+NEW.cantidad>limite THEN RAISE EXCEPTION 'Movimiento incompatible con la devolucion' USING ERRCODE='23514'; END IF;
 ELSIF NEW.detalle_baja_id IS NOT NULL THEN
  SELECT existencia_id,cantidad INTO origen,limite FROM detalle_bajas WHERE id=NEW.detalle_baja_id FOR UPDATE;
  SELECT COALESCE(sum(cantidad),0) INTO acumulado FROM movimientos_inventario WHERE detalle_baja_id=NEW.detalle_baja_id;
  IF origen<>NEW.existencia_id OR acumulado+NEW.cantidad>limite THEN RAISE EXCEPTION 'Movimiento incompatible con la baja' USING ERRCODE='23514'; END IF;
 ELSIF NEW.detalle_mantenimiento_id IS NOT NULL THEN
  SELECT existencia_id,cantidad INTO origen,limite FROM detalle_mantenimientos WHERE id=NEW.detalle_mantenimiento_id FOR UPDATE;
  SELECT COALESCE(sum(cantidad),0) INTO acumulado FROM movimientos_inventario WHERE detalle_mantenimiento_id=NEW.detalle_mantenimiento_id AND tipo=NEW.tipo;
  IF origen<>NEW.existencia_id OR acumulado+NEW.cantidad>limite THEN RAISE EXCEPTION 'Movimiento incompatible con el mantenimiento' USING ERRCODE='23514'; END IF;
 ELSIF NEW.detalle_traslado_id IS NOT NULL THEN
  SELECT existencia_origen_id,cantidad_enviada INTO origen,limite FROM detalle_traslados WHERE id=NEW.detalle_traslado_id FOR UPDATE;
  IF NEW.tipo='TRANSFER_OUT' AND (origen<>NEW.existencia_id OR NEW.cantidad>limite) THEN RAISE EXCEPTION 'Movimiento incompatible con el traslado de origen' USING ERRCODE='23514'; END IF;
  SELECT recurso_id INTO recurso FROM existencias WHERE id=origen;
  IF recurso IS DISTINCT FROM (SELECT recurso_id FROM existencias WHERE id=NEW.existencia_id) THEN RAISE EXCEPTION 'El traslado debe conservar el recurso' USING ERRCODE='23514'; END IF;
 END IF;
 RETURN NEW;
END $function$
;

CREATE VIEW "vista_permisos_contexto" AS  SELECT c.id AS contexto_id,
    s.usuario_cedula,
    a.id AS usuario_rol_id,
    a.rol_id,
    a.sede_id,
    a.laboratorio_id,
    p.codigo AS permiso
   FROM sesion_contextos c
     JOIN sesiones s ON s.id = c.sesion_id
     JOIN usuarios u ON u.cedula = s.usuario_cedula AND u.activo
     JOIN usuario_roles a ON a.id = c.usuario_rol_id AND a.activo
     JOIN roles r ON r.id = a.rol_id AND r.activo
     JOIN permisos p ON p.activo
     LEFT JOIN rol_permisos rp ON rp.rol_id = a.rol_id AND rp.permiso_id = p.id
     LEFT JOIN usuario_rol_permisos up ON up.usuario_rol_id = a.id AND up.permiso_id = p.id
  WHERE c.fin IS NULL AND s.fin IS NULL AND s.revocada_en IS NULL AND s.expira_en > CURRENT_TIMESTAMP AND COALESCE(up.permitido, u.acceso_total OR rp.id IS NOT NULL);;

CREATE VIEW "vista_prestamos_detalle" AS  SELECT d.id AS detalle_prestamo_id,
    d.prestamo_id,
    d.recurso_id,
    p.solicitante_cedula,
    p.laboratorio_id,
    d.cantidad_solicitada,
    d.requiere_devolucion,
    d.devolucion_prevista,
    COALESCE(e.entregado, 0::numeric) AS cantidad_entregada,
    COALESCE(v.devuelto, 0::numeric) AS cantidad_devuelta,
        CASE
            WHEN d.requiere_devolucion THEN COALESCE(e.entregado, 0::numeric) - COALESCE(v.devuelto, 0::numeric)
            ELSE 0::numeric
        END AS cantidad_pendiente,
    d.requiere_devolucion AND COALESCE(e.entregado, 0::numeric) > COALESCE(v.devuelto, 0::numeric) AND d.devolucion_prevista < CURRENT_TIMESTAMP AS vencido
   FROM detalle_prestamos d
     JOIN prestamos p ON p.id = d.prestamo_id
     LEFT JOIN LATERAL ( SELECT sum(detalle_entregas.cantidad) AS entregado
           FROM detalle_entregas
          WHERE detalle_entregas.detalle_prestamo_id = d.id) e ON true
     LEFT JOIN LATERAL ( SELECT sum(vd.cantidad) AS devuelto
           FROM detalle_devoluciones vd
             JOIN detalle_entregas ed ON ed.id = vd.detalle_entrega_id
          WHERE ed.detalle_prestamo_id = d.id) v ON true;;

CREATE VIEW vista_auditoria_usuarios AS
 SELECT a.*,CASE WHEN a.entidad='usuarios' THEN coalesce(m.usuario_cedula,a.entidad_id) END AS usuario_objeto_cedula
 FROM auditoria a LEFT JOIN usuarios_identificadores_anteriores m ON a.entidad='usuarios' AND m.uuid_anterior::text=a.entidad_id;


ALTER TABLE "alertas" ENABLE TRIGGER USER;

ALTER TABLE "auditoria" ENABLE TRIGGER USER;

ALTER TABLE "bajas" ENABLE TRIGGER USER;

ALTER TABLE "configuraciones" ENABLE TRIGGER USER;

ALTER TABLE "detalle_prestamos" ENABLE TRIGGER USER;

ALTER TABLE "devoluciones" ENABLE TRIGGER USER;

ALTER TABLE "entregas" ENABLE TRIGGER USER;

ALTER TABLE "eventos_seguridad" ENABLE TRIGGER USER;

ALTER TABLE "lotes_recursos" ENABLE TRIGGER USER;

ALTER TABLE "mantenimientos" ENABLE TRIGGER USER;

ALTER TABLE "movimientos_inventario" ENABLE TRIGGER USER;

ALTER TABLE "notificaciones" ENABLE TRIGGER USER;

ALTER TABLE "novedades" ENABLE TRIGGER USER;

ALTER TABLE "prestamos" ENABLE TRIGGER USER;

ALTER TABLE "recuperaciones_contrasena" ENABLE TRIGGER USER;

ALTER TABLE "sesiones" ENABLE TRIGGER USER;

ALTER TABLE "traslados" ENABLE TRIGGER USER;

ALTER TABLE "usuario_programas" ENABLE TRIGGER USER;

ALTER TABLE "usuario_rol_permisos" ENABLE TRIGGER USER;

ALTER TABLE "usuario_roles" ENABLE TRIGGER USER;

ALTER TABLE "usuarios" ENABLE TRIGGER USER;

ALTER TABLE "vinculaciones_usuario" ENABLE TRIGGER USER;

INSERT INTO auditoria(id,accion,entidad,detalle,fecha,resultado)
VALUES(gen_random_uuid(),'USER_DOCUMENT_PRIMARY_KEY_MIGRATION','usuarios',
jsonb_build_object('proceso_sistema',true,'origen_cedulas','codigo confirmado por usuario','usuarios_preservados',(SELECT count(*) FROM usuarios),'relaciones_actualizadas',28,'auditorias_anteriores_conservadas',true),CURRENT_TIMESTAMP,'SUCCESS');
COMMIT;
