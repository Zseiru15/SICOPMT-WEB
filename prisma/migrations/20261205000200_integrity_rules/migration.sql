BEGIN;

-- Reglas adicionales: Prisma describe las relaciones; PostgreSQL protege la integridad.
ALTER TABLE usuarios
 ADD CONSTRAINT usuarios_cedula_valida CHECK (cedula ~ '^[0-9]{5,30}$'),
 ADD CONSTRAINT usuarios_hash_argon2id CHECK (contrasena_hash IS NULL OR contrasena_hash LIKE '$argon2id$%');
ALTER TABLE vinculaciones_usuario ADD CONSTRAINT vinculacion_fechas CHECK (fin IS NULL OR fin >= inicio);
ALTER TABLE recuperaciones_contrasena
 ADD CONSTRAINT recuperacion_fechas CHECK (expira_en > creado_en AND (usado_en IS NULL OR usado_en >= creado_en)),
 ADD CONSTRAINT recuperacion_asistida_actor CHECK (metodo <> 'ASSISTED' OR (iniciado_por_id IS NOT NULL AND verificacion_identidad IS NOT NULL));
ALTER TABLE sesiones ADD CONSTRAINT sesion_fechas CHECK (expira_en > inicio AND ultima_actividad >= inicio AND (fin IS NULL OR fin >= inicio));
ALTER TABLE sesion_contextos ADD CONSTRAINT contexto_fechas CHECK (fin IS NULL OR fin >= inicio);
CREATE UNIQUE INDEX sesion_un_contexto_abierto ON sesion_contextos(sesion_id) WHERE fin IS NULL;
CREATE INDEX sesiones_vigencia ON sesiones(usuario_id, expira_en) WHERE revocada_en IS NULL AND fin IS NULL;

ALTER TABLE recursos
 ADD CONSTRAINT recurso_subcategoria_coherente FOREIGN KEY (subcategoria_id, categoria_id) REFERENCES subcategorias_recursos(id, categoria_id) ON DELETE RESTRICT,
 ADD CONSTRAINT recurso_limites CHECK ((existencia_minima IS NULL OR existencia_minima >= 0) AND (limite_prestamo_segundos IS NULL OR limite_prestamo_segundos > 0) AND (umbral_mantenimiento_segundos IS NULL OR umbral_mantenimiento_segundos > 0));
ALTER TABLE lotes_recursos
 ADD CONSTRAINT lote_cantidad_positiva CHECK (cantidad_ingreso > 0),
 ADD CONSTRAINT lote_fechas CHECK (vencimiento IS NULL OR fabricacion IS NULL OR vencimiento >= fabricacion);
ALTER TABLE existencias
 ADD CONSTRAINT existencia_lote_coherente FOREIGN KEY (lote_id, recurso_id) REFERENCES lotes_recursos(id, recurso_id) ON DELETE RESTRICT,
 ADD CONSTRAINT existencias_no_negativas CHECK (LEAST(disponible, prestado, mantenimiento, en_transito, baja, consumido) >= 0);
CREATE UNIQUE INDEX existencias_recurso_laboratorio_lote ON existencias(recurso_id, laboratorio_id, lote_id) NULLS NOT DISTINCT;
ALTER TABLE detalle_prestamos ADD CONSTRAINT solicitud_cantidad_positiva CHECK (cantidad_solicitada > 0);
ALTER TABLE detalle_entregas ADD CONSTRAINT entrega_cantidad_positiva CHECK (cantidad > 0);
ALTER TABLE detalle_devoluciones ADD CONSTRAINT devolucion_cantidad_positiva CHECK (cantidad > 0);
ALTER TABLE detalle_bajas ADD CONSTRAINT baja_cantidad_positiva CHECK (cantidad > 0);
ALTER TABLE detalle_mantenimientos ADD CONSTRAINT mantenimiento_cantidad_positiva CHECK (cantidad > 0);
ALTER TABLE mantenimientos ADD CONSTRAINT mantenimiento_fechas_costo CHECK ((fin IS NULL OR (inicio IS NOT NULL AND fin >= inicio)) AND (costo IS NULL OR costo >= 0));
ALTER TABLE traslados
 ADD CONSTRAINT traslado_laboratorios_distintos CHECK (laboratorio_origen_id <> laboratorio_destino_id),
 ADD CONSTRAINT traslado_recepcion_completa CHECK (estado NOT IN ('RECEIVED','DISCREPANCY') OR (recibido_por_id IS NOT NULL AND recibido_en IS NOT NULL)),
 ADD CONSTRAINT traslado_fechas CHECK ((enviado_en IS NULL OR enviado_en >= solicitado_en) AND (recibido_en IS NULL OR (enviado_en IS NOT NULL AND recibido_en >= enviado_en)));
