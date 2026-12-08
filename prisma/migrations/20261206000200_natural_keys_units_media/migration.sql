BEGIN;

LOCK TABLE "alertas","auditoria","bajas","categorias_recursos","configuraciones","detalle_bajas","detalle_devoluciones","detalle_entregas","detalle_mantenimientos","detalle_prestamos","detalle_traslados","devoluciones","entregas","eventos_seguridad","existencias","intentos_notificacion","laboratorios","logs_tecnicos","lotes_recursos","mantenimientos","movimientos_inventario","notificaciones","novedades","operaciones_sistema","permisos","prestamos","programas_academicos","recuperaciones_contrasena","recursos","referencias_anteriores","rol_permisos","roles","sedes","sesion_contextos","sesiones","subcategorias_recursos","traslados","usuario_programas","usuario_rol_permisos","usuario_roles","usuarios","vinculaciones_usuario" IN ACCESS EXCLUSIVE MODE;

DO $$ BEGIN IF EXISTS(SELECT 1 FROM recursos) OR EXISTS(SELECT 1 FROM lotes_recursos) THEN RAISE EXCEPTION 'Esta migracion exige revisar inventario antes de transformar lotes y unidades'; END IF; END $$;

CREATE FUNCTION generar_codigo(prefijo text,secuencia regclass,ancho integer) RETURNS text LANGUAGE plpgsql VOLATILE AS $$ DECLARE n text; BEGIN n:=nextval(secuencia)::text; RETURN prefijo||lpad(n,greatest(ancho,length(n)),'0'); END $$;

DROP VIEW "vista_permisos_contexto";

DROP VIEW "vista_prestamos_detalle";

DROP VIEW "vista_auditoria_usuarios";

DROP VIEW "vista_auditoria_legible";

ALTER TABLE "alertas" DISABLE TRIGGER USER;

ALTER TABLE "auditoria" DISABLE TRIGGER USER;

ALTER TABLE "bajas" DISABLE TRIGGER USER;

ALTER TABLE "categorias_recursos" DISABLE TRIGGER USER;

ALTER TABLE "configuraciones" DISABLE TRIGGER USER;

ALTER TABLE "detalle_bajas" DISABLE TRIGGER USER;

ALTER TABLE "detalle_devoluciones" DISABLE TRIGGER USER;

ALTER TABLE "detalle_entregas" DISABLE TRIGGER USER;

ALTER TABLE "detalle_mantenimientos" DISABLE TRIGGER USER;

ALTER TABLE "detalle_prestamos" DISABLE TRIGGER USER;

ALTER TABLE "detalle_traslados" DISABLE TRIGGER USER;

ALTER TABLE "devoluciones" DISABLE TRIGGER USER;

ALTER TABLE "entregas" DISABLE TRIGGER USER;

ALTER TABLE "eventos_seguridad" DISABLE TRIGGER USER;

ALTER TABLE "existencias" DISABLE TRIGGER USER;

ALTER TABLE "intentos_notificacion" DISABLE TRIGGER USER;

ALTER TABLE "laboratorios" DISABLE TRIGGER USER;

ALTER TABLE "logs_tecnicos" DISABLE TRIGGER USER;

ALTER TABLE "lotes_recursos" DISABLE TRIGGER USER;

ALTER TABLE "mantenimientos" DISABLE TRIGGER USER;

ALTER TABLE "movimientos_inventario" DISABLE TRIGGER USER;

ALTER TABLE "notificaciones" DISABLE TRIGGER USER;

ALTER TABLE "novedades" DISABLE TRIGGER USER;

ALTER TABLE "operaciones_sistema" DISABLE TRIGGER USER;

ALTER TABLE "permisos" DISABLE TRIGGER USER;

ALTER TABLE "prestamos" DISABLE TRIGGER USER;

ALTER TABLE "programas_academicos" DISABLE TRIGGER USER;

ALTER TABLE "recuperaciones_contrasena" DISABLE TRIGGER USER;

ALTER TABLE "recursos" DISABLE TRIGGER USER;

ALTER TABLE "referencias_anteriores" DISABLE TRIGGER USER;

ALTER TABLE "rol_permisos" DISABLE TRIGGER USER;

ALTER TABLE "roles" DISABLE TRIGGER USER;

ALTER TABLE "sedes" DISABLE TRIGGER USER;

ALTER TABLE "sesion_contextos" DISABLE TRIGGER USER;

ALTER TABLE "sesiones" DISABLE TRIGGER USER;

ALTER TABLE "subcategorias_recursos" DISABLE TRIGGER USER;

ALTER TABLE "traslados" DISABLE TRIGGER USER;

ALTER TABLE "usuario_programas" DISABLE TRIGGER USER;

ALTER TABLE "usuario_rol_permisos" DISABLE TRIGGER USER;

ALTER TABLE "usuario_roles" DISABLE TRIGGER USER;

ALTER TABLE "usuarios" DISABLE TRIGGER USER;

ALTER TABLE "vinculaciones_usuario" DISABLE TRIGGER USER;

ALTER TABLE "alertas" DROP CONSTRAINT "alertas_detalle_prestamo_id_fkey";

ALTER TABLE "alertas" DROP CONSTRAINT "alertas_lote_id_fkey";

ALTER TABLE "alertas" DROP CONSTRAINT "alertas_recurso_id_fkey";

ALTER TABLE "alertas" DROP CONSTRAINT "alertas_resuelto_por_cedula_fkey";

ALTER TABLE "auditoria" DROP CONSTRAINT "auditoria_contexto_id_fkey";

ALTER TABLE "auditoria" DROP CONSTRAINT "auditoria_sesion_id_fkey";

ALTER TABLE "auditoria" DROP CONSTRAINT "auditoria_usuario_cedula_fkey";

ALTER TABLE "bajas" DROP CONSTRAINT "bajas_contexto_id_fkey";

ALTER TABLE "bajas" DROP CONSTRAINT "bajas_registrado_por_cedula_fkey";

ALTER TABLE "configuraciones" DROP CONSTRAINT "configuraciones_actualizado_por_cedula_fkey";

ALTER TABLE "detalle_bajas" DROP CONSTRAINT "detalle_bajas_baja_id_fkey";

ALTER TABLE "detalle_bajas" DROP CONSTRAINT "detalle_bajas_existencia_id_fkey";

ALTER TABLE "detalle_devoluciones" DROP CONSTRAINT "detalle_devoluciones_detalle_entrega_id_fkey";

ALTER TABLE "detalle_devoluciones" DROP CONSTRAINT "detalle_devoluciones_devolucion_id_fkey";

ALTER TABLE "detalle_entregas" DROP CONSTRAINT "detalle_entregas_detalle_prestamo_id_fkey";

ALTER TABLE "detalle_entregas" DROP CONSTRAINT "detalle_entregas_entrega_id_fkey";

ALTER TABLE "detalle_entregas" DROP CONSTRAINT "detalle_entregas_existencia_id_fkey";

ALTER TABLE "detalle_mantenimientos" DROP CONSTRAINT "detalle_mantenimientos_existencia_id_fkey";

ALTER TABLE "detalle_mantenimientos" DROP CONSTRAINT "detalle_mantenimientos_mantenimiento_id_fkey";

ALTER TABLE "detalle_prestamos" DROP CONSTRAINT "detalle_prestamos_agregado_por_cedula_fkey";

ALTER TABLE "detalle_prestamos" DROP CONSTRAINT "detalle_prestamos_prestamo_id_fkey";

ALTER TABLE "detalle_prestamos" DROP CONSTRAINT "detalle_prestamos_recurso_id_fkey";

ALTER TABLE "detalle_traslados" DROP CONSTRAINT "detalle_traslados_existencia_origen_id_fkey";

ALTER TABLE "detalle_traslados" DROP CONSTRAINT "detalle_traslados_traslado_id_fkey";

ALTER TABLE "devoluciones" DROP CONSTRAINT "devoluciones_contexto_id_fkey";

ALTER TABLE "devoluciones" DROP CONSTRAINT "devoluciones_devuelto_por_cedula_fkey";

ALTER TABLE "devoluciones" DROP CONSTRAINT "devoluciones_prestamo_id_fkey";

ALTER TABLE "devoluciones" DROP CONSTRAINT "devoluciones_recibido_por_cedula_fkey";

ALTER TABLE "entregas" DROP CONSTRAINT "entregas_contexto_id_fkey";

ALTER TABLE "entregas" DROP CONSTRAINT "entregas_entregado_por_cedula_fkey";

ALTER TABLE "entregas" DROP CONSTRAINT "entregas_prestamo_id_fkey";

ALTER TABLE "entregas" DROP CONSTRAINT "entregas_recibido_por_cedula_fkey";

ALTER TABLE "eventos_seguridad" DROP CONSTRAINT "eventos_seguridad_actor_cedula_fkey";

ALTER TABLE "eventos_seguridad" DROP CONSTRAINT "eventos_seguridad_recuperacion_id_fkey";

ALTER TABLE "eventos_seguridad" DROP CONSTRAINT "eventos_seguridad_sesion_id_fkey";

ALTER TABLE "eventos_seguridad" DROP CONSTRAINT "eventos_seguridad_usuario_cedula_fkey";

ALTER TABLE "existencias" DROP CONSTRAINT "existencia_lote_coherente";

ALTER TABLE "existencias" DROP CONSTRAINT "existencias_laboratorio_id_fkey";

ALTER TABLE "existencias" DROP CONSTRAINT "existencias_lote_id_fkey";

ALTER TABLE "existencias" DROP CONSTRAINT "existencias_recurso_id_fkey";

ALTER TABLE "intentos_notificacion" DROP CONSTRAINT "intentos_notificacion_notificacion_id_fkey";

ALTER TABLE "laboratorios" DROP CONSTRAINT "laboratorios_sede_id_fkey";

ALTER TABLE "logs_tecnicos" DROP CONSTRAINT "logs_tecnicos_contexto_id_fkey";

ALTER TABLE "logs_tecnicos" DROP CONSTRAINT "logs_tecnicos_sesion_id_fkey";

ALTER TABLE "lotes_recursos" DROP CONSTRAINT "lotes_recursos_laboratorio_ingreso_id_fkey";

ALTER TABLE "lotes_recursos" DROP CONSTRAINT "lotes_recursos_recibido_por_cedula_fkey";

ALTER TABLE "lotes_recursos" DROP CONSTRAINT "lotes_recursos_recurso_id_fkey";

ALTER TABLE "mantenimientos" DROP CONSTRAINT "mantenimientos_contexto_id_fkey";

ALTER TABLE "mantenimientos" DROP CONSTRAINT "mantenimientos_registrado_por_cedula_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_actor_cedula_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_contexto_id_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_detalle_baja_id_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_detalle_devolucion_id_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_detalle_entrega_id_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_detalle_mantenimiento_id_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_detalle_traslado_id_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_existencia_id_fkey";

ALTER TABLE "notificaciones" DROP CONSTRAINT "notificaciones_alerta_id_fkey";

ALTER TABLE "notificaciones" DROP CONSTRAINT "notificaciones_usuario_cedula_fkey";

ALTER TABLE "novedades" DROP CONSTRAINT "novedades_detalle_devolucion_id_fkey";

ALTER TABLE "novedades" DROP CONSTRAINT "novedades_detalle_prestamo_id_fkey";

ALTER TABLE "novedades" DROP CONSTRAINT "novedades_prestatario_cedula_fkey";

ALTER TABLE "novedades" DROP CONSTRAINT "novedades_reportado_por_cedula_fkey";

ALTER TABLE "prestamos" DROP CONSTRAINT "prestamos_aprobado_por_cedula_fkey";

ALTER TABLE "prestamos" DROP CONSTRAINT "prestamos_contexto_id_fkey";

ALTER TABLE "prestamos" DROP CONSTRAINT "prestamos_laboratorio_id_fkey";

ALTER TABLE "prestamos" DROP CONSTRAINT "prestamos_solicitante_cedula_fkey";

ALTER TABLE "programas_academicos" DROP CONSTRAINT "programas_academicos_sede_id_fkey";

ALTER TABLE "recuperaciones_contrasena" DROP CONSTRAINT "recuperaciones_contrasena_iniciado_por_cedula_fkey";

ALTER TABLE "recuperaciones_contrasena" DROP CONSTRAINT "recuperaciones_contrasena_usuario_cedula_fkey";

ALTER TABLE "recursos" DROP CONSTRAINT "recurso_subcategoria_coherente";

ALTER TABLE "recursos" DROP CONSTRAINT "recursos_categoria_id_fkey";

ALTER TABLE "recursos" DROP CONSTRAINT "recursos_subcategoria_id_fkey";

ALTER TABLE "rol_permisos" DROP CONSTRAINT "rol_permisos_permiso_id_fkey";

