-- SICOPMT WEB: instalación vacía; no cargar en una base que ya tenga tablas.
BEGIN;
DO $$ BEGIN IF current_database()<>'sicopmt_web' THEN RAISE EXCEPTION 'Seleccione sicopmt_web'; END IF; IF EXISTS(SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE') THEN RAISE EXCEPTION 'La base debe estar vacia'; END IF; END $$;
--
-- PostgreSQL database dump
--

-- Dumped from database version 17.4
-- Dumped by pg_dump version 17.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: AlertStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."AlertStatus" AS ENUM (
    'OPEN',
    'ACKNOWLEDGED',
    'RESOLVED'
);


--
-- Name: CrudOperation; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."CrudOperation" AS ENUM (
    'CREAR',
    'LEER',
    'ACTUALIZAR',
    'ELIMINAR'
);


--
-- Name: IncidentStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."IncidentStatus" AS ENUM (
    'OPEN',
    'UNDER_REVIEW',
    'RESOLVED'
);


--
-- Name: LoanStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."LoanStatus" AS ENUM (
    'REQUESTED',
    'APPROVED',
    'IN_PROGRESS',
    'PARTIALLY_RETURNED',
    'CLOSED',
    'CANCELLED',
    'REJECTED'
);


--
-- Name: LogLevel; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."LogLevel" AS ENUM (
    'INFO',
    'WARNING',
    'ERROR',
    'CRITICAL'
);


--
-- Name: MaintenanceStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."MaintenanceStatus" AS ENUM (
    'PLANNED',
    'IN_PROGRESS',
    'COMPLETED',
    'CANCELLED'
);


--
-- Name: MaintenanceType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."MaintenanceType" AS ENUM (
    'PREVENTIVE',
    'CORRECTIVE'
);


--
-- Name: MovementType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."MovementType" AS ENUM (
    'ENTRY',
    'DELIVERY',
    'RETURN',
    'CONSUMPTION',
    'TRANSFER_OUT',
    'TRANSFER_IN',
    'RETIREMENT',
    'MAINTENANCE_OUT',
    'MAINTENANCE_IN',
    'ADJUSTMENT'
);


--
-- Name: NotificationStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."NotificationStatus" AS ENUM (
    'PENDING',
    'PROCESSING',
    'SENT',
    'FAILED',
    'CANCELLED'
);


--
-- Name: OperationResult; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."OperationResult" AS ENUM (
    'SUCCESS',
    'DENIED',
    'FAILURE'
);


--
-- Name: RecoveryMethod; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."RecoveryMethod" AS ENUM (
    'EMAIL',
    'ASSISTED'
);


--
-- Name: ResourceKind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."ResourceKind" AS ENUM (
    'EQUIPO',
    'CONSUMIBLE',
    'EXTRA'
);


--
-- Name: ReturnCondition; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."ReturnCondition" AS ENUM (
    'GOOD',
    'DAMAGED',
    'INCOMPLETE'
);


--
-- Name: TrackingMode; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."TrackingMode" AS ENUM (
    'INDIVIDUAL',
    'QUANTITY'
);


--
-- Name: TransferStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."TransferStatus" AS ENUM (
    'REQUESTED',
    'IN_TRANSIT',
    'RECEIVED',
    'REJECTED',
    'CANCELLED',
    'DISCREPANCY'
);


--
-- Name: UserProfileStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."UserProfileStatus" AS ENUM (
    'PENDING',
    'COMPLETE'
);


--
-- Name: actualizar_cuenta_acceso_total(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.actualizar_cuenta_acceso_total() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF NEW.acceso_total THEN PERFORM sincronizar_roles_acceso_total(NEW.pais_documento,NEW.tipo_documento,NEW.numero_documento); END IF;
 RETURN NEW; END
$$;


--
-- Name: actualizar_roles_acceso_total(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.actualizar_roles_acceso_total() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE cuenta record; BEGIN
 IF NEW.activo THEN FOR cuenta IN SELECT pais_documento,tipo_documento,numero_documento FROM usuarios WHERE acceso_total ORDER BY pais_documento,tipo_documento,numero_documento LOOP
 PERFORM sincronizar_roles_acceso_total(cuenta.pais_documento,cuenta.tipo_documento,cuenta.numero_documento); END LOOP; END IF;
 RETURN NEW; END
$$;


--
-- Name: aplicar_movimiento_inventario(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.aplicar_movimiento_inventario() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE q numeric:=NEW.cantidad; a numeric:=NEW.delta_disponible; p numeric:=NEW.delta_prestado;
 m numeric:=NEW.delta_mantenimiento; t numeric:=NEW.delta_transito; b numeric:=NEW.delta_baja; c numeric:=NEW.delta_consumido;
 es_retornable boolean; valido boolean:=false; recurso text;
BEGIN
 SELECT e.recurso_codigo,r.retornable INTO recurso,es_retornable FROM existencias e JOIN recursos r ON r.codigo=e.recurso_codigo WHERE e.id=NEW.existencia_id;
 PERFORM 1 FROM recursos WHERE codigo=recurso FOR UPDATE;
 CASE NEW.tipo
 WHEN 'ENTRY' THEN valido:=a=q AND p=0 AND m=0 AND t=0 AND b=0 AND c=0;
 WHEN 'DELIVERY' THEN valido:=es_retornable AND a=-q AND p=q AND m=0 AND t=0 AND b=0 AND c=0 AND NEW.detalle_entrega_id IS NOT NULL;
 WHEN 'CONSUMPTION' THEN valido:=NOT es_retornable AND a=-q AND c=q AND p=0 AND m=0 AND t=0 AND b=0 AND NEW.detalle_entrega_id IS NOT NULL;
 WHEN 'RETURN' THEN
  valido:=NEW.detalle_devolucion_id IS NOT NULL AND (
   (es_retornable AND p=-q AND a>=0 AND m>=0 AND a+m=q AND t=0 AND b=0 AND c=0) OR
   (NOT es_retornable AND a=q AND c=-q AND p=0 AND m=0 AND t=0 AND b=0 AND EXISTS(SELECT 1 FROM detalle_devoluciones WHERE id=NEW.detalle_devolucion_id AND sin_uso AND condicion='GOOD')));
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


--
-- Name: auditoria_impedir_modificacion(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.auditoria_impedir_modificacion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  RAISE EXCEPTION 'Los registros de auditoria no se pueden modificar ni eliminar'
    USING ERRCODE = '23000';
END;
$$;


--
-- Name: cerrar_contextos_sesion(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cerrar_contextos_sesion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN
 IF (NEW.fin IS NOT NULL OR NEW.revocada_en IS NOT NULL) AND OLD.fin IS NULL AND OLD.revocada_en IS NULL THEN
 UPDATE sesion_contextos SET fin=greatest(inicio,coalesce(NEW.fin,NEW.revocada_en)) WHERE sesion_id=NEW.id AND fin IS NULL;
 INSERT INTO eventos_seguridad(usuario_pais,usuario_tipo_documento,usuario_documento,tipo,resultado,detalle,sesion_id) VALUES(NEW.usuario_pais,NEW.usuario_tipo_documento,NEW.usuario_documento,'SESSION_CLOSED','SUCCESS',jsonb_build_object('contextos_cerrados',true),NEW.id);
 END IF; RETURN NEW; END $$;


--
-- Name: generar_codigo(text, regclass, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.generar_codigo(prefijo text, secuencia regclass, ancho integer) RETURNS text
    LANGUAGE plpgsql
    AS $$ DECLARE n text; BEGIN n:=nextval(secuencia)::text; RETURN prefijo||lpad(n,greatest(ancho,length(n)),'0'); END $$;


--
-- Name: impedir_cambio_codigo(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.impedir_cambio_codigo() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN
 IF to_jsonb(NEW)->TG_ARGV[0] IS DISTINCT FROM to_jsonb(OLD)->TG_ARGV[0] THEN RAISE EXCEPTION 'El codigo es permanente; cambie el nombre o cree otro registro' USING ERRCODE='23514'; END IF; RETURN NEW; END $$;


--
-- Name: impedir_cambio_historico(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.impedir_cambio_historico() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN RAISE EXCEPTION 'El registro historico no se modifica ni elimina: %',TG_TABLE_NAME USING ERRCODE='23000'; END $$;


--
-- Name: proteger_asignacion_usada(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.proteger_asignacion_usada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF ROW(NEW.usuario_pais,NEW.usuario_tipo_documento,NEW.usuario_documento,NEW.rol_codigo,NEW.sede_codigo,NEW.laboratorio_sede_codigo,NEW.laboratorio_codigo) IS DISTINCT FROM ROW(OLD.usuario_pais,OLD.usuario_tipo_documento,OLD.usuario_documento,OLD.rol_codigo,OLD.sede_codigo,OLD.laboratorio_sede_codigo,OLD.laboratorio_codigo)
 AND EXISTS(SELECT 1 FROM sesion_contextos WHERE usuario_rol_id=OLD.id) THEN
  RAISE EXCEPTION 'Cree otra asignacion; no cambie la identidad de un rol utilizado' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: proteger_contexto_historico(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.proteger_contexto_historico() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN
 IF TG_OP='DELETE' OR ROW(NEW.sesion_id,NEW.usuario_rol_id,NEW.inicio) IS DISTINCT FROM ROW(OLD.sesion_id,OLD.usuario_rol_id,OLD.inicio) OR (OLD.fin IS NOT NULL AND NEW.fin IS DISTINCT FROM OLD.fin) THEN RAISE EXCEPTION 'El contexto conserva sesion, rol e intervalo historico' USING ERRCODE='23000'; END IF;
 RETURN NEW; END $$;


--
-- Name: proteger_detalle_prestado(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.proteger_detalle_prestado() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF EXISTS(SELECT 1 FROM detalle_entregas WHERE detalle_prestamo_id=OLD.id) THEN
  IF ROW(NEW.prestamo_id,NEW.recurso_codigo,NEW.requiere_devolucion) IS DISTINCT FROM ROW(OLD.prestamo_id,OLD.recurso_codigo,OLD.requiere_devolucion) OR NEW.cantidad_solicitada<(SELECT sum(cantidad) FROM detalle_entregas WHERE detalle_prestamo_id=OLD.id) THEN
   RAISE EXCEPTION 'No se puede alterar un elemento ya entregado ni reducir su solicitud por debajo de lo entregado' USING ERRCODE='23514';
  END IF;
 END IF;
 RETURN NEW;
END $$;


--
-- Name: proteger_existencias(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.proteger_existencias() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE modo "TrackingMode"; total numeric; u unidades_recursos%ROWTYPE;
BEGIN
 IF TG_OP='UPDATE' AND (pg_trigger_depth()=1 OR ROW(NEW.recurso_codigo,NEW.laboratorio_sede_codigo,NEW.laboratorio_codigo,NEW.lote_codigo,NEW.unidad_codigo) IS DISTINCT FROM ROW(OLD.recurso_codigo,OLD.laboratorio_sede_codigo,OLD.laboratorio_codigo,OLD.lote_codigo,OLD.unidad_codigo)) THEN RAISE EXCEPTION 'La existencia conserva su identidad; los saldos cambian mediante movimientos' USING ERRCODE='23514'; END IF;
 IF TG_OP='INSERT' AND (NEW.disponible+NEW.prestado+NEW.mantenimiento+NEW.en_transito+NEW.baja+NEW.consumido)<>0 THEN RAISE EXCEPTION 'La existencia inicia en cero' USING ERRCODE='23514'; END IF;
 SELECT seguimiento INTO modo FROM recursos WHERE codigo=NEW.recurso_codigo FOR UPDATE;
 IF (modo='INDIVIDUAL')<>(NEW.unidad_codigo IS NOT NULL) THEN RAISE EXCEPTION 'Seguimiento individual exige unidad; cantidades no la usan' USING ERRCODE='23514'; END IF;
 IF NEW.unidad_codigo IS NOT NULL THEN
  SELECT * INTO u FROM unidades_recursos WHERE codigo=NEW.unidad_codigo;
  IF u.lote_codigo IS DISTINCT FROM NEW.lote_codigo THEN RAISE EXCEPTION 'La unidad conserva el lote de origen' USING ERRCODE='23514'; END IF;
  SELECT coalesce(sum(disponible+prestado+mantenimiento+en_transito+baja+consumido),0) INTO total FROM existencias WHERE unidad_codigo=NEW.unidad_codigo AND id<>NEW.id;
  IF total+NEW.disponible+NEW.prestado+NEW.mantenimiento+NEW.en_transito+NEW.baja+NEW.consumido>1 OR
     NEW.disponible<>trunc(NEW.disponible) OR NEW.prestado<>trunc(NEW.prestado) OR NEW.mantenimiento<>trunc(NEW.mantenimiento) OR NEW.en_transito<>trunc(NEW.en_transito) OR NEW.baja<>trunc(NEW.baja) OR NEW.consumido<>trunc(NEW.consumido) THEN RAISE EXCEPTION 'Una unidad fisica no puede duplicarse ni fraccionarse' USING ERRCODE='23514'; END IF;
 END IF;
 RETURN NEW;
END
$$;


--
-- Name: proteger_unidad_usada(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.proteger_unidad_usada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN
 IF ROW(NEW.codigo,NEW.recurso_codigo,NEW.lote_codigo) IS DISTINCT FROM ROW(OLD.codigo,OLD.recurso_codigo,OLD.lote_codigo) AND EXISTS(SELECT 1 FROM existencias WHERE unidad_codigo=OLD.codigo) THEN RAISE EXCEPTION 'La unidad con historial conserva su identidad, recurso y lote' USING ERRCODE='23514'; END IF; RETURN NEW; END $$;


--
-- Name: sincronizar_roles_acceso_total(text, text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sincronizar_roles_acceso_total(pais text, tipo text, numero text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE nuevos integer; reactivados integer;
BEGIN
 PERFORM 1 FROM usuarios WHERE pais_documento=pais AND tipo_documento=tipo AND numero_documento=numero AND acceso_total FOR UPDATE;
 IF NOT FOUND THEN RETURN; END IF;
 UPDATE usuario_roles a SET activo=true FROM roles r WHERE a.usuario_pais=pais AND a.usuario_tipo_documento=tipo AND a.usuario_documento=numero AND a.rol_codigo=r.codigo AND r.activo AND NOT a.activo;
 GET DIAGNOSTICS reactivados=ROW_COUNT;
 INSERT INTO usuario_roles(usuario_pais,usuario_tipo_documento,usuario_documento,rol_codigo,creado_en,activo)
 SELECT pais,tipo,numero,r.codigo,CURRENT_TIMESTAMP,true FROM roles r WHERE r.activo AND NOT EXISTS(SELECT 1 FROM usuario_roles a WHERE a.usuario_pais=pais AND a.usuario_tipo_documento=tipo AND a.usuario_documento=numero AND a.rol_codigo=r.codigo) ON CONFLICT DO NOTHING;
 GET DIAGNOSTICS nuevos=ROW_COUNT;
 IF nuevos+reactivados>0 THEN INSERT INTO auditoria(accion,entidad,entidad_id,detalle) VALUES('FULL_ACCESS_ROLE_SYNC','usuarios',pais||':'||tipo||':'||numero,jsonb_build_object('proceso_sistema',true,'roles_asignados',nuevos,'roles_reactivados',reactivados)); END IF;
END $$;


--
-- Name: validar_categoria_recurso(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_categoria_recurso() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF NEW.retornable AND EXISTS(SELECT 1 FROM categorias_recursos WHERE codigo=NEW.categoria_codigo AND tipo='CONSUMIBLE') THEN
   RAISE EXCEPTION 'Un consumible no requiere devolucion' USING ERRCODE='23514';
 END IF;
 IF TG_OP='UPDATE' AND (NEW.seguimiento <> OLD.seguimiento OR NEW.categoria_codigo <> OLD.categoria_codigo OR NEW.retornable <> OLD.retornable) AND
   (EXISTS(SELECT 1 FROM existencias WHERE recurso_codigo=OLD.codigo) OR EXISTS(SELECT 1 FROM detalle_prestamos WHERE recurso_codigo=OLD.codigo)) THEN
   RAISE EXCEPTION 'El seguimiento, categoria y devolucion no se cambian despues de registrar operaciones' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: validar_contexto_sesion(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_contexto_sesion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE propietario record; asignado record;
BEGIN
 SELECT * INTO propietario FROM sesiones WHERE id=NEW.sesion_id FOR UPDATE;
 SELECT * INTO asignado FROM usuario_roles WHERE id=NEW.usuario_rol_id;
 IF asignado.id IS NULL OR ROW(propietario.usuario_pais,propietario.usuario_tipo_documento,propietario.usuario_documento) IS DISTINCT FROM ROW(asignado.usuario_pais,asignado.usuario_tipo_documento,asignado.usuario_documento) OR (NEW.fin IS NULL AND (NOT asignado.activo OR propietario.fin IS NOT NULL OR propietario.revocada_en IS NOT NULL OR propietario.expira_en<=CURRENT_TIMESTAMP)) THEN RAISE EXCEPTION 'El contexto requiere sesion vigente y rol propio activo' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END
$$;


--
-- Name: validar_detalle_devolucion(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_detalle_devolucion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE d detalle_entregas%ROWTYPE; solicitud detalle_prestamos%ROWTYPE; devolucion devoluciones%ROWTYPE;
BEGIN
 SELECT * INTO d FROM detalle_entregas WHERE id=NEW.detalle_entrega_id FOR UPDATE;
 SELECT * INTO solicitud FROM detalle_prestamos WHERE id=d.detalle_prestamo_id;
 SELECT * INTO devolucion FROM devoluciones WHERE id=NEW.devolucion_id;
 IF (NOT solicitud.requiere_devolucion AND NOT NEW.sin_uso) OR solicitud.prestamo_id<>devolucion.prestamo_id OR devolucion.devuelto_en<(SELECT entregado_en FROM entregas WHERE id=d.entrega_id) THEN
  RAISE EXCEPTION 'La devolucion debe corresponder a su entrega; consumibles solo sin usar' USING ERRCODE='23514';
 END IF;
 IF COALESCE((SELECT sum(cantidad) FROM detalle_devoluciones WHERE detalle_entrega_id=d.id),0)+NEW.cantidad>d.cantidad THEN
  RAISE EXCEPTION 'La cantidad devuelta supera la entregada' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: validar_detalle_entrega(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_detalle_entrega() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE d detalle_prestamos%ROWTYPE; e entregas%ROWTYPE; s existencias%ROWTYPE; retornable boolean;
BEGIN
 SELECT * INTO d FROM detalle_prestamos WHERE id=NEW.detalle_prestamo_id FOR UPDATE;
 SELECT * INTO e FROM entregas WHERE id=NEW.entrega_id;
 SELECT * INTO s FROM existencias WHERE id=NEW.existencia_id;
 SELECT r.retornable INTO retornable FROM recursos r WHERE r.codigo=d.recurso_codigo;
 IF e.prestamo_id<>d.prestamo_id OR s.recurso_codigo<>d.recurso_codigo OR ROW(s.laboratorio_sede_codigo,s.laboratorio_codigo)<>(SELECT laboratorio_sede_codigo,laboratorio_codigo FROM prestamos WHERE id=d.prestamo_id) OR d.requiere_devolucion<>retornable THEN
   RAISE EXCEPTION 'El elemento, laboratorio o devolucion no corresponden al prestamo' USING ERRCODE='23514';
 END IF;
 IF COALESCE((SELECT sum(cantidad) FROM detalle_entregas WHERE detalle_prestamo_id=d.id),0)+NEW.cantidad>d.cantidad_solicitada THEN
   RAISE EXCEPTION 'La cantidad entregada supera la solicitada' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: validar_entrega(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_entrega() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE p prestamos%ROWTYPE;
BEGIN
 SELECT * INTO p FROM prestamos WHERE id=NEW.prestamo_id AND estado IN ('APPROVED','IN_PROGRESS','PARTIALLY_RETURNED') FOR UPDATE;
 IF p.id IS NULL OR ROW(p.solicitante_pais,p.solicitante_tipo_documento,p.solicitante_documento) IS DISTINCT FROM ROW(NEW.recibido_por_pais,NEW.recibido_por_tipo_documento,NEW.recibido_por_documento) THEN RAISE EXCEPTION 'La entrega requiere aprobacion y receptor igual al solicitante' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END
$$;


--
-- Name: validar_novedad_prestatario(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_novedad_prestatario() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE p prestamos%ROWTYPE;
BEGIN
 SELECT p0.* INTO p FROM detalle_prestamos d JOIN prestamos p0 ON p0.id=d.prestamo_id WHERE d.id=NEW.detalle_prestamo_id;
 IF ROW(NEW.prestatario_pais,NEW.prestatario_tipo_documento,NEW.prestatario_documento) IS DISTINCT FROM ROW(p.solicitante_pais,p.solicitante_tipo_documento,p.solicitante_documento) OR
 (NEW.detalle_devolucion_id IS NOT NULL AND NEW.detalle_prestamo_id IS DISTINCT FROM (SELECT e.detalle_prestamo_id FROM detalle_devoluciones d JOIN detalle_entregas e ON e.id=d.detalle_entrega_id WHERE d.id=NEW.detalle_devolucion_id)) THEN RAISE EXCEPTION 'La novedad debe corresponder al prestatario y elemento' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END
$$;


--
-- Name: validar_origen_movimiento(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_origen_movimiento() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE origen integer; limite numeric; acumulado numeric; recurso text; contexto_usuario record;
BEGIN
 SELECT s.usuario_pais,s.usuario_tipo_documento,s.usuario_documento INTO contexto_usuario FROM sesion_contextos c JOIN sesiones s ON s.id=c.sesion_id WHERE c.id=NEW.contexto_id;
 IF ROW(NEW.actor_pais,NEW.actor_tipo_documento,NEW.actor_documento) IS DISTINCT FROM ROW(contexto_usuario.usuario_pais,contexto_usuario.usuario_tipo_documento,contexto_usuario.usuario_documento) THEN RAISE EXCEPTION 'El actor no corresponde al contexto de sesion' USING ERRCODE='23514'; END IF;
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
  SELECT recurso_codigo INTO recurso FROM existencias WHERE id=origen;
  IF (SELECT ROW(recurso_codigo,lote_codigo,unidad_codigo) FROM existencias WHERE id=origen) IS DISTINCT FROM (SELECT ROW(recurso_codigo,lote_codigo,unidad_codigo) FROM existencias WHERE id=NEW.existencia_id) THEN RAISE EXCEPTION 'El traslado debe conservar el recurso' USING ERRCODE='23514'; END IF;
 END IF;
 RETURN NEW;
END $$;


--
-- Name: verificar_movimiento_completo(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.verificar_movimiento_completo() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: accesos_pendientes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.accesos_pendientes (
    id integer NOT NULL,
    token_hash character varying(64) NOT NULL,
    usuario_pais character varying(2) NOT NULL,
    usuario_tipo_documento character varying(20) NOT NULL,
    usuario_documento character varying(30) NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    expira_en timestamp(3) with time zone NOT NULL,
    usado_en timestamp(3) with time zone,
    cancelado_en timestamp(3) with time zone,
    version_contrasena timestamp(3) with time zone,
    CONSTRAINT acceso_pendiente_fechas CHECK (((expira_en > creado_en) AND ((usado_en IS NULL) OR (usado_en >= creado_en)) AND ((cancelado_en IS NULL) OR (cancelado_en >= creado_en)) AND (num_nonnulls(usado_en, cancelado_en) <= 1)))
);


--
-- Name: accesos_pendientes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.accesos_pendientes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: accesos_pendientes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.accesos_pendientes_id_seq OWNED BY public.accesos_pendientes.id;


--
-- Name: alertas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alertas (
    id integer NOT NULL,
    tipo character varying(80) NOT NULL,
    estado public."AlertStatus" DEFAULT 'OPEN'::public."AlertStatus" NOT NULL,
    mensaje text NOT NULL,
    clave_deduplicacion character varying(180) NOT NULL,
    resuelto_en timestamp(3) with time zone,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    recurso_codigo text,
    lote_codigo text,
    detalle_prestamo_id integer,
    resuelto_por_documento character varying(30),
    resuelto_por_pais character varying(2),
    resuelto_por_tipo_documento character varying(20),
    CONSTRAINT alerta_objetivo CHECK ((num_nonnulls(recurso_codigo, lote_codigo, detalle_prestamo_id) >= 1))
);


--
-- Name: alertas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.alertas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: alertas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.alertas_id_seq OWNED BY public.alertas.id;


--
-- Name: auditoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria (
    id integer NOT NULL,
    usuario_documento character varying(30),
    accion character varying(80) NOT NULL,
    entidad character varying(80) NOT NULL,
    entidad_id character varying(120),
    detalle jsonb,
    fecha timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    antes jsonb,
    contexto_id integer,
    operacion_id integer,
    despues jsonb,
    resultado public."OperationResult" DEFAULT 'SUCCESS'::public."OperationResult" NOT NULL,
    sesion_id integer,
    referencia_legible character varying(250),
    usuario_pais character varying(2),
    usuario_tipo_documento character varying(20)
);


--
-- Name: auditoria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auditoria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auditoria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auditoria_id_seq OWNED BY public.auditoria.id;


--
-- Name: bajas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bajas (
    id integer NOT NULL,
    motivo text NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    registrado_por_documento character varying(30) NOT NULL,
    contexto_id integer NOT NULL,
    registrado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    registrado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: bajas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.bajas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bajas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.bajas_id_seq OWNED BY public.bajas.id;


--
-- Name: categorias_recursos_codigo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categorias_recursos_codigo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categorias_recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categorias_recursos (
    codigo character varying(40) DEFAULT public.generar_codigo('CAT-'::text, 'public.categorias_recursos_codigo_seq'::regclass, 3) NOT NULL,
    tipo public."ResourceKind" NOT NULL,
    nombre character varying(100) NOT NULL,
    activo boolean DEFAULT true NOT NULL
);


--
-- Name: configuraciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.configuraciones (
    clave character varying(100) NOT NULL,
    valor jsonb NOT NULL,
    actualizado_en timestamp(3) with time zone NOT NULL,
    actualizado_por_documento character varying(30) NOT NULL,
    actualizado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    actualizado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: detalle_bajas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_bajas (
    id integer NOT NULL,
    cantidad numeric(14,3) NOT NULL,
    observaciones text,
    baja_id integer NOT NULL,
    existencia_id integer NOT NULL,
    CONSTRAINT baja_cantidad_positiva CHECK ((cantidad > (0)::numeric))
);


--
-- Name: detalle_bajas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detalle_bajas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detalle_bajas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detalle_bajas_id_seq OWNED BY public.detalle_bajas.id;


--
-- Name: detalle_devoluciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_devoluciones (
    id integer NOT NULL,
    cantidad numeric(14,3) NOT NULL,
    condicion public."ReturnCondition" NOT NULL,
    observaciones text,
    devolucion_id integer NOT NULL,
    detalle_entrega_id integer NOT NULL,
    sin_uso boolean DEFAULT false NOT NULL,
    CONSTRAINT devolucion_cantidad_positiva CHECK ((cantidad > (0)::numeric)),
    CONSTRAINT devolucion_sin_uso_buen_estado CHECK (((NOT sin_uso) OR (condicion = 'GOOD'::public."ReturnCondition")))
);


--
-- Name: detalle_devoluciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detalle_devoluciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detalle_devoluciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detalle_devoluciones_id_seq OWNED BY public.detalle_devoluciones.id;


--
-- Name: detalle_entregas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_entregas (
    id integer NOT NULL,
    cantidad numeric(14,3) NOT NULL,
    condicion_salida text,
    entrega_id integer NOT NULL,
    detalle_prestamo_id integer NOT NULL,
    existencia_id integer NOT NULL,
    CONSTRAINT entrega_cantidad_positiva CHECK ((cantidad > (0)::numeric))
);


--
-- Name: detalle_entregas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detalle_entregas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detalle_entregas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detalle_entregas_id_seq OWNED BY public.detalle_entregas.id;


--
-- Name: detalle_mantenimientos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_mantenimientos (
    id integer NOT NULL,
    cantidad numeric(14,3) NOT NULL,
    observaciones text,
    mantenimiento_id integer NOT NULL,
    existencia_id integer NOT NULL,
    CONSTRAINT mantenimiento_cantidad_positiva CHECK ((cantidad > (0)::numeric))
);


--
-- Name: detalle_mantenimientos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detalle_mantenimientos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detalle_mantenimientos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detalle_mantenimientos_id_seq OWNED BY public.detalle_mantenimientos.id;


--
-- Name: detalle_prestamos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_prestamos (
    id integer NOT NULL,
    cantidad_solicitada numeric(14,3) NOT NULL,
    devolucion_prevista timestamp(3) with time zone,
    requiere_devolucion boolean NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    prestamo_id integer NOT NULL,
    recurso_codigo text NOT NULL,
    agregado_por_documento character varying(30) NOT NULL,
    agregado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    agregado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT solicitud_cantidad_positiva CHECK ((cantidad_solicitada > (0)::numeric))
);


--
-- Name: detalle_prestamos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detalle_prestamos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detalle_prestamos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detalle_prestamos_id_seq OWNED BY public.detalle_prestamos.id;


--
-- Name: detalle_traslados; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_traslados (
    id integer NOT NULL,
    cantidad_enviada numeric(14,3) NOT NULL,
    cantidad_recibida numeric(14,3),
    observaciones text,
    traslado_id integer NOT NULL,
    existencia_origen_id integer NOT NULL,
    CONSTRAINT traslado_cantidades CHECK (((cantidad_enviada > (0)::numeric) AND ((cantidad_recibida IS NULL) OR ((cantidad_recibida >= (0)::numeric) AND (cantidad_recibida <= cantidad_enviada)))))
);


--
-- Name: detalle_traslados_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.detalle_traslados_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: detalle_traslados_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.detalle_traslados_id_seq OWNED BY public.detalle_traslados.id;


--
-- Name: devoluciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.devoluciones (
    id integer NOT NULL,
    devuelto_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones text,
    prestamo_id integer NOT NULL,
    devuelto_por_documento character varying(30) NOT NULL,
    recibido_por_documento character varying(30) NOT NULL,
    contexto_id integer NOT NULL,
    devuelto_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    devuelto_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    recibido_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    recibido_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: devoluciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.devoluciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: devoluciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.devoluciones_id_seq OWNED BY public.devoluciones.id;


--
-- Name: entregas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.entregas (
    id integer NOT NULL,
    entregado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observaciones text,
    prestamo_id integer NOT NULL,
    entregado_por_documento character varying(30) NOT NULL,
    recibido_por_documento character varying(30) NOT NULL,
    contexto_id integer NOT NULL,
    entregado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    entregado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    recibido_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    recibido_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: entregas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.entregas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: entregas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.entregas_id_seq OWNED BY public.entregas.id;


--
-- Name: eventos_seguridad; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.eventos_seguridad (
    id integer NOT NULL,
    tipo character varying(80) NOT NULL,
    metodo public."RecoveryMethod",
    resultado public."OperationResult" NOT NULL,
    operacion_id integer,
    detalle jsonb,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    usuario_documento character varying(30) NOT NULL,
    actor_documento character varying(30),
    recuperacion_id integer,
    sesion_id integer,
    actor_pais character varying(2),
    actor_tipo_documento character varying(20),
    usuario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    usuario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: eventos_seguridad_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.eventos_seguridad_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: eventos_seguridad_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.eventos_seguridad_id_seq OWNED BY public.eventos_seguridad.id;


--
-- Name: existencias; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.existencias (
    id integer NOT NULL,
    disponible numeric(14,3) DEFAULT 0 NOT NULL,
    prestado numeric(14,3) DEFAULT 0 NOT NULL,
    mantenimiento numeric(14,3) DEFAULT 0 NOT NULL,
    en_transito numeric(14,3) DEFAULT 0 NOT NULL,
    baja numeric(14,3) DEFAULT 0 NOT NULL,
    consumido numeric(14,3) DEFAULT 0 NOT NULL,
    actualizado_en timestamp(3) with time zone NOT NULL,
    recurso_codigo text NOT NULL,
    lote_codigo text,
    laboratorio_codigo text NOT NULL,
    laboratorio_sede_codigo text NOT NULL,
    unidad_codigo character varying(40),
    CONSTRAINT existencias_no_negativas CHECK ((LEAST(disponible, prestado, mantenimiento, en_transito, baja, consumido) >= (0)::numeric))
);


--
-- Name: existencias_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.existencias_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: existencias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.existencias_id_seq OWNED BY public.existencias.id;


--
-- Name: imagenes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes (
    id integer NOT NULL,
    contenido bytea NOT NULL,
    formato character varying(100) NOT NULL,
    nombre_original character varying(255) NOT NULL,
    tamano_bytes integer GENERATED ALWAYS AS (octet_length(contenido)) STORED,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    subida_por_pais character varying(2) NOT NULL,
    subida_por_tipo_documento character varying(20) NOT NULL,
    subida_por_documento character varying(30) NOT NULL,
    CONSTRAINT imagenes_contenido_check CHECK ((octet_length(contenido) > 0)),
    CONSTRAINT imagenes_formato_check CHECK (((formato)::text = ANY (ARRAY[('image/jpeg'::character varying)::text, ('image/png'::character varying)::text, ('image/webp'::character varying)::text, ('image/gif'::character varying)::text, ('image/avif'::character varying)::text])))
);


--
-- Name: imagenes_bajas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_bajas (
    id integer NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_bajas_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_devoluciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_devoluciones (
    id integer NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_devoluciones_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_entregas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_entregas (
    id integer NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_entregas_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.imagenes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: imagenes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.imagenes_id_seq OWNED BY public.imagenes.id;


--
-- Name: imagenes_laboratorios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_laboratorios (
    sede_codigo text NOT NULL,
    codigo text NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_laboratorios_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_lotes_recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_lotes_recursos (
    codigo_lote text NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_lotes_recursos_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_mantenimientos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_mantenimientos (
    id integer NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_mantenimientos_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_novedades; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_novedades (
    id integer NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_novedades_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_recursos (
    codigo text NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_recursos_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_traslados; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_traslados (
    id integer NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_traslados_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_unidades_recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_unidades_recursos (
    codigo text NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_unidades_recursos_orden_check CHECK ((orden >= 0))
);


--
-- Name: imagenes_usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.imagenes_usuarios (
    pais_documento text NOT NULL,
    tipo_documento text NOT NULL,
    numero_documento text NOT NULL,
    imagen_id integer NOT NULL,
    orden integer DEFAULT 0 NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    descripcion text,
    CONSTRAINT imagenes_usuarios_orden_check CHECK ((orden >= 0))
);


--
-- Name: intentos_notificacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.intentos_notificacion (
    id integer NOT NULL,
    fecha timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    exito boolean NOT NULL,
    codigo_error character varying(100),
    referencia_proveedor character varying(200),
    notificacion_id integer NOT NULL
);


--
-- Name: intentos_notificacion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.intentos_notificacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: intentos_notificacion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.intentos_notificacion_id_seq OWNED BY public.intentos_notificacion.id;


--
-- Name: laboratorios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.laboratorios (
    sede_codigo text NOT NULL,
    codigo character varying(40) NOT NULL,
    nombre character varying(150) NOT NULL,
    ubicacion character varying(200),
    activo boolean DEFAULT true NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    actualizado_en timestamp(3) with time zone NOT NULL
);


--
-- Name: logs_tecnicos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.logs_tecnicos (
    id integer NOT NULL,
    nivel public."LogLevel" NOT NULL,
    codigo character varying(100) NOT NULL,
    mensaje text NOT NULL,
    detalle jsonb,
    operacion_id integer,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sesion_id integer,
    contexto_id integer
);


--
-- Name: logs_tecnicos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.logs_tecnicos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: logs_tecnicos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.logs_tecnicos_id_seq OWNED BY public.logs_tecnicos.id;


--
-- Name: lotes_recursos_codigo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lotes_recursos_codigo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lotes_recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lotes_recursos (
    codigo_lote character varying(100) DEFAULT public.generar_codigo('LOT-'::text, 'public.lotes_recursos_codigo_seq'::regclass, 6) NOT NULL,
    fabricacion date,
    vencimiento date,
    observaciones text,
    recurso_codigo text NOT NULL,
    codigo_fabricante character varying(120),
    CONSTRAINT lote_fechas CHECK (((vencimiento IS NULL) OR (fabricacion IS NULL) OR (vencimiento >= fabricacion)))
);


--
-- Name: mantenimientos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mantenimientos (
    id integer NOT NULL,
    tipo public."MaintenanceType" NOT NULL,
    estado public."MaintenanceStatus" DEFAULT 'PLANNED'::public."MaintenanceStatus" NOT NULL,
    programado_en timestamp(3) with time zone,
    inicio timestamp(3) with time zone,
    fin timestamp(3) with time zone,
    tecnico character varying(200),
    descripcion text NOT NULL,
    costo numeric(14,2),
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    registrado_por_documento character varying(30) NOT NULL,
    contexto_id integer NOT NULL,
    registrado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    registrado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT mantenimiento_fechas_costo CHECK ((((fin IS NULL) OR ((inicio IS NOT NULL) AND (fin >= inicio))) AND ((costo IS NULL) OR (costo >= (0)::numeric))))
);


--
-- Name: mantenimientos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mantenimientos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mantenimientos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mantenimientos_id_seq OWNED BY public.mantenimientos.id;


--
-- Name: movimientos_inventario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movimientos_inventario (
    id integer NOT NULL,
    tipo public."MovementType" NOT NULL,
    cantidad numeric(14,3) NOT NULL,
    delta_disponible numeric(14,3) DEFAULT 0 NOT NULL,
    delta_prestado numeric(14,3) DEFAULT 0 NOT NULL,
    delta_mantenimiento numeric(14,3) DEFAULT 0 NOT NULL,
    delta_transito numeric(14,3) DEFAULT 0 NOT NULL,
    delta_baja numeric(14,3) DEFAULT 0 NOT NULL,
    delta_consumido numeric(14,3) DEFAULT 0 NOT NULL,
    motivo text NOT NULL,
    operacion_id integer NOT NULL,
    clave_idempotencia character varying(180) NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    existencia_id integer NOT NULL,
    actor_documento character varying(30) NOT NULL,
    contexto_id integer NOT NULL,
    detalle_entrega_id integer,
    detalle_devolucion_id integer,
    detalle_traslado_id integer,
    detalle_baja_id integer,
    detalle_mantenimiento_id integer,
    actor_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    actor_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT movimiento_cantidad CHECK ((cantidad > (0)::numeric)),
    CONSTRAINT movimiento_tipo_origen CHECK ((((tipo = ANY (ARRAY['ENTRY'::public."MovementType", 'ADJUSTMENT'::public."MovementType"])) AND (num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id) = 0)) OR ((tipo = ANY (ARRAY['DELIVERY'::public."MovementType", 'CONSUMPTION'::public."MovementType"])) AND (detalle_entrega_id IS NOT NULL)) OR ((tipo = 'RETURN'::public."MovementType") AND (detalle_devolucion_id IS NOT NULL)) OR ((tipo = ANY (ARRAY['TRANSFER_OUT'::public."MovementType", 'TRANSFER_IN'::public."MovementType"])) AND (detalle_traslado_id IS NOT NULL)) OR ((tipo = 'RETIREMENT'::public."MovementType") AND (detalle_baja_id IS NOT NULL)) OR ((tipo = ANY (ARRAY['MAINTENANCE_OUT'::public."MovementType", 'MAINTENANCE_IN'::public."MovementType"])) AND (detalle_mantenimiento_id IS NOT NULL)))),
    CONSTRAINT movimiento_un_origen CHECK ((num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id) <= 1))
);


--
-- Name: movimientos_inventario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.movimientos_inventario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: movimientos_inventario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.movimientos_inventario_id_seq OWNED BY public.movimientos_inventario.id;


--
-- Name: notificaciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notificaciones (
    id integer NOT NULL,
    canal character varying(30) DEFAULT 'EMAIL'::character varying NOT NULL,
    estado public."NotificationStatus" DEFAULT 'PENDING'::public."NotificationStatus" NOT NULL,
    destinatario character varying(254) NOT NULL,
    programada_en timestamp(3) with time zone NOT NULL,
    enviada_en timestamp(3) with time zone,
    clave_idempotencia character varying(180) NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    alerta_id integer NOT NULL,
    usuario_documento character varying(30) NOT NULL,
    usuario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    usuario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: notificaciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notificaciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notificaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notificaciones_id_seq OWNED BY public.notificaciones.id;


--
-- Name: novedades; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.novedades (
    id integer NOT NULL,
    descripcion text NOT NULL,
    estado public."IncidentStatus" DEFAULT 'OPEN'::public."IncidentStatus" NOT NULL,
    resolucion text,
    resuelto_en timestamp(3) with time zone,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    detalle_devolucion_id integer,
    detalle_prestamo_id integer NOT NULL,
    prestatario_documento character varying(30) NOT NULL,
    reportado_por_documento character varying(30) NOT NULL,
    prestatario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    prestatario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    reportado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    reportado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: novedades_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.novedades_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: novedades_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.novedades_id_seq OWNED BY public.novedades.id;


--
-- Name: operaciones_sistema; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.operaciones_sistema (
    id integer NOT NULL,
    descripcion character varying(200),
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: operaciones_sistema_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.operaciones_sistema_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: operaciones_sistema_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.operaciones_sistema_id_seq OWNED BY public.operaciones_sistema.id;


--
-- Name: paises; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paises (
    codigo character varying(2) NOT NULL,
    nombre character varying(100) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT pais_codigo_valido CHECK (((codigo)::text ~ '^[A-Z]{2}$'::text)),
    CONSTRAINT pais_nombre_valido CHECK ((length(btrim((nombre)::text)) > 0))
);


--
-- Name: periodos_usuario_programa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.periodos_usuario_programa (
    id integer NOT NULL,
    usuario_pais character varying(2) NOT NULL,
    usuario_tipo_documento character varying(20) NOT NULL,
    usuario_documento character varying(30) NOT NULL,
    programa_codigo text NOT NULL,
    inicio timestamp(3) with time zone,
    fin timestamp(3) with time zone,
    observaciones text,
    CONSTRAINT periodos_usuario_programa_check CHECK (((inicio IS NULL) OR (fin IS NULL) OR (fin >= inicio)))
);


--
-- Name: periodos_usuario_programa_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.periodos_usuario_programa_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: periodos_usuario_programa_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.periodos_usuario_programa_id_seq OWNED BY public.periodos_usuario_programa.id;


--
-- Name: permisos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permisos (
    codigo character varying(100) NOT NULL,
    descripcion character varying(250) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    seccion character varying(60) NOT NULL,
    operacion public."CrudOperation" NOT NULL,
    accion_especifica character varying(80),
    CONSTRAINT permiso_codigo_crud CHECK (((NOT activo) OR ((split_part((codigo)::text, '.'::text, 1) = (seccion)::text) AND (split_part((codigo)::text, '.'::text, 2) = lower((operacion)::text)) AND ((codigo)::text = ((((seccion)::text || '.'::text) || lower((operacion)::text)) ||
CASE
    WHEN (accion_especifica IS NULL) THEN ''::text
    ELSE ('.'::text || (accion_especifica)::text)
END)))))
);


--
-- Name: prestamos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prestamos (
    id integer NOT NULL,
    estado public."LoanStatus" DEFAULT 'REQUESTED'::public."LoanStatus" NOT NULL,
    solicitado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    aprobado_en timestamp(3) with time zone,
    cerrado_en timestamp(3) with time zone,
    observaciones text,
    solicitante_documento character varying(30) NOT NULL,
    aprobado_por_documento character varying(30),
    laboratorio_codigo text NOT NULL,
    contexto_id integer NOT NULL,
    laboratorio_sede_codigo text NOT NULL,
    aprobado_por_pais character varying(2),
    aprobado_por_tipo_documento character varying(20),
    solicitante_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    solicitante_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT prestamo_fechas CHECK ((((aprobado_en IS NULL) OR ((aprobado_por_documento IS NOT NULL) AND (aprobado_en >= solicitado_en))) AND ((cerrado_en IS NULL) OR (cerrado_en >= solicitado_en))))
);


--
-- Name: prestamos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.prestamos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: prestamos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.prestamos_id_seq OWNED BY public.prestamos.id;


--
-- Name: programas_academicos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.programas_academicos (
    codigo character varying(40) NOT NULL,
    nombre character varying(150) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    sede_codigo text NOT NULL
);


--
-- Name: recuperaciones_contrasena; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.recuperaciones_contrasena (
    id integer NOT NULL,
    metodo public."RecoveryMethod" NOT NULL,
    token_hash character varying(128) NOT NULL,
    expira_en timestamp(3) with time zone NOT NULL,
    usado_en timestamp(3) with time zone,
    revocado_en timestamp(3) with time zone,
    verificacion_identidad character varying(500),
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    usuario_documento character varying(30) NOT NULL,
    iniciado_por_documento character varying(30),
    iniciado_por_pais character varying(2),
    iniciado_por_tipo_documento character varying(20),
    usuario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    usuario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT recuperacion_asistida_actor CHECK (((metodo <> 'ASSISTED'::public."RecoveryMethod") OR ((iniciado_por_documento IS NOT NULL) AND (verificacion_identidad IS NOT NULL)))),
    CONSTRAINT recuperacion_fechas CHECK (((expira_en > creado_en) AND ((usado_en IS NULL) OR (usado_en >= creado_en))))
);


--
-- Name: recuperaciones_contrasena_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.recuperaciones_contrasena_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: recuperaciones_contrasena_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.recuperaciones_contrasena_id_seq OWNED BY public.recuperaciones_contrasena.id;


--
-- Name: recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.recursos (
    codigo character varying(60) NOT NULL,
    nombre character varying(180) NOT NULL,
    descripcion text,
    seguimiento public."TrackingMode" NOT NULL,
    retornable boolean NOT NULL,
    unidad character varying(30) NOT NULL,
    marca character varying(100),
    modelo character varying(100),
    numero_serie character varying(120),
    codigo_barras character varying(120),
    rfid character varying(120),
    adquisicion date,
    vencimiento date,
    proximo_mantenimiento timestamp(3) with time zone,
    umbral_mantenimiento_segundos bigint,
    existencia_minima numeric(14,3),
    limite_prestamo_segundos integer,
    activo boolean DEFAULT true NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    actualizado_en timestamp(3) with time zone NOT NULL,
    categoria_codigo text NOT NULL,
    subcategoria_codigo text,
    CONSTRAINT recurso_limites CHECK ((((existencia_minima IS NULL) OR (existencia_minima >= (0)::numeric)) AND ((limite_prestamo_segundos IS NULL) OR (limite_prestamo_segundos > 0)) AND ((umbral_mantenimiento_segundos IS NULL) OR (umbral_mantenimiento_segundos > 0))))
);


--
-- Name: referencias_anteriores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.referencias_anteriores (
    entidad character varying(80) NOT NULL,
    referencia_anterior character varying(120) NOT NULL,
    referencia_actual character varying(120) NOT NULL,
    migrado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: rol_permisos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol_permisos (
    rol_codigo text NOT NULL,
    permiso_codigo text NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: roles_codigo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_codigo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    codigo character varying(40) DEFAULT public.generar_codigo('ROL-'::text, 'public.roles_codigo_seq'::regclass, 3) NOT NULL,
    clave character varying(40) NOT NULL,
    nombre character varying(100) NOT NULL,
    activo boolean DEFAULT true NOT NULL
);


--
-- Name: sedes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sedes (
    codigo character varying(30) NOT NULL,
    nombre character varying(120) NOT NULL,
    ciudad character varying(100) NOT NULL,
    activa boolean DEFAULT true NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    actualizado_en timestamp(3) with time zone NOT NULL
);


--
-- Name: sesion_contextos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sesion_contextos (
    id integer NOT NULL,
    inicio timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fin timestamp(3) with time zone,
    sesion_id integer NOT NULL,
    usuario_rol_id integer NOT NULL,
    CONSTRAINT contexto_fechas CHECK (((fin IS NULL) OR (fin >= inicio)))
);


--
-- Name: sesion_contextos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sesion_contextos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sesion_contextos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sesion_contextos_id_seq OWNED BY public.sesion_contextos.id;


--
-- Name: sesiones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sesiones (
    id integer NOT NULL,
    token_hash character varying(128) NOT NULL,
    inicio timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ultima_actividad timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    expira_en timestamp(3) with time zone NOT NULL,
    fin timestamp(3) with time zone,
    revocada_en timestamp(3) with time zone,
    ip character varying(45),
    agente character varying(500),
    usuario_documento character varying(30) NOT NULL,
    usuario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    usuario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT sesion_fechas CHECK (((expira_en > inicio) AND (ultima_actividad >= inicio) AND ((fin IS NULL) OR (fin >= inicio))))
);


--
-- Name: sesiones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sesiones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sesiones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sesiones_id_seq OWNED BY public.sesiones.id;


--
-- Name: subcategorias_recursos_codigo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subcategorias_recursos_codigo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subcategorias_recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subcategorias_recursos (
    codigo character varying(40) DEFAULT public.generar_codigo('SUB-'::text, 'public.subcategorias_recursos_codigo_seq'::regclass, 3) NOT NULL,
    nombre character varying(120) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    categoria_codigo text NOT NULL
);


--
-- Name: tipos_documento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipos_documento (
    codigo character varying(20) NOT NULL,
    nombre character varying(120) NOT NULL,
    nombre_corto character varying(80) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    CONSTRAINT tipo_documento_codigo_valido CHECK (((codigo)::text ~ '^[A-Z][A-Z0-9_-]{0,19}$'::text)),
    CONSTRAINT tipo_documento_nombre_valido CHECK (((length(btrim((nombre)::text)) > 0) AND (length(btrim((nombre_corto)::text)) > 0)))
);


--
-- Name: traslados; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.traslados (
    id integer NOT NULL,
    estado public."TransferStatus" DEFAULT 'REQUESTED'::public."TransferStatus" NOT NULL,
    solicitado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    enviado_en timestamp(3) with time zone,
    recibido_en timestamp(3) with time zone,
    observaciones_salida text,
    observaciones_recepcion text,
    laboratorio_origen_codigo text NOT NULL,
    laboratorio_destino_codigo text NOT NULL,
    solicitado_por_documento character varying(30) NOT NULL,
    recibido_por_documento character varying(30),
    contexto_id integer NOT NULL,
    laboratorio_destino_sede_codigo text NOT NULL,
    laboratorio_origen_sede_codigo text NOT NULL,
    recibido_por_pais character varying(2),
    recibido_por_tipo_documento character varying(20),
    solicitado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    solicitado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT traslado_fechas CHECK ((((enviado_en IS NULL) OR (enviado_en >= solicitado_en)) AND ((recibido_en IS NULL) OR ((enviado_en IS NOT NULL) AND (recibido_en >= enviado_en))))),
    CONSTRAINT traslado_laboratorios_distintos CHECK (((laboratorio_origen_sede_codigo <> laboratorio_destino_sede_codigo) OR (laboratorio_origen_codigo <> laboratorio_destino_codigo))),
    CONSTRAINT traslado_recepcion_completa CHECK (((estado <> ALL (ARRAY['RECEIVED'::public."TransferStatus", 'DISCREPANCY'::public."TransferStatus"])) OR ((recibido_por_documento IS NOT NULL) AND (recibido_en IS NOT NULL))))
);


--
-- Name: traslados_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.traslados_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: traslados_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.traslados_id_seq OWNED BY public.traslados.id;


--
-- Name: unidades_recursos_codigo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.unidades_recursos_codigo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: unidades_recursos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.unidades_recursos (
    codigo character varying(40) DEFAULT public.generar_codigo('UNI-'::text, 'public.unidades_recursos_codigo_seq'::regclass, 6) NOT NULL,
    recurso_codigo text NOT NULL,
    lote_codigo text,
    numero_serie character varying(120),
    codigo_barras character varying(120),
    rfid character varying(120),
    adquisicion date,
    vencimiento date,
    proximo_mantenimiento timestamp(3) with time zone,
    activo boolean DEFAULT true NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: usuario_programas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_programas (
    usuario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    usuario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    usuario_documento character varying(30) NOT NULL,
    programa_codigo text NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: usuario_rol_permisos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_rol_permisos (
    usuario_rol_id integer NOT NULL,
    permiso_codigo text NOT NULL,
    permitido boolean NOT NULL,
    motivo character varying(500) NOT NULL,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    otorgado_por_documento character varying(30) NOT NULL,
    otorgado_por_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    otorgado_por_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL
);


--
-- Name: usuario_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_roles (
    id integer NOT NULL,
    usuario_documento character varying(30) NOT NULL,
    rol_codigo text NOT NULL,
    sede_codigo text,
    laboratorio_codigo text,
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    laboratorio_sede_codigo text,
    usuario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    usuario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT usuario_roles_un_solo_alcance CHECK ((num_nonnulls(sede_codigo, laboratorio_codigo) <= 1))
);


--
-- Name: usuario_roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuario_roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuario_roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuario_roles_id_seq OWNED BY public.usuario_roles.id;


--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios (
    pais_documento character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    numero_documento character varying(30) NOT NULL,
    nombre character varying(150) NOT NULL,
    correo character varying(254),
    contrasena_hash character varying(255),
    activo boolean DEFAULT false NOT NULL,
    fecha_consentimiento timestamp(3) with time zone,
    version_consentimiento character varying(40),
    creado_en timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    actualizado_en timestamp(3) with time zone NOT NULL,
    contrasena_cambiada_en timestamp(3) with time zone,
    correo_verificado_en timestamp(3) with time zone,
    telefono character varying(30),
    estado_perfil public."UserProfileStatus" DEFAULT 'PENDING'::public."UserProfileStatus" NOT NULL,
    acceso_total boolean DEFAULT false NOT NULL,
    CONSTRAINT usuario_acceso_completo CHECK (((NOT activo) OR ((estado_perfil = 'COMPLETE'::public."UserProfileStatus") AND (contrasena_hash IS NOT NULL)))),
    CONSTRAINT usuario_documento_valido CHECK ((((pais_documento)::text ~ '^[A-Z]{2}$'::text) AND ((tipo_documento)::text ~ '^[A-Z][A-Z0-9_-]{0,19}$'::text) AND ((numero_documento)::text ~ '^[A-Za-z0-9][A-Za-z0-9 ./-]{0,29}$'::text) AND ((numero_documento)::text = btrim((numero_documento)::text)))),
    CONSTRAINT usuario_perfil_completo CHECK (((estado_perfil <> 'COMPLETE'::public."UserProfileStatus") OR ((numero_documento IS NOT NULL) AND (correo IS NOT NULL)))),
    CONSTRAINT usuarios_consentimiento_completo CHECK (((fecha_consentimiento IS NULL) = (version_consentimiento IS NULL))),
    CONSTRAINT usuarios_correo_normalizado CHECK ((((correo)::text = lower(btrim((correo)::text))) AND (length((correo)::text) > 0))),
    CONSTRAINT usuarios_hash_argon2id CHECK (((contrasena_hash IS NULL) OR ((contrasena_hash)::text ~~ '$argon2id$%'::text)))
);


--
-- Name: vinculaciones_usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vinculaciones_usuario (
    id integer NOT NULL,
    tipo character varying(40) NOT NULL,
    inicio timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fin timestamp(3) with time zone,
    usuario_documento character varying(30) NOT NULL,
    sede_codigo text,
    usuario_pais character varying(2) DEFAULT 'CO'::character varying NOT NULL,
    usuario_tipo_documento character varying(20) DEFAULT 'CC'::character varying NOT NULL,
    CONSTRAINT vinculacion_fechas CHECK (((fin IS NULL) OR (fin >= inicio)))
);


--
-- Name: vinculaciones_usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.vinculaciones_usuario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: vinculaciones_usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.vinculaciones_usuario_id_seq OWNED BY public.vinculaciones_usuario.id;


--
-- Name: vista_auditoria_legible; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_auditoria_legible AS
 SELECT a.id AS registro,
    a.fecha,
    COALESCE(u.nombre, 'Proceso del sistema'::character varying) AS usuario,
    a.usuario_pais,
    a.usuario_tipo_documento,
    a.usuario_documento,
    r.nombre AS rol,
    COALESCE(l.nombre, s.nombre, 'General'::character varying) AS ambito,
    a.accion,
    a.entidad,
    a.entidad_id AS registro_afectado,
    COALESCE(a.referencia_legible, tu.nombre, ts.nombre, tr.nombre, tp.descripcion, rc.nombre, ((((rr.codigo)::text || ' â€” '::text) || (rr.nombre)::text))::character varying, (((a.entidad)::text || COALESCE((' '::text || (a.entidad_id)::text), ''::text)))::character varying) AS referencia,
    a.resultado,
    a.sesion_id AS sesion,
    a.contexto_id AS contexto,
    a.operacion_id AS operacion,
    a.detalle,
    a.antes,
    a.despues
   FROM ((((((((((((public.auditoria a
     LEFT JOIN public.usuarios u ON ((((u.pais_documento)::text = (a.usuario_pais)::text) AND ((u.tipo_documento)::text = (a.usuario_tipo_documento)::text) AND ((u.numero_documento)::text = (a.usuario_documento)::text))))
     LEFT JOIN public.sesion_contextos c ON ((c.id = a.contexto_id)))
     LEFT JOIN public.usuario_roles ur ON ((ur.id = c.usuario_rol_id)))
     LEFT JOIN public.roles r ON (((r.codigo)::text = ur.rol_codigo)))
     LEFT JOIN public.laboratorios l ON (((l.sede_codigo = ur.laboratorio_sede_codigo) AND ((l.codigo)::text = ur.laboratorio_codigo))))
     LEFT JOIN public.sedes s ON (((s.codigo)::text = ur.sede_codigo)))
     LEFT JOIN public.usuarios tu ON ((((a.entidad)::text = 'usuarios'::text) AND ((((((tu.pais_documento)::text || ':'::text) || (tu.tipo_documento)::text) || ':'::text) || (tu.numero_documento)::text) = (a.entidad_id)::text))))
     LEFT JOIN public.sedes ts ON ((((a.entidad)::text = 'sedes'::text) AND ((ts.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN public.roles tr ON ((((a.entidad)::text = 'roles'::text) AND ((tr.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN public.permisos tp ON ((((a.entidad)::text = 'permisos'::text) AND ((tp.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN public.categorias_recursos rc ON ((((a.entidad)::text = 'categorias_recursos'::text) AND ((rc.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN public.recursos rr ON ((((a.entidad)::text = 'recursos'::text) AND ((rr.codigo)::text = (a.entidad_id)::text))));


--
-- Name: vista_auditoria_usuarios; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_auditoria_usuarios AS
 SELECT id,
    usuario_documento,
    accion,
    entidad,
    entidad_id,
    detalle,
    fecha,
    antes,
    contexto_id,
    operacion_id,
    despues,
    resultado,
    sesion_id,
    referencia_legible,
    usuario_pais,
    usuario_tipo_documento,
        CASE
            WHEN ((entidad)::text = 'usuarios'::text) THEN entidad_id
            ELSE NULL::character varying
        END AS usuario_objeto_documento
   FROM public.auditoria a;


--
-- Name: vista_permisos_contexto; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_permisos_contexto AS
 SELECT c.id AS contexto_id,
    s.usuario_pais,
    s.usuario_tipo_documento,
    s.usuario_documento,
    a.id AS usuario_rol_id,
    a.rol_codigo,
    r.clave AS rol,
    a.sede_codigo,
    a.laboratorio_sede_codigo,
    a.laboratorio_codigo,
    p.codigo AS permiso
   FROM (((((((public.sesion_contextos c
     JOIN public.sesiones s ON ((s.id = c.sesion_id)))
     JOIN public.usuarios u ON ((((u.pais_documento)::text = (s.usuario_pais)::text) AND ((u.tipo_documento)::text = (s.usuario_tipo_documento)::text) AND ((u.numero_documento)::text = (s.usuario_documento)::text) AND u.activo)))
     JOIN public.usuario_roles a ON (((a.id = c.usuario_rol_id) AND a.activo)))
     JOIN public.roles r ON ((((r.codigo)::text = a.rol_codigo) AND r.activo)))
     JOIN public.permisos p ON (p.activo))
     LEFT JOIN public.rol_permisos rp ON (((rp.rol_codigo = a.rol_codigo) AND (rp.permiso_codigo = (p.codigo)::text))))
     LEFT JOIN public.usuario_rol_permisos up ON (((up.usuario_rol_id = a.id) AND (up.permiso_codigo = (p.codigo)::text))))
  WHERE ((c.fin IS NULL) AND (s.fin IS NULL) AND (s.revocada_en IS NULL) AND (s.expira_en > CURRENT_TIMESTAMP) AND COALESCE(up.permitido, (u.acceso_total OR (rp.permiso_codigo IS NOT NULL))));


--
-- Name: vista_prestamos_detalle; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_prestamos_detalle AS
 SELECT d.id AS detalle_prestamo_id,
    d.prestamo_id,
    d.recurso_codigo,
    p.solicitante_pais,
    p.solicitante_tipo_documento,
    p.solicitante_documento,
    p.laboratorio_sede_codigo,
    p.laboratorio_codigo,
    d.cantidad_solicitada,
    d.requiere_devolucion,
    d.devolucion_prevista,
    COALESCE(e.entregado, (0)::numeric) AS cantidad_entregada,
    COALESCE(v.devuelto, (0)::numeric) AS cantidad_devuelta,
        CASE
            WHEN d.requiere_devolucion THEN (COALESCE(e.entregado, (0)::numeric) - COALESCE(v.devuelto, (0)::numeric))
            ELSE (0)::numeric
        END AS cantidad_pendiente,
    (d.requiere_devolucion AND (COALESCE(e.entregado, (0)::numeric) > COALESCE(v.devuelto, (0)::numeric)) AND (d.devolucion_prevista < CURRENT_TIMESTAMP)) AS vencido
   FROM (((public.detalle_prestamos d
     JOIN public.prestamos p ON ((p.id = d.prestamo_id)))
     LEFT JOIN LATERAL ( SELECT sum(detalle_entregas.cantidad) AS entregado
           FROM public.detalle_entregas
          WHERE (detalle_entregas.detalle_prestamo_id = d.id)) e ON (true))
     LEFT JOIN LATERAL ( SELECT sum(vd.cantidad) AS devuelto
           FROM (public.detalle_devoluciones vd
             JOIN public.detalle_entregas ed ON ((ed.id = vd.detalle_entrega_id)))
          WHERE (ed.detalle_prestamo_id = d.id)) v ON (true));


--
-- Name: vista_unidades_recursos; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_unidades_recursos AS
 SELECT u.codigo AS unidad,
    u.recurso_codigo,
    r.nombre,
    u.numero_serie,
    u.lote_codigo,
    e.id AS existencia,
    e.laboratorio_sede_codigo,
    e.laboratorio_codigo,
    e.disponible,
    e.prestado,
    e.mantenimiento,
    e.en_transito,
    e.baja
   FROM ((public.unidades_recursos u
     JOIN public.recursos r ON (((r.codigo)::text = u.recurso_codigo)))
     LEFT JOIN public.existencias e ON (((e.unidad_codigo)::text = (u.codigo)::text)));


--
-- Name: accesos_pendientes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accesos_pendientes ALTER COLUMN id SET DEFAULT nextval('public.accesos_pendientes_id_seq'::regclass);


--
-- Name: alertas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas ALTER COLUMN id SET DEFAULT nextval('public.alertas_id_seq'::regclass);


--
-- Name: auditoria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria ALTER COLUMN id SET DEFAULT nextval('public.auditoria_id_seq'::regclass);


--
-- Name: bajas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bajas ALTER COLUMN id SET DEFAULT nextval('public.bajas_id_seq'::regclass);


--
-- Name: detalle_bajas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_bajas ALTER COLUMN id SET DEFAULT nextval('public.detalle_bajas_id_seq'::regclass);


--
-- Name: detalle_devoluciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_devoluciones ALTER COLUMN id SET DEFAULT nextval('public.detalle_devoluciones_id_seq'::regclass);


--
-- Name: detalle_entregas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_entregas ALTER COLUMN id SET DEFAULT nextval('public.detalle_entregas_id_seq'::regclass);


--
-- Name: detalle_mantenimientos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_mantenimientos ALTER COLUMN id SET DEFAULT nextval('public.detalle_mantenimientos_id_seq'::regclass);


--
-- Name: detalle_prestamos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_prestamos ALTER COLUMN id SET DEFAULT nextval('public.detalle_prestamos_id_seq'::regclass);


--
-- Name: detalle_traslados id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_traslados ALTER COLUMN id SET DEFAULT nextval('public.detalle_traslados_id_seq'::regclass);


--
-- Name: devoluciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devoluciones ALTER COLUMN id SET DEFAULT nextval('public.devoluciones_id_seq'::regclass);


--
-- Name: entregas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entregas ALTER COLUMN id SET DEFAULT nextval('public.entregas_id_seq'::regclass);


--
-- Name: eventos_seguridad id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventos_seguridad ALTER COLUMN id SET DEFAULT nextval('public.eventos_seguridad_id_seq'::regclass);


--
-- Name: existencias id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.existencias ALTER COLUMN id SET DEFAULT nextval('public.existencias_id_seq'::regclass);


--
-- Name: imagenes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes ALTER COLUMN id SET DEFAULT nextval('public.imagenes_id_seq'::regclass);


--
-- Name: intentos_notificacion id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.intentos_notificacion ALTER COLUMN id SET DEFAULT nextval('public.intentos_notificacion_id_seq'::regclass);


--
-- Name: logs_tecnicos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.logs_tecnicos ALTER COLUMN id SET DEFAULT nextval('public.logs_tecnicos_id_seq'::regclass);


--
-- Name: mantenimientos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mantenimientos ALTER COLUMN id SET DEFAULT nextval('public.mantenimientos_id_seq'::regclass);


--
-- Name: movimientos_inventario id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario ALTER COLUMN id SET DEFAULT nextval('public.movimientos_inventario_id_seq'::regclass);


--
-- Name: notificaciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones ALTER COLUMN id SET DEFAULT nextval('public.notificaciones_id_seq'::regclass);


--
-- Name: novedades id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.novedades ALTER COLUMN id SET DEFAULT nextval('public.novedades_id_seq'::regclass);


--
-- Name: operaciones_sistema id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.operaciones_sistema ALTER COLUMN id SET DEFAULT nextval('public.operaciones_sistema_id_seq'::regclass);


--
-- Name: periodos_usuario_programa id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.periodos_usuario_programa ALTER COLUMN id SET DEFAULT nextval('public.periodos_usuario_programa_id_seq'::regclass);


--
-- Name: prestamos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prestamos ALTER COLUMN id SET DEFAULT nextval('public.prestamos_id_seq'::regclass);


--
-- Name: recuperaciones_contrasena id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recuperaciones_contrasena ALTER COLUMN id SET DEFAULT nextval('public.recuperaciones_contrasena_id_seq'::regclass);


--
-- Name: sesion_contextos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sesion_contextos ALTER COLUMN id SET DEFAULT nextval('public.sesion_contextos_id_seq'::regclass);


--
-- Name: sesiones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sesiones ALTER COLUMN id SET DEFAULT nextval('public.sesiones_id_seq'::regclass);


--
-- Name: traslados id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.traslados ALTER COLUMN id SET DEFAULT nextval('public.traslados_id_seq'::regclass);


--
-- Name: usuario_roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_roles ALTER COLUMN id SET DEFAULT nextval('public.usuario_roles_id_seq'::regclass);


--
-- Name: vinculaciones_usuario id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vinculaciones_usuario ALTER COLUMN id SET DEFAULT nextval('public.vinculaciones_usuario_id_seq'::regclass);


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: accesos_pendientes accesos_pendientes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accesos_pendientes
    ADD CONSTRAINT accesos_pendientes_pkey PRIMARY KEY (id);


--
-- Name: accesos_pendientes accesos_pendientes_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accesos_pendientes
    ADD CONSTRAINT accesos_pendientes_token_hash_key UNIQUE (token_hash);


--
-- Name: alertas alertas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_pkey PRIMARY KEY (id);


--
-- Name: auditoria auditoria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_pkey PRIMARY KEY (id);


--
-- Name: bajas bajas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bajas
    ADD CONSTRAINT bajas_pkey PRIMARY KEY (id);


--
-- Name: categorias_recursos categorias_recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categorias_recursos
    ADD CONSTRAINT categorias_recursos_pkey PRIMARY KEY (codigo);


--
-- Name: configuraciones configuraciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.configuraciones
    ADD CONSTRAINT configuraciones_pkey PRIMARY KEY (clave);


--
-- Name: detalle_bajas detalle_bajas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_bajas
    ADD CONSTRAINT detalle_bajas_pkey PRIMARY KEY (id);


--
-- Name: detalle_devoluciones detalle_devoluciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_devoluciones
    ADD CONSTRAINT detalle_devoluciones_pkey PRIMARY KEY (id);


--
-- Name: detalle_entregas detalle_entregas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_entregas
    ADD CONSTRAINT detalle_entregas_pkey PRIMARY KEY (id);


--
-- Name: detalle_mantenimientos detalle_mantenimientos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_mantenimientos
    ADD CONSTRAINT detalle_mantenimientos_pkey PRIMARY KEY (id);


--
-- Name: detalle_prestamos detalle_prestamos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_prestamos
    ADD CONSTRAINT detalle_prestamos_pkey PRIMARY KEY (id);


--
-- Name: detalle_traslados detalle_traslados_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_traslados
    ADD CONSTRAINT detalle_traslados_pkey PRIMARY KEY (id);


--
-- Name: devoluciones devoluciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devoluciones
    ADD CONSTRAINT devoluciones_pkey PRIMARY KEY (id);


--
-- Name: entregas entregas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entregas
    ADD CONSTRAINT entregas_pkey PRIMARY KEY (id);


--
-- Name: eventos_seguridad eventos_seguridad_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventos_seguridad
    ADD CONSTRAINT eventos_seguridad_pkey PRIMARY KEY (id);


--
-- Name: existencias existencias_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.existencias
    ADD CONSTRAINT existencias_pkey PRIMARY KEY (id);


--
-- Name: imagenes_bajas imagenes_bajas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_bajas
    ADD CONSTRAINT imagenes_bajas_pkey PRIMARY KEY (id, imagen_id);


--
-- Name: imagenes_devoluciones imagenes_devoluciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_devoluciones
    ADD CONSTRAINT imagenes_devoluciones_pkey PRIMARY KEY (id, imagen_id);


--
-- Name: imagenes_entregas imagenes_entregas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_entregas
    ADD CONSTRAINT imagenes_entregas_pkey PRIMARY KEY (id, imagen_id);


--
-- Name: imagenes_laboratorios imagenes_laboratorios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_laboratorios
    ADD CONSTRAINT imagenes_laboratorios_pkey PRIMARY KEY (sede_codigo, codigo, imagen_id);


--
-- Name: imagenes_lotes_recursos imagenes_lotes_recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_lotes_recursos
    ADD CONSTRAINT imagenes_lotes_recursos_pkey PRIMARY KEY (codigo_lote, imagen_id);


--
-- Name: imagenes_mantenimientos imagenes_mantenimientos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_mantenimientos
    ADD CONSTRAINT imagenes_mantenimientos_pkey PRIMARY KEY (id, imagen_id);


--
-- Name: imagenes_novedades imagenes_novedades_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_novedades
    ADD CONSTRAINT imagenes_novedades_pkey PRIMARY KEY (id, imagen_id);


--
-- Name: imagenes imagenes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes
    ADD CONSTRAINT imagenes_pkey PRIMARY KEY (id);


--
-- Name: imagenes_recursos imagenes_recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_recursos
    ADD CONSTRAINT imagenes_recursos_pkey PRIMARY KEY (codigo, imagen_id);


--
-- Name: imagenes_traslados imagenes_traslados_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_traslados
    ADD CONSTRAINT imagenes_traslados_pkey PRIMARY KEY (id, imagen_id);


--
-- Name: imagenes_unidades_recursos imagenes_unidades_recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_unidades_recursos
    ADD CONSTRAINT imagenes_unidades_recursos_pkey PRIMARY KEY (codigo, imagen_id);


--
-- Name: imagenes_usuarios imagenes_usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_usuarios
    ADD CONSTRAINT imagenes_usuarios_pkey PRIMARY KEY (pais_documento, tipo_documento, numero_documento, imagen_id);


--
-- Name: intentos_notificacion intentos_notificacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.intentos_notificacion
    ADD CONSTRAINT intentos_notificacion_pkey PRIMARY KEY (id);


--
-- Name: laboratorios laboratorios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.laboratorios
    ADD CONSTRAINT laboratorios_pkey PRIMARY KEY (sede_codigo, codigo);


--
-- Name: logs_tecnicos logs_tecnicos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.logs_tecnicos
    ADD CONSTRAINT logs_tecnicos_pkey PRIMARY KEY (id);


--
-- Name: lotes_recursos lotes_recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lotes_recursos
    ADD CONSTRAINT lotes_recursos_pkey PRIMARY KEY (codigo_lote);


--
-- Name: mantenimientos mantenimientos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mantenimientos
    ADD CONSTRAINT mantenimientos_pkey PRIMARY KEY (id);


--
-- Name: movimientos_inventario movimientos_inventario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_pkey PRIMARY KEY (id);


--
-- Name: notificaciones notificaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_pkey PRIMARY KEY (id);


--
-- Name: novedades novedades_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.novedades
    ADD CONSTRAINT novedades_pkey PRIMARY KEY (id);


--
-- Name: operaciones_sistema operaciones_sistema_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.operaciones_sistema
    ADD CONSTRAINT operaciones_sistema_pkey PRIMARY KEY (id);


--
-- Name: paises paises_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paises
    ADD CONSTRAINT paises_pkey PRIMARY KEY (codigo);


--
-- Name: periodos_usuario_programa periodos_usuario_programa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.periodos_usuario_programa
    ADD CONSTRAINT periodos_usuario_programa_pkey PRIMARY KEY (id);


--
-- Name: permisos permisos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permisos
    ADD CONSTRAINT permisos_pkey PRIMARY KEY (codigo);


--
-- Name: prestamos prestamos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prestamos
    ADD CONSTRAINT prestamos_pkey PRIMARY KEY (id);


--
-- Name: programas_academicos programas_academicos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.programas_academicos
    ADD CONSTRAINT programas_academicos_pkey PRIMARY KEY (codigo);


--
-- Name: recuperaciones_contrasena recuperaciones_contrasena_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recuperaciones_contrasena
    ADD CONSTRAINT recuperaciones_contrasena_pkey PRIMARY KEY (id);


--
-- Name: recursos recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recursos
    ADD CONSTRAINT recursos_pkey PRIMARY KEY (codigo);


--
-- Name: referencias_anteriores referencias_anteriores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.referencias_anteriores
    ADD CONSTRAINT referencias_anteriores_pkey PRIMARY KEY (entidad, referencia_anterior);


--
-- Name: rol_permisos rol_permisos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol_permisos
    ADD CONSTRAINT rol_permisos_pkey PRIMARY KEY (rol_codigo, permiso_codigo);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (codigo);


--
-- Name: sedes sedes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sedes
    ADD CONSTRAINT sedes_pkey PRIMARY KEY (codigo);


--
-- Name: sesion_contextos sesion_contextos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sesion_contextos
    ADD CONSTRAINT sesion_contextos_pkey PRIMARY KEY (id);


--
-- Name: sesiones sesiones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sesiones
    ADD CONSTRAINT sesiones_pkey PRIMARY KEY (id);


--
-- Name: subcategorias_recursos subcategorias_recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subcategorias_recursos
    ADD CONSTRAINT subcategorias_recursos_pkey PRIMARY KEY (codigo);


--
-- Name: tipos_documento tipos_documento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipos_documento
    ADD CONSTRAINT tipos_documento_pkey PRIMARY KEY (codigo);


--
-- Name: traslados traslados_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.traslados
    ADD CONSTRAINT traslados_pkey PRIMARY KEY (id);


--
-- Name: unidades_recursos unidades_recursos_codigo_barras_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_recursos
    ADD CONSTRAINT unidades_recursos_codigo_barras_key UNIQUE (codigo_barras);


--
-- Name: unidades_recursos unidades_recursos_codigo_recurso_codigo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_recursos
    ADD CONSTRAINT unidades_recursos_codigo_recurso_codigo_key UNIQUE (codigo, recurso_codigo);


--
-- Name: unidades_recursos unidades_recursos_numero_serie_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_recursos
    ADD CONSTRAINT unidades_recursos_numero_serie_key UNIQUE (numero_serie);


--
-- Name: unidades_recursos unidades_recursos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_recursos
    ADD CONSTRAINT unidades_recursos_pkey PRIMARY KEY (codigo);


--
-- Name: unidades_recursos unidades_recursos_rfid_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_recursos
    ADD CONSTRAINT unidades_recursos_rfid_key UNIQUE (rfid);


--
-- Name: usuario_programas usuario_programas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_programas
    ADD CONSTRAINT usuario_programas_pkey PRIMARY KEY (usuario_pais, usuario_tipo_documento, usuario_documento, programa_codigo);


--
-- Name: usuario_rol_permisos usuario_rol_permisos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol_permisos
    ADD CONSTRAINT usuario_rol_permisos_pkey PRIMARY KEY (usuario_rol_id, permiso_codigo);


--
-- Name: usuario_roles usuario_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_pkey PRIMARY KEY (id);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (pais_documento, tipo_documento, numero_documento);


--
-- Name: vinculaciones_usuario vinculaciones_usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vinculaciones_usuario
    ADD CONSTRAINT vinculaciones_usuario_pkey PRIMARY KEY (id);


--
-- Name: accesos_pendientes_expira_en_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX accesos_pendientes_expira_en_idx ON public.accesos_pendientes USING btree (expira_en);


--
-- Name: alertas_clave_deduplicacion_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX alertas_clave_deduplicacion_key ON public.alertas USING btree (clave_deduplicacion);


--
-- Name: alertas_detalle_prestamo_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alertas_detalle_prestamo_id_idx ON public.alertas USING btree (detalle_prestamo_id);


--
-- Name: alertas_lote_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alertas_lote_id_idx ON public.alertas USING btree (lote_codigo);


--
-- Name: alertas_recurso_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alertas_recurso_id_idx ON public.alertas USING btree (recurso_codigo);


--
-- Name: alertas_resuelto_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alertas_resuelto_por_cedula_idx ON public.alertas USING btree (resuelto_por_documento);


--
-- Name: auditoria_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_contexto_id_idx ON public.auditoria USING btree (contexto_id);


--
-- Name: auditoria_entidad_entidad_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_entidad_entidad_id_idx ON public.auditoria USING btree (entidad, entidad_id);


--
-- Name: auditoria_fecha_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_fecha_idx ON public.auditoria USING btree (fecha);


--
-- Name: auditoria_intentos_acceso_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_intentos_acceso_idx ON public.auditoria USING btree (entidad_id, fecha) WHERE ((accion)::text = 'AUTH_LOGIN_FAILED'::text);


--
-- Name: auditoria_operacion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_operacion_id_idx ON public.auditoria USING btree (operacion_id);


--
-- Name: auditoria_sesion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_sesion_id_idx ON public.auditoria USING btree (sesion_id);


--
-- Name: auditoria_usuario_cedula_fecha_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_usuario_cedula_fecha_idx ON public.auditoria USING btree (usuario_documento, fecha);


--
-- Name: auditoria_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX auditoria_usuario_cedula_idx ON public.auditoria USING btree (usuario_documento);


--
-- Name: bajas_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bajas_contexto_id_idx ON public.bajas USING btree (contexto_id);


--
-- Name: bajas_registrado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX bajas_registrado_por_cedula_idx ON public.bajas USING btree (registrado_por_documento);


--
-- Name: categorias_recursos_codigo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX categorias_recursos_codigo_key ON public.categorias_recursos USING btree (tipo);


--
-- Name: configuraciones_actualizado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX configuraciones_actualizado_por_cedula_idx ON public.configuraciones USING btree (actualizado_por_documento);


--
-- Name: configuraciones_clave_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX configuraciones_clave_key ON public.configuraciones USING btree (clave);


--
-- Name: contexto_activo_por_sesion_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX contexto_activo_por_sesion_key ON public.sesion_contextos USING btree (sesion_id) WHERE (fin IS NULL);


--
-- Name: detalle_baja_existencia_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX detalle_baja_existencia_key ON public.detalle_bajas USING btree (baja_id, existencia_id);


--
-- Name: detalle_bajas_baja_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_bajas_baja_id_idx ON public.detalle_bajas USING btree (baja_id);


--
-- Name: detalle_bajas_existencia_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_bajas_existencia_id_idx ON public.detalle_bajas USING btree (existencia_id);


--
-- Name: detalle_devoluciones_detalle_entrega_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_devoluciones_detalle_entrega_id_idx ON public.detalle_devoluciones USING btree (detalle_entrega_id);


--
-- Name: detalle_devoluciones_devolucion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_devoluciones_devolucion_id_idx ON public.detalle_devoluciones USING btree (devolucion_id);


--
-- Name: detalle_entregas_detalle_prestamo_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_entregas_detalle_prestamo_id_idx ON public.detalle_entregas USING btree (detalle_prestamo_id);


--
-- Name: detalle_entregas_entrega_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_entregas_entrega_id_idx ON public.detalle_entregas USING btree (entrega_id);


--
-- Name: detalle_entregas_existencia_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_entregas_existencia_id_idx ON public.detalle_entregas USING btree (existencia_id);


--
-- Name: detalle_entregas_id_detalle_prestamo_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX detalle_entregas_id_detalle_prestamo_id_key ON public.detalle_entregas USING btree (id, detalle_prestamo_id);


--
-- Name: detalle_mantenimiento_existencia_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX detalle_mantenimiento_existencia_key ON public.detalle_mantenimientos USING btree (mantenimiento_id, existencia_id);


--
-- Name: detalle_mantenimientos_existencia_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_mantenimientos_existencia_id_idx ON public.detalle_mantenimientos USING btree (existencia_id);


--
-- Name: detalle_mantenimientos_mantenimiento_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_mantenimientos_mantenimiento_id_idx ON public.detalle_mantenimientos USING btree (mantenimiento_id);


--
-- Name: detalle_prestamos_agregado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_prestamos_agregado_por_cedula_idx ON public.detalle_prestamos USING btree (agregado_por_documento);


--
-- Name: detalle_prestamos_id_prestamo_id_recurso_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX detalle_prestamos_id_prestamo_id_recurso_id_key ON public.detalle_prestamos USING btree (id, prestamo_id, recurso_codigo);


--
-- Name: detalle_prestamos_prestamo_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_prestamos_prestamo_id_idx ON public.detalle_prestamos USING btree (prestamo_id);


--
-- Name: detalle_prestamos_recurso_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_prestamos_recurso_id_idx ON public.detalle_prestamos USING btree (recurso_codigo);


--
-- Name: detalle_traslado_existencia_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX detalle_traslado_existencia_key ON public.detalle_traslados USING btree (traslado_id, existencia_origen_id);


--
-- Name: detalle_traslados_existencia_origen_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_traslados_existencia_origen_id_idx ON public.detalle_traslados USING btree (existencia_origen_id);


--
-- Name: detalle_traslados_traslado_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX detalle_traslados_traslado_id_idx ON public.detalle_traslados USING btree (traslado_id);


--
-- Name: devoluciones_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX devoluciones_contexto_id_idx ON public.devoluciones USING btree (contexto_id);


--
-- Name: devoluciones_devuelto_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX devoluciones_devuelto_por_cedula_idx ON public.devoluciones USING btree (devuelto_por_documento);


--
-- Name: devoluciones_id_prestamo_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX devoluciones_id_prestamo_id_key ON public.devoluciones USING btree (id, prestamo_id);


--
-- Name: devoluciones_prestamo_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX devoluciones_prestamo_id_idx ON public.devoluciones USING btree (prestamo_id);


--
-- Name: devoluciones_recibido_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX devoluciones_recibido_por_cedula_idx ON public.devoluciones USING btree (recibido_por_documento);


--
-- Name: entregas_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX entregas_contexto_id_idx ON public.entregas USING btree (contexto_id);


--
-- Name: entregas_entregado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX entregas_entregado_por_cedula_idx ON public.entregas USING btree (entregado_por_documento);


--
-- Name: entregas_id_prestamo_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX entregas_id_prestamo_id_key ON public.entregas USING btree (id, prestamo_id);


--
-- Name: entregas_prestamo_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX entregas_prestamo_id_idx ON public.entregas USING btree (prestamo_id);


--
-- Name: entregas_recibido_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX entregas_recibido_por_cedula_idx ON public.entregas USING btree (recibido_por_documento);


--
-- Name: eventos_seguridad_actor_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX eventos_seguridad_actor_cedula_idx ON public.eventos_seguridad USING btree (actor_documento);


--
-- Name: eventos_seguridad_recuperacion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX eventos_seguridad_recuperacion_id_idx ON public.eventos_seguridad USING btree (recuperacion_id);


--
-- Name: eventos_seguridad_sesion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX eventos_seguridad_sesion_id_idx ON public.eventos_seguridad USING btree (sesion_id);


--
-- Name: eventos_seguridad_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX eventos_seguridad_usuario_cedula_idx ON public.eventos_seguridad USING btree (usuario_documento);


--
-- Name: existencias_id_recurso_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX existencias_id_recurso_id_key ON public.existencias USING btree (id, recurso_codigo);


--
-- Name: existencias_laboratorio_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX existencias_laboratorio_id_idx ON public.existencias USING btree (laboratorio_codigo);


--
-- Name: existencias_lote_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX existencias_lote_id_idx ON public.existencias USING btree (lote_codigo);


--
-- Name: existencias_recurso_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX existencias_recurso_id_idx ON public.existencias USING btree (recurso_codigo);


--
-- Name: existencias_ubicacion_lote_unidad_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX existencias_ubicacion_lote_unidad_key ON public.existencias USING btree (recurso_codigo, laboratorio_sede_codigo, laboratorio_codigo, lote_codigo, unidad_codigo) NULLS NOT DISTINCT;


--
-- Name: imagenes_bajas_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_bajas_imagen_idx ON public.imagenes_bajas USING btree (imagen_id);


--
-- Name: imagenes_bajas_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_bajas_principal_key ON public.imagenes_bajas USING btree (id) WHERE principal;


--
-- Name: imagenes_devoluciones_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_devoluciones_imagen_idx ON public.imagenes_devoluciones USING btree (imagen_id);


--
-- Name: imagenes_devoluciones_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_devoluciones_principal_key ON public.imagenes_devoluciones USING btree (id) WHERE principal;


--
-- Name: imagenes_entregas_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_entregas_imagen_idx ON public.imagenes_entregas USING btree (imagen_id);


--
-- Name: imagenes_entregas_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_entregas_principal_key ON public.imagenes_entregas USING btree (id) WHERE principal;


--
-- Name: imagenes_laboratorios_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_laboratorios_imagen_idx ON public.imagenes_laboratorios USING btree (imagen_id);


--
-- Name: imagenes_laboratorios_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_laboratorios_principal_key ON public.imagenes_laboratorios USING btree (sede_codigo, codigo) WHERE principal;


--
-- Name: imagenes_lotes_recursos_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_lotes_recursos_imagen_idx ON public.imagenes_lotes_recursos USING btree (imagen_id);


--
-- Name: imagenes_lotes_recursos_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_lotes_recursos_principal_key ON public.imagenes_lotes_recursos USING btree (codigo_lote) WHERE principal;


--
-- Name: imagenes_mantenimientos_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_mantenimientos_imagen_idx ON public.imagenes_mantenimientos USING btree (imagen_id);


--
-- Name: imagenes_mantenimientos_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_mantenimientos_principal_key ON public.imagenes_mantenimientos USING btree (id) WHERE principal;


--
-- Name: imagenes_novedades_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_novedades_imagen_idx ON public.imagenes_novedades USING btree (imagen_id);


--
-- Name: imagenes_novedades_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_novedades_principal_key ON public.imagenes_novedades USING btree (id) WHERE principal;


--
-- Name: imagenes_recursos_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_recursos_imagen_idx ON public.imagenes_recursos USING btree (imagen_id);


--
-- Name: imagenes_recursos_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_recursos_principal_key ON public.imagenes_recursos USING btree (codigo) WHERE principal;


--
-- Name: imagenes_traslados_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_traslados_imagen_idx ON public.imagenes_traslados USING btree (imagen_id);


--
-- Name: imagenes_traslados_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_traslados_principal_key ON public.imagenes_traslados USING btree (id) WHERE principal;


--
-- Name: imagenes_unidades_recursos_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_unidades_recursos_imagen_idx ON public.imagenes_unidades_recursos USING btree (imagen_id);


--
-- Name: imagenes_unidades_recursos_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_unidades_recursos_principal_key ON public.imagenes_unidades_recursos USING btree (codigo) WHERE principal;


--
-- Name: imagenes_usuarios_imagen_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX imagenes_usuarios_imagen_idx ON public.imagenes_usuarios USING btree (imagen_id);


--
-- Name: imagenes_usuarios_principal_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX imagenes_usuarios_principal_key ON public.imagenes_usuarios USING btree (pais_documento, tipo_documento, numero_documento) WHERE principal;


--
-- Name: intentos_notificacion_notificacion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX intentos_notificacion_notificacion_id_idx ON public.intentos_notificacion USING btree (notificacion_id);


--
-- Name: laboratorio_nombre_sede_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX laboratorio_nombre_sede_key ON public.laboratorios USING btree (sede_codigo, lower(btrim((nombre)::text)));


--
-- Name: laboratorios_sede_id_codigo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX laboratorios_sede_id_codigo_key ON public.laboratorios USING btree (sede_codigo, codigo);


--
-- Name: laboratorios_sede_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX laboratorios_sede_id_idx ON public.laboratorios USING btree (sede_codigo);


--
-- Name: logs_tecnicos_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX logs_tecnicos_contexto_id_idx ON public.logs_tecnicos USING btree (contexto_id);


--
-- Name: logs_tecnicos_creado_en_nivel_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX logs_tecnicos_creado_en_nivel_idx ON public.logs_tecnicos USING btree (creado_en, nivel);


--
-- Name: logs_tecnicos_operacion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX logs_tecnicos_operacion_id_idx ON public.logs_tecnicos USING btree (operacion_id);


--
-- Name: logs_tecnicos_sesion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX logs_tecnicos_sesion_id_idx ON public.logs_tecnicos USING btree (sesion_id);


--
-- Name: lotes_recursos_codigo_lote_recurso_codigo_natural_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX lotes_recursos_codigo_lote_recurso_codigo_natural_key ON public.lotes_recursos USING btree (codigo_lote, recurso_codigo);


--
-- Name: lotes_recursos_recurso_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX lotes_recursos_recurso_id_idx ON public.lotes_recursos USING btree (recurso_codigo);


--
-- Name: mantenimientos_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX mantenimientos_contexto_id_idx ON public.mantenimientos USING btree (contexto_id);


--
-- Name: mantenimientos_registrado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX mantenimientos_registrado_por_cedula_idx ON public.mantenimientos USING btree (registrado_por_documento);


--
-- Name: movimientos_inventario_actor_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_actor_cedula_idx ON public.movimientos_inventario USING btree (actor_documento);


--
-- Name: movimientos_inventario_clave_idempotencia_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX movimientos_inventario_clave_idempotencia_key ON public.movimientos_inventario USING btree (clave_idempotencia);


--
-- Name: movimientos_inventario_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_contexto_id_idx ON public.movimientos_inventario USING btree (contexto_id);


--
-- Name: movimientos_inventario_creado_en_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_creado_en_idx ON public.movimientos_inventario USING btree (creado_en);


--
-- Name: movimientos_inventario_detalle_baja_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_detalle_baja_id_idx ON public.movimientos_inventario USING btree (detalle_baja_id);


--
-- Name: movimientos_inventario_detalle_devolucion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_detalle_devolucion_id_idx ON public.movimientos_inventario USING btree (detalle_devolucion_id);


--
-- Name: movimientos_inventario_detalle_entrega_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_detalle_entrega_id_idx ON public.movimientos_inventario USING btree (detalle_entrega_id);


--
-- Name: movimientos_inventario_detalle_mantenimiento_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_detalle_mantenimiento_id_idx ON public.movimientos_inventario USING btree (detalle_mantenimiento_id);


--
-- Name: movimientos_inventario_detalle_traslado_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_detalle_traslado_id_idx ON public.movimientos_inventario USING btree (detalle_traslado_id);


--
-- Name: movimientos_inventario_existencia_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_existencia_id_idx ON public.movimientos_inventario USING btree (existencia_id);


--
-- Name: movimientos_inventario_operacion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX movimientos_inventario_operacion_id_idx ON public.movimientos_inventario USING btree (operacion_id);


--
-- Name: notificaciones_alerta_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notificaciones_alerta_id_idx ON public.notificaciones USING btree (alerta_id);


--
-- Name: notificaciones_clave_idempotencia_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX notificaciones_clave_idempotencia_key ON public.notificaciones USING btree (clave_idempotencia);


--
-- Name: notificaciones_estado_programada_en_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notificaciones_estado_programada_en_idx ON public.notificaciones USING btree (estado, programada_en);


--
-- Name: notificaciones_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notificaciones_usuario_cedula_idx ON public.notificaciones USING btree (usuario_documento);


--
-- Name: novedades_detalle_devolucion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX novedades_detalle_devolucion_id_idx ON public.novedades USING btree (detalle_devolucion_id);


--
-- Name: novedades_detalle_prestamo_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX novedades_detalle_prestamo_id_idx ON public.novedades USING btree (detalle_prestamo_id);


--
-- Name: novedades_prestatario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX novedades_prestatario_cedula_idx ON public.novedades USING btree (prestatario_documento);


--
-- Name: novedades_reportado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX novedades_reportado_por_cedula_idx ON public.novedades USING btree (reportado_por_documento);


--
-- Name: periodo_programa_abierto_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX periodo_programa_abierto_key ON public.periodos_usuario_programa USING btree (usuario_pais, usuario_tipo_documento, usuario_documento, programa_codigo) WHERE (fin IS NULL);


--
-- Name: permisos_codigo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX permisos_codigo_key ON public.permisos USING btree (codigo);


--
-- Name: permisos_seccion_operacion_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX permisos_seccion_operacion_idx ON public.permisos USING btree (seccion, operacion);


--
-- Name: prestamos_aprobado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX prestamos_aprobado_por_cedula_idx ON public.prestamos USING btree (aprobado_por_documento);


--
-- Name: prestamos_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX prestamos_contexto_id_idx ON public.prestamos USING btree (contexto_id);


--
-- Name: prestamos_laboratorio_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX prestamos_laboratorio_id_idx ON public.prestamos USING btree (laboratorio_codigo);


--
-- Name: prestamos_solicitante_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX prestamos_solicitante_cedula_idx ON public.prestamos USING btree (solicitante_documento);


--
-- Name: programas_academicos_codigo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX programas_academicos_codigo_key ON public.programas_academicos USING btree (codigo);


--
-- Name: programas_academicos_sede_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX programas_academicos_sede_id_idx ON public.programas_academicos USING btree (sede_codigo);


--
-- Name: recuperaciones_contrasena_iniciado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX recuperaciones_contrasena_iniciado_por_cedula_idx ON public.recuperaciones_contrasena USING btree (iniciado_por_documento);


--
-- Name: recuperaciones_contrasena_token_hash_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX recuperaciones_contrasena_token_hash_key ON public.recuperaciones_contrasena USING btree (token_hash);


--
-- Name: recuperaciones_contrasena_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX recuperaciones_contrasena_usuario_cedula_idx ON public.recuperaciones_contrasena USING btree (usuario_documento);


--
-- Name: recursos_categoria_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX recursos_categoria_id_idx ON public.recursos USING btree (categoria_codigo);


--
-- Name: recursos_codigo_barras_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX recursos_codigo_barras_key ON public.recursos USING btree (codigo_barras);


--
-- Name: recursos_codigo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX recursos_codigo_key ON public.recursos USING btree (codigo);


--
-- Name: recursos_numero_serie_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX recursos_numero_serie_key ON public.recursos USING btree (numero_serie);


--
-- Name: recursos_rfid_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX recursos_rfid_key ON public.recursos USING btree (rfid);


--
-- Name: recursos_subcategoria_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX recursos_subcategoria_id_idx ON public.recursos USING btree (subcategoria_codigo);


--
-- Name: referencias_anteriores_entidad_referencia_actual_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX referencias_anteriores_entidad_referencia_actual_idx ON public.referencias_anteriores USING btree (entidad, referencia_actual);


--
-- Name: referencias_anteriores_entidad_referencia_anterior_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX referencias_anteriores_entidad_referencia_anterior_key ON public.referencias_anteriores USING btree (entidad, referencia_anterior);


--
-- Name: rol_permisos_permiso_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX rol_permisos_permiso_id_idx ON public.rol_permisos USING btree (permiso_codigo);


--
-- Name: rol_permisos_rol_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX rol_permisos_rol_id_idx ON public.rol_permisos USING btree (rol_codigo);


--
-- Name: rol_permisos_rol_id_permiso_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX rol_permisos_rol_id_permiso_id_key ON public.rol_permisos USING btree (rol_codigo, permiso_codigo);


--
-- Name: roles_codigo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX roles_codigo_key ON public.roles USING btree (clave);


--
-- Name: sedes_codigo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX sedes_codigo_key ON public.sedes USING btree (codigo);


--
-- Name: sesion_contextos_sesion_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sesion_contextos_sesion_id_idx ON public.sesion_contextos USING btree (sesion_id);


--
-- Name: sesion_contextos_usuario_rol_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sesion_contextos_usuario_rol_id_idx ON public.sesion_contextos USING btree (usuario_rol_id);


--
-- Name: sesion_un_contexto_abierto; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX sesion_un_contexto_abierto ON public.sesion_contextos USING btree (sesion_id) WHERE (fin IS NULL);


--
-- Name: sesiones_token_hash_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX sesiones_token_hash_key ON public.sesiones USING btree (token_hash);


--
-- Name: sesiones_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sesiones_usuario_cedula_idx ON public.sesiones USING btree (usuario_documento);


--
-- Name: sesiones_vigencia; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sesiones_vigencia ON public.sesiones USING btree (usuario_documento, expira_en) WHERE ((revocada_en IS NULL) AND (fin IS NULL));


--
-- Name: subcategorias_recursos_categoria_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX subcategorias_recursos_categoria_id_idx ON public.subcategorias_recursos USING btree (categoria_codigo);


--
-- Name: subcategorias_recursos_categoria_id_nombre_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX subcategorias_recursos_categoria_id_nombre_key ON public.subcategorias_recursos USING btree (categoria_codigo, nombre);


--
-- Name: subcategorias_recursos_codigo_categoria_codigo_natural_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX subcategorias_recursos_codigo_categoria_codigo_natural_key ON public.subcategorias_recursos USING btree (codigo, categoria_codigo);


--
-- Name: traslados_contexto_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX traslados_contexto_id_idx ON public.traslados USING btree (contexto_id);


--
-- Name: traslados_laboratorio_destino_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX traslados_laboratorio_destino_id_idx ON public.traslados USING btree (laboratorio_destino_codigo);


--
-- Name: traslados_laboratorio_origen_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX traslados_laboratorio_origen_id_idx ON public.traslados USING btree (laboratorio_origen_codigo);


--
-- Name: traslados_recibido_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX traslados_recibido_por_cedula_idx ON public.traslados USING btree (recibido_por_documento);


--
-- Name: traslados_solicitado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX traslados_solicitado_por_cedula_idx ON public.traslados USING btree (solicitado_por_documento);


--
-- Name: usuario_programas_programa_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_programas_programa_id_idx ON public.usuario_programas USING btree (programa_codigo);


--
-- Name: usuario_programas_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_programas_usuario_cedula_idx ON public.usuario_programas USING btree (usuario_documento);


--
-- Name: usuario_rol_permisos_otorgado_por_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_rol_permisos_otorgado_por_cedula_idx ON public.usuario_rol_permisos USING btree (otorgado_por_documento);


--
-- Name: usuario_rol_permisos_permiso_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_rol_permisos_permiso_id_idx ON public.usuario_rol_permisos USING btree (permiso_codigo);


--
-- Name: usuario_rol_permisos_usuario_rol_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_rol_permisos_usuario_rol_id_idx ON public.usuario_rol_permisos USING btree (usuario_rol_id);


--
-- Name: usuario_rol_permisos_usuario_rol_id_permiso_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX usuario_rol_permisos_usuario_rol_id_permiso_id_key ON public.usuario_rol_permisos USING btree (usuario_rol_id, permiso_codigo);


--
-- Name: usuario_roles_asignacion_unica; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX usuario_roles_asignacion_unica ON public.usuario_roles USING btree (usuario_pais, usuario_tipo_documento, usuario_documento, rol_codigo, COALESCE(sede_codigo, ''::text), COALESCE(laboratorio_sede_codigo, ''::text), COALESCE(laboratorio_codigo, ''::text));


--
-- Name: usuario_roles_laboratorio_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_roles_laboratorio_id_idx ON public.usuario_roles USING btree (laboratorio_codigo);


--
-- Name: usuario_roles_rol_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_roles_rol_id_idx ON public.usuario_roles USING btree (rol_codigo);


--
-- Name: usuario_roles_sede_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_roles_sede_id_idx ON public.usuario_roles USING btree (sede_codigo);


--
-- Name: usuario_roles_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuario_roles_usuario_cedula_idx ON public.usuario_roles USING btree (usuario_documento);


--
-- Name: usuarios_correo_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX usuarios_correo_key ON public.usuarios USING btree (correo);


--
-- Name: usuarios_perfiles_pendientes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usuarios_perfiles_pendientes ON public.usuarios USING btree (estado_perfil) WHERE (estado_perfil = 'PENDING'::public."UserProfileStatus");


--
-- Name: vinculaciones_usuario_sede_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vinculaciones_usuario_sede_id_idx ON public.vinculaciones_usuario USING btree (sede_codigo);


--
-- Name: vinculaciones_usuario_usuario_cedula_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vinculaciones_usuario_usuario_cedula_idx ON public.vinculaciones_usuario USING btree (usuario_documento);


--
-- Name: usuario_roles asignacion_usada_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER asignacion_usada_inmutable BEFORE UPDATE ON public.usuario_roles FOR EACH ROW EXECUTE FUNCTION public.proteger_asignacion_usada();


--
-- Name: auditoria auditoria_no_truncar; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER auditoria_no_truncar BEFORE TRUNCATE ON public.auditoria FOR EACH STATEMENT EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: auditoria auditoria_solo_insercion; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER auditoria_solo_insercion BEFORE DELETE OR UPDATE ON public.auditoria FOR EACH ROW EXECUTE FUNCTION public.auditoria_impedir_modificacion();


--
-- Name: recursos categoria_recurso_valida; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER categoria_recurso_valida BEFORE INSERT OR UPDATE ON public.recursos FOR EACH ROW EXECUTE FUNCTION public.validar_categoria_recurso();


--
-- Name: categorias_recursos codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.categorias_recursos FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: laboratorios codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.laboratorios FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: lotes_recursos codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.lotes_recursos FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo_lote');


--
-- Name: paises codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.paises FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: permisos codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.permisos FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: recursos codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.recursos FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: roles codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.roles FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: sedes codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.sedes FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: subcategorias_recursos codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.subcategorias_recursos FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: tipos_documento codigo_permanente; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.tipos_documento FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_codigo('codigo');


--
-- Name: sesion_contextos contexto_historico_protegido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER contexto_historico_protegido BEFORE DELETE OR UPDATE ON public.sesion_contextos FOR EACH ROW EXECUTE FUNCTION public.proteger_contexto_historico();


--
-- Name: sesion_contextos contexto_usuario_valido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER contexto_usuario_valido BEFORE INSERT OR UPDATE ON public.sesion_contextos FOR EACH ROW EXECUTE FUNCTION public.validar_contexto_sesion();


--
-- Name: usuarios cuenta_acceso_total_roles; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cuenta_acceso_total_roles AFTER INSERT OR UPDATE OF acceso_total ON public.usuarios FOR EACH ROW EXECUTE FUNCTION public.actualizar_cuenta_acceso_total();


--
-- Name: detalle_devoluciones detalle_devolucion_valido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER detalle_devolucion_valido BEFORE INSERT ON public.detalle_devoluciones FOR EACH ROW EXECUTE FUNCTION public.validar_detalle_devolucion();


--
-- Name: detalle_entregas detalle_entrega_valido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER detalle_entrega_valido BEFORE INSERT ON public.detalle_entregas FOR EACH ROW EXECUTE FUNCTION public.validar_detalle_entrega();


--
-- Name: detalle_prestamos detalle_prestado_protegido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER detalle_prestado_protegido BEFORE UPDATE ON public.detalle_prestamos FOR EACH ROW EXECUTE FUNCTION public.proteger_detalle_prestado();


--
-- Name: detalle_devoluciones devolucion_movimiento_completo; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER devolucion_movimiento_completo AFTER INSERT ON public.detalle_devoluciones DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.verificar_movimiento_completo();


--
-- Name: detalle_entregas entrega_movimiento_completo; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER entrega_movimiento_completo AFTER INSERT ON public.detalle_entregas DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.verificar_movimiento_completo();


--
-- Name: entregas entrega_receptor_valido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER entrega_receptor_valido BEFORE INSERT ON public.entregas FOR EACH ROW EXECUTE FUNCTION public.validar_entrega();


--
-- Name: existencias existencias_protegidas; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER existencias_protegidas BEFORE INSERT OR UPDATE ON public.existencias FOR EACH ROW EXECUTE FUNCTION public.proteger_existencias();


--
-- Name: detalle_devoluciones historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.detalle_devoluciones FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: detalle_entregas historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.detalle_entregas FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: devoluciones historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.devoluciones FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: entregas historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.entregas FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: eventos_seguridad historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.eventos_seguridad FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: intentos_notificacion historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.intentos_notificacion FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: logs_tecnicos historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.logs_tecnicos FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: movimientos_inventario historial_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.movimientos_inventario FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: imagenes imagen_original_inmutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER imagen_original_inmutable BEFORE UPDATE ON public.imagenes FOR EACH ROW EXECUTE FUNCTION public.impedir_cambio_historico();


--
-- Name: movimientos_inventario movimiento_actualiza_saldos; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER movimiento_actualiza_saldos AFTER INSERT ON public.movimientos_inventario FOR EACH ROW EXECUTE FUNCTION public.aplicar_movimiento_inventario();


--
-- Name: movimientos_inventario movimiento_origen_valido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER movimiento_origen_valido BEFORE INSERT ON public.movimientos_inventario FOR EACH ROW EXECUTE FUNCTION public.validar_origen_movimiento();


--
-- Name: novedades novedad_prestatario_valido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER novedad_prestatario_valido BEFORE INSERT OR UPDATE ON public.novedades FOR EACH ROW EXECUTE FUNCTION public.validar_novedad_prestatario();


--
-- Name: roles rol_nuevo_acceso_total; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER rol_nuevo_acceso_total AFTER INSERT OR UPDATE OF activo ON public.roles FOR EACH ROW EXECUTE FUNCTION public.actualizar_roles_acceso_total();


--
-- Name: sesiones sesion_cierra_contextos; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sesion_cierra_contextos AFTER UPDATE OF fin, revocada_en ON public.sesiones FOR EACH ROW EXECUTE FUNCTION public.cerrar_contextos_sesion();


--
-- Name: unidades_recursos unidad_identidad_protegida; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER unidad_identidad_protegida BEFORE UPDATE ON public.unidades_recursos FOR EACH ROW EXECUTE FUNCTION public.proteger_unidad_usada();


--
-- Name: accesos_pendientes accesos_pendientes_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accesos_pendientes
    ADD CONSTRAINT accesos_pendientes_usuario_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: alertas alertas_detalle_prestamo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_detalle_prestamo_id_fkey FOREIGN KEY (detalle_prestamo_id) REFERENCES public.detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: alertas alertas_lote_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_lote_id_fkey FOREIGN KEY (lote_codigo) REFERENCES public.lotes_recursos(codigo_lote) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: alertas alertas_recurso_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_recurso_id_fkey FOREIGN KEY (recurso_codigo) REFERENCES public.recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: alertas alertas_resuelto_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_resuelto_por_cedula_fkey FOREIGN KEY (resuelto_por_pais, resuelto_por_tipo_documento, resuelto_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: auditoria auditoria_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: auditoria auditoria_operacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_operacion_id_fkey FOREIGN KEY (operacion_id) REFERENCES public.operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: auditoria auditoria_sesion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_sesion_id_fkey FOREIGN KEY (sesion_id) REFERENCES public.sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: auditoria auditoria_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: bajas bajas_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bajas
    ADD CONSTRAINT bajas_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: bajas bajas_registrado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bajas
    ADD CONSTRAINT bajas_registrado_por_cedula_fkey FOREIGN KEY (registrado_por_pais, registrado_por_tipo_documento, registrado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: configuraciones configuraciones_actualizado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.configuraciones
    ADD CONSTRAINT configuraciones_actualizado_por_cedula_fkey FOREIGN KEY (actualizado_por_pais, actualizado_por_tipo_documento, actualizado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_bajas detalle_bajas_baja_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_bajas
    ADD CONSTRAINT detalle_bajas_baja_id_fkey FOREIGN KEY (baja_id) REFERENCES public.bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_bajas detalle_bajas_existencia_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_bajas
    ADD CONSTRAINT detalle_bajas_existencia_id_fkey FOREIGN KEY (existencia_id) REFERENCES public.existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_devoluciones detalle_devoluciones_detalle_entrega_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_devoluciones
    ADD CONSTRAINT detalle_devoluciones_detalle_entrega_id_fkey FOREIGN KEY (detalle_entrega_id) REFERENCES public.detalle_entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_devoluciones detalle_devoluciones_devolucion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_devoluciones
    ADD CONSTRAINT detalle_devoluciones_devolucion_id_fkey FOREIGN KEY (devolucion_id) REFERENCES public.devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_entregas detalle_entregas_detalle_prestamo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_entregas
    ADD CONSTRAINT detalle_entregas_detalle_prestamo_id_fkey FOREIGN KEY (detalle_prestamo_id) REFERENCES public.detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_entregas detalle_entregas_entrega_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_entregas
    ADD CONSTRAINT detalle_entregas_entrega_id_fkey FOREIGN KEY (entrega_id) REFERENCES public.entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_entregas detalle_entregas_existencia_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_entregas
    ADD CONSTRAINT detalle_entregas_existencia_id_fkey FOREIGN KEY (existencia_id) REFERENCES public.existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_mantenimientos detalle_mantenimientos_existencia_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_mantenimientos
    ADD CONSTRAINT detalle_mantenimientos_existencia_id_fkey FOREIGN KEY (existencia_id) REFERENCES public.existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_mantenimientos detalle_mantenimientos_mantenimiento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_mantenimientos
    ADD CONSTRAINT detalle_mantenimientos_mantenimiento_id_fkey FOREIGN KEY (mantenimiento_id) REFERENCES public.mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_prestamos detalle_prestamos_agregado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_prestamos
    ADD CONSTRAINT detalle_prestamos_agregado_por_cedula_fkey FOREIGN KEY (agregado_por_pais, agregado_por_tipo_documento, agregado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_prestamos detalle_prestamos_prestamo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_prestamos
    ADD CONSTRAINT detalle_prestamos_prestamo_id_fkey FOREIGN KEY (prestamo_id) REFERENCES public.prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_prestamos detalle_prestamos_recurso_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_prestamos
    ADD CONSTRAINT detalle_prestamos_recurso_id_fkey FOREIGN KEY (recurso_codigo) REFERENCES public.recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_traslados detalle_traslados_existencia_origen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_traslados
    ADD CONSTRAINT detalle_traslados_existencia_origen_id_fkey FOREIGN KEY (existencia_origen_id) REFERENCES public.existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: detalle_traslados detalle_traslados_traslado_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_traslados
    ADD CONSTRAINT detalle_traslados_traslado_id_fkey FOREIGN KEY (traslado_id) REFERENCES public.traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: devoluciones devoluciones_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devoluciones
    ADD CONSTRAINT devoluciones_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: devoluciones devoluciones_devuelto_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devoluciones
    ADD CONSTRAINT devoluciones_devuelto_por_cedula_fkey FOREIGN KEY (devuelto_por_pais, devuelto_por_tipo_documento, devuelto_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: devoluciones devoluciones_prestamo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devoluciones
    ADD CONSTRAINT devoluciones_prestamo_id_fkey FOREIGN KEY (prestamo_id) REFERENCES public.prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: devoluciones devoluciones_recibido_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devoluciones
    ADD CONSTRAINT devoluciones_recibido_por_cedula_fkey FOREIGN KEY (recibido_por_pais, recibido_por_tipo_documento, recibido_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: entregas entregas_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entregas
    ADD CONSTRAINT entregas_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: entregas entregas_entregado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entregas
    ADD CONSTRAINT entregas_entregado_por_cedula_fkey FOREIGN KEY (entregado_por_pais, entregado_por_tipo_documento, entregado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: entregas entregas_prestamo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entregas
    ADD CONSTRAINT entregas_prestamo_id_fkey FOREIGN KEY (prestamo_id) REFERENCES public.prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: entregas entregas_recibido_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entregas
    ADD CONSTRAINT entregas_recibido_por_cedula_fkey FOREIGN KEY (recibido_por_pais, recibido_por_tipo_documento, recibido_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: eventos_seguridad eventos_seguridad_actor_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventos_seguridad
    ADD CONSTRAINT eventos_seguridad_actor_cedula_fkey FOREIGN KEY (actor_pais, actor_tipo_documento, actor_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: eventos_seguridad eventos_seguridad_operacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventos_seguridad
    ADD CONSTRAINT eventos_seguridad_operacion_id_fkey FOREIGN KEY (operacion_id) REFERENCES public.operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: eventos_seguridad eventos_seguridad_recuperacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventos_seguridad
    ADD CONSTRAINT eventos_seguridad_recuperacion_id_fkey FOREIGN KEY (recuperacion_id) REFERENCES public.recuperaciones_contrasena(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: eventos_seguridad eventos_seguridad_sesion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventos_seguridad
    ADD CONSTRAINT eventos_seguridad_sesion_id_fkey FOREIGN KEY (sesion_id) REFERENCES public.sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: eventos_seguridad eventos_seguridad_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.eventos_seguridad
    ADD CONSTRAINT eventos_seguridad_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: existencias existencia_lote_coherente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.existencias
    ADD CONSTRAINT existencia_lote_coherente FOREIGN KEY (lote_codigo, recurso_codigo) REFERENCES public.lotes_recursos(codigo_lote, recurso_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: existencias existencia_unidad_recurso_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.existencias
    ADD CONSTRAINT existencia_unidad_recurso_fkey FOREIGN KEY (unidad_codigo, recurso_codigo) REFERENCES public.unidades_recursos(codigo, recurso_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: existencias existencias_laboratorio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.existencias
    ADD CONSTRAINT existencias_laboratorio_id_fkey FOREIGN KEY (laboratorio_sede_codigo, laboratorio_codigo) REFERENCES public.laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: existencias existencias_lote_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.existencias
    ADD CONSTRAINT existencias_lote_id_fkey FOREIGN KEY (lote_codigo) REFERENCES public.lotes_recursos(codigo_lote) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: existencias existencias_recurso_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.existencias
    ADD CONSTRAINT existencias_recurso_id_fkey FOREIGN KEY (recurso_codigo) REFERENCES public.recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_bajas imagenes_bajas_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_bajas
    ADD CONSTRAINT imagenes_bajas_id_fkey FOREIGN KEY (id) REFERENCES public.bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_bajas imagenes_bajas_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_bajas
    ADD CONSTRAINT imagenes_bajas_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_devoluciones imagenes_devoluciones_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_devoluciones
    ADD CONSTRAINT imagenes_devoluciones_id_fkey FOREIGN KEY (id) REFERENCES public.devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_devoluciones imagenes_devoluciones_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_devoluciones
    ADD CONSTRAINT imagenes_devoluciones_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_entregas imagenes_entregas_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_entregas
    ADD CONSTRAINT imagenes_entregas_id_fkey FOREIGN KEY (id) REFERENCES public.entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_entregas imagenes_entregas_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_entregas
    ADD CONSTRAINT imagenes_entregas_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_laboratorios imagenes_laboratorios_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_laboratorios
    ADD CONSTRAINT imagenes_laboratorios_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_laboratorios imagenes_laboratorios_sede_codigo_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_laboratorios
    ADD CONSTRAINT imagenes_laboratorios_sede_codigo_codigo_fkey FOREIGN KEY (sede_codigo, codigo) REFERENCES public.laboratorios(sede_codigo, codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_lotes_recursos imagenes_lotes_recursos_codigo_lote_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_lotes_recursos
    ADD CONSTRAINT imagenes_lotes_recursos_codigo_lote_fkey FOREIGN KEY (codigo_lote) REFERENCES public.lotes_recursos(codigo_lote) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_lotes_recursos imagenes_lotes_recursos_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_lotes_recursos
    ADD CONSTRAINT imagenes_lotes_recursos_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_mantenimientos imagenes_mantenimientos_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_mantenimientos
    ADD CONSTRAINT imagenes_mantenimientos_id_fkey FOREIGN KEY (id) REFERENCES public.mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_mantenimientos imagenes_mantenimientos_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_mantenimientos
    ADD CONSTRAINT imagenes_mantenimientos_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_novedades imagenes_novedades_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_novedades
    ADD CONSTRAINT imagenes_novedades_id_fkey FOREIGN KEY (id) REFERENCES public.novedades(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_novedades imagenes_novedades_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_novedades
    ADD CONSTRAINT imagenes_novedades_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_recursos imagenes_recursos_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_recursos
    ADD CONSTRAINT imagenes_recursos_codigo_fkey FOREIGN KEY (codigo) REFERENCES public.recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_recursos imagenes_recursos_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_recursos
    ADD CONSTRAINT imagenes_recursos_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes imagenes_subida_por_pais_subida_por_tipo_documento_subida__fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes
    ADD CONSTRAINT imagenes_subida_por_pais_subida_por_tipo_documento_subida__fkey FOREIGN KEY (subida_por_pais, subida_por_tipo_documento, subida_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_traslados imagenes_traslados_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_traslados
    ADD CONSTRAINT imagenes_traslados_id_fkey FOREIGN KEY (id) REFERENCES public.traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_traslados imagenes_traslados_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_traslados
    ADD CONSTRAINT imagenes_traslados_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_unidades_recursos imagenes_unidades_recursos_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_unidades_recursos
    ADD CONSTRAINT imagenes_unidades_recursos_codigo_fkey FOREIGN KEY (codigo) REFERENCES public.unidades_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: imagenes_unidades_recursos imagenes_unidades_recursos_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_unidades_recursos
    ADD CONSTRAINT imagenes_unidades_recursos_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_usuarios imagenes_usuarios_imagen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_usuarios
    ADD CONSTRAINT imagenes_usuarios_imagen_id_fkey FOREIGN KEY (imagen_id) REFERENCES public.imagenes(id) ON DELETE RESTRICT;


--
-- Name: imagenes_usuarios imagenes_usuarios_pais_documento_tipo_documento_numero_doc_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.imagenes_usuarios
    ADD CONSTRAINT imagenes_usuarios_pais_documento_tipo_documento_numero_doc_fkey FOREIGN KEY (pais_documento, tipo_documento, numero_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: intentos_notificacion intentos_notificacion_notificacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.intentos_notificacion
    ADD CONSTRAINT intentos_notificacion_notificacion_id_fkey FOREIGN KEY (notificacion_id) REFERENCES public.notificaciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: laboratorios laboratorios_sede_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.laboratorios
    ADD CONSTRAINT laboratorios_sede_id_fkey FOREIGN KEY (sede_codigo) REFERENCES public.sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: logs_tecnicos logs_tecnicos_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.logs_tecnicos
    ADD CONSTRAINT logs_tecnicos_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: logs_tecnicos logs_tecnicos_operacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.logs_tecnicos
    ADD CONSTRAINT logs_tecnicos_operacion_id_fkey FOREIGN KEY (operacion_id) REFERENCES public.operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: logs_tecnicos logs_tecnicos_sesion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.logs_tecnicos
    ADD CONSTRAINT logs_tecnicos_sesion_id_fkey FOREIGN KEY (sesion_id) REFERENCES public.sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: lotes_recursos lotes_recursos_recurso_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lotes_recursos
    ADD CONSTRAINT lotes_recursos_recurso_id_fkey FOREIGN KEY (recurso_codigo) REFERENCES public.recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: mantenimientos mantenimientos_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mantenimientos
    ADD CONSTRAINT mantenimientos_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: mantenimientos mantenimientos_registrado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mantenimientos
    ADD CONSTRAINT mantenimientos_registrado_por_cedula_fkey FOREIGN KEY (registrado_por_pais, registrado_por_tipo_documento, registrado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_actor_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_actor_cedula_fkey FOREIGN KEY (actor_pais, actor_tipo_documento, actor_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_detalle_baja_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_detalle_baja_id_fkey FOREIGN KEY (detalle_baja_id) REFERENCES public.detalle_bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_detalle_devolucion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_detalle_devolucion_id_fkey FOREIGN KEY (detalle_devolucion_id) REFERENCES public.detalle_devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_detalle_entrega_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_detalle_entrega_id_fkey FOREIGN KEY (detalle_entrega_id) REFERENCES public.detalle_entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_detalle_mantenimiento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_detalle_mantenimiento_id_fkey FOREIGN KEY (detalle_mantenimiento_id) REFERENCES public.detalle_mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_detalle_traslado_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_detalle_traslado_id_fkey FOREIGN KEY (detalle_traslado_id) REFERENCES public.detalle_traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_existencia_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_existencia_id_fkey FOREIGN KEY (existencia_id) REFERENCES public.existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: movimientos_inventario movimientos_inventario_operacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimientos_inventario
    ADD CONSTRAINT movimientos_inventario_operacion_id_fkey FOREIGN KEY (operacion_id) REFERENCES public.operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: notificaciones notificaciones_alerta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_alerta_id_fkey FOREIGN KEY (alerta_id) REFERENCES public.alertas(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: notificaciones notificaciones_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: novedades novedades_detalle_devolucion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.novedades
    ADD CONSTRAINT novedades_detalle_devolucion_id_fkey FOREIGN KEY (detalle_devolucion_id) REFERENCES public.detalle_devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: novedades novedades_detalle_prestamo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.novedades
    ADD CONSTRAINT novedades_detalle_prestamo_id_fkey FOREIGN KEY (detalle_prestamo_id) REFERENCES public.detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: novedades novedades_prestatario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.novedades
    ADD CONSTRAINT novedades_prestatario_cedula_fkey FOREIGN KEY (prestatario_pais, prestatario_tipo_documento, prestatario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: novedades novedades_reportado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.novedades
    ADD CONSTRAINT novedades_reportado_por_cedula_fkey FOREIGN KEY (reportado_por_pais, reportado_por_tipo_documento, reportado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: periodos_usuario_programa periodos_usuario_programa_usuario_pais_usuario_tipo_docume_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.periodos_usuario_programa
    ADD CONSTRAINT periodos_usuario_programa_usuario_pais_usuario_tipo_docume_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento, programa_codigo) REFERENCES public.usuario_programas(usuario_pais, usuario_tipo_documento, usuario_documento, programa_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: prestamos prestamos_aprobado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prestamos
    ADD CONSTRAINT prestamos_aprobado_por_cedula_fkey FOREIGN KEY (aprobado_por_pais, aprobado_por_tipo_documento, aprobado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: prestamos prestamos_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prestamos
    ADD CONSTRAINT prestamos_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: prestamos prestamos_laboratorio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prestamos
    ADD CONSTRAINT prestamos_laboratorio_id_fkey FOREIGN KEY (laboratorio_sede_codigo, laboratorio_codigo) REFERENCES public.laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: prestamos prestamos_solicitante_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prestamos
    ADD CONSTRAINT prestamos_solicitante_cedula_fkey FOREIGN KEY (solicitante_pais, solicitante_tipo_documento, solicitante_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: programas_academicos programas_academicos_sede_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.programas_academicos
    ADD CONSTRAINT programas_academicos_sede_id_fkey FOREIGN KEY (sede_codigo) REFERENCES public.sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: recuperaciones_contrasena recuperaciones_contrasena_iniciado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recuperaciones_contrasena
    ADD CONSTRAINT recuperaciones_contrasena_iniciado_por_cedula_fkey FOREIGN KEY (iniciado_por_pais, iniciado_por_tipo_documento, iniciado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: recuperaciones_contrasena recuperaciones_contrasena_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recuperaciones_contrasena
    ADD CONSTRAINT recuperaciones_contrasena_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: recursos recurso_subcategoria_coherente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recursos
    ADD CONSTRAINT recurso_subcategoria_coherente FOREIGN KEY (subcategoria_codigo, categoria_codigo) REFERENCES public.subcategorias_recursos(codigo, categoria_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: recursos recursos_categoria_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recursos
    ADD CONSTRAINT recursos_categoria_id_fkey FOREIGN KEY (categoria_codigo) REFERENCES public.categorias_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: recursos recursos_subcategoria_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recursos
    ADD CONSTRAINT recursos_subcategoria_id_fkey FOREIGN KEY (subcategoria_codigo) REFERENCES public.subcategorias_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: rol_permisos rol_permisos_permiso_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol_permisos
    ADD CONSTRAINT rol_permisos_permiso_id_fkey FOREIGN KEY (permiso_codigo) REFERENCES public.permisos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: rol_permisos rol_permisos_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol_permisos
    ADD CONSTRAINT rol_permisos_rol_id_fkey FOREIGN KEY (rol_codigo) REFERENCES public.roles(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: sesion_contextos sesion_contextos_sesion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sesion_contextos
    ADD CONSTRAINT sesion_contextos_sesion_id_fkey FOREIGN KEY (sesion_id) REFERENCES public.sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: sesion_contextos sesion_contextos_usuario_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sesion_contextos
    ADD CONSTRAINT sesion_contextos_usuario_rol_id_fkey FOREIGN KEY (usuario_rol_id) REFERENCES public.usuario_roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: sesiones sesiones_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sesiones
    ADD CONSTRAINT sesiones_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: subcategorias_recursos subcategorias_recursos_categoria_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subcategorias_recursos
    ADD CONSTRAINT subcategorias_recursos_categoria_id_fkey FOREIGN KEY (categoria_codigo) REFERENCES public.categorias_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: traslados traslados_contexto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.traslados
    ADD CONSTRAINT traslados_contexto_id_fkey FOREIGN KEY (contexto_id) REFERENCES public.sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: traslados traslados_laboratorio_destino_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.traslados
    ADD CONSTRAINT traslados_laboratorio_destino_id_fkey FOREIGN KEY (laboratorio_destino_sede_codigo, laboratorio_destino_codigo) REFERENCES public.laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: traslados traslados_laboratorio_origen_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.traslados
    ADD CONSTRAINT traslados_laboratorio_origen_id_fkey FOREIGN KEY (laboratorio_origen_sede_codigo, laboratorio_origen_codigo) REFERENCES public.laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: traslados traslados_recibido_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.traslados
    ADD CONSTRAINT traslados_recibido_por_cedula_fkey FOREIGN KEY (recibido_por_pais, recibido_por_tipo_documento, recibido_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: traslados traslados_solicitado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.traslados
    ADD CONSTRAINT traslados_solicitado_por_cedula_fkey FOREIGN KEY (solicitado_por_pais, solicitado_por_tipo_documento, solicitado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: unidades_recursos unidades_recursos_lote_codigo_recurso_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_recursos
    ADD CONSTRAINT unidades_recursos_lote_codigo_recurso_codigo_fkey FOREIGN KEY (lote_codigo, recurso_codigo) REFERENCES public.lotes_recursos(codigo_lote, recurso_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: unidades_recursos unidades_recursos_recurso_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_recursos
    ADD CONSTRAINT unidades_recursos_recurso_codigo_fkey FOREIGN KEY (recurso_codigo) REFERENCES public.recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_programas usuario_programas_programa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_programas
    ADD CONSTRAINT usuario_programas_programa_id_fkey FOREIGN KEY (programa_codigo) REFERENCES public.programas_academicos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_programas usuario_programas_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_programas
    ADD CONSTRAINT usuario_programas_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_rol_permisos usuario_rol_permisos_otorgado_por_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol_permisos
    ADD CONSTRAINT usuario_rol_permisos_otorgado_por_cedula_fkey FOREIGN KEY (otorgado_por_pais, otorgado_por_tipo_documento, otorgado_por_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_rol_permisos usuario_rol_permisos_permiso_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol_permisos
    ADD CONSTRAINT usuario_rol_permisos_permiso_id_fkey FOREIGN KEY (permiso_codigo) REFERENCES public.permisos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_rol_permisos usuario_rol_permisos_usuario_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_rol_permisos
    ADD CONSTRAINT usuario_rol_permisos_usuario_rol_id_fkey FOREIGN KEY (usuario_rol_id) REFERENCES public.usuario_roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_roles usuario_roles_laboratorio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_laboratorio_id_fkey FOREIGN KEY (laboratorio_sede_codigo, laboratorio_codigo) REFERENCES public.laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_roles usuario_roles_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_rol_id_fkey FOREIGN KEY (rol_codigo) REFERENCES public.roles(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_roles usuario_roles_sede_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_sede_id_fkey FOREIGN KEY (sede_codigo) REFERENCES public.sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuario_roles usuario_roles_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuarios usuarios_pais_documento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pais_documento_fkey FOREIGN KEY (pais_documento) REFERENCES public.paises(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: usuarios usuarios_tipo_documento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_tipo_documento_fkey FOREIGN KEY (tipo_documento) REFERENCES public.tipos_documento(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: vinculaciones_usuario vinculaciones_usuario_sede_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vinculaciones_usuario
    ADD CONSTRAINT vinculaciones_usuario_sede_id_fkey FOREIGN KEY (sede_codigo) REFERENCES public.sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: vinculaciones_usuario vinculaciones_usuario_usuario_cedula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vinculaciones_usuario
    ADD CONSTRAINT vinculaciones_usuario_usuario_cedula_fkey FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES public.usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--


SET search_path TO public;
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('1','c4dc8e8d701fcce131414a5a81c9af440e883067ca546ff79d17e6aca4049a7b','20261129000100_initial_access',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('2','9c818172dbbe4776106af669e7a8ecef05c2f5832c5d474b511e2bbf3531b6ea','20261205000100_domain_structure',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('3','5d571201758673d1dd4a52af5d1cfc3cd0a6da4fcf6ab5af8d7aa14777070d63','20261205000200_integrity_rules',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('4','8ade231e9b0d911763d40d6869f2d627eb5fcc516191b7d262b1995d90779818','20261205000300_pending_user_profiles',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('5','7f183b28574f5066dbde98b139f5a4234c1cc85c2b03687bcb3b0d840a4dd4d2','20261205000400_unused_consumable_returns',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('6','40ffb400ce70736e5c1dfee93f665c7eb4efc97080395437789203467bcdb622','20261205000500_personal_full_access',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('7','48c9697062b13711e6f2cf339e60e62b872266258f59ea5b01c69d0f20d755e2','20261205000600_crud_permissions',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('8','e7a44f111a1165bc13601b9e814913515c1403d0869f4baecb0defe2400d3ce9','20261205000700_user_document_primary_key',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('9','f1a9a2be1fae827542046bd4e7e3ac8f74ce221e24867af26cf2a060daeb4d0f','20261206000100_simple_identifiers',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('10','ee5c26f0b65ce122aa1c8502ab20d713893641416b00a599191c84db2953b03c','20261206000200_natural_keys_units_media',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('11','350151b3206dcb958ed89fa0df9a12afc8bf3a44b0f98a2956722ce733b5a266','20261206000300_primary_keys_first',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('12','c93bedc08f05aeafa9f0cbaa9364d7495dc40672ef91ac72b4ef70f9aed0de4c','20261206000400_document_catalogs',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('13','41ce44d4a916e83d0d973919556fe06447bd78735d100f49aa4be883132ad5f3','20261206000500_auth_attempt_index',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('14','54b2b1f8e398059d465ca7a92a6af66464d59decb6aecbb173130654033fef36','20261206000600_login_role_selection',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);
INSERT INTO public.paises(codigo,nombre,activo) VALUES
('AD','Andorra',TRUE),
('AE','Emiratos Árabes Unidos',TRUE),
('AF','Afganistán',TRUE),
('AG','Antigua y Barbuda',TRUE),
('AI','Anguila',TRUE),
('AL','Albania',TRUE),
('AM','Armenia',TRUE),
('AO','Angola',TRUE),
('AQ','Antártida',TRUE),
('AR','Argentina',TRUE),
('AS','Samoa Americana',TRUE),
('AT','Austria',TRUE),
('AU','Australia',TRUE),
('AW','Aruba',TRUE),
('AX','Islas Aland',TRUE),
('AZ','Azerbaiyán',TRUE),
('BA','Bosnia y Herzegovina',TRUE),
('BB','Barbados',TRUE),
('BD','Bangladés',TRUE),
('BE','Bélgica',TRUE),
('BF','Burkina Faso',TRUE),
('BG','Bulgaria',TRUE),
('BH','Baréin',TRUE),
('BI','Burundi',TRUE),
('BJ','Benín',TRUE),
('BL','San Bartolomé',TRUE),
('BM','Bermudas',TRUE),
('BN','Brunéi',TRUE),
('BO','Bolivia',TRUE),
('BQ','Caribe neerlandés',TRUE),
('BR','Brasil',TRUE),
('BS','Bahamas',TRUE),
('BT','Bután',TRUE),
('BV','Isla Bouvet',TRUE),
('BW','Botsuana',TRUE),
('BY','Bielorrusia',TRUE),
('BZ','Belice',TRUE),
('CA','Canadá',TRUE),
('CC','Islas Cocos',TRUE),
('CD','República Democrática del Congo',TRUE),
('CF','República Centroafricana',TRUE),
('CG','Congo',TRUE),
('CH','Suiza',TRUE),
('CI','Côte d’Ivoire',TRUE),
('CK','Islas Cook',TRUE),
('CL','Chile',TRUE),
('CM','Camerún',TRUE),
('CN','China',TRUE),
('CO','Colombia',TRUE),
('CR','Costa Rica',TRUE),
('CU','Cuba',TRUE),
('CV','Cabo Verde',TRUE),
('CW','Curazao',TRUE),
('CX','Isla de Navidad',TRUE),
('CY','Chipre',TRUE),
('CZ','Chequia',TRUE),
('DE','Alemania',TRUE),
('DJ','Yibuti',TRUE),
('DK','Dinamarca',TRUE),
('DM','Dominica',TRUE),
('DO','República Dominicana',TRUE),
('DZ','Argelia',TRUE),
('EC','Ecuador',TRUE),
('EE','Estonia',TRUE),
('EG','Egipto',TRUE),
('EH','Sáhara Occidental',TRUE),
('ER','Eritrea',TRUE),
('ES','España',TRUE),
('ET','Etiopía',TRUE),
('FI','Finlandia',TRUE),
('FJ','Fiyi',TRUE),
('FK','Islas Malvinas',TRUE),
('FM','Micronesia',TRUE),
('FO','Islas Feroe',TRUE),
('FR','Francia',TRUE),
('GA','Gabón',TRUE),
('GB','Reino Unido',TRUE),
('GD','Granada',TRUE),
('GE','Georgia',TRUE),
('GF','Guayana Francesa',TRUE),
('GG','Guernesey',TRUE),
('GH','Ghana',TRUE),
('GI','Gibraltar',TRUE),
('GL','Groenlandia',TRUE),
('GM','Gambia',TRUE),
('GN','Guinea',TRUE),
('GP','Guadalupe',TRUE),
('GQ','Guinea Ecuatorial',TRUE),
('GR','Grecia',TRUE),
('GS','Islas Georgia del Sur y Sandwich del Sur',TRUE),
('GT','Guatemala',TRUE),
('GU','Guam',TRUE),
('GW','Guinea-Bisáu',TRUE),
('GY','Guyana',TRUE),
('HK','RAE de Hong Kong (China)',TRUE),
('HM','Islas Heard y McDonald',TRUE),
('HN','Honduras',TRUE),
('HR','Croacia',TRUE),
('HT','Haití',TRUE),
('HU','Hungría',TRUE),
('ID','Indonesia',TRUE),
('IE','Irlanda',TRUE),
('IL','Israel',TRUE),
('IM','Isla de Man',TRUE),
('IN','India',TRUE),
('IO','Territorio Británico del Océano Índico',TRUE),
('IQ','Irak',TRUE),
('IR','Irán',TRUE),
('IS','Islandia',TRUE),
('IT','Italia',TRUE),
('JE','Jersey',TRUE),
('JM','Jamaica',TRUE),
('JO','Jordania',TRUE),
('JP','Japón',TRUE),
('KE','Kenia',TRUE),
('KG','Kirguistán',TRUE),
('KH','Camboya',TRUE),
('KI','Kiribati',TRUE),
('KM','Comoras',TRUE),
('KN','San Cristóbal y Nieves',TRUE),
('KP','Corea del Norte',TRUE),
('KR','Corea del Sur',TRUE),
('KW','Kuwait',TRUE),
('KY','Islas Caimán',TRUE),
('KZ','Kazajistán',TRUE),
('LA','Laos',TRUE),
('LB','Líbano',TRUE),
('LC','Santa Lucía',TRUE),
('LI','Liechtenstein',TRUE),
('LK','Sri Lanka',TRUE),
('LR','Liberia',TRUE),
('LS','Lesoto',TRUE),
('LT','Lituania',TRUE),
('LU','Luxemburgo',TRUE),
('LV','Letonia',TRUE),
('LY','Libia',TRUE),
('MA','Marruecos',TRUE),
('MC','Mónaco',TRUE),
('MD','Moldavia',TRUE),
('ME','Montenegro',TRUE),
('MF','San Martín',TRUE),
('MG','Madagascar',TRUE),
('MH','Islas Marshall',TRUE),
('MK','Macedonia del Norte',TRUE),
('ML','Mali',TRUE),
('MM','Myanmar (Birmania)',TRUE),
('MN','Mongolia',TRUE),
('MO','RAE de Macao (China)',TRUE),
('MP','Islas Marianas del Norte',TRUE),
('MQ','Martinica',TRUE),
('MR','Mauritania',TRUE),
('MS','Montserrat',TRUE),
('MT','Malta',TRUE),
('MU','Mauricio',TRUE),
('MV','Maldivas',TRUE),
('MW','Malaui',TRUE),
('MX','México',TRUE),
('MY','Malasia',TRUE),
('MZ','Mozambique',TRUE),
('NA','Namibia',TRUE),
('NC','Nueva Caledonia',TRUE),
('NE','Níger',TRUE),
('NF','Isla Norfolk',TRUE),
('NG','Nigeria',TRUE),
('NI','Nicaragua',TRUE),
('NL','Países Bajos',TRUE),
('NO','Noruega',TRUE),
('NP','Nepal',TRUE),
('NR','Nauru',TRUE),
('NU','Niue',TRUE),
('NZ','Nueva Zelanda',TRUE),
('OM','Omán',TRUE),
('PA','Panamá',TRUE),
('PE','Perú',TRUE),
('PF','Polinesia Francesa',TRUE),
('PG','Papúa Nueva Guinea',TRUE),
('PH','Filipinas',TRUE),
('PK','Pakistán',TRUE),
('PL','Polonia',TRUE),
('PM','San Pedro y Miquelón',TRUE),
('PN','Islas Pitcairn',TRUE),
('PR','Puerto Rico',TRUE),
('PS','Territorios Palestinos',TRUE),
('PT','Portugal',TRUE),
('PW','Palaos',TRUE),
('PY','Paraguay',TRUE),
('QA','Catar',TRUE),
('RE','Reunión',TRUE),
('RO','Rumanía',TRUE),
('RS','Serbia',TRUE),
('RU','Rusia',TRUE),
('RW','Ruanda',TRUE),
('SA','Arabia Saudí',TRUE),
('SB','Islas Salomón',TRUE),
('SC','Seychelles',TRUE),
('SD','Sudán',TRUE),
('SE','Suecia',TRUE),
('SG','Singapur',TRUE),
('SH','Santa Elena',TRUE),
('SI','Eslovenia',TRUE),
('SJ','Svalbard y Jan Mayen',TRUE),
('SK','Eslovaquia',TRUE),
('SL','Sierra Leona',TRUE),
('SM','San Marino',TRUE),
('SN','Senegal',TRUE),
('SO','Somalia',TRUE),
('SR','Surinam',TRUE),
('SS','Sudán del Sur',TRUE),
('ST','Santo Tomé y Príncipe',TRUE),
('SV','El Salvador',TRUE),
('SX','Sint Maarten',TRUE),
('SY','Siria',TRUE),
('SZ','Esuatini',TRUE),
('TC','Islas Turcas y Caicos',TRUE),
('TD','Chad',TRUE),
('TF','Territorios Australes Franceses',TRUE),
('TG','Togo',TRUE),
('TH','Tailandia',TRUE),
('TJ','Tayikistán',TRUE),
('TK','Tokelau',TRUE),
('TL','Timor-Leste',TRUE),
('TM','Turkmenistán',TRUE),
('TN','Túnez',TRUE),
('TO','Tonga',TRUE),
('TR','Turquía',TRUE),
('TT','Trinidad y Tobago',TRUE),
('TV','Tuvalu',TRUE),
('TW','Taiwán',TRUE),
('TZ','Tanzania',TRUE),
('UA','Ucrania',TRUE),
('UG','Uganda',TRUE),
('UM','Islas menores alejadas de EE. UU.',TRUE),
('US','Estados Unidos',TRUE),
('UY','Uruguay',TRUE),
('UZ','Uzbekistán',TRUE),
('VA','Ciudad del Vaticano',TRUE),
('VC','San Vicente y las Granadinas',TRUE),
('VE','Venezuela',TRUE),
('VG','Islas Vírgenes Británicas',TRUE),
('VI','Islas Vírgenes de EE. UU.',TRUE),
('VN','Vietnam',TRUE),
('VU','Vanuatu',TRUE),
('WF','Wallis y Futuna',TRUE),
('WS','Samoa',TRUE),
('YE','Yemen',TRUE),
('YT','Mayotte',TRUE),
('ZA','Sudáfrica',TRUE),
('ZM','Zambia',TRUE),
('ZW','Zimbabue',TRUE);
INSERT INTO public.tipos_documento(codigo,nombre,nombre_corto,activo) VALUES
('CC','Cédula de ciudadanía','Cédula (CC)',TRUE),
('CE','Cédula de extranjería','Extranjería (CE)',TRUE),
('DNI','Documento nacional de identidad','Documento DNI',TRUE),
('ID','Identificación extranjera','Identificación ID',TRUE),
('OTRO','Otro documento','Otro documento',TRUE),
('PAS','Pasaporte','Pasaporte (PAS)',TRUE),
('PEP','Permiso especial de permanencia','Permiso PEP',TRUE),
('PPT','Permiso de protección temporal','Permiso PPT',TRUE),
('TI','Tarjeta de identidad','Tarjeta (TI)',TRUE);
COMMIT;