ALTER TABLE detalle_traslados ADD CONSTRAINT traslado_cantidades CHECK (cantidad_enviada > 0 AND (cantidad_recibida IS NULL OR (cantidad_recibida >= 0 AND cantidad_recibida <= cantidad_enviada)));
ALTER TABLE prestamos ADD CONSTRAINT prestamo_fechas CHECK ((aprobado_en IS NULL OR (aprobado_por_id IS NOT NULL AND aprobado_en >= solicitado_en)) AND (cerrado_en IS NULL OR cerrado_en >= solicitado_en));
ALTER TABLE movimientos_inventario
 ADD CONSTRAINT movimiento_cantidad CHECK (cantidad > 0),
 ADD CONSTRAINT movimiento_un_origen CHECK (num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id) <= 1),
 ADD CONSTRAINT movimiento_tipo_origen CHECK (
  (tipo IN ('ENTRY','ADJUSTMENT') AND num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id)=0) OR
  (tipo IN ('DELIVERY','CONSUMPTION') AND detalle_entrega_id IS NOT NULL) OR
  (tipo='RETURN' AND detalle_devolucion_id IS NOT NULL) OR
  (tipo IN ('TRANSFER_OUT','TRANSFER_IN') AND detalle_traslado_id IS NOT NULL) OR
  (tipo='RETIREMENT' AND detalle_baja_id IS NOT NULL) OR
  (tipo IN ('MAINTENANCE_OUT','MAINTENANCE_IN') AND detalle_mantenimiento_id IS NOT NULL));
ALTER TABLE alertas ADD CONSTRAINT alerta_objetivo CHECK (num_nonnulls(recurso_id, lote_id, detalle_prestamo_id) >= 1);

-- El contexto conserva el rol utilizado en ese momento, aunque la sesión cambie de rol.
CREATE FUNCTION validar_contexto_sesion() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE propietario uuid; asignado uuid;
BEGIN
 SELECT usuario_id INTO propietario FROM sesiones WHERE id=NEW.sesion_id;
 SELECT usuario_id INTO asignado FROM usuario_roles WHERE id=NEW.usuario_rol_id AND activo;
 IF propietario IS DISTINCT FROM asignado THEN RAISE EXCEPTION 'El rol no pertenece al usuario de la sesion o esta inactivo' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER contexto_usuario_valido BEFORE INSERT OR UPDATE ON sesion_contextos FOR EACH ROW EXECUTE FUNCTION validar_contexto_sesion();

CREATE FUNCTION validar_categoria_recurso() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.retornable AND EXISTS(SELECT 1 FROM categorias_recursos WHERE id=NEW.categoria_id AND codigo='CONSUMIBLE') THEN
   RAISE EXCEPTION 'Un consumible no requiere devolucion' USING ERRCODE='23514';
 END IF;
 IF TG_OP='UPDATE' AND (NEW.seguimiento <> OLD.seguimiento OR NEW.categoria_id <> OLD.categoria_id OR NEW.retornable <> OLD.retornable) AND
   (EXISTS(SELECT 1 FROM existencias WHERE recurso_id=OLD.id) OR EXISTS(SELECT 1 FROM detalle_prestamos WHERE recurso_id=OLD.id)) THEN
   RAISE EXCEPTION 'El seguimiento, categoria y devolucion no se cambian despues de registrar operaciones' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER categoria_recurso_valida BEFORE INSERT OR UPDATE ON recursos FOR EACH ROW EXECUTE FUNCTION validar_categoria_recurso();