ALTER TABLE "rol_permisos" DROP CONSTRAINT "rol_permisos_rol_id_fkey";

ALTER TABLE "sesion_contextos" DROP CONSTRAINT "sesion_contextos_sesion_id_fkey";

ALTER TABLE "sesion_contextos" DROP CONSTRAINT "sesion_contextos_usuario_rol_id_fkey";

ALTER TABLE "sesiones" DROP CONSTRAINT "sesiones_usuario_cedula_fkey";

ALTER TABLE "subcategorias_recursos" DROP CONSTRAINT "subcategorias_recursos_categoria_id_fkey";

ALTER TABLE "traslados" DROP CONSTRAINT "traslados_contexto_id_fkey";

ALTER TABLE "traslados" DROP CONSTRAINT "traslados_laboratorio_destino_id_fkey";

ALTER TABLE "traslados" DROP CONSTRAINT "traslados_laboratorio_origen_id_fkey";

ALTER TABLE "traslados" DROP CONSTRAINT "traslados_recibido_por_cedula_fkey";

ALTER TABLE "traslados" DROP CONSTRAINT "traslados_solicitado_por_cedula_fkey";

ALTER TABLE "usuario_programas" DROP CONSTRAINT "usuario_programas_programa_id_fkey";

ALTER TABLE "usuario_programas" DROP CONSTRAINT "usuario_programas_usuario_cedula_fkey";

ALTER TABLE "usuario_rol_permisos" DROP CONSTRAINT "usuario_rol_permisos_otorgado_por_cedula_fkey";

ALTER TABLE "usuario_rol_permisos" DROP CONSTRAINT "usuario_rol_permisos_permiso_id_fkey";

ALTER TABLE "usuario_rol_permisos" DROP CONSTRAINT "usuario_rol_permisos_usuario_rol_id_fkey";

ALTER TABLE "usuario_roles" DROP CONSTRAINT "usuario_roles_laboratorio_id_fkey";

ALTER TABLE "usuario_roles" DROP CONSTRAINT "usuario_roles_rol_id_fkey";

ALTER TABLE "usuario_roles" DROP CONSTRAINT "usuario_roles_sede_id_fkey";

ALTER TABLE "usuario_roles" DROP CONSTRAINT "usuario_roles_usuario_cedula_fkey";

ALTER TABLE "vinculaciones_usuario" DROP CONSTRAINT "vinculaciones_usuario_sede_id_fkey";

ALTER TABLE "vinculaciones_usuario" DROP CONSTRAINT "vinculaciones_usuario_usuario_cedula_fkey";

ALTER TABLE "alertas" DROP CONSTRAINT "alerta_objetivo";

ALTER TABLE "detalle_bajas" DROP CONSTRAINT "baja_cantidad_positiva";

ALTER TABLE "detalle_devoluciones" DROP CONSTRAINT "devolucion_cantidad_positiva";

ALTER TABLE "detalle_devoluciones" DROP CONSTRAINT "devolucion_sin_uso_buen_estado";

ALTER TABLE "detalle_entregas" DROP CONSTRAINT "entrega_cantidad_positiva";

ALTER TABLE "detalle_mantenimientos" DROP CONSTRAINT "mantenimiento_cantidad_positiva";

ALTER TABLE "detalle_prestamos" DROP CONSTRAINT "solicitud_cantidad_positiva";

ALTER TABLE "detalle_traslados" DROP CONSTRAINT "traslado_cantidades";

ALTER TABLE "existencias" DROP CONSTRAINT "existencias_no_negativas";

ALTER TABLE "lotes_recursos" DROP CONSTRAINT "lote_cantidad_positiva";

ALTER TABLE "lotes_recursos" DROP CONSTRAINT "lote_fechas";

ALTER TABLE "mantenimientos" DROP CONSTRAINT "mantenimiento_fechas_costo";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimiento_cantidad";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimiento_tipo_origen";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimiento_un_origen";

ALTER TABLE "permisos" DROP CONSTRAINT "permiso_codigo_crud";

ALTER TABLE "prestamos" DROP CONSTRAINT "prestamo_fechas";

ALTER TABLE "recuperaciones_contrasena" DROP CONSTRAINT "recuperacion_asistida_actor";

ALTER TABLE "recuperaciones_contrasena" DROP CONSTRAINT "recuperacion_fechas";

ALTER TABLE "recursos" DROP CONSTRAINT "recurso_limites";

ALTER TABLE "sesion_contextos" DROP CONSTRAINT "contexto_fechas";

ALTER TABLE "sesiones" DROP CONSTRAINT "sesion_fechas";

ALTER TABLE "traslados" DROP CONSTRAINT "traslado_fechas";

ALTER TABLE "traslados" DROP CONSTRAINT "traslado_laboratorios_distintos";

ALTER TABLE "traslados" DROP CONSTRAINT "traslado_recepcion_completa";

ALTER TABLE "usuario_roles" DROP CONSTRAINT "usuario_roles_un_solo_alcance";

ALTER TABLE "usuarios" DROP CONSTRAINT "usuario_acceso_completo";

ALTER TABLE "usuarios" DROP CONSTRAINT "usuario_perfil_completo";

ALTER TABLE "usuarios" DROP CONSTRAINT "usuarios_cedula_valida";

ALTER TABLE "usuarios" DROP CONSTRAINT "usuarios_consentimiento_completo";

ALTER TABLE "usuarios" DROP CONSTRAINT "usuarios_correo_normalizado";

ALTER TABLE "usuarios" DROP CONSTRAINT "usuarios_hash_argon2id";

ALTER TABLE "vinculaciones_usuario" DROP CONSTRAINT "vinculacion_fechas";

ALTER TABLE "auditoria" DROP CONSTRAINT "auditoria_operacion_id_fkey";

ALTER TABLE "eventos_seguridad" DROP CONSTRAINT "eventos_seguridad_operacion_id_fkey";

ALTER TABLE "logs_tecnicos" DROP CONSTRAINT "logs_tecnicos_operacion_id_fkey";

ALTER TABLE "movimientos_inventario" DROP CONSTRAINT "movimientos_inventario_operacion_id_fkey";

DROP INDEX usuario_roles_asignacion_unica;

DROP INDEX IF EXISTS existencias_ubicacion_lote_unica;

CREATE TEMP TABLE mapa_sedes ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo FROM "sedes";

CREATE TEMP TABLE mapa_laboratorios ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo,sede_id sede_anterior FROM "laboratorios";

ALTER TABLE "roles" RENAME COLUMN codigo TO clave;

CREATE SEQUENCE roles_codigo_seq;

ALTER TABLE "roles" ADD COLUMN codigo varchar(40);

UPDATE "roles" SET codigo='ROL-'||lpad(id::text,greatest(3,length(id::text)),'0');

SELECT setval('roles_codigo_seq',coalesce(max(id),0)+1,false) FROM "roles";

ALTER TABLE "roles" ALTER COLUMN codigo SET DEFAULT generar_codigo('ROL-','roles_codigo_seq'::regclass,3);

CREATE TEMP TABLE mapa_roles ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo FROM "roles";

CREATE TEMP TABLE mapa_programas_academicos ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo FROM "programas_academicos";

CREATE TEMP TABLE mapa_permisos ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo FROM "permisos";

ALTER TABLE "categorias_recursos" RENAME COLUMN codigo TO tipo;

CREATE SEQUENCE categorias_recursos_codigo_seq;

ALTER TABLE "categorias_recursos" ADD COLUMN codigo varchar(40);

UPDATE "categorias_recursos" SET codigo='CAT-'||lpad(id::text,greatest(3,length(id::text)),'0');

SELECT setval('categorias_recursos_codigo_seq',coalesce(max(id),0)+1,false) FROM "categorias_recursos";

ALTER TABLE "categorias_recursos" ALTER COLUMN codigo SET DEFAULT generar_codigo('CAT-','categorias_recursos_codigo_seq'::regclass,3);

CREATE TEMP TABLE mapa_categorias_recursos ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo FROM "categorias_recursos";

CREATE SEQUENCE subcategorias_recursos_codigo_seq;

ALTER TABLE "subcategorias_recursos" ADD COLUMN codigo varchar(40);

UPDATE "subcategorias_recursos" SET codigo='SUB-'||lpad(id::text,greatest(3,length(id::text)),'0');

SELECT setval('subcategorias_recursos_codigo_seq',coalesce(max(id),0)+1,false) FROM "subcategorias_recursos";

ALTER TABLE "subcategorias_recursos" ALTER COLUMN codigo SET DEFAULT generar_codigo('SUB-','subcategorias_recursos_codigo_seq'::regclass,3);

CREATE TEMP TABLE mapa_subcategorias_recursos ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo FROM "subcategorias_recursos";

CREATE TEMP TABLE mapa_recursos ON COMMIT DROP AS SELECT id anterior,"codigo" nuevo FROM "recursos";

CREATE SEQUENCE lotes_recursos_codigo_seq;

ALTER TABLE lotes_recursos ALTER COLUMN codigo_lote SET DEFAULT generar_codigo('LOT-','lotes_recursos_codigo_seq'::regclass,6);

CREATE TEMP TABLE mapa_lotes_recursos ON COMMIT DROP AS SELECT id anterior,"codigo_lote" nuevo FROM "lotes_recursos";

CREATE TEMP TABLE mapa_configuraciones ON COMMIT DROP AS SELECT id anterior,"clave" nuevo FROM "configuraciones";

ALTER TABLE "alertas" ALTER COLUMN "lote_id" TYPE text USING "lote_id"::text;

UPDATE "alertas" x SET "lote_id"=m.nuevo FROM mapa_lotes_recursos m WHERE x."lote_id"=m.anterior::text;

ALTER TABLE "alertas" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "alertas" x SET "recurso_id"=m.nuevo FROM mapa_recursos m WHERE x."recurso_id"=m.anterior::text;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "detalle_prestamos" x SET "recurso_id"=m.nuevo FROM mapa_recursos m WHERE x."recurso_id"=m.anterior::text;

ALTER TABLE "existencias" ALTER COLUMN "lote_id" TYPE text USING "lote_id"::text;

UPDATE "existencias" x SET "lote_id"=m.nuevo FROM mapa_lotes_recursos m WHERE x."lote_id"=m.anterior::text;

ALTER TABLE "existencias" ADD COLUMN "laboratorio_sede_codigo" text;

UPDATE "existencias" x SET "laboratorio_sede_codigo"=s.nuevo FROM mapa_laboratorios l JOIN mapa_sedes s ON s.anterior=l.sede_anterior WHERE x."laboratorio_id"=l.anterior;

ALTER TABLE "existencias" ALTER COLUMN "laboratorio_id" TYPE text USING "laboratorio_id"::text;

UPDATE "existencias" x SET "laboratorio_id"=m.nuevo FROM mapa_laboratorios m WHERE x."laboratorio_id"=m.anterior::text;

ALTER TABLE "existencias" ALTER COLUMN "lote_id" TYPE text USING "lote_id"::text;

UPDATE "existencias" x SET "lote_id"=m.nuevo FROM mapa_lotes_recursos m WHERE x."lote_id"=m.anterior::text;

ALTER TABLE "existencias" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "existencias" x SET "recurso_id"=m.nuevo FROM mapa_recursos m WHERE x."recurso_id"=m.anterior::text;

ALTER TABLE "laboratorios" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "laboratorios" x SET "sede_id"=m.nuevo FROM mapa_sedes m WHERE x."sede_id"=m.anterior::text;

ALTER TABLE "lotes_recursos" ADD COLUMN "laboratorio_ingreso_sede_codigo" text;

UPDATE "lotes_recursos" x SET "laboratorio_ingreso_sede_codigo"=s.nuevo FROM mapa_laboratorios l JOIN mapa_sedes s ON s.anterior=l.sede_anterior WHERE x."laboratorio_ingreso_id"=l.anterior;

ALTER TABLE "lotes_recursos" ALTER COLUMN "laboratorio_ingreso_id" TYPE text USING "laboratorio_ingreso_id"::text;

UPDATE "lotes_recursos" x SET "laboratorio_ingreso_id"=m.nuevo FROM mapa_laboratorios m WHERE x."laboratorio_ingreso_id"=m.anterior::text;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "lotes_recursos" x SET "recurso_id"=m.nuevo FROM mapa_recursos m WHERE x."recurso_id"=m.anterior::text;

ALTER TABLE "prestamos" ADD COLUMN "laboratorio_sede_codigo" text;

UPDATE "prestamos" x SET "laboratorio_sede_codigo"=s.nuevo FROM mapa_laboratorios l JOIN mapa_sedes s ON s.anterior=l.sede_anterior WHERE x."laboratorio_id"=l.anterior;

ALTER TABLE "prestamos" ALTER COLUMN "laboratorio_id" TYPE text USING "laboratorio_id"::text;