-- Todas las cantidades se actualizan desde el libro de movimientos en la misma transacción.
CREATE FUNCTION proteger_existencias() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE modo "TrackingMode"; total numeric;
BEGIN
 IF TG_OP='UPDATE' AND pg_trigger_depth()=1 THEN
   RAISE EXCEPTION 'Modificar existencias mediante movimientos_inventario' USING ERRCODE='23514';
 END IF;
 IF TG_OP='INSERT' AND (NEW.disponible+NEW.prestado+NEW.mantenimiento+NEW.en_transito+NEW.baja+NEW.consumido) <> 0 THEN
   RAISE EXCEPTION 'La existencia inicia en cero; registre el ingreso como movimiento' USING ERRCODE='23514';
 END IF;
 SELECT seguimiento INTO modo FROM recursos WHERE id=NEW.recurso_id FOR UPDATE;
 IF modo='INDIVIDUAL' THEN
   SELECT COALESCE(sum(disponible+prestado+mantenimiento+en_transito+baja+consumido),0) INTO total FROM existencias WHERE recurso_id=NEW.recurso_id AND id<>NEW.id;
   IF total+NEW.disponible+NEW.prestado+NEW.mantenimiento+NEW.en_transito+NEW.baja+NEW.consumido > 1 OR
      NEW.disponible<>trunc(NEW.disponible) OR NEW.prestado<>trunc(NEW.prestado) OR NEW.mantenimiento<>trunc(NEW.mantenimiento) OR NEW.en_transito<>trunc(NEW.en_transito) OR NEW.baja<>trunc(NEW.baja) OR NEW.consumido<>trunc(NEW.consumido) THEN
     RAISE EXCEPTION 'Un recurso individual representa una sola unidad' USING ERRCODE='23514';
   END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER existencias_protegidas BEFORE INSERT OR UPDATE ON existencias FOR EACH ROW EXECUTE FUNCTION proteger_existencias();

CREATE FUNCTION aplicar_movimiento_inventario() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE q numeric:=NEW.cantidad; a numeric:=NEW.delta_disponible; p numeric:=NEW.delta_prestado;
 m numeric:=NEW.delta_mantenimiento; t numeric:=NEW.delta_transito; b numeric:=NEW.delta_baja; c numeric:=NEW.delta_consumido;
 es_retornable boolean; valido boolean:=false; recurso uuid;