UPDATE "prestamos" x SET "laboratorio_id"=m.nuevo FROM mapa_laboratorios m WHERE x."laboratorio_id"=m.anterior::text;

ALTER TABLE "programas_academicos" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "programas_academicos" x SET "sede_id"=m.nuevo FROM mapa_sedes m WHERE x."sede_id"=m.anterior::text;

ALTER TABLE "recursos" ALTER COLUMN "subcategoria_id" TYPE text USING "subcategoria_id"::text;

UPDATE "recursos" x SET "subcategoria_id"=m.nuevo FROM mapa_subcategorias_recursos m WHERE x."subcategoria_id"=m.anterior::text;

ALTER TABLE "recursos" ALTER COLUMN "categoria_id" TYPE text USING "categoria_id"::text;

UPDATE "recursos" x SET "categoria_id"=m.nuevo FROM mapa_categorias_recursos m WHERE x."categoria_id"=m.anterior::text;

ALTER TABLE "recursos" ALTER COLUMN "subcategoria_id" TYPE text USING "subcategoria_id"::text;

UPDATE "recursos" x SET "subcategoria_id"=m.nuevo FROM mapa_subcategorias_recursos m WHERE x."subcategoria_id"=m.anterior::text;

ALTER TABLE "rol_permisos" ALTER COLUMN "permiso_id" TYPE text USING "permiso_id"::text;

UPDATE "rol_permisos" x SET "permiso_id"=m.nuevo FROM mapa_permisos m WHERE x."permiso_id"=m.anterior::text;

ALTER TABLE "rol_permisos" ALTER COLUMN "rol_id" TYPE text USING "rol_id"::text;

UPDATE "rol_permisos" x SET "rol_id"=m.nuevo FROM mapa_roles m WHERE x."rol_id"=m.anterior::text;

ALTER TABLE "subcategorias_recursos" ALTER COLUMN "categoria_id" TYPE text USING "categoria_id"::text;

UPDATE "subcategorias_recursos" x SET "categoria_id"=m.nuevo FROM mapa_categorias_recursos m WHERE x."categoria_id"=m.anterior::text;

ALTER TABLE "traslados" ADD COLUMN "laboratorio_destino_sede_codigo" text;

UPDATE "traslados" x SET "laboratorio_destino_sede_codigo"=s.nuevo FROM mapa_laboratorios l JOIN mapa_sedes s ON s.anterior=l.sede_anterior WHERE x."laboratorio_destino_id"=l.anterior;

ALTER TABLE "traslados" ALTER COLUMN "laboratorio_destino_id" TYPE text USING "laboratorio_destino_id"::text;

UPDATE "traslados" x SET "laboratorio_destino_id"=m.nuevo FROM mapa_laboratorios m WHERE x."laboratorio_destino_id"=m.anterior::text;

ALTER TABLE "traslados" ADD COLUMN "laboratorio_origen_sede_codigo" text;

UPDATE "traslados" x SET "laboratorio_origen_sede_codigo"=s.nuevo FROM mapa_laboratorios l JOIN mapa_sedes s ON s.anterior=l.sede_anterior WHERE x."laboratorio_origen_id"=l.anterior;

ALTER TABLE "traslados" ALTER COLUMN "laboratorio_origen_id" TYPE text USING "laboratorio_origen_id"::text;

UPDATE "traslados" x SET "laboratorio_origen_id"=m.nuevo FROM mapa_laboratorios m WHERE x."laboratorio_origen_id"=m.anterior::text;

ALTER TABLE "usuario_programas" ALTER COLUMN "programa_id" TYPE text USING "programa_id"::text;

UPDATE "usuario_programas" x SET "programa_id"=m.nuevo FROM mapa_programas_academicos m WHERE x."programa_id"=m.anterior::text;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "permiso_id" TYPE text USING "permiso_id"::text;

UPDATE "usuario_rol_permisos" x SET "permiso_id"=m.nuevo FROM mapa_permisos m WHERE x."permiso_id"=m.anterior::text;

ALTER TABLE "usuario_roles" ADD COLUMN "laboratorio_sede_codigo" text;

UPDATE "usuario_roles" x SET "laboratorio_sede_codigo"=s.nuevo FROM mapa_laboratorios l JOIN mapa_sedes s ON s.anterior=l.sede_anterior WHERE x."laboratorio_id"=l.anterior;

ALTER TABLE "usuario_roles" ALTER COLUMN "laboratorio_id" TYPE text USING "laboratorio_id"::text;

UPDATE "usuario_roles" x SET "laboratorio_id"=m.nuevo FROM mapa_laboratorios m WHERE x."laboratorio_id"=m.anterior::text;

ALTER TABLE "usuario_roles" ALTER COLUMN "rol_id" TYPE text USING "rol_id"::text;

UPDATE "usuario_roles" x SET "rol_id"=m.nuevo FROM mapa_roles m WHERE x."rol_id"=m.anterior::text;

ALTER TABLE "usuario_roles" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "usuario_roles" x SET "sede_id"=m.nuevo FROM mapa_sedes m WHERE x."sede_id"=m.anterior::text;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "vinculaciones_usuario" x SET "sede_id"=m.nuevo FROM mapa_sedes m WHERE x."sede_id"=m.anterior::text;

ALTER TABLE usuarios ADD COLUMN pais_documento varchar(2) NOT NULL DEFAULT 'CO', ADD COLUMN tipo_documento varchar(20) NOT NULL DEFAULT 'CC';

ALTER TABLE "alertas" ADD COLUMN "resuelto_por_pais" varchar(2);

UPDATE "alertas" SET "resuelto_por_pais"='CO' WHERE "resuelto_por_cedula" IS NOT NULL;

ALTER TABLE "alertas" ADD COLUMN "resuelto_por_tipo_documento" varchar(20);

UPDATE "alertas" SET "resuelto_por_tipo_documento"='CC' WHERE "resuelto_por_cedula" IS NOT NULL;

ALTER TABLE "auditoria" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "auditoria" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "auditoria" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "auditoria" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "bajas" ADD COLUMN "registrado_por_pais" varchar(2);

UPDATE "bajas" SET "registrado_por_pais"='CO' WHERE "registrado_por_cedula" IS NOT NULL;

ALTER TABLE "bajas" ALTER COLUMN "registrado_por_pais" SET NOT NULL;

ALTER TABLE "bajas" ALTER COLUMN "registrado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "bajas" ADD COLUMN "registrado_por_tipo_documento" varchar(20);

UPDATE "bajas" SET "registrado_por_tipo_documento"='CC' WHERE "registrado_por_cedula" IS NOT NULL;

ALTER TABLE "bajas" ALTER COLUMN "registrado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "bajas" ALTER COLUMN "registrado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "configuraciones" ADD COLUMN "actualizado_por_pais" varchar(2);

UPDATE "configuraciones" SET "actualizado_por_pais"='CO' WHERE "actualizado_por_cedula" IS NOT NULL;

ALTER TABLE "configuraciones" ALTER COLUMN "actualizado_por_pais" SET NOT NULL;

ALTER TABLE "configuraciones" ALTER COLUMN "actualizado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "configuraciones" ADD COLUMN "actualizado_por_tipo_documento" varchar(20);

UPDATE "configuraciones" SET "actualizado_por_tipo_documento"='CC' WHERE "actualizado_por_cedula" IS NOT NULL;

ALTER TABLE "configuraciones" ALTER COLUMN "actualizado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "configuraciones" ALTER COLUMN "actualizado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "detalle_prestamos" ADD COLUMN "agregado_por_pais" varchar(2);

UPDATE "detalle_prestamos" SET "agregado_por_pais"='CO' WHERE "agregado_por_cedula" IS NOT NULL;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "agregado_por_pais" SET NOT NULL;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "agregado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "detalle_prestamos" ADD COLUMN "agregado_por_tipo_documento" varchar(20);

UPDATE "detalle_prestamos" SET "agregado_por_tipo_documento"='CC' WHERE "agregado_por_cedula" IS NOT NULL;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "agregado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "agregado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "devoluciones" ADD COLUMN "devuelto_por_pais" varchar(2);

UPDATE "devoluciones" SET "devuelto_por_pais"='CO' WHERE "devuelto_por_cedula" IS NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "devuelto_por_pais" SET NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "devuelto_por_pais" SET DEFAULT 'CO';

ALTER TABLE "devoluciones" ADD COLUMN "devuelto_por_tipo_documento" varchar(20);

UPDATE "devoluciones" SET "devuelto_por_tipo_documento"='CC' WHERE "devuelto_por_cedula" IS NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "devuelto_por_tipo_documento" SET NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "devuelto_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "devoluciones" ADD COLUMN "recibido_por_pais" varchar(2);

UPDATE "devoluciones" SET "recibido_por_pais"='CO' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "recibido_por_pais" SET NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "recibido_por_pais" SET DEFAULT 'CO';

ALTER TABLE "devoluciones" ADD COLUMN "recibido_por_tipo_documento" varchar(20);

UPDATE "devoluciones" SET "recibido_por_tipo_documento"='CC' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "recibido_por_tipo_documento" SET NOT NULL;

ALTER TABLE "devoluciones" ALTER COLUMN "recibido_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "entregas" ADD COLUMN "entregado_por_pais" varchar(2);

UPDATE "entregas" SET "entregado_por_pais"='CO' WHERE "entregado_por_cedula" IS NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "entregado_por_pais" SET NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "entregado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "entregas" ADD COLUMN "entregado_por_tipo_documento" varchar(20);

UPDATE "entregas" SET "entregado_por_tipo_documento"='CC' WHERE "entregado_por_cedula" IS NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "entregado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "entregado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "entregas" ADD COLUMN "recibido_por_pais" varchar(2);

UPDATE "entregas" SET "recibido_por_pais"='CO' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "recibido_por_pais" SET NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "recibido_por_pais" SET DEFAULT 'CO';

ALTER TABLE "entregas" ADD COLUMN "recibido_por_tipo_documento" varchar(20);

UPDATE "entregas" SET "recibido_por_tipo_documento"='CC' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "recibido_por_tipo_documento" SET NOT NULL;

ALTER TABLE "entregas" ALTER COLUMN "recibido_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "eventos_seguridad" ADD COLUMN "actor_pais" varchar(2);

UPDATE "eventos_seguridad" SET "actor_pais"='CO' WHERE "actor_cedula" IS NOT NULL;

ALTER TABLE "eventos_seguridad" ADD COLUMN "actor_tipo_documento" varchar(20);

UPDATE "eventos_seguridad" SET "actor_tipo_documento"='CC' WHERE "actor_cedula" IS NOT NULL;

ALTER TABLE "eventos_seguridad" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "eventos_seguridad" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "usuario_pais" SET NOT NULL;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "usuario_pais" SET DEFAULT 'CO';

ALTER TABLE "eventos_seguridad" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "eventos_seguridad" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "usuario_tipo_documento" SET NOT NULL;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "usuario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "lotes_recursos" ADD COLUMN "recibido_por_pais" varchar(2);

UPDATE "lotes_recursos" SET "recibido_por_pais"='CO' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recibido_por_pais" SET NOT NULL;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recibido_por_pais" SET DEFAULT 'CO';

ALTER TABLE "lotes_recursos" ADD COLUMN "recibido_por_tipo_documento" varchar(20);

UPDATE "lotes_recursos" SET "recibido_por_tipo_documento"='CC' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recibido_por_tipo_documento" SET NOT NULL;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recibido_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "mantenimientos" ADD COLUMN "registrado_por_pais" varchar(2);

UPDATE "mantenimientos" SET "registrado_por_pais"='CO' WHERE "registrado_por_cedula" IS NOT NULL;

ALTER TABLE "mantenimientos" ALTER COLUMN "registrado_por_pais" SET NOT NULL;

ALTER TABLE "mantenimientos" ALTER COLUMN "registrado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "mantenimientos" ADD COLUMN "registrado_por_tipo_documento" varchar(20);

UPDATE "mantenimientos" SET "registrado_por_tipo_documento"='CC' WHERE "registrado_por_cedula" IS NOT NULL;

ALTER TABLE "mantenimientos" ALTER COLUMN "registrado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "mantenimientos" ALTER COLUMN "registrado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "movimientos_inventario" ADD COLUMN "actor_pais" varchar(2);

UPDATE "movimientos_inventario" SET "actor_pais"='CO' WHERE "actor_cedula" IS NOT NULL;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "actor_pais" SET NOT NULL;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "actor_pais" SET DEFAULT 'CO';

ALTER TABLE "movimientos_inventario" ADD COLUMN "actor_tipo_documento" varchar(20);

UPDATE "movimientos_inventario" SET "actor_tipo_documento"='CC' WHERE "actor_cedula" IS NOT NULL;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "actor_tipo_documento" SET NOT NULL;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "actor_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "notificaciones" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "notificaciones" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "notificaciones" ALTER COLUMN "usuario_pais" SET NOT NULL;