BEGIN
 SELECT e.recurso_id,r.retornable INTO recurso,es_retornable FROM existencias e JOIN recursos r ON r.id=e.recurso_id WHERE e.id=NEW.existencia_id;
 -- Serialize all movements of a resource, including transfers between laboratories.
 PERFORM 1 FROM recursos WHERE id=recurso FOR UPDATE;
 CASE NEW.tipo
 WHEN 'ENTRY' THEN valido:=a=q AND p=0 AND m=0 AND t=0 AND b=0 AND c=0;
 WHEN 'DELIVERY' THEN valido:=es_retornable AND a=-q AND p=q AND m=0 AND t=0 AND b=0 AND c=0 AND NEW.detalle_entrega_id IS NOT NULL;
 WHEN 'CONSUMPTION' THEN valido:=NOT es_retornable AND a=-q AND c=q AND p=0 AND m=0 AND t=0 AND b=0 AND NEW.detalle_entrega_id IS NOT NULL;
 WHEN 'RETURN' THEN valido:=es_retornable AND p=-q AND a>=0 AND m>=0 AND a+m=q AND t=0 AND b=0 AND c=0 AND NEW.detalle_devolucion_id IS NOT NULL;
 WHEN 'MAINTENANCE_OUT' THEN valido:=a=-q AND m=q AND p=0 AND t=0 AND b=0 AND c=0 AND NEW.detalle_mantenimiento_id IS NOT NULL;
 WHEN 'MAINTENANCE_IN' THEN valido:=a=q AND m=-q AND p=0 AND t=0 AND b=0 AND c=0 AND NEW.detalle_mantenimiento_id IS NOT NULL;
 WHEN 'RETIREMENT' THEN valido:=a<=0 AND m<=0 AND a+m=-q AND b=q AND p=0 AND t=0 AND c=0 AND NEW.detalle_baja_id IS NOT NULL;
 WHEN 'TRANSFER_OUT' THEN valido:=a=-q AND t=q AND p=0 AND m=0 AND b=0 AND c=0 AND NEW.detalle_traslado_id IS NOT NULL;
 WHEN 'TRANSFER_IN' THEN valido:=((t=-q AND a=0) OR (a=q AND t=0)) AND p=0 AND m=0 AND b=0 AND c=0 AND NEW.detalle_traslado_id IS NOT NULL;
 WHEN 'ADJUSTMENT' THEN valido:=abs(a)=q AND p=0 AND m=0 AND t=0 AND b=0 AND c=0;
 END CASE;
 IF NOT valido THEN RAISE EXCEPTION 'Los cambios de saldo no corresponden al tipo de movimiento' USING ERRCODE='23514'; END IF;
 UPDATE existencias SET disponible=disponible+a,prestado=prestado+p,mantenimiento=mantenimiento+m,en_transito=en_transito+t,baja=baja+b,consumido=consumido+c,actualizado_en=CURRENT_TIMESTAMP WHERE id=NEW.existencia_id;
 RETURN NEW;
END $$;
CREATE TRIGGER movimiento_actualiza_saldos AFTER INSERT ON movimientos_inventario FOR EACH ROW EXECUTE FUNCTION aplicar_movimiento_inventario();

CREATE FUNCTION validar_entrega() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE solicitante uuid;
BEGIN
 SELECT solicitante_id INTO solicitante FROM prestamos WHERE id=NEW.prestamo_id AND estado IN ('APPROVED','IN_PROGRESS','PARTIALLY_RETURNED') FOR UPDATE;
 IF solicitante IS NULL OR solicitante<>NEW.recibido_por_id THEN RAISE EXCEPTION 'La entrega requiere aprobacion y el receptor debe ser el solicitante' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER entrega_receptor_valido BEFORE INSERT ON entregas FOR EACH ROW EXECUTE FUNCTION validar_entrega();

CREATE FUNCTION validar_detalle_entrega() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE d detalle_prestamos%ROWTYPE; e entregas%ROWTYPE; s existencias%ROWTYPE; retornable boolean;
BEGIN
 SELECT * INTO d FROM detalle_prestamos WHERE id=NEW.detalle_prestamo_id FOR UPDATE;
 SELECT * INTO e FROM entregas WHERE id=NEW.entrega_id;
 SELECT * INTO s FROM existencias WHERE id=NEW.existencia_id;
 SELECT r.retornable INTO retornable FROM recursos r WHERE r.id=d.recurso_id;
 IF e.prestamo_id<>d.prestamo_id OR s.recurso_id<>d.recurso_id OR s.laboratorio_id<>(SELECT laboratorio_id FROM prestamos WHERE id=d.prestamo_id) OR d.requiere_devolucion<>retornable THEN
   RAISE EXCEPTION 'El elemento, laboratorio o devolucion no corresponden al prestamo' USING ERRCODE='23514';
 END IF;
 IF COALESCE((SELECT sum(cantidad) FROM detalle_entregas WHERE detalle_prestamo_id=d.id),0)+NEW.cantidad>d.cantidad_solicitada THEN
   RAISE EXCEPTION 'La cantidad entregada supera la solicitada' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER detalle_entrega_valido BEFORE INSERT ON detalle_entregas FOR EACH ROW EXECUTE FUNCTION validar_detalle_entrega();