ALTER TABLE "notificaciones" ALTER COLUMN "usuario_pais" SET DEFAULT 'CO';

ALTER TABLE "notificaciones" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "notificaciones" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "notificaciones" ALTER COLUMN "usuario_tipo_documento" SET NOT NULL;

ALTER TABLE "notificaciones" ALTER COLUMN "usuario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "novedades" ADD COLUMN "prestatario_pais" varchar(2);

UPDATE "novedades" SET "prestatario_pais"='CO' WHERE "prestatario_cedula" IS NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "prestatario_pais" SET NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "prestatario_pais" SET DEFAULT 'CO';

ALTER TABLE "novedades" ADD COLUMN "prestatario_tipo_documento" varchar(20);

UPDATE "novedades" SET "prestatario_tipo_documento"='CC' WHERE "prestatario_cedula" IS NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "prestatario_tipo_documento" SET NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "prestatario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "novedades" ADD COLUMN "reportado_por_pais" varchar(2);

UPDATE "novedades" SET "reportado_por_pais"='CO' WHERE "reportado_por_cedula" IS NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "reportado_por_pais" SET NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "reportado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "novedades" ADD COLUMN "reportado_por_tipo_documento" varchar(20);

UPDATE "novedades" SET "reportado_por_tipo_documento"='CC' WHERE "reportado_por_cedula" IS NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "reportado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "novedades" ALTER COLUMN "reportado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "prestamos" ADD COLUMN "aprobado_por_pais" varchar(2);

UPDATE "prestamos" SET "aprobado_por_pais"='CO' WHERE "aprobado_por_cedula" IS NOT NULL;

ALTER TABLE "prestamos" ADD COLUMN "aprobado_por_tipo_documento" varchar(20);

UPDATE "prestamos" SET "aprobado_por_tipo_documento"='CC' WHERE "aprobado_por_cedula" IS NOT NULL;

ALTER TABLE "prestamos" ADD COLUMN "solicitante_pais" varchar(2);

UPDATE "prestamos" SET "solicitante_pais"='CO' WHERE "solicitante_cedula" IS NOT NULL;

ALTER TABLE "prestamos" ALTER COLUMN "solicitante_pais" SET NOT NULL;

ALTER TABLE "prestamos" ALTER COLUMN "solicitante_pais" SET DEFAULT 'CO';

ALTER TABLE "prestamos" ADD COLUMN "solicitante_tipo_documento" varchar(20);

UPDATE "prestamos" SET "solicitante_tipo_documento"='CC' WHERE "solicitante_cedula" IS NOT NULL;

ALTER TABLE "prestamos" ALTER COLUMN "solicitante_tipo_documento" SET NOT NULL;

ALTER TABLE "prestamos" ALTER COLUMN "solicitante_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "recuperaciones_contrasena" ADD COLUMN "iniciado_por_pais" varchar(2);

UPDATE "recuperaciones_contrasena" SET "iniciado_por_pais"='CO' WHERE "iniciado_por_cedula" IS NOT NULL;

ALTER TABLE "recuperaciones_contrasena" ADD COLUMN "iniciado_por_tipo_documento" varchar(20);

UPDATE "recuperaciones_contrasena" SET "iniciado_por_tipo_documento"='CC' WHERE "iniciado_por_cedula" IS NOT NULL;

ALTER TABLE "recuperaciones_contrasena" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "recuperaciones_contrasena" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "usuario_pais" SET NOT NULL;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "usuario_pais" SET DEFAULT 'CO';

ALTER TABLE "recuperaciones_contrasena" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "recuperaciones_contrasena" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "usuario_tipo_documento" SET NOT NULL;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN "usuario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "sesiones" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "sesiones" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "sesiones" ALTER COLUMN "usuario_pais" SET NOT NULL;

ALTER TABLE "sesiones" ALTER COLUMN "usuario_pais" SET DEFAULT 'CO';

ALTER TABLE "sesiones" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "sesiones" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "sesiones" ALTER COLUMN "usuario_tipo_documento" SET NOT NULL;

ALTER TABLE "sesiones" ALTER COLUMN "usuario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "traslados" ADD COLUMN "recibido_por_pais" varchar(2);

UPDATE "traslados" SET "recibido_por_pais"='CO' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "traslados" ADD COLUMN "recibido_por_tipo_documento" varchar(20);

UPDATE "traslados" SET "recibido_por_tipo_documento"='CC' WHERE "recibido_por_cedula" IS NOT NULL;

ALTER TABLE "traslados" ADD COLUMN "solicitado_por_pais" varchar(2);

UPDATE "traslados" SET "solicitado_por_pais"='CO' WHERE "solicitado_por_cedula" IS NOT NULL;

ALTER TABLE "traslados" ALTER COLUMN "solicitado_por_pais" SET NOT NULL;

ALTER TABLE "traslados" ALTER COLUMN "solicitado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "traslados" ADD COLUMN "solicitado_por_tipo_documento" varchar(20);

UPDATE "traslados" SET "solicitado_por_tipo_documento"='CC' WHERE "solicitado_por_cedula" IS NOT NULL;

ALTER TABLE "traslados" ALTER COLUMN "solicitado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "traslados" ALTER COLUMN "solicitado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "usuario_programas" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "usuario_programas" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "usuario_programas" ALTER COLUMN "usuario_pais" SET NOT NULL;

ALTER TABLE "usuario_programas" ALTER COLUMN "usuario_pais" SET DEFAULT 'CO';

ALTER TABLE "usuario_programas" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "usuario_programas" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "usuario_programas" ALTER COLUMN "usuario_tipo_documento" SET NOT NULL;

ALTER TABLE "usuario_programas" ALTER COLUMN "usuario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "usuario_rol_permisos" ADD COLUMN "otorgado_por_pais" varchar(2);

UPDATE "usuario_rol_permisos" SET "otorgado_por_pais"='CO' WHERE "otorgado_por_cedula" IS NOT NULL;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "otorgado_por_pais" SET NOT NULL;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "otorgado_por_pais" SET DEFAULT 'CO';

ALTER TABLE "usuario_rol_permisos" ADD COLUMN "otorgado_por_tipo_documento" varchar(20);

UPDATE "usuario_rol_permisos" SET "otorgado_por_tipo_documento"='CC' WHERE "otorgado_por_cedula" IS NOT NULL;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "otorgado_por_tipo_documento" SET NOT NULL;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "otorgado_por_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "usuario_roles" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "usuario_roles" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "usuario_roles" ALTER COLUMN "usuario_pais" SET NOT NULL;

ALTER TABLE "usuario_roles" ALTER COLUMN "usuario_pais" SET DEFAULT 'CO';

ALTER TABLE "usuario_roles" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "usuario_roles" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "usuario_roles" ALTER COLUMN "usuario_tipo_documento" SET NOT NULL;

ALTER TABLE "usuario_roles" ALTER COLUMN "usuario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "vinculaciones_usuario" ADD COLUMN "usuario_pais" varchar(2);

UPDATE "vinculaciones_usuario" SET "usuario_pais"='CO' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "usuario_pais" SET NOT NULL;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "usuario_pais" SET DEFAULT 'CO';

ALTER TABLE "vinculaciones_usuario" ADD COLUMN "usuario_tipo_documento" varchar(20);

UPDATE "vinculaciones_usuario" SET "usuario_tipo_documento"='CC' WHERE "usuario_cedula" IS NOT NULL;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "usuario_tipo_documento" SET NOT NULL;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "usuario_tipo_documento" SET DEFAULT 'CC';

ALTER TABLE "sedes" DROP COLUMN id CASCADE;

ALTER TABLE "sedes" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "laboratorios" DROP COLUMN id CASCADE;

ALTER TABLE "laboratorios" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "roles" DROP COLUMN id CASCADE;

ALTER TABLE "roles" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "programas_academicos" DROP COLUMN id CASCADE;

ALTER TABLE "programas_academicos" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "permisos" DROP COLUMN id CASCADE;

ALTER TABLE "permisos" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "categorias_recursos" DROP COLUMN id CASCADE;

ALTER TABLE "categorias_recursos" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "subcategorias_recursos" DROP COLUMN id CASCADE;

ALTER TABLE "subcategorias_recursos" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "recursos" DROP COLUMN id CASCADE;

ALTER TABLE "recursos" ALTER COLUMN "codigo" SET NOT NULL;

ALTER TABLE "lotes_recursos" DROP COLUMN id CASCADE;

ALTER TABLE "lotes_recursos" ALTER COLUMN "codigo_lote" SET NOT NULL;

ALTER TABLE "configuraciones" DROP COLUMN id CASCADE;

ALTER TABLE "configuraciones" ALTER COLUMN "clave" SET NOT NULL;

ALTER TABLE "alertas" RENAME COLUMN "recurso_id" TO "recurso_codigo";

ALTER TABLE "alertas" RENAME COLUMN "lote_id" TO "lote_codigo";

ALTER TABLE "alertas" RENAME COLUMN "resuelto_por_cedula" TO "resuelto_por_documento";

ALTER TABLE "auditoria" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "bajas" RENAME COLUMN "registrado_por_cedula" TO "registrado_por_documento";

ALTER TABLE "configuraciones" RENAME COLUMN "actualizado_por_cedula" TO "actualizado_por_documento";

ALTER TABLE "detalle_prestamos" RENAME COLUMN "recurso_id" TO "recurso_codigo";

ALTER TABLE "detalle_prestamos" RENAME COLUMN "agregado_por_cedula" TO "agregado_por_documento";

ALTER TABLE "devoluciones" RENAME COLUMN "devuelto_por_cedula" TO "devuelto_por_documento";

ALTER TABLE "devoluciones" RENAME COLUMN "recibido_por_cedula" TO "recibido_por_documento";

ALTER TABLE "entregas" RENAME COLUMN "recibido_por_cedula" TO "recibido_por_documento";

ALTER TABLE "entregas" RENAME COLUMN "entregado_por_cedula" TO "entregado_por_documento";

ALTER TABLE "eventos_seguridad" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "eventos_seguridad" RENAME COLUMN "actor_cedula" TO "actor_documento";

ALTER TABLE "existencias" RENAME COLUMN "recurso_id" TO "recurso_codigo";

ALTER TABLE "existencias" RENAME COLUMN "lote_id" TO "lote_codigo";

ALTER TABLE "existencias" RENAME COLUMN "laboratorio_id" TO "laboratorio_codigo";

ALTER TABLE "laboratorios" RENAME COLUMN "sede_id" TO "sede_codigo";

ALTER TABLE "lotes_recursos" RENAME COLUMN "recurso_id" TO "recurso_codigo";

ALTER TABLE "lotes_recursos" RENAME COLUMN "laboratorio_ingreso_id" TO "laboratorio_ingreso_codigo";

ALTER TABLE "lotes_recursos" RENAME COLUMN "recibido_por_cedula" TO "recibido_por_documento";

ALTER TABLE "mantenimientos" RENAME COLUMN "registrado_por_cedula" TO "registrado_por_documento";

ALTER TABLE "movimientos_inventario" RENAME COLUMN "actor_cedula" TO "actor_documento";

ALTER TABLE "notificaciones" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "novedades" RENAME COLUMN "prestatario_cedula" TO "prestatario_documento";

ALTER TABLE "novedades" RENAME COLUMN "reportado_por_cedula" TO "reportado_por_documento";

ALTER TABLE "prestamos" RENAME COLUMN "laboratorio_id" TO "laboratorio_codigo";

ALTER TABLE "prestamos" RENAME COLUMN "solicitante_cedula" TO "solicitante_documento";

ALTER TABLE "prestamos" RENAME COLUMN "aprobado_por_cedula" TO "aprobado_por_documento";

ALTER TABLE "programas_academicos" RENAME COLUMN "sede_id" TO "sede_codigo";

ALTER TABLE "recuperaciones_contrasena" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "recuperaciones_contrasena" RENAME COLUMN "iniciado_por_cedula" TO "iniciado_por_documento";

ALTER TABLE "recursos" RENAME COLUMN "categoria_id" TO "categoria_codigo";

ALTER TABLE "recursos" RENAME COLUMN "subcategoria_id" TO "subcategoria_codigo";

ALTER TABLE "rol_permisos" RENAME COLUMN "rol_id" TO "rol_codigo";

ALTER TABLE "rol_permisos" RENAME COLUMN "permiso_id" TO "permiso_codigo";

ALTER TABLE "sesiones" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "subcategorias_recursos" RENAME COLUMN "categoria_id" TO "categoria_codigo";

ALTER TABLE "traslados" RENAME COLUMN "laboratorio_origen_id" TO "laboratorio_origen_codigo";

ALTER TABLE "traslados" RENAME COLUMN "laboratorio_destino_id" TO "laboratorio_destino_codigo";