CREATE FUNCTION validar_detalle_devolucion() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE d detalle_entregas%ROWTYPE; solicitud detalle_prestamos%ROWTYPE; devolucion devoluciones%ROWTYPE;
BEGIN
 SELECT * INTO d FROM detalle_entregas WHERE id=NEW.detalle_entrega_id FOR UPDATE;
 SELECT * INTO solicitud FROM detalle_prestamos WHERE id=d.detalle_prestamo_id;
 SELECT * INTO devolucion FROM devoluciones WHERE id=NEW.devolucion_id;
 IF NOT solicitud.requiere_devolucion OR solicitud.prestamo_id<>devolucion.prestamo_id OR devolucion.devuelto_en<(SELECT entregado_en FROM entregas WHERE id=d.entrega_id) THEN
   RAISE EXCEPTION 'La devolucion no corresponde a una entrega retornable del prestamo' USING ERRCODE='23514';
 END IF;
 IF COALESCE((SELECT sum(cantidad) FROM detalle_devoluciones WHERE detalle_entrega_id=d.id),0)+NEW.cantidad>d.cantidad THEN
   RAISE EXCEPTION 'La cantidad devuelta supera la entregada' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER detalle_devolucion_valido BEFORE INSERT ON detalle_devoluciones FOR EACH ROW EXECUTE FUNCTION validar_detalle_devolucion();

-- No se reescriben hechos históricos. Las correcciones se registran como eventos nuevos.
CREATE FUNCTION impedir_cambio_historico() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'El registro historico no se modifica ni elimina: %',TG_TABLE_NAME USING ERRCODE='23000'; END $$;
DO $$ DECLARE tabla text; BEGIN
 FOREACH tabla IN ARRAY ARRAY['movimientos_inventario','entregas','detalle_entregas','devoluciones','detalle_devoluciones','eventos_seguridad','logs_tecnicos','intentos_notificacion'] LOOP
  EXECUTE format('CREATE TRIGGER historial_inmutable BEFORE UPDATE OR DELETE ON %I FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico()',tabla);
 END LOOP;
END $$;
CREATE TRIGGER auditoria_no_truncar BEFORE TRUNCATE ON auditoria FOR EACH STATEMENT EXECUTE FUNCTION impedir_cambio_historico();
-- La asignación utilizada no puede convertirse retrospectivamente en otro rol/ámbito.
CREATE FUNCTION proteger_asignacion_usada() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF ROW(NEW.usuario_id,NEW.rol_id,NEW.sede_id,NEW.laboratorio_id) IS DISTINCT FROM ROW(OLD.usuario_id,OLD.rol_id,OLD.sede_id,OLD.laboratorio_id)
 AND EXISTS(SELECT 1 FROM sesion_contextos WHERE usuario_rol_id=OLD.id) THEN
  RAISE EXCEPTION 'Cree otra asignacion; no cambie la identidad de un rol utilizado' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER asignacion_usada_inmutable BEFORE UPDATE ON usuario_roles FOR EACH ROW EXECUTE FUNCTION proteger_asignacion_usada();

CREATE FUNCTION validar_novedad_prestatario() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.prestatario_id IS DISTINCT FROM (SELECT p.solicitante_id FROM detalle_prestamos d JOIN prestamos p ON p.id=d.prestamo_id WHERE d.id=NEW.detalle_prestamo_id) OR
 (NEW.detalle_devolucion_id IS NOT NULL AND NEW.detalle_prestamo_id IS DISTINCT FROM (SELECT e.detalle_prestamo_id FROM detalle_devoluciones d JOIN detalle_entregas e ON e.id=d.detalle_entrega_id WHERE d.id=NEW.detalle_devolucion_id)) THEN
  RAISE EXCEPTION 'La novedad debe corresponder al prestatario y elemento de la devolucion' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER novedad_prestatario_valido BEFORE INSERT OR UPDATE ON novedades FOR EACH ROW EXECUTE FUNCTION validar_novedad_prestatario();

CREATE FUNCTION validar_origen_movimiento() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE origen uuid; limite numeric; acumulado numeric; recurso uuid; contexto_usuario uuid;
BEGIN
 SELECT s.usuario_id INTO contexto_usuario FROM sesion_contextos c JOIN sesiones s ON s.id=c.sesion_id WHERE c.id=NEW.contexto_id;
 IF NEW.actor_id IS DISTINCT FROM contexto_usuario THEN RAISE EXCEPTION 'El actor no corresponde al contexto de sesion' USING ERRCODE='23514'; END IF;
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
END $$;
CREATE TRIGGER movimiento_origen_valido BEFORE INSERT ON movimientos_inventario FOR EACH ROW EXECUTE FUNCTION validar_origen_movimiento();

CREATE FUNCTION proteger_detalle_prestado() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF EXISTS(SELECT 1 FROM detalle_entregas WHERE detalle_prestamo_id=OLD.id) THEN
  IF ROW(NEW.prestamo_id,NEW.recurso_id,NEW.requiere_devolucion) IS DISTINCT FROM ROW(OLD.prestamo_id,OLD.recurso_id,OLD.requiere_devolucion) OR NEW.cantidad_solicitada<(SELECT sum(cantidad) FROM detalle_entregas WHERE detalle_prestamo_id=OLD.id) THEN
   RAISE EXCEPTION 'No se puede alterar un elemento ya entregado ni reducir su solicitud por debajo de lo entregado' USING ERRCODE='23514';
  END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER detalle_prestado_protegido BEFORE UPDATE ON detalle_prestamos FOR EACH ROW EXECUTE FUNCTION proteger_detalle_prestado();

-- Una entrega/devolución no puede confirmarse sin su movimiento de existencias.
CREATE FUNCTION verificar_movimiento_completo() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE registrado numeric;
BEGIN
 IF TG_TABLE_NAME='detalle_entregas' THEN
  SELECT COALESCE(sum(cantidad),0) INTO registrado FROM movimientos_inventario WHERE detalle_entrega_id=NEW.id;
 ELSE
  SELECT COALESCE(sum(cantidad),0) INTO registrado FROM movimientos_inventario WHERE detalle_devolucion_id=NEW.id;
 END IF;
 IF registrado<>NEW.cantidad THEN RAISE EXCEPTION 'La entrega/devolucion debe registrar sus movimientos completos en la misma transaccion' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE CONSTRAINT TRIGGER entrega_movimiento_completo AFTER INSERT ON detalle_entregas DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verificar_movimiento_completo();
CREATE CONSTRAINT TRIGGER devolucion_movimiento_completo AFTER INSERT ON detalle_devoluciones DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verificar_movimiento_completo();

-- Consultas compartidas para la futura aplicación; no sustituyen autorización del servidor.
CREATE VIEW vista_permisos_contexto AS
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
AND COALESCE(up.permitido,rp.id IS NOT NULL);

CREATE VIEW vista_prestamos_detalle AS
SELECT d.id detalle_prestamo_id,d.prestamo_id,d.recurso_id,p.solicitante_id,p.laboratorio_id,
 d.cantidad_solicitada,d.requiere_devolucion,d.devolucion_prevista,
 COALESCE(e.entregado,0) cantidad_entregada,COALESCE(v.devuelto,0) cantidad_devuelta,
 CASE WHEN d.requiere_devolucion THEN COALESCE(e.entregado,0)-COALESCE(v.devuelto,0) ELSE 0 END cantidad_pendiente,
 (d.requiere_devolucion AND COALESCE(e.entregado,0)>COALESCE(v.devuelto,0) AND d.devolucion_prevista<CURRENT_TIMESTAMP) vencido
FROM detalle_prestamos d JOIN prestamos p ON p.id=d.prestamo_id
LEFT JOIN LATERAL (SELECT sum(cantidad) entregado FROM detalle_entregas WHERE detalle_prestamo_id=d.id) e ON true
LEFT JOIN LATERAL (SELECT sum(vd.cantidad) devuelto FROM detalle_devoluciones vd JOIN detalle_entregas ed ON ed.id=vd.detalle_entrega_id WHERE ed.detalle_prestamo_id=d.id) v ON true;
COMMIT;