ALTER TABLE "traslados" RENAME COLUMN "recibido_por_cedula" TO "recibido_por_documento";

ALTER TABLE "traslados" RENAME COLUMN "solicitado_por_cedula" TO "solicitado_por_documento";

ALTER TABLE "usuario_programas" RENAME COLUMN "programa_id" TO "programa_codigo";

ALTER TABLE "usuario_programas" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "usuario_rol_permisos" RENAME COLUMN "permiso_id" TO "permiso_codigo";

ALTER TABLE "usuario_rol_permisos" RENAME COLUMN "otorgado_por_cedula" TO "otorgado_por_documento";

ALTER TABLE "usuario_roles" RENAME COLUMN "sede_id" TO "sede_codigo";

ALTER TABLE "usuario_roles" RENAME COLUMN "rol_id" TO "rol_codigo";

ALTER TABLE "usuario_roles" RENAME COLUMN "laboratorio_id" TO "laboratorio_codigo";

ALTER TABLE "usuario_roles" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "usuarios" RENAME COLUMN "cedula" TO "numero_documento";

ALTER TABLE "vinculaciones_usuario" RENAME COLUMN "sede_id" TO "sede_codigo";

ALTER TABLE "vinculaciones_usuario" RENAME COLUMN "usuario_cedula" TO "usuario_documento";

ALTER TABLE "sedes" ADD CONSTRAINT "sedes_pkey" PRIMARY KEY(codigo);

ALTER TABLE "laboratorios" ADD CONSTRAINT "laboratorios_pkey" PRIMARY KEY(sede_codigo,codigo);

ALTER TABLE "roles" ADD CONSTRAINT "roles_pkey" PRIMARY KEY(codigo);

ALTER TABLE "programas_academicos" ADD CONSTRAINT "programas_academicos_pkey" PRIMARY KEY(codigo);

ALTER TABLE "permisos" ADD CONSTRAINT "permisos_pkey" PRIMARY KEY(codigo);

ALTER TABLE "categorias_recursos" ADD CONSTRAINT "categorias_recursos_pkey" PRIMARY KEY(codigo);

ALTER TABLE "subcategorias_recursos" ADD CONSTRAINT "subcategorias_recursos_pkey" PRIMARY KEY(codigo);

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_pkey" PRIMARY KEY(codigo);

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_pkey" PRIMARY KEY(codigo_lote);

ALTER TABLE "configuraciones" ADD CONSTRAINT "configuraciones_pkey" PRIMARY KEY(clave);

ALTER TABLE usuarios DROP CONSTRAINT usuarios_pkey;

ALTER TABLE usuarios ADD CONSTRAINT usuarios_pkey PRIMARY KEY(pais_documento,tipo_documento,numero_documento);

DROP INDEX IF EXISTS usuario_programas_usuario_cedula_programa_id_key;

ALTER TABLE rol_permisos DROP COLUMN id CASCADE;

ALTER TABLE rol_permisos ADD CONSTRAINT rol_permisos_pkey PRIMARY KEY(rol_codigo,permiso_codigo);

ALTER TABLE usuario_rol_permisos DROP COLUMN id CASCADE;

ALTER TABLE usuario_rol_permisos ADD CONSTRAINT usuario_rol_permisos_pkey PRIMARY KEY(usuario_rol_id,permiso_codigo);

ALTER TABLE usuario_programas DROP COLUMN id CASCADE;

ALTER TABLE usuario_programas ADD CONSTRAINT usuario_programas_pkey PRIMARY KEY(usuario_pais,usuario_tipo_documento,usuario_documento,programa_codigo);

ALTER TABLE referencias_anteriores DROP COLUMN id CASCADE;

ALTER TABLE referencias_anteriores ADD CONSTRAINT referencias_anteriores_pkey PRIMARY KEY(entidad,referencia_anterior);

ALTER TABLE lotes_recursos DROP COLUMN ingreso,DROP COLUMN cantidad_ingreso,DROP COLUMN recibido_por_documento,DROP COLUMN recibido_por_pais,DROP COLUMN recibido_por_tipo_documento,DROP COLUMN laboratorio_ingreso_codigo,DROP COLUMN laboratorio_ingreso_sede_codigo;

ALTER TABLE lotes_recursos ADD COLUMN codigo_fabricante varchar(120);

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_detalle_prestamo_id_fkey" FOREIGN KEY(detalle_prestamo_id) REFERENCES "detalle_prestamos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_lote_id_fkey" FOREIGN KEY(lote_codigo) REFERENCES "lotes_recursos"(codigo_lote) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_recurso_id_fkey" FOREIGN KEY(recurso_codigo) REFERENCES "recursos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_resuelto_por_cedula_fkey" FOREIGN KEY(resuelto_por_pais,resuelto_por_tipo_documento,resuelto_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_sesion_id_fkey" FOREIGN KEY(sesion_id) REFERENCES "sesiones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_registrado_por_cedula_fkey" FOREIGN KEY(registrado_por_pais,registrado_por_tipo_documento,registrado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "configuraciones" ADD CONSTRAINT "configuraciones_actualizado_por_cedula_fkey" FOREIGN KEY(actualizado_por_pais,actualizado_por_tipo_documento,actualizado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_baja_id_fkey" FOREIGN KEY(baja_id) REFERENCES "bajas"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_existencia_id_fkey" FOREIGN KEY(existencia_id) REFERENCES "existencias"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_detalle_entrega_id_fkey" FOREIGN KEY(detalle_entrega_id) REFERENCES "detalle_entregas"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_devolucion_id_fkey" FOREIGN KEY(devolucion_id) REFERENCES "devoluciones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_detalle_prestamo_id_fkey" FOREIGN KEY(detalle_prestamo_id) REFERENCES "detalle_prestamos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_entrega_id_fkey" FOREIGN KEY(entrega_id) REFERENCES "entregas"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_existencia_id_fkey" FOREIGN KEY(existencia_id) REFERENCES "existencias"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_existencia_id_fkey" FOREIGN KEY(existencia_id) REFERENCES "existencias"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_mantenimiento_id_fkey" FOREIGN KEY(mantenimiento_id) REFERENCES "mantenimientos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_agregado_por_cedula_fkey" FOREIGN KEY(agregado_por_pais,agregado_por_tipo_documento,agregado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_prestamo_id_fkey" FOREIGN KEY(prestamo_id) REFERENCES "prestamos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_recurso_id_fkey" FOREIGN KEY(recurso_codigo) REFERENCES "recursos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_existencia_origen_id_fkey" FOREIGN KEY(existencia_origen_id) REFERENCES "existencias"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_traslado_id_fkey" FOREIGN KEY(traslado_id) REFERENCES "traslados"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_devuelto_por_cedula_fkey" FOREIGN KEY(devuelto_por_pais,devuelto_por_tipo_documento,devuelto_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_prestamo_id_fkey" FOREIGN KEY(prestamo_id) REFERENCES "prestamos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_recibido_por_cedula_fkey" FOREIGN KEY(recibido_por_pais,recibido_por_tipo_documento,recibido_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_entregado_por_cedula_fkey" FOREIGN KEY(entregado_por_pais,entregado_por_tipo_documento,entregado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_prestamo_id_fkey" FOREIGN KEY(prestamo_id) REFERENCES "prestamos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_recibido_por_cedula_fkey" FOREIGN KEY(recibido_por_pais,recibido_por_tipo_documento,recibido_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_actor_cedula_fkey" FOREIGN KEY(actor_pais,actor_tipo_documento,actor_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_recuperacion_id_fkey" FOREIGN KEY(recuperacion_id) REFERENCES "recuperaciones_contrasena"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_sesion_id_fkey" FOREIGN KEY(sesion_id) REFERENCES "sesiones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE UNIQUE INDEX IF NOT EXISTS lotes_recursos_codigo_lote_recurso_codigo_natural_key ON "lotes_recursos"(codigo_lote,recurso_codigo);

ALTER TABLE "existencias" ADD CONSTRAINT "existencia_lote_coherente" FOREIGN KEY(lote_codigo,recurso_codigo) REFERENCES "lotes_recursos"(codigo_lote,recurso_codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_laboratorio_id_fkey" FOREIGN KEY(laboratorio_sede_codigo,laboratorio_codigo) REFERENCES "laboratorios"(sede_codigo,codigo) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_lote_id_fkey" FOREIGN KEY(lote_codigo) REFERENCES "lotes_recursos"(codigo_lote) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_recurso_id_fkey" FOREIGN KEY(recurso_codigo) REFERENCES "recursos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "intentos_notificacion" ADD CONSTRAINT "intentos_notificacion_notificacion_id_fkey" FOREIGN KEY(notificacion_id) REFERENCES "notificaciones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "laboratorios" ADD CONSTRAINT "laboratorios_sede_id_fkey" FOREIGN KEY(sede_codigo) REFERENCES "sedes"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_sesion_id_fkey" FOREIGN KEY(sesion_id) REFERENCES "sesiones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_recurso_id_fkey" FOREIGN KEY(recurso_codigo) REFERENCES "recursos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_registrado_por_cedula_fkey" FOREIGN KEY(registrado_por_pais,registrado_por_tipo_documento,registrado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_actor_cedula_fkey" FOREIGN KEY(actor_pais,actor_tipo_documento,actor_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_baja_id_fkey" FOREIGN KEY(detalle_baja_id) REFERENCES "detalle_bajas"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_devolucion_id_fkey" FOREIGN KEY(detalle_devolucion_id) REFERENCES "detalle_devoluciones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_entrega_id_fkey" FOREIGN KEY(detalle_entrega_id) REFERENCES "detalle_entregas"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_mantenimiento_id_fkey" FOREIGN KEY(detalle_mantenimiento_id) REFERENCES "detalle_mantenimientos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_traslado_id_fkey" FOREIGN KEY(detalle_traslado_id) REFERENCES "detalle_traslados"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_existencia_id_fkey" FOREIGN KEY(existencia_id) REFERENCES "existencias"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_alerta_id_fkey" FOREIGN KEY(alerta_id) REFERENCES "alertas"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_devolucion_id_fkey" FOREIGN KEY(detalle_devolucion_id) REFERENCES "detalle_devoluciones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_prestamo_id_fkey" FOREIGN KEY(detalle_prestamo_id) REFERENCES "detalle_prestamos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_prestatario_cedula_fkey" FOREIGN KEY(prestatario_pais,prestatario_tipo_documento,prestatario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_reportado_por_cedula_fkey" FOREIGN KEY(reportado_por_pais,reportado_por_tipo_documento,reportado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_aprobado_por_cedula_fkey" FOREIGN KEY(aprobado_por_pais,aprobado_por_tipo_documento,aprobado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_laboratorio_id_fkey" FOREIGN KEY(laboratorio_sede_codigo,laboratorio_codigo) REFERENCES "laboratorios"(sede_codigo,codigo) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_solicitante_cedula_fkey" FOREIGN KEY(solicitante_pais,solicitante_tipo_documento,solicitante_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "programas_academicos" ADD CONSTRAINT "programas_academicos_sede_id_fkey" FOREIGN KEY(sede_codigo) REFERENCES "sedes"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_iniciado_por_cedula_fkey" FOREIGN KEY(iniciado_por_pais,iniciado_por_tipo_documento,iniciado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE UNIQUE INDEX IF NOT EXISTS subcategorias_recursos_codigo_categoria_codigo_natural_key ON "subcategorias_recursos"(codigo,categoria_codigo);

ALTER TABLE "recursos" ADD CONSTRAINT "recurso_subcategoria_coherente" FOREIGN KEY(subcategoria_codigo,categoria_codigo) REFERENCES "subcategorias_recursos"(codigo,categoria_codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_categoria_id_fkey" FOREIGN KEY(categoria_codigo) REFERENCES "categorias_recursos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_subcategoria_id_fkey" FOREIGN KEY(subcategoria_codigo) REFERENCES "subcategorias_recursos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_permiso_id_fkey" FOREIGN KEY(permiso_codigo) REFERENCES "permisos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_rol_id_fkey" FOREIGN KEY(rol_codigo) REFERENCES "roles"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_sesion_id_fkey" FOREIGN KEY(sesion_id) REFERENCES "sesiones"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_usuario_rol_id_fkey" FOREIGN KEY(usuario_rol_id) REFERENCES "usuario_roles"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "sesiones" ADD CONSTRAINT "sesiones_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "subcategorias_recursos" ADD CONSTRAINT "subcategorias_recursos_categoria_id_fkey" FOREIGN KEY(categoria_codigo) REFERENCES "categorias_recursos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_contexto_id_fkey" FOREIGN KEY(contexto_id) REFERENCES "sesion_contextos"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_destino_id_fkey" FOREIGN KEY(laboratorio_destino_sede_codigo,laboratorio_destino_codigo) REFERENCES "laboratorios"(sede_codigo,codigo) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_origen_id_fkey" FOREIGN KEY(laboratorio_origen_sede_codigo,laboratorio_origen_codigo) REFERENCES "laboratorios"(sede_codigo,codigo) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_recibido_por_cedula_fkey" FOREIGN KEY(recibido_por_pais,recibido_por_tipo_documento,recibido_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_solicitado_por_cedula_fkey" FOREIGN KEY(solicitado_por_pais,solicitado_por_tipo_documento,solicitado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_programa_id_fkey" FOREIGN KEY(programa_codigo) REFERENCES "programas_academicos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_otorgado_por_cedula_fkey" FOREIGN KEY(otorgado_por_pais,otorgado_por_tipo_documento,otorgado_por_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_permiso_id_fkey" FOREIGN KEY(permiso_codigo) REFERENCES "permisos"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_usuario_rol_id_fkey" FOREIGN KEY(usuario_rol_id) REFERENCES "usuario_roles"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_laboratorio_id_fkey" FOREIGN KEY(laboratorio_sede_codigo,laboratorio_codigo) REFERENCES "laboratorios"(sede_codigo,codigo) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_rol_id_fkey" FOREIGN KEY(rol_codigo) REFERENCES "roles"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_sede_id_fkey" FOREIGN KEY(sede_codigo) REFERENCES "sedes"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_sede_id_fkey" FOREIGN KEY(sede_codigo) REFERENCES "sedes"(codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_usuario_cedula_fkey" FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES "usuarios"(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES "operaciones_sistema"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES "operaciones_sistema"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES "operaciones_sistema"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES "operaciones_sistema"(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE existencias ALTER COLUMN laboratorio_sede_codigo SET NOT NULL;

ALTER TABLE prestamos ALTER COLUMN laboratorio_sede_codigo SET NOT NULL;

ALTER TABLE traslados ALTER COLUMN laboratorio_destino_sede_codigo SET NOT NULL;

ALTER TABLE traslados ALTER COLUMN laboratorio_origen_sede_codigo SET NOT NULL;

ALTER TABLE "alertas" ADD CONSTRAINT "alerta_objetivo" CHECK ((num_nonnulls(recurso_codigo, lote_codigo, detalle_prestamo_id) >= 1));

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "baja_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "devolucion_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "devolucion_sin_uso_buen_estado" CHECK (((NOT sin_uso) OR (condicion = 'GOOD'::"ReturnCondition")));

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "entrega_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "mantenimiento_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "solicitud_cantidad_positiva" CHECK ((cantidad_solicitada > (0)::numeric));

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "traslado_cantidades" CHECK (((cantidad_enviada > (0)::numeric) AND ((cantidad_recibida IS NULL) OR ((cantidad_recibida >= (0)::numeric) AND (cantidad_recibida <= cantidad_enviada)))));

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_no_negativas" CHECK ((LEAST(disponible, prestado, mantenimiento, en_transito, baja, consumido) >= (0)::numeric));

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lote_fechas" CHECK (((vencimiento IS NULL) OR (fabricacion IS NULL) OR (vencimiento >= fabricacion)));

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimiento_fechas_costo" CHECK ((((fin IS NULL) OR ((inicio IS NOT NULL) AND (fin >= inicio))) AND ((costo IS NULL) OR (costo >= (0)::numeric))));

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimiento_cantidad" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimiento_tipo_origen" CHECK ((((tipo = ANY (ARRAY['ENTRY'::"MovementType", 'ADJUSTMENT'::"MovementType"])) AND (num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id) = 0)) OR ((tipo = ANY (ARRAY['DELIVERY'::"MovementType", 'CONSUMPTION'::"MovementType"])) AND (detalle_entrega_id IS NOT NULL)) OR ((tipo = 'RETURN'::"MovementType") AND (detalle_devolucion_id IS NOT NULL)) OR ((tipo = ANY (ARRAY['TRANSFER_OUT'::"MovementType", 'TRANSFER_IN'::"MovementType"])) AND (detalle_traslado_id IS NOT NULL)) OR ((tipo = 'RETIREMENT'::"MovementType") AND (detalle_baja_id IS NOT NULL)) OR ((tipo = ANY (ARRAY['MAINTENANCE_OUT'::"MovementType", 'MAINTENANCE_IN'::"MovementType"])) AND (detalle_mantenimiento_id IS NOT NULL))));

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimiento_un_origen" CHECK ((num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id) <= 1));

ALTER TABLE "permisos" ADD CONSTRAINT "permiso_codigo_crud" CHECK (((NOT activo) OR ((split_part((codigo)::text, '.'::text, 1) = (seccion)::text) AND (split_part((codigo)::text, '.'::text, 2) = lower((operacion)::text)) AND ((codigo)::text = ((((seccion)::text || '.'::text) || lower((operacion)::text)) ||
CASE
    WHEN (accion_especifica IS NULL) THEN ''::text
    ELSE ('.'::text || (accion_especifica)::text)
END)))));

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamo_fechas" CHECK ((((aprobado_en IS NULL) OR ((aprobado_por_documento IS NOT NULL) AND (aprobado_en >= solicitado_en))) AND ((cerrado_en IS NULL) OR (cerrado_en >= solicitado_en))));

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperacion_asistida_actor" CHECK (((metodo <> 'ASSISTED'::"RecoveryMethod") OR ((iniciado_por_documento IS NOT NULL) AND (verificacion_identidad IS NOT NULL))));

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperacion_fechas" CHECK (((expira_en > creado_en) AND ((usado_en IS NULL) OR (usado_en >= creado_en))));

ALTER TABLE "recursos" ADD CONSTRAINT "recurso_limites" CHECK ((((existencia_minima IS NULL) OR (existencia_minima >= (0)::numeric)) AND ((limite_prestamo_segundos IS NULL) OR (limite_prestamo_segundos > 0)) AND ((umbral_mantenimiento_segundos IS NULL) OR (umbral_mantenimiento_segundos > 0))));

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "contexto_fechas" CHECK (((fin IS NULL) OR (fin >= inicio)));

ALTER TABLE "sesiones" ADD CONSTRAINT "sesion_fechas" CHECK (((expira_en > inicio) AND (ultima_actividad >= inicio) AND ((fin IS NULL) OR (fin >= inicio))));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_fechas" CHECK ((((enviado_en IS NULL) OR (enviado_en >= solicitado_en)) AND ((recibido_en IS NULL) OR ((enviado_en IS NOT NULL) AND (recibido_en >= enviado_en)))));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_laboratorios_distintos" CHECK (ROW(laboratorio_origen_sede_codigo,laboratorio_origen_codigo)<>ROW(laboratorio_destino_sede_codigo,laboratorio_destino_codigo));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_recepcion_completa" CHECK (((estado <> ALL (ARRAY['RECEIVED'::"TransferStatus", 'DISCREPANCY'::"TransferStatus"])) OR ((recibido_por_documento IS NOT NULL) AND (recibido_en IS NOT NULL))));

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_un_solo_alcance" CHECK ((num_nonnulls(sede_codigo, laboratorio_codigo) <= 1));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuario_acceso_completo" CHECK (((NOT activo) OR ((estado_perfil = 'COMPLETE'::"UserProfileStatus") AND (contrasena_hash IS NOT NULL))));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuario_perfil_completo" CHECK (((estado_perfil <> 'COMPLETE'::"UserProfileStatus") OR ((numero_documento IS NOT NULL) AND (correo IS NOT NULL))));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_consentimiento_completo" CHECK (((fecha_consentimiento IS NULL) = (version_consentimiento IS NULL)));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_correo_normalizado" CHECK ((((correo)::text = lower(btrim((correo)::text))) AND (length((correo)::text) > 0)));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_hash_argon2id" CHECK (((contrasena_hash IS NULL) OR ((contrasena_hash)::text ~~ '$argon2id$%'::text)));

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculacion_fechas" CHECK (((fin IS NULL) OR (fin >= inicio)));

ALTER TABLE usuarios ADD CONSTRAINT usuario_documento_valido CHECK(pais_documento ~ '^[A-Z]{2}$' AND tipo_documento ~ '^[A-Z][A-Z0-9_-]{0,19}$' AND numero_documento ~ '^[A-Za-z0-9][A-Za-z0-9 ./-]{0,29}$' AND numero_documento=btrim(numero_documento));

CREATE UNIQUE INDEX laboratorio_nombre_sede_key ON laboratorios(sede_codigo,lower(btrim(nombre)));

CREATE UNIQUE INDEX usuario_roles_asignacion_unica ON usuario_roles(usuario_pais,usuario_tipo_documento,usuario_documento,rol_codigo,coalesce(sede_codigo,''),coalesce(laboratorio_sede_codigo,''),coalesce(laboratorio_codigo,''));

DO $$ DECLARE r record; BEGIN FOR r IN SELECT indexname FROM pg_indexes WHERE schemaname='public' AND tablename='existencias' AND indexdef LIKE 'CREATE UNIQUE%' AND indexdef LIKE '%laboratorio_codigo%' LOOP EXECUTE format('DROP INDEX %I',r.indexname); END LOOP; END $$;

CREATE SEQUENCE unidades_recursos_codigo_seq;

CREATE TABLE unidades_recursos(codigo varchar(40) PRIMARY KEY DEFAULT generar_codigo('UNI-','unidades_recursos_codigo_seq'::regclass,6),recurso_codigo text NOT NULL REFERENCES recursos(codigo) ON DELETE RESTRICT ON UPDATE CASCADE,lote_codigo text,numero_serie varchar(120) UNIQUE,codigo_barras varchar(120) UNIQUE,rfid varchar(120) UNIQUE,adquisicion date,vencimiento date,proximo_mantenimiento timestamptz(3),activo boolean NOT NULL DEFAULT true,creado_en timestamptz(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,UNIQUE(codigo,recurso_codigo),FOREIGN KEY(lote_codigo,recurso_codigo) REFERENCES lotes_recursos(codigo_lote,recurso_codigo) ON DELETE RESTRICT ON UPDATE CASCADE);

ALTER TABLE existencias ADD COLUMN unidad_codigo varchar(40);

ALTER TABLE existencias ADD CONSTRAINT existencia_unidad_recurso_fkey FOREIGN KEY(unidad_codigo,recurso_codigo) REFERENCES unidades_recursos(codigo,recurso_codigo) ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE UNIQUE INDEX existencias_ubicacion_lote_unidad_key ON existencias(recurso_codigo,laboratorio_sede_codigo,laboratorio_codigo,lote_codigo,unidad_codigo) NULLS NOT DISTINCT;

CREATE UNIQUE INDEX detalle_traslado_existencia_key ON detalle_traslados(traslado_id,existencia_origen_id);

CREATE UNIQUE INDEX detalle_baja_existencia_key ON detalle_bajas(baja_id,existencia_id);

CREATE UNIQUE INDEX detalle_mantenimiento_existencia_key ON detalle_mantenimientos(mantenimiento_id,existencia_id);

CREATE TABLE periodos_usuario_programa(id SERIAL PRIMARY KEY,usuario_pais varchar(2) NOT NULL,usuario_tipo_documento varchar(20) NOT NULL,usuario_documento varchar(30) NOT NULL,programa_codigo text NOT NULL,inicio timestamptz(3),fin timestamptz(3),observaciones text,FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento,programa_codigo) REFERENCES usuario_programas(usuario_pais,usuario_tipo_documento,usuario_documento,programa_codigo) ON DELETE RESTRICT ON UPDATE CASCADE,CHECK(fin IS NULL OR (inicio IS NOT NULL AND fin>=inicio)));

INSERT INTO periodos_usuario_programa(usuario_pais,usuario_tipo_documento,usuario_documento,programa_codigo,observaciones) SELECT usuario_pais,usuario_tipo_documento,usuario_documento,programa_codigo,'Vinculacion migrada; fecha academica de ingreso no confirmada' FROM usuario_programas;

CREATE TABLE imagenes(id SERIAL PRIMARY KEY,contenido bytea NOT NULL,formato varchar(100) NOT NULL,nombre_original varchar(255) NOT NULL,tamano_bytes integer GENERATED ALWAYS AS(octet_length(contenido)) STORED,creado_en timestamptz(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,subida_por_pais varchar(2) NOT NULL,subida_por_tipo_documento varchar(20) NOT NULL,subida_por_documento varchar(30) NOT NULL,FOREIGN KEY(subida_por_pais,subida_por_tipo_documento,subida_por_documento) REFERENCES usuarios(pais_documento,tipo_documento,numero_documento) ON DELETE RESTRICT ON UPDATE CASCADE,CHECK(octet_length(contenido)>0),CHECK(formato IN('image/jpeg','image/png','image/webp','image/gif','image/avif')));

CREATE TABLE imagenes_usuarios(pais_documento text NOT NULL,tipo_documento text NOT NULL,numero_documento text NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(pais_documento,tipo_documento,numero_documento,imagen_id),FOREIGN KEY(pais_documento,tipo_documento,numero_documento) REFERENCES usuarios(pais_documento,tipo_documento,numero_documento) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_usuarios_principal_key ON imagenes_usuarios(pais_documento,tipo_documento,numero_documento) WHERE principal;

CREATE INDEX imagenes_usuarios_imagen_idx ON imagenes_usuarios(imagen_id);

CREATE TABLE imagenes_recursos(codigo text NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(codigo,imagen_id),FOREIGN KEY(codigo) REFERENCES recursos(codigo) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_recursos_principal_key ON imagenes_recursos(codigo) WHERE principal;

CREATE INDEX imagenes_recursos_imagen_idx ON imagenes_recursos(imagen_id);

CREATE TABLE imagenes_unidades_recursos(codigo text NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(codigo,imagen_id),FOREIGN KEY(codigo) REFERENCES unidades_recursos(codigo) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_unidades_recursos_principal_key ON imagenes_unidades_recursos(codigo) WHERE principal;

CREATE INDEX imagenes_unidades_recursos_imagen_idx ON imagenes_unidades_recursos(imagen_id);

CREATE TABLE imagenes_lotes_recursos(codigo_lote text NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(codigo_lote,imagen_id),FOREIGN KEY(codigo_lote) REFERENCES lotes_recursos(codigo_lote) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_lotes_recursos_principal_key ON imagenes_lotes_recursos(codigo_lote) WHERE principal;

CREATE INDEX imagenes_lotes_recursos_imagen_idx ON imagenes_lotes_recursos(imagen_id);

CREATE TABLE imagenes_laboratorios(sede_codigo text NOT NULL,codigo text NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(sede_codigo,codigo,imagen_id),FOREIGN KEY(sede_codigo,codigo) REFERENCES laboratorios(sede_codigo,codigo) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_laboratorios_principal_key ON imagenes_laboratorios(sede_codigo,codigo) WHERE principal;

CREATE INDEX imagenes_laboratorios_imagen_idx ON imagenes_laboratorios(imagen_id);

CREATE TABLE imagenes_entregas(id integer NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(id,imagen_id),FOREIGN KEY(id) REFERENCES entregas(id) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_entregas_principal_key ON imagenes_entregas(id) WHERE principal;

CREATE INDEX imagenes_entregas_imagen_idx ON imagenes_entregas(imagen_id);

CREATE TABLE imagenes_devoluciones(id integer NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(id,imagen_id),FOREIGN KEY(id) REFERENCES devoluciones(id) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_devoluciones_principal_key ON imagenes_devoluciones(id) WHERE principal;

CREATE INDEX imagenes_devoluciones_imagen_idx ON imagenes_devoluciones(imagen_id);

CREATE TABLE imagenes_novedades(id integer NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(id,imagen_id),FOREIGN KEY(id) REFERENCES novedades(id) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_novedades_principal_key ON imagenes_novedades(id) WHERE principal;

CREATE INDEX imagenes_novedades_imagen_idx ON imagenes_novedades(imagen_id);

CREATE TABLE imagenes_mantenimientos(id integer NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(id,imagen_id),FOREIGN KEY(id) REFERENCES mantenimientos(id) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_mantenimientos_principal_key ON imagenes_mantenimientos(id) WHERE principal;

CREATE INDEX imagenes_mantenimientos_imagen_idx ON imagenes_mantenimientos(imagen_id);

CREATE TABLE imagenes_bajas(id integer NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(id,imagen_id),FOREIGN KEY(id) REFERENCES bajas(id) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_bajas_principal_key ON imagenes_bajas(id) WHERE principal;

CREATE INDEX imagenes_bajas_imagen_idx ON imagenes_bajas(imagen_id);

CREATE TABLE imagenes_traslados(id integer NOT NULL,imagen_id integer NOT NULL REFERENCES imagenes(id) ON DELETE RESTRICT,orden integer NOT NULL DEFAULT 0 CHECK(orden>=0),principal boolean NOT NULL DEFAULT false,descripcion text,PRIMARY KEY(id,imagen_id),FOREIGN KEY(id) REFERENCES traslados(id) ON DELETE RESTRICT ON UPDATE CASCADE);

CREATE UNIQUE INDEX imagenes_traslados_principal_key ON imagenes_traslados(id) WHERE principal;

CREATE INDEX imagenes_traslados_imagen_idx ON imagenes_traslados(imagen_id);

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_sedes m WHERE a.entidad='sedes' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_sedes m WHERE a.entidad='sedes' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=s.nuevo||'/'||m.nuevo FROM mapa_laboratorios m JOIN mapa_sedes s ON s.anterior=m.sede_anterior WHERE a.entidad='laboratorios' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=s.nuevo||'/'||m.nuevo FROM mapa_laboratorios m JOIN mapa_sedes s ON s.anterior=m.sede_anterior WHERE a.entidad='laboratorios' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_roles m WHERE a.entidad='roles' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_roles m WHERE a.entidad='roles' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_programas_academicos m WHERE a.entidad='programas_academicos' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_programas_academicos m WHERE a.entidad='programas_academicos' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_permisos m WHERE a.entidad='permisos' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_permisos m WHERE a.entidad='permisos' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_categorias_recursos m WHERE a.entidad='categorias_recursos' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_categorias_recursos m WHERE a.entidad='categorias_recursos' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_subcategorias_recursos m WHERE a.entidad='subcategorias_recursos' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_subcategorias_recursos m WHERE a.entidad='subcategorias_recursos' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_recursos m WHERE a.entidad='recursos' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_recursos m WHERE a.entidad='recursos' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_lotes_recursos m WHERE a.entidad='lotes_recursos' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_lotes_recursos m WHERE a.entidad='lotes_recursos' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria a SET entidad_id=m.nuevo FROM mapa_configuraciones m WHERE a.entidad='configuraciones' AND a.entidad_id=m.anterior::text;

UPDATE referencias_anteriores a SET referencia_actual=m.nuevo FROM mapa_configuraciones m WHERE a.entidad='configuraciones' AND a.referencia_actual=m.anterior::text;

UPDATE auditoria SET entidad_id='CO:CC:'||entidad_id WHERE entidad='usuarios' AND entidad_id IS NOT NULL;

UPDATE referencias_anteriores SET referencia_actual='CO:CC:'||referencia_actual WHERE entidad='usuarios';

DROP FUNCTION sincronizar_roles_acceso_total(text);

CREATE FUNCTION sincronizar_roles_acceso_total(pais text,tipo text,numero text) RETURNS void LANGUAGE plpgsql AS $$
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

CREATE OR REPLACE FUNCTION public.auditoria_impedir_modificacion()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  RAISE EXCEPTION 'Los registros de auditoria no se pueden modificar ni eliminar'
    USING ERRCODE = '23000';
END;
$function$
;

CREATE OR REPLACE FUNCTION public.validar_categoria_recurso()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
 IF NEW.retornable AND EXISTS(SELECT 1 FROM categorias_recursos WHERE codigo=NEW.categoria_codigo AND tipo='CONSUMIBLE') THEN
   RAISE EXCEPTION 'Un consumible no requiere devolucion' USING ERRCODE='23514';
 END IF;
 IF TG_OP='UPDATE' AND (NEW.seguimiento <> OLD.seguimiento OR NEW.categoria_codigo <> OLD.categoria_codigo OR NEW.retornable <> OLD.retornable) AND
   (EXISTS(SELECT 1 FROM existencias WHERE recurso_codigo=OLD.codigo) OR EXISTS(SELECT 1 FROM detalle_prestamos WHERE recurso_codigo=OLD.codigo)) THEN
   RAISE EXCEPTION 'El seguimiento, categoria y devolucion no se cambian despues de registrar operaciones' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.validar_detalle_entrega()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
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
END $function$
;

CREATE OR REPLACE FUNCTION public.impedir_cambio_historico()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN RAISE EXCEPTION 'El registro historico no se modifica ni elimina: %',TG_TABLE_NAME USING ERRCODE='23000'; END $function$
;

CREATE OR REPLACE FUNCTION public.proteger_asignacion_usada()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
 IF ROW(NEW.usuario_pais,NEW.usuario_tipo_documento,NEW.usuario_documento,NEW.rol_codigo,NEW.sede_codigo,NEW.laboratorio_sede_codigo,NEW.laboratorio_codigo) IS DISTINCT FROM ROW(OLD.usuario_pais,OLD.usuario_tipo_documento,OLD.usuario_documento,OLD.rol_codigo,OLD.sede_codigo,OLD.laboratorio_sede_codigo,OLD.laboratorio_codigo)
 AND EXISTS(SELECT 1 FROM sesion_contextos WHERE usuario_rol_id=OLD.id) THEN
  RAISE EXCEPTION 'Cree otra asignacion; no cambie la identidad de un rol utilizado' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.proteger_detalle_prestado()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
 IF EXISTS(SELECT 1 FROM detalle_entregas WHERE detalle_prestamo_id=OLD.id) THEN
  IF ROW(NEW.prestamo_id,NEW.recurso_codigo,NEW.requiere_devolucion) IS DISTINCT FROM ROW(OLD.prestamo_id,OLD.recurso_codigo,OLD.requiere_devolucion) OR NEW.cantidad_solicitada<(SELECT sum(cantidad) FROM detalle_entregas WHERE detalle_prestamo_id=OLD.id) THEN
   RAISE EXCEPTION 'No se puede alterar un elemento ya entregado ni reducir su solicitud por debajo de lo entregado' USING ERRCODE='23514';
  END IF;
 END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.verificar_movimiento_completo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE registrado numeric;
BEGIN
 IF TG_TABLE_NAME='detalle_entregas' THEN
  SELECT COALESCE(sum(cantidad),0) INTO registrado FROM movimientos_inventario WHERE detalle_entrega_id=NEW.id;
 ELSE
  SELECT COALESCE(sum(cantidad),0) INTO registrado FROM movimientos_inventario WHERE detalle_devolucion_id=NEW.id;
 END IF;
 IF registrado<>NEW.cantidad THEN RAISE EXCEPTION 'La entrega/devolucion debe registrar sus movimientos completos en la misma transaccion' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $function$
;

CREATE OR REPLACE FUNCTION public.validar_detalle_devolucion()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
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
END $function$
;

CREATE OR REPLACE FUNCTION public.validar_origen_movimiento()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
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
END $function$
;

CREATE OR REPLACE FUNCTION proteger_existencias() RETURNS trigger LANGUAGE plpgsql AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION validar_entrega() RETURNS trigger LANGUAGE plpgsql AS $function$
DECLARE p prestamos%ROWTYPE;
BEGIN
 SELECT * INTO p FROM prestamos WHERE id=NEW.prestamo_id AND estado IN ('APPROVED','IN_PROGRESS','PARTIALLY_RETURNED') FOR UPDATE;
 IF p.id IS NULL OR ROW(p.solicitante_pais,p.solicitante_tipo_documento,p.solicitante_documento) IS DISTINCT FROM ROW(NEW.recibido_por_pais,NEW.recibido_por_tipo_documento,NEW.recibido_por_documento) THEN RAISE EXCEPTION 'La entrega requiere aprobacion y receptor igual al solicitante' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END
$function$;

CREATE OR REPLACE FUNCTION public.aplicar_movimiento_inventario()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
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
END $function$
;

CREATE OR REPLACE FUNCTION actualizar_cuenta_acceso_total() RETURNS trigger LANGUAGE plpgsql AS $function$
BEGIN
 IF NEW.acceso_total THEN PERFORM sincronizar_roles_acceso_total(NEW.pais_documento,NEW.tipo_documento,NEW.numero_documento); END IF;
 RETURN NEW; END
$function$;

CREATE OR REPLACE FUNCTION actualizar_roles_acceso_total() RETURNS trigger LANGUAGE plpgsql AS $function$
DECLARE cuenta record; BEGIN
 IF NEW.activo THEN FOR cuenta IN SELECT pais_documento,tipo_documento,numero_documento FROM usuarios WHERE acceso_total ORDER BY pais_documento,tipo_documento,numero_documento LOOP
 PERFORM sincronizar_roles_acceso_total(cuenta.pais_documento,cuenta.tipo_documento,cuenta.numero_documento); END LOOP; END IF;
 RETURN NEW; END
$function$;

CREATE OR REPLACE FUNCTION validar_contexto_sesion() RETURNS trigger LANGUAGE plpgsql AS $function$
DECLARE propietario record; asignado record;
BEGIN
 SELECT * INTO propietario FROM sesiones WHERE id=NEW.sesion_id FOR UPDATE;
 SELECT * INTO asignado FROM usuario_roles WHERE id=NEW.usuario_rol_id;
 IF asignado.id IS NULL OR ROW(propietario.usuario_pais,propietario.usuario_tipo_documento,propietario.usuario_documento) IS DISTINCT FROM ROW(asignado.usuario_pais,asignado.usuario_tipo_documento,asignado.usuario_documento) OR (NEW.fin IS NULL AND (NOT asignado.activo OR propietario.fin IS NOT NULL OR propietario.revocada_en IS NOT NULL OR propietario.expira_en<=CURRENT_TIMESTAMP)) THEN RAISE EXCEPTION 'El contexto requiere sesion vigente y rol propio activo' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END
$function$;

CREATE OR REPLACE FUNCTION validar_novedad_prestatario() RETURNS trigger LANGUAGE plpgsql AS $function$
DECLARE p prestamos%ROWTYPE;
BEGIN
 SELECT p0.* INTO p FROM detalle_prestamos d JOIN prestamos p0 ON p0.id=d.prestamo_id WHERE d.id=NEW.detalle_prestamo_id;
 IF ROW(NEW.prestatario_pais,NEW.prestatario_tipo_documento,NEW.prestatario_documento) IS DISTINCT FROM ROW(p.solicitante_pais,p.solicitante_tipo_documento,p.solicitante_documento) OR
 (NEW.detalle_devolucion_id IS NOT NULL AND NEW.detalle_prestamo_id IS DISTINCT FROM (SELECT e.detalle_prestamo_id FROM detalle_devoluciones d JOIN detalle_entregas e ON e.id=d.detalle_entrega_id WHERE d.id=NEW.detalle_devolucion_id)) THEN RAISE EXCEPTION 'La novedad debe corresponder al prestatario y elemento' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END
$function$;

CREATE OR REPLACE FUNCTION cerrar_contextos_sesion() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 IF (NEW.fin IS NOT NULL OR NEW.revocada_en IS NOT NULL) AND OLD.fin IS NULL AND OLD.revocada_en IS NULL THEN
 UPDATE sesion_contextos SET fin=greatest(inicio,coalesce(NEW.fin,NEW.revocada_en)) WHERE sesion_id=NEW.id AND fin IS NULL;
 INSERT INTO eventos_seguridad(usuario_pais,usuario_tipo_documento,usuario_documento,tipo,resultado,detalle,sesion_id) VALUES(NEW.usuario_pais,NEW.usuario_tipo_documento,NEW.usuario_documento,'SESSION_CLOSED','SUCCESS',jsonb_build_object('contextos_cerrados',true),NEW.id);
 END IF; RETURN NEW; END $$;
CREATE TRIGGER sesion_cierra_contextos AFTER UPDATE OF fin,revocada_en ON sesiones FOR EACH ROW EXECUTE FUNCTION cerrar_contextos_sesion();
CREATE UNIQUE INDEX contexto_activo_por_sesion_key ON sesion_contextos(sesion_id) WHERE fin IS NULL;
CREATE OR REPLACE FUNCTION proteger_unidad_usada() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 IF ROW(NEW.codigo,NEW.recurso_codigo,NEW.lote_codigo) IS DISTINCT FROM ROW(OLD.codigo,OLD.recurso_codigo,OLD.lote_codigo) AND EXISTS(SELECT 1 FROM existencias WHERE unidad_codigo=OLD.codigo) THEN RAISE EXCEPTION 'La unidad con historial conserva su identidad, recurso y lote' USING ERRCODE='23514'; END IF; RETURN NEW; END $$;
CREATE TRIGGER unidad_identidad_protegida BEFORE UPDATE ON unidades_recursos FOR EACH ROW EXECUTE FUNCTION proteger_unidad_usada();
CREATE TRIGGER imagen_original_inmutable BEFORE UPDATE ON imagenes FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();
CREATE OR REPLACE FUNCTION impedir_cambio_codigo() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 IF to_jsonb(NEW)->TG_ARGV[0] IS DISTINCT FROM to_jsonb(OLD)->TG_ARGV[0] THEN RAISE EXCEPTION 'El codigo es permanente; cambie el nombre o cree otro registro' USING ERRCODE='23514'; END IF; RETURN NEW; END $$;


CREATE TRIGGER codigo_permanente BEFORE UPDATE ON sedes FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON laboratorios FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON roles FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON permisos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON categorias_recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON subcategorias_recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON lotes_recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo_lote');

CREATE VIEW vista_permisos_contexto AS
SELECT c.id contexto_id,s.usuario_pais,s.usuario_tipo_documento,s.usuario_documento,a.id usuario_rol_id,a.rol_codigo,r.clave rol,a.sede_codigo,a.laboratorio_sede_codigo,a.laboratorio_codigo,p.codigo permiso
FROM sesion_contextos c JOIN sesiones s ON s.id=c.sesion_id
JOIN usuarios u ON ROW(u.pais_documento,u.tipo_documento,u.numero_documento)=ROW(s.usuario_pais,s.usuario_tipo_documento,s.usuario_documento) AND u.activo
JOIN usuario_roles a ON a.id=c.usuario_rol_id AND a.activo JOIN roles r ON r.codigo=a.rol_codigo AND r.activo JOIN permisos p ON p.activo
LEFT JOIN rol_permisos rp ON rp.rol_codigo=a.rol_codigo AND rp.permiso_codigo=p.codigo
LEFT JOIN usuario_rol_permisos up ON up.usuario_rol_id=a.id AND up.permiso_codigo=p.codigo
WHERE c.fin IS NULL AND s.fin IS NULL AND s.revocada_en IS NULL AND s.expira_en>CURRENT_TIMESTAMP AND coalesce(up.permitido,u.acceso_total OR rp.permiso_codigo IS NOT NULL);
CREATE VIEW vista_auditoria_usuarios AS SELECT a.*,CASE WHEN entidad='usuarios' THEN entidad_id END usuario_objeto_documento FROM auditoria a;
CREATE VIEW vista_auditoria_legible AS
SELECT a.id registro,a.fecha,coalesce(u.nombre,'Proceso del sistema') usuario,a.usuario_pais,a.usuario_tipo_documento,a.usuario_documento,r.nombre rol,coalesce(l.nombre,s.nombre,'General') ambito,a.accion,a.entidad,a.entidad_id registro_afectado,
coalesce(a.referencia_legible,tu.nombre,ts.nombre,tr.nombre,tp.descripcion,rc.nombre,rr.codigo||' — '||rr.nombre,a.entidad||coalesce(' '||a.entidad_id,'')) referencia,a.resultado,a.sesion_id sesion,a.contexto_id contexto,a.operacion_id operacion,a.detalle,a.antes,a.despues
FROM auditoria a LEFT JOIN usuarios u ON ROW(u.pais_documento,u.tipo_documento,u.numero_documento)=ROW(a.usuario_pais,a.usuario_tipo_documento,a.usuario_documento)
LEFT JOIN sesion_contextos c ON c.id=a.contexto_id LEFT JOIN usuario_roles ur ON ur.id=c.usuario_rol_id LEFT JOIN roles r ON r.codigo=ur.rol_codigo
LEFT JOIN laboratorios l ON l.sede_codigo=ur.laboratorio_sede_codigo AND l.codigo=ur.laboratorio_codigo LEFT JOIN sedes s ON s.codigo=ur.sede_codigo
LEFT JOIN usuarios tu ON a.entidad='usuarios' AND tu.pais_documento||':'||tu.tipo_documento||':'||tu.numero_documento=a.entidad_id
LEFT JOIN sedes ts ON a.entidad='sedes' AND ts.codigo=a.entidad_id LEFT JOIN roles tr ON a.entidad='roles' AND tr.codigo=a.entidad_id LEFT JOIN permisos tp ON a.entidad='permisos' AND tp.codigo=a.entidad_id
LEFT JOIN categorias_recursos rc ON a.entidad='categorias_recursos' AND rc.codigo=a.entidad_id LEFT JOIN recursos rr ON a.entidad='recursos' AND rr.codigo=a.entidad_id;
CREATE VIEW vista_unidades_recursos AS SELECT u.codigo unidad,u.recurso_codigo,r.nombre,u.numero_serie,u.lote_codigo,e.id existencia,e.laboratorio_sede_codigo,e.laboratorio_codigo,e.disponible,e.prestado,e.mantenimiento,e.en_transito,e.baja FROM unidades_recursos u JOIN recursos r ON r.codigo=u.recurso_codigo LEFT JOIN existencias e ON e.unidad_codigo=u.codigo;


CREATE VIEW vista_prestamos_detalle AS  SELECT d.id AS detalle_prestamo_id,
    d.prestamo_id,
    d.recurso_codigo,
    p.solicitante_pais,p.solicitante_tipo_documento,p.solicitante_documento,
    p.laboratorio_sede_codigo,p.laboratorio_codigo,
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
   FROM (((detalle_prestamos d
     JOIN prestamos p ON ((p.id = d.prestamo_id)))
     LEFT JOIN LATERAL ( SELECT sum(detalle_entregas.cantidad) AS entregado
           FROM detalle_entregas
          WHERE (detalle_entregas.detalle_prestamo_id = d.id)) e ON (true))
     LEFT JOIN LATERAL ( SELECT sum(vd.cantidad) AS devuelto
           FROM (detalle_devoluciones vd
             JOIN detalle_entregas ed ON ((ed.id = vd.detalle_entrega_id)))
          WHERE (ed.detalle_prestamo_id = d.id)) v ON (true));;

ALTER TABLE "alertas" ENABLE TRIGGER USER;

ALTER TABLE "auditoria" ENABLE TRIGGER USER;

ALTER TABLE "bajas" ENABLE TRIGGER USER;

ALTER TABLE "categorias_recursos" ENABLE TRIGGER USER;

ALTER TABLE "configuraciones" ENABLE TRIGGER USER;

ALTER TABLE "detalle_bajas" ENABLE TRIGGER USER;

ALTER TABLE "detalle_devoluciones" ENABLE TRIGGER USER;

ALTER TABLE "detalle_entregas" ENABLE TRIGGER USER;

ALTER TABLE "detalle_mantenimientos" ENABLE TRIGGER USER;

ALTER TABLE "detalle_prestamos" ENABLE TRIGGER USER;

ALTER TABLE "detalle_traslados" ENABLE TRIGGER USER;

ALTER TABLE "devoluciones" ENABLE TRIGGER USER;

ALTER TABLE "entregas" ENABLE TRIGGER USER;

ALTER TABLE "eventos_seguridad" ENABLE TRIGGER USER;

ALTER TABLE "existencias" ENABLE TRIGGER USER;

ALTER TABLE "intentos_notificacion" ENABLE TRIGGER USER;

ALTER TABLE "laboratorios" ENABLE TRIGGER USER;

ALTER TABLE "logs_tecnicos" ENABLE TRIGGER USER;

ALTER TABLE "lotes_recursos" ENABLE TRIGGER USER;

ALTER TABLE "mantenimientos" ENABLE TRIGGER USER;

ALTER TABLE "movimientos_inventario" ENABLE TRIGGER USER;

ALTER TABLE "notificaciones" ENABLE TRIGGER USER;

ALTER TABLE "novedades" ENABLE TRIGGER USER;

ALTER TABLE "operaciones_sistema" ENABLE TRIGGER USER;

ALTER TABLE "permisos" ENABLE TRIGGER USER;

ALTER TABLE "prestamos" ENABLE TRIGGER USER;

ALTER TABLE "programas_academicos" ENABLE TRIGGER USER;

ALTER TABLE "recuperaciones_contrasena" ENABLE TRIGGER USER;

ALTER TABLE "recursos" ENABLE TRIGGER USER;

ALTER TABLE "referencias_anteriores" ENABLE TRIGGER USER;

ALTER TABLE "rol_permisos" ENABLE TRIGGER USER;

ALTER TABLE "roles" ENABLE TRIGGER USER;

ALTER TABLE "sedes" ENABLE TRIGGER USER;

ALTER TABLE "sesion_contextos" ENABLE TRIGGER USER;

ALTER TABLE "sesiones" ENABLE TRIGGER USER;

ALTER TABLE "subcategorias_recursos" ENABLE TRIGGER USER;

ALTER TABLE "traslados" ENABLE TRIGGER USER;

ALTER TABLE "usuario_programas" ENABLE TRIGGER USER;

ALTER TABLE "usuario_rol_permisos" ENABLE TRIGGER USER;

ALTER TABLE "usuario_roles" ENABLE TRIGGER USER;

ALTER TABLE "usuarios" ENABLE TRIGGER USER;

ALTER TABLE "vinculaciones_usuario" ENABLE TRIGGER USER;

INSERT INTO auditoria(accion,entidad,referencia_legible,detalle) VALUES('NATURAL_KEYS_AND_MEDIA_MIGRATION','base_de_datos','Claves legibles, documentos internacionales, unidades e imagenes',jsonb_build_object('datos_conservados',true));

COMMIT;
