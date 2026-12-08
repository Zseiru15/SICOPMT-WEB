BEGIN;

LOCK TABLE "alertas","auditoria","bajas","categorias_recursos","configuraciones","detalle_bajas","detalle_devoluciones","detalle_entregas","detalle_mantenimientos","detalle_prestamos","detalle_traslados","devoluciones","entregas","eventos_seguridad","existencias","intentos_notificacion","laboratorios","logs_tecnicos","lotes_recursos","mantenimientos","movimientos_inventario","notificaciones","novedades","permisos","prestamos","programas_academicos","recuperaciones_contrasena","recursos","rol_permisos","roles","sedes","sesion_contextos","sesiones","subcategorias_recursos","traslados","usuario_programas","usuario_rol_permisos","usuario_roles","usuarios","usuarios_identificadores_anteriores","vinculaciones_usuario" IN ACCESS EXCLUSIVE MODE;

CREATE TEMP TABLE claves_simples(entidad varchar(80),anterior varchar(120),nuevo integer,PRIMARY KEY(entidad,anterior)) ON COMMIT DROP;
CREATE TABLE operaciones_sistema(id SERIAL PRIMARY KEY,descripcion varchar(200),creado_en timestamptz(3) NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TEMP TABLE correlaciones_simples(anterior varchar(120) PRIMARY KEY,nuevo integer UNIQUE) ON COMMIT DROP;
CREATE TABLE referencias_anteriores(id SERIAL PRIMARY KEY,entidad varchar(80) NOT NULL,referencia_anterior varchar(120) NOT NULL,referencia_actual varchar(120) NOT NULL,migrado_en timestamptz(3) NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE UNIQUE INDEX referencias_anteriores_entidad_referencia_anterior_key ON referencias_anteriores(entidad,referencia_anterior);
CREATE INDEX referencias_anteriores_entidad_referencia_actual_idx ON referencias_anteriores(entidad,referencia_actual);


INSERT INTO claves_simples SELECT 'sedes',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "sedes";

INSERT INTO claves_simples SELECT 'laboratorios',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "laboratorios";

INSERT INTO claves_simples SELECT 'roles',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "roles";

INSERT INTO claves_simples SELECT 'usuario_roles',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "usuario_roles";

INSERT INTO claves_simples SELECT 'auditoria',id::text,row_number() OVER(ORDER BY fecha,id::text)::integer FROM "auditoria";

INSERT INTO claves_simples SELECT 'programas_academicos',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "programas_academicos";

INSERT INTO claves_simples SELECT 'usuario_programas',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "usuario_programas";

INSERT INTO claves_simples SELECT 'vinculaciones_usuario',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "vinculaciones_usuario";

INSERT INTO claves_simples SELECT 'permisos',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "permisos";

INSERT INTO claves_simples SELECT 'rol_permisos',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "rol_permisos";

INSERT INTO claves_simples SELECT 'usuario_rol_permisos',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "usuario_rol_permisos";

INSERT INTO claves_simples SELECT 'sesiones',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "sesiones";

INSERT INTO claves_simples SELECT 'sesion_contextos',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "sesion_contextos";

INSERT INTO claves_simples SELECT 'logs_tecnicos',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "logs_tecnicos";

INSERT INTO claves_simples SELECT 'recuperaciones_contrasena',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "recuperaciones_contrasena";

INSERT INTO claves_simples SELECT 'eventos_seguridad',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "eventos_seguridad";

INSERT INTO claves_simples SELECT 'categorias_recursos',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "categorias_recursos";

INSERT INTO claves_simples SELECT 'subcategorias_recursos',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "subcategorias_recursos";

INSERT INTO claves_simples SELECT 'recursos',id::text,row_number() OVER(ORDER BY codigo,id::text)::integer FROM "recursos";

INSERT INTO claves_simples SELECT 'lotes_recursos',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "lotes_recursos";

INSERT INTO claves_simples SELECT 'existencias',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "existencias";

INSERT INTO claves_simples SELECT 'prestamos',id::text,numero::integer FROM "prestamos";

INSERT INTO claves_simples SELECT 'detalle_prestamos',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "detalle_prestamos";

INSERT INTO claves_simples SELECT 'entregas',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "entregas";

INSERT INTO claves_simples SELECT 'detalle_entregas',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "detalle_entregas";

INSERT INTO claves_simples SELECT 'devoluciones',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "devoluciones";

INSERT INTO claves_simples SELECT 'detalle_devoluciones',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "detalle_devoluciones";

INSERT INTO claves_simples SELECT 'novedades',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "novedades";

INSERT INTO claves_simples SELECT 'traslados',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "traslados";

INSERT INTO claves_simples SELECT 'detalle_traslados',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "detalle_traslados";

INSERT INTO claves_simples SELECT 'bajas',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "bajas";

INSERT INTO claves_simples SELECT 'detalle_bajas',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "detalle_bajas";

INSERT INTO claves_simples SELECT 'mantenimientos',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "mantenimientos";

INSERT INTO claves_simples SELECT 'detalle_mantenimientos',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "detalle_mantenimientos";

INSERT INTO claves_simples SELECT 'movimientos_inventario',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "movimientos_inventario";

INSERT INTO claves_simples SELECT 'alertas',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "alertas";

INSERT INTO claves_simples SELECT 'notificaciones',id::text,row_number() OVER(ORDER BY creado_en,id::text)::integer FROM "notificaciones";

INSERT INTO claves_simples SELECT 'intentos_notificacion',id::text,row_number() OVER(ORDER BY fecha,id::text)::integer FROM "intentos_notificacion";

INSERT INTO claves_simples SELECT 'configuraciones',id::text,row_number() OVER(ORDER BY id::text)::integer FROM "configuraciones";

INSERT INTO correlaciones_simples SELECT anterior,row_number() OVER(ORDER BY anterior)::integer FROM (SELECT correlacion_id::text anterior FROM "auditoria" WHERE correlacion_id IS NOT NULL UNION SELECT correlacion_id::text anterior FROM "eventos_seguridad" WHERE correlacion_id IS NOT NULL UNION SELECT correlacion_id::text anterior FROM "logs_tecnicos" WHERE correlacion_id IS NOT NULL UNION SELECT correlacion_id::text anterior FROM "movimientos_inventario" WHERE correlacion_id IS NOT NULL) r;

INSERT INTO operaciones_sistema(id,descripcion) SELECT nuevo,'Operación migrada '||nuevo FROM correlaciones_simples;

INSERT INTO referencias_anteriores(entidad,referencia_anterior,referencia_actual) SELECT entidad,anterior,nuevo::text FROM claves_simples;

INSERT INTO referencias_anteriores(entidad,referencia_anterior,referencia_actual,migrado_en) SELECT 'usuarios',uuid_anterior::text,usuario_cedula,migrado_en FROM usuarios_identificadores_anteriores;

INSERT INTO referencias_anteriores(entidad,referencia_anterior,referencia_actual) SELECT 'operaciones_sistema',anterior,nuevo::text FROM correlaciones_simples;

DROP VIEW "vista_permisos_contexto";

DROP VIEW "vista_prestamos_detalle";

DROP VIEW "vista_auditoria_usuarios";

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

ALTER TABLE "permisos" DISABLE TRIGGER USER;

ALTER TABLE "prestamos" DISABLE TRIGGER USER;

ALTER TABLE "programas_academicos" DISABLE TRIGGER USER;

ALTER TABLE "recuperaciones_contrasena" DISABLE TRIGGER USER;

ALTER TABLE "recursos" DISABLE TRIGGER USER;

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

ALTER TABLE "usuarios_identificadores_anteriores" DISABLE TRIGGER USER;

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

ALTER TABLE "usuarios_identificadores_anteriores" DROP CONSTRAINT "usuarios_identificadores_anteriores_usuario_cedula_fkey";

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

DROP INDEX usuario_roles_asignacion_unica;

ALTER TABLE "sedes" ALTER COLUMN id TYPE text USING id::text;

UPDATE "sedes" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='sedes' AND r.id=m.anterior;

ALTER TABLE "sedes" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "sedes_id_seq" AS integer OWNED BY "sedes".id;

ALTER TABLE "sedes" ALTER COLUMN id SET DEFAULT nextval('public.sedes_id_seq'::regclass);

SELECT setval('public.sedes_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "sedes";

ALTER TABLE "laboratorios" ALTER COLUMN id TYPE text USING id::text;

UPDATE "laboratorios" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='laboratorios' AND r.id=m.anterior;

ALTER TABLE "laboratorios" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "laboratorios_id_seq" AS integer OWNED BY "laboratorios".id;

ALTER TABLE "laboratorios" ALTER COLUMN id SET DEFAULT nextval('public.laboratorios_id_seq'::regclass);

SELECT setval('public.laboratorios_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "laboratorios";

ALTER TABLE "roles" ALTER COLUMN id TYPE text USING id::text;

UPDATE "roles" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='roles' AND r.id=m.anterior;

ALTER TABLE "roles" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "roles_id_seq" AS integer OWNED BY "roles".id;

ALTER TABLE "roles" ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);

SELECT setval('public.roles_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "roles";

ALTER TABLE "usuario_roles" ALTER COLUMN id TYPE text USING id::text;

UPDATE "usuario_roles" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='usuario_roles' AND r.id=m.anterior;

ALTER TABLE "usuario_roles" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "usuario_roles_id_seq" AS integer OWNED BY "usuario_roles".id;

ALTER TABLE "usuario_roles" ALTER COLUMN id SET DEFAULT nextval('public.usuario_roles_id_seq'::regclass);

SELECT setval('public.usuario_roles_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "usuario_roles";

ALTER TABLE "auditoria" ALTER COLUMN id TYPE text USING id::text;

UPDATE "auditoria" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='auditoria' AND r.id=m.anterior;

ALTER TABLE "auditoria" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "auditoria_id_seq" AS integer OWNED BY "auditoria".id;

ALTER TABLE "auditoria" ALTER COLUMN id SET DEFAULT nextval('public.auditoria_id_seq'::regclass);

SELECT setval('public.auditoria_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "auditoria";

ALTER TABLE "programas_academicos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "programas_academicos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='programas_academicos' AND r.id=m.anterior;

ALTER TABLE "programas_academicos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "programas_academicos_id_seq" AS integer OWNED BY "programas_academicos".id;

ALTER TABLE "programas_academicos" ALTER COLUMN id SET DEFAULT nextval('public.programas_academicos_id_seq'::regclass);

SELECT setval('public.programas_academicos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "programas_academicos";

ALTER TABLE "usuario_programas" ALTER COLUMN id TYPE text USING id::text;

UPDATE "usuario_programas" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='usuario_programas' AND r.id=m.anterior;

ALTER TABLE "usuario_programas" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "usuario_programas_id_seq" AS integer OWNED BY "usuario_programas".id;

ALTER TABLE "usuario_programas" ALTER COLUMN id SET DEFAULT nextval('public.usuario_programas_id_seq'::regclass);

SELECT setval('public.usuario_programas_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "usuario_programas";

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN id TYPE text USING id::text;

UPDATE "vinculaciones_usuario" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='vinculaciones_usuario' AND r.id=m.anterior;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "vinculaciones_usuario_id_seq" AS integer OWNED BY "vinculaciones_usuario".id;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN id SET DEFAULT nextval('public.vinculaciones_usuario_id_seq'::regclass);

SELECT setval('public.vinculaciones_usuario_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "vinculaciones_usuario";

ALTER TABLE "permisos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "permisos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='permisos' AND r.id=m.anterior;

ALTER TABLE "permisos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "permisos_id_seq" AS integer OWNED BY "permisos".id;

ALTER TABLE "permisos" ALTER COLUMN id SET DEFAULT nextval('public.permisos_id_seq'::regclass);

SELECT setval('public.permisos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "permisos";

ALTER TABLE "rol_permisos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "rol_permisos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='rol_permisos' AND r.id=m.anterior;

ALTER TABLE "rol_permisos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "rol_permisos_id_seq" AS integer OWNED BY "rol_permisos".id;

ALTER TABLE "rol_permisos" ALTER COLUMN id SET DEFAULT nextval('public.rol_permisos_id_seq'::regclass);

SELECT setval('public.rol_permisos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "rol_permisos";

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "usuario_rol_permisos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='usuario_rol_permisos' AND r.id=m.anterior;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "usuario_rol_permisos_id_seq" AS integer OWNED BY "usuario_rol_permisos".id;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN id SET DEFAULT nextval('public.usuario_rol_permisos_id_seq'::regclass);

SELECT setval('public.usuario_rol_permisos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "usuario_rol_permisos";

ALTER TABLE "sesiones" ALTER COLUMN id TYPE text USING id::text;

UPDATE "sesiones" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesiones' AND r.id=m.anterior;

ALTER TABLE "sesiones" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "sesiones_id_seq" AS integer OWNED BY "sesiones".id;

ALTER TABLE "sesiones" ALTER COLUMN id SET DEFAULT nextval('public.sesiones_id_seq'::regclass);

SELECT setval('public.sesiones_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "sesiones";

ALTER TABLE "sesion_contextos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "sesion_contextos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r.id=m.anterior;

ALTER TABLE "sesion_contextos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "sesion_contextos_id_seq" AS integer OWNED BY "sesion_contextos".id;

ALTER TABLE "sesion_contextos" ALTER COLUMN id SET DEFAULT nextval('public.sesion_contextos_id_seq'::regclass);

SELECT setval('public.sesion_contextos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "sesion_contextos";

ALTER TABLE "logs_tecnicos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "logs_tecnicos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='logs_tecnicos' AND r.id=m.anterior;

ALTER TABLE "logs_tecnicos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "logs_tecnicos_id_seq" AS integer OWNED BY "logs_tecnicos".id;

ALTER TABLE "logs_tecnicos" ALTER COLUMN id SET DEFAULT nextval('public.logs_tecnicos_id_seq'::regclass);

SELECT setval('public.logs_tecnicos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "logs_tecnicos";

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN id TYPE text USING id::text;

UPDATE "recuperaciones_contrasena" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='recuperaciones_contrasena' AND r.id=m.anterior;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "recuperaciones_contrasena_id_seq" AS integer OWNED BY "recuperaciones_contrasena".id;

ALTER TABLE "recuperaciones_contrasena" ALTER COLUMN id SET DEFAULT nextval('public.recuperaciones_contrasena_id_seq'::regclass);

SELECT setval('public.recuperaciones_contrasena_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "recuperaciones_contrasena";

ALTER TABLE "eventos_seguridad" ALTER COLUMN id TYPE text USING id::text;

UPDATE "eventos_seguridad" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='eventos_seguridad' AND r.id=m.anterior;

ALTER TABLE "eventos_seguridad" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "eventos_seguridad_id_seq" AS integer OWNED BY "eventos_seguridad".id;

ALTER TABLE "eventos_seguridad" ALTER COLUMN id SET DEFAULT nextval('public.eventos_seguridad_id_seq'::regclass);

SELECT setval('public.eventos_seguridad_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "eventos_seguridad";

ALTER TABLE "categorias_recursos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "categorias_recursos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='categorias_recursos' AND r.id=m.anterior;

ALTER TABLE "categorias_recursos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "categorias_recursos_id_seq" AS integer OWNED BY "categorias_recursos".id;

ALTER TABLE "categorias_recursos" ALTER COLUMN id SET DEFAULT nextval('public.categorias_recursos_id_seq'::regclass);

SELECT setval('public.categorias_recursos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "categorias_recursos";

ALTER TABLE "subcategorias_recursos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "subcategorias_recursos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='subcategorias_recursos' AND r.id=m.anterior;

ALTER TABLE "subcategorias_recursos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "subcategorias_recursos_id_seq" AS integer OWNED BY "subcategorias_recursos".id;

ALTER TABLE "subcategorias_recursos" ALTER COLUMN id SET DEFAULT nextval('public.subcategorias_recursos_id_seq'::regclass);

SELECT setval('public.subcategorias_recursos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "subcategorias_recursos";

ALTER TABLE "recursos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "recursos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='recursos' AND r.id=m.anterior;

ALTER TABLE "recursos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "recursos_id_seq" AS integer OWNED BY "recursos".id;

ALTER TABLE "recursos" ALTER COLUMN id SET DEFAULT nextval('public.recursos_id_seq'::regclass);

SELECT setval('public.recursos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "recursos";

ALTER TABLE "lotes_recursos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "lotes_recursos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='lotes_recursos' AND r.id=m.anterior;

ALTER TABLE "lotes_recursos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "lotes_recursos_id_seq" AS integer OWNED BY "lotes_recursos".id;

ALTER TABLE "lotes_recursos" ALTER COLUMN id SET DEFAULT nextval('public.lotes_recursos_id_seq'::regclass);

SELECT setval('public.lotes_recursos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "lotes_recursos";

ALTER TABLE "existencias" ALTER COLUMN id TYPE text USING id::text;

UPDATE "existencias" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='existencias' AND r.id=m.anterior;

ALTER TABLE "existencias" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "existencias_id_seq" AS integer OWNED BY "existencias".id;

ALTER TABLE "existencias" ALTER COLUMN id SET DEFAULT nextval('public.existencias_id_seq'::regclass);

SELECT setval('public.existencias_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "existencias";

ALTER TABLE "prestamos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "prestamos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='prestamos' AND r.id=m.anterior;

ALTER TABLE "prestamos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "prestamos_id_seq" AS integer OWNED BY "prestamos".id;

ALTER TABLE "prestamos" ALTER COLUMN id SET DEFAULT nextval('public.prestamos_id_seq'::regclass);

SELECT setval('public.prestamos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "prestamos";

ALTER TABLE "detalle_prestamos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "detalle_prestamos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_prestamos' AND r.id=m.anterior;

ALTER TABLE "detalle_prestamos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "detalle_prestamos_id_seq" AS integer OWNED BY "detalle_prestamos".id;

ALTER TABLE "detalle_prestamos" ALTER COLUMN id SET DEFAULT nextval('public.detalle_prestamos_id_seq'::regclass);

SELECT setval('public.detalle_prestamos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "detalle_prestamos";

ALTER TABLE "entregas" ALTER COLUMN id TYPE text USING id::text;

UPDATE "entregas" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='entregas' AND r.id=m.anterior;

ALTER TABLE "entregas" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "entregas_id_seq" AS integer OWNED BY "entregas".id;

ALTER TABLE "entregas" ALTER COLUMN id SET DEFAULT nextval('public.entregas_id_seq'::regclass);

SELECT setval('public.entregas_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "entregas";

ALTER TABLE "detalle_entregas" ALTER COLUMN id TYPE text USING id::text;

UPDATE "detalle_entregas" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_entregas' AND r.id=m.anterior;

ALTER TABLE "detalle_entregas" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "detalle_entregas_id_seq" AS integer OWNED BY "detalle_entregas".id;

ALTER TABLE "detalle_entregas" ALTER COLUMN id SET DEFAULT nextval('public.detalle_entregas_id_seq'::regclass);

SELECT setval('public.detalle_entregas_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "detalle_entregas";

ALTER TABLE "devoluciones" ALTER COLUMN id TYPE text USING id::text;

UPDATE "devoluciones" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='devoluciones' AND r.id=m.anterior;

ALTER TABLE "devoluciones" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "devoluciones_id_seq" AS integer OWNED BY "devoluciones".id;

ALTER TABLE "devoluciones" ALTER COLUMN id SET DEFAULT nextval('public.devoluciones_id_seq'::regclass);

SELECT setval('public.devoluciones_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "devoluciones";

ALTER TABLE "detalle_devoluciones" ALTER COLUMN id TYPE text USING id::text;

UPDATE "detalle_devoluciones" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_devoluciones' AND r.id=m.anterior;

ALTER TABLE "detalle_devoluciones" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "detalle_devoluciones_id_seq" AS integer OWNED BY "detalle_devoluciones".id;

ALTER TABLE "detalle_devoluciones" ALTER COLUMN id SET DEFAULT nextval('public.detalle_devoluciones_id_seq'::regclass);

SELECT setval('public.detalle_devoluciones_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "detalle_devoluciones";

ALTER TABLE "novedades" ALTER COLUMN id TYPE text USING id::text;

UPDATE "novedades" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='novedades' AND r.id=m.anterior;

ALTER TABLE "novedades" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "novedades_id_seq" AS integer OWNED BY "novedades".id;

ALTER TABLE "novedades" ALTER COLUMN id SET DEFAULT nextval('public.novedades_id_seq'::regclass);

SELECT setval('public.novedades_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "novedades";

ALTER TABLE "traslados" ALTER COLUMN id TYPE text USING id::text;

UPDATE "traslados" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='traslados' AND r.id=m.anterior;

ALTER TABLE "traslados" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "traslados_id_seq" AS integer OWNED BY "traslados".id;

ALTER TABLE "traslados" ALTER COLUMN id SET DEFAULT nextval('public.traslados_id_seq'::regclass);

SELECT setval('public.traslados_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "traslados";

ALTER TABLE "detalle_traslados" ALTER COLUMN id TYPE text USING id::text;

UPDATE "detalle_traslados" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_traslados' AND r.id=m.anterior;

ALTER TABLE "detalle_traslados" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "detalle_traslados_id_seq" AS integer OWNED BY "detalle_traslados".id;

ALTER TABLE "detalle_traslados" ALTER COLUMN id SET DEFAULT nextval('public.detalle_traslados_id_seq'::regclass);

SELECT setval('public.detalle_traslados_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "detalle_traslados";

ALTER TABLE "bajas" ALTER COLUMN id TYPE text USING id::text;

UPDATE "bajas" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='bajas' AND r.id=m.anterior;

ALTER TABLE "bajas" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "bajas_id_seq" AS integer OWNED BY "bajas".id;

ALTER TABLE "bajas" ALTER COLUMN id SET DEFAULT nextval('public.bajas_id_seq'::regclass);

SELECT setval('public.bajas_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "bajas";

ALTER TABLE "detalle_bajas" ALTER COLUMN id TYPE text USING id::text;

UPDATE "detalle_bajas" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_bajas' AND r.id=m.anterior;

ALTER TABLE "detalle_bajas" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "detalle_bajas_id_seq" AS integer OWNED BY "detalle_bajas".id;

ALTER TABLE "detalle_bajas" ALTER COLUMN id SET DEFAULT nextval('public.detalle_bajas_id_seq'::regclass);

SELECT setval('public.detalle_bajas_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "detalle_bajas";

ALTER TABLE "mantenimientos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "mantenimientos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='mantenimientos' AND r.id=m.anterior;

ALTER TABLE "mantenimientos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "mantenimientos_id_seq" AS integer OWNED BY "mantenimientos".id;

ALTER TABLE "mantenimientos" ALTER COLUMN id SET DEFAULT nextval('public.mantenimientos_id_seq'::regclass);

SELECT setval('public.mantenimientos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "mantenimientos";

ALTER TABLE "detalle_mantenimientos" ALTER COLUMN id TYPE text USING id::text;

UPDATE "detalle_mantenimientos" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_mantenimientos' AND r.id=m.anterior;

ALTER TABLE "detalle_mantenimientos" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "detalle_mantenimientos_id_seq" AS integer OWNED BY "detalle_mantenimientos".id;

ALTER TABLE "detalle_mantenimientos" ALTER COLUMN id SET DEFAULT nextval('public.detalle_mantenimientos_id_seq'::regclass);

SELECT setval('public.detalle_mantenimientos_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "detalle_mantenimientos";

ALTER TABLE "movimientos_inventario" ALTER COLUMN id TYPE text USING id::text;

UPDATE "movimientos_inventario" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='movimientos_inventario' AND r.id=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "movimientos_inventario_id_seq" AS integer OWNED BY "movimientos_inventario".id;

ALTER TABLE "movimientos_inventario" ALTER COLUMN id SET DEFAULT nextval('public.movimientos_inventario_id_seq'::regclass);

SELECT setval('public.movimientos_inventario_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "movimientos_inventario";

ALTER TABLE "alertas" ALTER COLUMN id TYPE text USING id::text;

UPDATE "alertas" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='alertas' AND r.id=m.anterior;

ALTER TABLE "alertas" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "alertas_id_seq" AS integer OWNED BY "alertas".id;

ALTER TABLE "alertas" ALTER COLUMN id SET DEFAULT nextval('public.alertas_id_seq'::regclass);

SELECT setval('public.alertas_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "alertas";

ALTER TABLE "notificaciones" ALTER COLUMN id TYPE text USING id::text;

UPDATE "notificaciones" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='notificaciones' AND r.id=m.anterior;

ALTER TABLE "notificaciones" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "notificaciones_id_seq" AS integer OWNED BY "notificaciones".id;

ALTER TABLE "notificaciones" ALTER COLUMN id SET DEFAULT nextval('public.notificaciones_id_seq'::regclass);

SELECT setval('public.notificaciones_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "notificaciones";

ALTER TABLE "intentos_notificacion" ALTER COLUMN id TYPE text USING id::text;

UPDATE "intentos_notificacion" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='intentos_notificacion' AND r.id=m.anterior;

ALTER TABLE "intentos_notificacion" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "intentos_notificacion_id_seq" AS integer OWNED BY "intentos_notificacion".id;

ALTER TABLE "intentos_notificacion" ALTER COLUMN id SET DEFAULT nextval('public.intentos_notificacion_id_seq'::regclass);

SELECT setval('public.intentos_notificacion_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "intentos_notificacion";

ALTER TABLE "configuraciones" ALTER COLUMN id TYPE text USING id::text;

UPDATE "configuraciones" r SET id=m.nuevo::text FROM claves_simples m WHERE m.entidad='configuraciones' AND r.id=m.anterior;

ALTER TABLE "configuraciones" ALTER COLUMN id TYPE integer USING id::integer;

CREATE SEQUENCE "configuraciones_id_seq" AS integer OWNED BY "configuraciones".id;

ALTER TABLE "configuraciones" ALTER COLUMN id SET DEFAULT nextval('public.configuraciones_id_seq'::regclass);

SELECT setval('public.configuraciones_id_seq'::regclass,coalesce(max(id),0)+1,false) FROM "configuraciones";

ALTER TABLE "alertas" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "alertas" r SET "recurso_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='recursos' AND r."recurso_id"=m.anterior;

ALTER TABLE "alertas" ALTER COLUMN "recurso_id" TYPE integer USING "recurso_id"::integer;

ALTER TABLE "alertas" ALTER COLUMN "lote_id" TYPE text USING "lote_id"::text;

UPDATE "alertas" r SET "lote_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='lotes_recursos' AND r."lote_id"=m.anterior;

ALTER TABLE "alertas" ALTER COLUMN "lote_id" TYPE integer USING "lote_id"::integer;

ALTER TABLE "alertas" ALTER COLUMN "detalle_prestamo_id" TYPE text USING "detalle_prestamo_id"::text;

UPDATE "alertas" r SET "detalle_prestamo_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_prestamos' AND r."detalle_prestamo_id"=m.anterior;

ALTER TABLE "alertas" ALTER COLUMN "detalle_prestamo_id" TYPE integer USING "detalle_prestamo_id"::integer;

ALTER TABLE "auditoria" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "auditoria" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "auditoria" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "auditoria" ALTER COLUMN "correlacion_id" TYPE text USING "correlacion_id"::text;

UPDATE "auditoria" r SET "correlacion_id"=m.nuevo::text FROM correlaciones_simples m WHERE r."correlacion_id"=m.anterior;

ALTER TABLE "auditoria" ALTER COLUMN "correlacion_id" TYPE integer USING "correlacion_id"::integer;

ALTER TABLE "auditoria" RENAME COLUMN "correlacion_id" TO "operacion_id";

ALTER INDEX IF EXISTS "auditoria_correlacion_id_idx" RENAME TO "auditoria_operacion_id_idx";

ALTER TABLE "auditoria" ALTER COLUMN "sesion_id" TYPE text USING "sesion_id"::text;

UPDATE "auditoria" r SET "sesion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesiones' AND r."sesion_id"=m.anterior;

ALTER TABLE "auditoria" ALTER COLUMN "sesion_id" TYPE integer USING "sesion_id"::integer;

ALTER TABLE "bajas" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "bajas" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "bajas" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "detalle_bajas" ALTER COLUMN "baja_id" TYPE text USING "baja_id"::text;

UPDATE "detalle_bajas" r SET "baja_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='bajas' AND r."baja_id"=m.anterior;

ALTER TABLE "detalle_bajas" ALTER COLUMN "baja_id" TYPE integer USING "baja_id"::integer;

ALTER TABLE "detalle_bajas" ALTER COLUMN "existencia_id" TYPE text USING "existencia_id"::text;

UPDATE "detalle_bajas" r SET "existencia_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='existencias' AND r."existencia_id"=m.anterior;

ALTER TABLE "detalle_bajas" ALTER COLUMN "existencia_id" TYPE integer USING "existencia_id"::integer;

ALTER TABLE "detalle_devoluciones" ALTER COLUMN "devolucion_id" TYPE text USING "devolucion_id"::text;

UPDATE "detalle_devoluciones" r SET "devolucion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='devoluciones' AND r."devolucion_id"=m.anterior;

ALTER TABLE "detalle_devoluciones" ALTER COLUMN "devolucion_id" TYPE integer USING "devolucion_id"::integer;

ALTER TABLE "detalle_devoluciones" ALTER COLUMN "detalle_entrega_id" TYPE text USING "detalle_entrega_id"::text;

UPDATE "detalle_devoluciones" r SET "detalle_entrega_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_entregas' AND r."detalle_entrega_id"=m.anterior;

ALTER TABLE "detalle_devoluciones" ALTER COLUMN "detalle_entrega_id" TYPE integer USING "detalle_entrega_id"::integer;

ALTER TABLE "detalle_entregas" ALTER COLUMN "entrega_id" TYPE text USING "entrega_id"::text;

UPDATE "detalle_entregas" r SET "entrega_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='entregas' AND r."entrega_id"=m.anterior;

ALTER TABLE "detalle_entregas" ALTER COLUMN "entrega_id" TYPE integer USING "entrega_id"::integer;

ALTER TABLE "detalle_entregas" ALTER COLUMN "detalle_prestamo_id" TYPE text USING "detalle_prestamo_id"::text;

UPDATE "detalle_entregas" r SET "detalle_prestamo_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_prestamos' AND r."detalle_prestamo_id"=m.anterior;

ALTER TABLE "detalle_entregas" ALTER COLUMN "detalle_prestamo_id" TYPE integer USING "detalle_prestamo_id"::integer;

ALTER TABLE "detalle_entregas" ALTER COLUMN "existencia_id" TYPE text USING "existencia_id"::text;

UPDATE "detalle_entregas" r SET "existencia_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='existencias' AND r."existencia_id"=m.anterior;

ALTER TABLE "detalle_entregas" ALTER COLUMN "existencia_id" TYPE integer USING "existencia_id"::integer;

ALTER TABLE "detalle_mantenimientos" ALTER COLUMN "mantenimiento_id" TYPE text USING "mantenimiento_id"::text;

UPDATE "detalle_mantenimientos" r SET "mantenimiento_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='mantenimientos' AND r."mantenimiento_id"=m.anterior;

ALTER TABLE "detalle_mantenimientos" ALTER COLUMN "mantenimiento_id" TYPE integer USING "mantenimiento_id"::integer;

ALTER TABLE "detalle_mantenimientos" ALTER COLUMN "existencia_id" TYPE text USING "existencia_id"::text;

UPDATE "detalle_mantenimientos" r SET "existencia_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='existencias' AND r."existencia_id"=m.anterior;

ALTER TABLE "detalle_mantenimientos" ALTER COLUMN "existencia_id" TYPE integer USING "existencia_id"::integer;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "prestamo_id" TYPE text USING "prestamo_id"::text;

UPDATE "detalle_prestamos" r SET "prestamo_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='prestamos' AND r."prestamo_id"=m.anterior;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "prestamo_id" TYPE integer USING "prestamo_id"::integer;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "detalle_prestamos" r SET "recurso_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='recursos' AND r."recurso_id"=m.anterior;

ALTER TABLE "detalle_prestamos" ALTER COLUMN "recurso_id" TYPE integer USING "recurso_id"::integer;

ALTER TABLE "detalle_traslados" ALTER COLUMN "traslado_id" TYPE text USING "traslado_id"::text;

UPDATE "detalle_traslados" r SET "traslado_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='traslados' AND r."traslado_id"=m.anterior;

ALTER TABLE "detalle_traslados" ALTER COLUMN "traslado_id" TYPE integer USING "traslado_id"::integer;

ALTER TABLE "detalle_traslados" ALTER COLUMN "existencia_origen_id" TYPE text USING "existencia_origen_id"::text;

UPDATE "detalle_traslados" r SET "existencia_origen_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='existencias' AND r."existencia_origen_id"=m.anterior;

ALTER TABLE "detalle_traslados" ALTER COLUMN "existencia_origen_id" TYPE integer USING "existencia_origen_id"::integer;

ALTER TABLE "devoluciones" ALTER COLUMN "prestamo_id" TYPE text USING "prestamo_id"::text;

UPDATE "devoluciones" r SET "prestamo_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='prestamos' AND r."prestamo_id"=m.anterior;

ALTER TABLE "devoluciones" ALTER COLUMN "prestamo_id" TYPE integer USING "prestamo_id"::integer;

ALTER TABLE "devoluciones" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "devoluciones" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "devoluciones" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "entregas" ALTER COLUMN "prestamo_id" TYPE text USING "prestamo_id"::text;

UPDATE "entregas" r SET "prestamo_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='prestamos' AND r."prestamo_id"=m.anterior;

ALTER TABLE "entregas" ALTER COLUMN "prestamo_id" TYPE integer USING "prestamo_id"::integer;

ALTER TABLE "entregas" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "entregas" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "entregas" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "correlacion_id" TYPE text USING "correlacion_id"::text;

UPDATE "eventos_seguridad" r SET "correlacion_id"=m.nuevo::text FROM correlaciones_simples m WHERE r."correlacion_id"=m.anterior;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "correlacion_id" TYPE integer USING "correlacion_id"::integer;

ALTER TABLE "eventos_seguridad" RENAME COLUMN "correlacion_id" TO "operacion_id";

ALTER INDEX IF EXISTS "eventos_seguridad_correlacion_id_idx" RENAME TO "eventos_seguridad_operacion_id_idx";

ALTER TABLE "eventos_seguridad" ALTER COLUMN "recuperacion_id" TYPE text USING "recuperacion_id"::text;

UPDATE "eventos_seguridad" r SET "recuperacion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='recuperaciones_contrasena' AND r."recuperacion_id"=m.anterior;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "recuperacion_id" TYPE integer USING "recuperacion_id"::integer;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "sesion_id" TYPE text USING "sesion_id"::text;

UPDATE "eventos_seguridad" r SET "sesion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesiones' AND r."sesion_id"=m.anterior;

ALTER TABLE "eventos_seguridad" ALTER COLUMN "sesion_id" TYPE integer USING "sesion_id"::integer;

ALTER TABLE "existencias" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "existencias" r SET "recurso_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='recursos' AND r."recurso_id"=m.anterior;

ALTER TABLE "existencias" ALTER COLUMN "recurso_id" TYPE integer USING "recurso_id"::integer;

ALTER TABLE "existencias" ALTER COLUMN "lote_id" TYPE text USING "lote_id"::text;

UPDATE "existencias" r SET "lote_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='lotes_recursos' AND r."lote_id"=m.anterior;

ALTER TABLE "existencias" ALTER COLUMN "lote_id" TYPE integer USING "lote_id"::integer;

ALTER TABLE "existencias" ALTER COLUMN "laboratorio_id" TYPE text USING "laboratorio_id"::text;

UPDATE "existencias" r SET "laboratorio_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='laboratorios' AND r."laboratorio_id"=m.anterior;

ALTER TABLE "existencias" ALTER COLUMN "laboratorio_id" TYPE integer USING "laboratorio_id"::integer;

ALTER TABLE "intentos_notificacion" ALTER COLUMN "notificacion_id" TYPE text USING "notificacion_id"::text;

UPDATE "intentos_notificacion" r SET "notificacion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='notificaciones' AND r."notificacion_id"=m.anterior;

ALTER TABLE "intentos_notificacion" ALTER COLUMN "notificacion_id" TYPE integer USING "notificacion_id"::integer;

ALTER TABLE "laboratorios" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "laboratorios" r SET "sede_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sedes' AND r."sede_id"=m.anterior;

ALTER TABLE "laboratorios" ALTER COLUMN "sede_id" TYPE integer USING "sede_id"::integer;

ALTER TABLE "logs_tecnicos" ALTER COLUMN "correlacion_id" TYPE text USING "correlacion_id"::text;

UPDATE "logs_tecnicos" r SET "correlacion_id"=m.nuevo::text FROM correlaciones_simples m WHERE r."correlacion_id"=m.anterior;

ALTER TABLE "logs_tecnicos" ALTER COLUMN "correlacion_id" TYPE integer USING "correlacion_id"::integer;

ALTER TABLE "logs_tecnicos" RENAME COLUMN "correlacion_id" TO "operacion_id";

ALTER INDEX IF EXISTS "logs_tecnicos_correlacion_id_idx" RENAME TO "logs_tecnicos_operacion_id_idx";

ALTER TABLE "logs_tecnicos" ALTER COLUMN "sesion_id" TYPE text USING "sesion_id"::text;

UPDATE "logs_tecnicos" r SET "sesion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesiones' AND r."sesion_id"=m.anterior;

ALTER TABLE "logs_tecnicos" ALTER COLUMN "sesion_id" TYPE integer USING "sesion_id"::integer;

ALTER TABLE "logs_tecnicos" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "logs_tecnicos" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "logs_tecnicos" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recurso_id" TYPE text USING "recurso_id"::text;

UPDATE "lotes_recursos" r SET "recurso_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='recursos' AND r."recurso_id"=m.anterior;

ALTER TABLE "lotes_recursos" ALTER COLUMN "recurso_id" TYPE integer USING "recurso_id"::integer;

ALTER TABLE "lotes_recursos" ALTER COLUMN "laboratorio_ingreso_id" TYPE text USING "laboratorio_ingreso_id"::text;

UPDATE "lotes_recursos" r SET "laboratorio_ingreso_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='laboratorios' AND r."laboratorio_ingreso_id"=m.anterior;

ALTER TABLE "lotes_recursos" ALTER COLUMN "laboratorio_ingreso_id" TYPE integer USING "laboratorio_ingreso_id"::integer;

ALTER TABLE "mantenimientos" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "mantenimientos" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "mantenimientos" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "correlacion_id" TYPE text USING "correlacion_id"::text;

UPDATE "movimientos_inventario" r SET "correlacion_id"=m.nuevo::text FROM correlaciones_simples m WHERE r."correlacion_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "correlacion_id" TYPE integer USING "correlacion_id"::integer;

ALTER TABLE "movimientos_inventario" RENAME COLUMN "correlacion_id" TO "operacion_id";

ALTER INDEX IF EXISTS "movimientos_inventario_correlacion_id_idx" RENAME TO "movimientos_inventario_operacion_id_idx";

ALTER TABLE "movimientos_inventario" ALTER COLUMN "existencia_id" TYPE text USING "existencia_id"::text;

UPDATE "movimientos_inventario" r SET "existencia_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='existencias' AND r."existencia_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "existencia_id" TYPE integer USING "existencia_id"::integer;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "movimientos_inventario" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_entrega_id" TYPE text USING "detalle_entrega_id"::text;

UPDATE "movimientos_inventario" r SET "detalle_entrega_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_entregas' AND r."detalle_entrega_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_entrega_id" TYPE integer USING "detalle_entrega_id"::integer;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_devolucion_id" TYPE text USING "detalle_devolucion_id"::text;

UPDATE "movimientos_inventario" r SET "detalle_devolucion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_devoluciones' AND r."detalle_devolucion_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_devolucion_id" TYPE integer USING "detalle_devolucion_id"::integer;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_traslado_id" TYPE text USING "detalle_traslado_id"::text;

UPDATE "movimientos_inventario" r SET "detalle_traslado_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_traslados' AND r."detalle_traslado_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_traslado_id" TYPE integer USING "detalle_traslado_id"::integer;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_baja_id" TYPE text USING "detalle_baja_id"::text;

UPDATE "movimientos_inventario" r SET "detalle_baja_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_bajas' AND r."detalle_baja_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_baja_id" TYPE integer USING "detalle_baja_id"::integer;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_mantenimiento_id" TYPE text USING "detalle_mantenimiento_id"::text;

UPDATE "movimientos_inventario" r SET "detalle_mantenimiento_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_mantenimientos' AND r."detalle_mantenimiento_id"=m.anterior;

ALTER TABLE "movimientos_inventario" ALTER COLUMN "detalle_mantenimiento_id" TYPE integer USING "detalle_mantenimiento_id"::integer;

ALTER TABLE "notificaciones" ALTER COLUMN "alerta_id" TYPE text USING "alerta_id"::text;

UPDATE "notificaciones" r SET "alerta_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='alertas' AND r."alerta_id"=m.anterior;

ALTER TABLE "notificaciones" ALTER COLUMN "alerta_id" TYPE integer USING "alerta_id"::integer;

ALTER TABLE "novedades" ALTER COLUMN "detalle_devolucion_id" TYPE text USING "detalle_devolucion_id"::text;

UPDATE "novedades" r SET "detalle_devolucion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_devoluciones' AND r."detalle_devolucion_id"=m.anterior;

ALTER TABLE "novedades" ALTER COLUMN "detalle_devolucion_id" TYPE integer USING "detalle_devolucion_id"::integer;

ALTER TABLE "novedades" ALTER COLUMN "detalle_prestamo_id" TYPE text USING "detalle_prestamo_id"::text;

UPDATE "novedades" r SET "detalle_prestamo_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='detalle_prestamos' AND r."detalle_prestamo_id"=m.anterior;

ALTER TABLE "novedades" ALTER COLUMN "detalle_prestamo_id" TYPE integer USING "detalle_prestamo_id"::integer;

ALTER TABLE "prestamos" ALTER COLUMN "laboratorio_id" TYPE text USING "laboratorio_id"::text;

UPDATE "prestamos" r SET "laboratorio_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='laboratorios' AND r."laboratorio_id"=m.anterior;

ALTER TABLE "prestamos" ALTER COLUMN "laboratorio_id" TYPE integer USING "laboratorio_id"::integer;

ALTER TABLE "prestamos" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "prestamos" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "prestamos" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "programas_academicos" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "programas_academicos" r SET "sede_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sedes' AND r."sede_id"=m.anterior;

ALTER TABLE "programas_academicos" ALTER COLUMN "sede_id" TYPE integer USING "sede_id"::integer;

ALTER TABLE "recursos" ALTER COLUMN "categoria_id" TYPE text USING "categoria_id"::text;

UPDATE "recursos" r SET "categoria_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='categorias_recursos' AND r."categoria_id"=m.anterior;

ALTER TABLE "recursos" ALTER COLUMN "categoria_id" TYPE integer USING "categoria_id"::integer;

ALTER TABLE "recursos" ALTER COLUMN "subcategoria_id" TYPE text USING "subcategoria_id"::text;

UPDATE "recursos" r SET "subcategoria_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='subcategorias_recursos' AND r."subcategoria_id"=m.anterior;

ALTER TABLE "recursos" ALTER COLUMN "subcategoria_id" TYPE integer USING "subcategoria_id"::integer;

ALTER TABLE "rol_permisos" ALTER COLUMN "rol_id" TYPE text USING "rol_id"::text;

UPDATE "rol_permisos" r SET "rol_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='roles' AND r."rol_id"=m.anterior;

ALTER TABLE "rol_permisos" ALTER COLUMN "rol_id" TYPE integer USING "rol_id"::integer;

ALTER TABLE "rol_permisos" ALTER COLUMN "permiso_id" TYPE text USING "permiso_id"::text;

UPDATE "rol_permisos" r SET "permiso_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='permisos' AND r."permiso_id"=m.anterior;

ALTER TABLE "rol_permisos" ALTER COLUMN "permiso_id" TYPE integer USING "permiso_id"::integer;

ALTER TABLE "sesion_contextos" ALTER COLUMN "sesion_id" TYPE text USING "sesion_id"::text;

UPDATE "sesion_contextos" r SET "sesion_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesiones' AND r."sesion_id"=m.anterior;

ALTER TABLE "sesion_contextos" ALTER COLUMN "sesion_id" TYPE integer USING "sesion_id"::integer;

ALTER TABLE "sesion_contextos" ALTER COLUMN "usuario_rol_id" TYPE text USING "usuario_rol_id"::text;

UPDATE "sesion_contextos" r SET "usuario_rol_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='usuario_roles' AND r."usuario_rol_id"=m.anterior;

ALTER TABLE "sesion_contextos" ALTER COLUMN "usuario_rol_id" TYPE integer USING "usuario_rol_id"::integer;

ALTER TABLE "subcategorias_recursos" ALTER COLUMN "categoria_id" TYPE text USING "categoria_id"::text;

UPDATE "subcategorias_recursos" r SET "categoria_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='categorias_recursos' AND r."categoria_id"=m.anterior;

ALTER TABLE "subcategorias_recursos" ALTER COLUMN "categoria_id" TYPE integer USING "categoria_id"::integer;

ALTER TABLE "traslados" ALTER COLUMN "laboratorio_origen_id" TYPE text USING "laboratorio_origen_id"::text;

UPDATE "traslados" r SET "laboratorio_origen_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='laboratorios' AND r."laboratorio_origen_id"=m.anterior;

ALTER TABLE "traslados" ALTER COLUMN "laboratorio_origen_id" TYPE integer USING "laboratorio_origen_id"::integer;

ALTER TABLE "traslados" ALTER COLUMN "laboratorio_destino_id" TYPE text USING "laboratorio_destino_id"::text;

UPDATE "traslados" r SET "laboratorio_destino_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='laboratorios' AND r."laboratorio_destino_id"=m.anterior;

ALTER TABLE "traslados" ALTER COLUMN "laboratorio_destino_id" TYPE integer USING "laboratorio_destino_id"::integer;

ALTER TABLE "traslados" ALTER COLUMN "contexto_id" TYPE text USING "contexto_id"::text;

UPDATE "traslados" r SET "contexto_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sesion_contextos' AND r."contexto_id"=m.anterior;

ALTER TABLE "traslados" ALTER COLUMN "contexto_id" TYPE integer USING "contexto_id"::integer;

ALTER TABLE "usuario_programas" ALTER COLUMN "programa_id" TYPE text USING "programa_id"::text;

UPDATE "usuario_programas" r SET "programa_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='programas_academicos' AND r."programa_id"=m.anterior;

ALTER TABLE "usuario_programas" ALTER COLUMN "programa_id" TYPE integer USING "programa_id"::integer;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "usuario_rol_id" TYPE text USING "usuario_rol_id"::text;

UPDATE "usuario_rol_permisos" r SET "usuario_rol_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='usuario_roles' AND r."usuario_rol_id"=m.anterior;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "usuario_rol_id" TYPE integer USING "usuario_rol_id"::integer;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "permiso_id" TYPE text USING "permiso_id"::text;

UPDATE "usuario_rol_permisos" r SET "permiso_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='permisos' AND r."permiso_id"=m.anterior;

ALTER TABLE "usuario_rol_permisos" ALTER COLUMN "permiso_id" TYPE integer USING "permiso_id"::integer;

ALTER TABLE "usuario_roles" ALTER COLUMN "rol_id" TYPE text USING "rol_id"::text;

UPDATE "usuario_roles" r SET "rol_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='roles' AND r."rol_id"=m.anterior;

ALTER TABLE "usuario_roles" ALTER COLUMN "rol_id" TYPE integer USING "rol_id"::integer;

ALTER TABLE "usuario_roles" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "usuario_roles" r SET "sede_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sedes' AND r."sede_id"=m.anterior;

ALTER TABLE "usuario_roles" ALTER COLUMN "sede_id" TYPE integer USING "sede_id"::integer;

ALTER TABLE "usuario_roles" ALTER COLUMN "laboratorio_id" TYPE text USING "laboratorio_id"::text;

UPDATE "usuario_roles" r SET "laboratorio_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='laboratorios' AND r."laboratorio_id"=m.anterior;

ALTER TABLE "usuario_roles" ALTER COLUMN "laboratorio_id" TYPE integer USING "laboratorio_id"::integer;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "sede_id" TYPE text USING "sede_id"::text;

UPDATE "vinculaciones_usuario" r SET "sede_id"=m.nuevo::text FROM claves_simples m WHERE m.entidad='sedes' AND r."sede_id"=m.anterior;

ALTER TABLE "vinculaciones_usuario" ALTER COLUMN "sede_id" TYPE integer USING "sede_id"::integer;

UPDATE auditoria a SET entidad_id=m.referencia_actual FROM referencias_anteriores m WHERE a.entidad=m.entidad AND a.entidad_id=m.referencia_anterior;

ALTER TABLE auditoria ADD COLUMN referencia_legible varchar(250);

ALTER TABLE prestamos DROP COLUMN numero;

DROP TABLE usuarios_identificadores_anteriores;

SELECT setval('operaciones_sistema_id_seq',coalesce(max(id),0)+1,false) FROM operaciones_sistema;

CREATE UNIQUE INDEX usuario_roles_asignacion_unica ON usuario_roles(usuario_cedula,rol_id,COALESCE(sede_id,0),COALESCE(laboratorio_id,0));

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_detalle_prestamo_id_fkey" FOREIGN KEY (detalle_prestamo_id) REFERENCES detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_lote_id_fkey" FOREIGN KEY (lote_id) REFERENCES lotes_recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_recurso_id_fkey" FOREIGN KEY (recurso_id) REFERENCES recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_resuelto_por_cedula_fkey" FOREIGN KEY (resuelto_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_registrado_por_cedula_fkey" FOREIGN KEY (registrado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "configuraciones" ADD CONSTRAINT "configuraciones_actualizado_por_cedula_fkey" FOREIGN KEY (actualizado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_baja_id_fkey" FOREIGN KEY (baja_id) REFERENCES bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_detalle_entrega_id_fkey" FOREIGN KEY (detalle_entrega_id) REFERENCES detalle_entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_devolucion_id_fkey" FOREIGN KEY (devolucion_id) REFERENCES devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_detalle_prestamo_id_fkey" FOREIGN KEY (detalle_prestamo_id) REFERENCES detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_entrega_id_fkey" FOREIGN KEY (entrega_id) REFERENCES entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_mantenimiento_id_fkey" FOREIGN KEY (mantenimiento_id) REFERENCES mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_agregado_por_cedula_fkey" FOREIGN KEY (agregado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_prestamo_id_fkey" FOREIGN KEY (prestamo_id) REFERENCES prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_recurso_id_fkey" FOREIGN KEY (recurso_id) REFERENCES recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_existencia_origen_id_fkey" FOREIGN KEY (existencia_origen_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_traslado_id_fkey" FOREIGN KEY (traslado_id) REFERENCES traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_devuelto_por_cedula_fkey" FOREIGN KEY (devuelto_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_prestamo_id_fkey" FOREIGN KEY (prestamo_id) REFERENCES prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_recibido_por_cedula_fkey" FOREIGN KEY (recibido_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_entregado_por_cedula_fkey" FOREIGN KEY (entregado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_prestamo_id_fkey" FOREIGN KEY (prestamo_id) REFERENCES prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_recibido_por_cedula_fkey" FOREIGN KEY (recibido_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_actor_cedula_fkey" FOREIGN KEY (actor_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_recuperacion_id_fkey" FOREIGN KEY (recuperacion_id) REFERENCES recuperaciones_contrasena(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencia_lote_coherente" FOREIGN KEY (lote_id, recurso_id) REFERENCES lotes_recursos(id, recurso_id) ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_laboratorio_id_fkey" FOREIGN KEY (laboratorio_id) REFERENCES laboratorios(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_lote_id_fkey" FOREIGN KEY (lote_id) REFERENCES lotes_recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_recurso_id_fkey" FOREIGN KEY (recurso_id) REFERENCES recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "intentos_notificacion" ADD CONSTRAINT "intentos_notificacion_notificacion_id_fkey" FOREIGN KEY (notificacion_id) REFERENCES notificaciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "laboratorios" ADD CONSTRAINT "laboratorios_sede_id_fkey" FOREIGN KEY (sede_id) REFERENCES sedes(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_laboratorio_ingreso_id_fkey" FOREIGN KEY (laboratorio_ingreso_id) REFERENCES laboratorios(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_recibido_por_cedula_fkey" FOREIGN KEY (recibido_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_recurso_id_fkey" FOREIGN KEY (recurso_id) REFERENCES recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_registrado_por_cedula_fkey" FOREIGN KEY (registrado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_actor_cedula_fkey" FOREIGN KEY (actor_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_baja_id_fkey" FOREIGN KEY (detalle_baja_id) REFERENCES detalle_bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_devolucion_id_fkey" FOREIGN KEY (detalle_devolucion_id) REFERENCES detalle_devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_entrega_id_fkey" FOREIGN KEY (detalle_entrega_id) REFERENCES detalle_entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_mantenimiento_id_fkey" FOREIGN KEY (detalle_mantenimiento_id) REFERENCES detalle_mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_traslado_id_fkey" FOREIGN KEY (detalle_traslado_id) REFERENCES detalle_traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_alerta_id_fkey" FOREIGN KEY (alerta_id) REFERENCES alertas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_devolucion_id_fkey" FOREIGN KEY (detalle_devolucion_id) REFERENCES detalle_devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_prestamo_id_fkey" FOREIGN KEY (detalle_prestamo_id) REFERENCES detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_prestatario_cedula_fkey" FOREIGN KEY (prestatario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_reportado_por_cedula_fkey" FOREIGN KEY (reportado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_aprobado_por_cedula_fkey" FOREIGN KEY (aprobado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_laboratorio_id_fkey" FOREIGN KEY (laboratorio_id) REFERENCES laboratorios(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_solicitante_cedula_fkey" FOREIGN KEY (solicitante_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "programas_academicos" ADD CONSTRAINT "programas_academicos_sede_id_fkey" FOREIGN KEY (sede_id) REFERENCES sedes(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_iniciado_por_cedula_fkey" FOREIGN KEY (iniciado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recursos" ADD CONSTRAINT "recurso_subcategoria_coherente" FOREIGN KEY (subcategoria_id, categoria_id) REFERENCES subcategorias_recursos(id, categoria_id) ON DELETE RESTRICT;

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_categoria_id_fkey" FOREIGN KEY (categoria_id) REFERENCES categorias_recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_subcategoria_id_fkey" FOREIGN KEY (subcategoria_id) REFERENCES subcategorias_recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_permiso_id_fkey" FOREIGN KEY (permiso_id) REFERENCES permisos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_rol_id_fkey" FOREIGN KEY (rol_id) REFERENCES roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_usuario_rol_id_fkey" FOREIGN KEY (usuario_rol_id) REFERENCES usuario_roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "sesiones" ADD CONSTRAINT "sesiones_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "subcategorias_recursos" ADD CONSTRAINT "subcategorias_recursos_categoria_id_fkey" FOREIGN KEY (categoria_id) REFERENCES categorias_recursos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_destino_id_fkey" FOREIGN KEY (laboratorio_destino_id) REFERENCES laboratorios(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_origen_id_fkey" FOREIGN KEY (laboratorio_origen_id) REFERENCES laboratorios(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_recibido_por_cedula_fkey" FOREIGN KEY (recibido_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_solicitado_por_cedula_fkey" FOREIGN KEY (solicitado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_programa_id_fkey" FOREIGN KEY (programa_id) REFERENCES programas_academicos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_otorgado_por_cedula_fkey" FOREIGN KEY (otorgado_por_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_permiso_id_fkey" FOREIGN KEY (permiso_id) REFERENCES permisos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_usuario_rol_id_fkey" FOREIGN KEY (usuario_rol_id) REFERENCES usuario_roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_laboratorio_id_fkey" FOREIGN KEY (laboratorio_id) REFERENCES laboratorios(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_rol_id_fkey" FOREIGN KEY (rol_id) REFERENCES roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_sede_id_fkey" FOREIGN KEY (sede_id) REFERENCES sedes(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_sede_id_fkey" FOREIGN KEY (sede_id) REFERENCES sedes(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_usuario_cedula_fkey" FOREIGN KEY (usuario_cedula) REFERENCES usuarios(cedula) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "alertas" ADD CONSTRAINT "alerta_objetivo" CHECK ((num_nonnulls(recurso_id, lote_id, detalle_prestamo_id) >= 1));

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "baja_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "devolucion_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "devolucion_sin_uso_buen_estado" CHECK (((NOT sin_uso) OR (condicion = 'GOOD'::"ReturnCondition")));

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "entrega_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "mantenimiento_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "solicitud_cantidad_positiva" CHECK ((cantidad_solicitada > (0)::numeric));

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "traslado_cantidades" CHECK (((cantidad_enviada > (0)::numeric) AND ((cantidad_recibida IS NULL) OR ((cantidad_recibida >= (0)::numeric) AND (cantidad_recibida <= cantidad_enviada)))));

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_no_negativas" CHECK ((LEAST(disponible, prestado, mantenimiento, en_transito, baja, consumido) >= (0)::numeric));

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lote_cantidad_positiva" CHECK ((cantidad_ingreso > (0)::numeric));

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

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamo_fechas" CHECK ((((aprobado_en IS NULL) OR ((aprobado_por_cedula IS NOT NULL) AND (aprobado_en >= solicitado_en))) AND ((cerrado_en IS NULL) OR (cerrado_en >= solicitado_en))));

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperacion_asistida_actor" CHECK (((metodo <> 'ASSISTED'::"RecoveryMethod") OR ((iniciado_por_cedula IS NOT NULL) AND (verificacion_identidad IS NOT NULL))));

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperacion_fechas" CHECK (((expira_en > creado_en) AND ((usado_en IS NULL) OR (usado_en >= creado_en))));

ALTER TABLE "recursos" ADD CONSTRAINT "recurso_limites" CHECK ((((existencia_minima IS NULL) OR (existencia_minima >= (0)::numeric)) AND ((limite_prestamo_segundos IS NULL) OR (limite_prestamo_segundos > 0)) AND ((umbral_mantenimiento_segundos IS NULL) OR (umbral_mantenimiento_segundos > 0))));

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "contexto_fechas" CHECK (((fin IS NULL) OR (fin >= inicio)));

ALTER TABLE "sesiones" ADD CONSTRAINT "sesion_fechas" CHECK (((expira_en > inicio) AND (ultima_actividad >= inicio) AND ((fin IS NULL) OR (fin >= inicio))));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_fechas" CHECK ((((enviado_en IS NULL) OR (enviado_en >= solicitado_en)) AND ((recibido_en IS NULL) OR ((enviado_en IS NOT NULL) AND (recibido_en >= enviado_en)))));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_laboratorios_distintos" CHECK ((laboratorio_origen_id <> laboratorio_destino_id));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_recepcion_completa" CHECK (((estado <> ALL (ARRAY['RECEIVED'::"TransferStatus", 'DISCREPANCY'::"TransferStatus"])) OR ((recibido_por_cedula IS NOT NULL) AND (recibido_en IS NOT NULL))));

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_un_solo_alcance" CHECK ((num_nonnulls(sede_id, laboratorio_id) <= 1));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuario_acceso_completo" CHECK (((NOT activo) OR ((estado_perfil = 'COMPLETE'::"UserProfileStatus") AND (contrasena_hash IS NOT NULL))));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuario_perfil_completo" CHECK (((estado_perfil <> 'COMPLETE'::"UserProfileStatus") OR ((cedula IS NOT NULL) AND (correo IS NOT NULL))));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_cedula_valida" CHECK (((cedula)::text ~ '^[0-9]{5,30}$'::text));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_consentimiento_completo" CHECK (((fecha_consentimiento IS NULL) = (version_consentimiento IS NULL)));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_correo_normalizado" CHECK ((((correo)::text = lower(btrim((correo)::text))) AND (length((correo)::text) > 0)));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_hash_argon2id" CHECK (((contrasena_hash IS NULL) OR ((contrasena_hash)::text ~~ '$argon2id$%'::text)));

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculacion_fechas" CHECK (((fin IS NULL) OR (fin >= inicio)));

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES operaciones_sistema(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES operaciones_sistema(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES operaciones_sistema(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_operacion_id_fkey" FOREIGN KEY(operacion_id) REFERENCES operaciones_sistema(id) ON DELETE RESTRICT ON UPDATE CASCADE;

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
 IF NEW.retornable AND EXISTS(SELECT 1 FROM categorias_recursos WHERE id=NEW.categoria_id AND codigo='CONSUMIBLE') THEN
   RAISE EXCEPTION 'Un consumible no requiere devolucion' USING ERRCODE='23514';
 END IF;
 IF TG_OP='UPDATE' AND (NEW.seguimiento <> OLD.seguimiento OR NEW.categoria_id <> OLD.categoria_id OR NEW.retornable <> OLD.retornable) AND
   (EXISTS(SELECT 1 FROM existencias WHERE recurso_id=OLD.id) OR EXISTS(SELECT 1 FROM detalle_prestamos WHERE recurso_id=OLD.id)) THEN
   RAISE EXCEPTION 'El seguimiento, categoria y devolucion no se cambian despues de registrar operaciones' USING ERRCODE='23514';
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
  IF ROW(NEW.prestamo_id,NEW.recurso_id,NEW.requiere_devolucion) IS DISTINCT FROM ROW(OLD.prestamo_id,OLD.recurso_id,OLD.requiere_devolucion) OR NEW.cantidad_solicitada<(SELECT sum(cantidad) FROM detalle_entregas WHERE detalle_prestamo_id=OLD.id) THEN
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

CREATE OR REPLACE FUNCTION public.proteger_existencias()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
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
 SELECT r.retornable INTO retornable FROM recursos r WHERE r.id=d.recurso_id;
 IF e.prestamo_id<>d.prestamo_id OR s.recurso_id<>d.recurso_id OR s.laboratorio_id<>(SELECT laboratorio_id FROM prestamos WHERE id=d.prestamo_id) OR d.requiere_devolucion<>retornable THEN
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
 IF ROW(NEW.usuario_cedula,NEW.rol_id,NEW.sede_id,NEW.laboratorio_id) IS DISTINCT FROM ROW(OLD.usuario_cedula,OLD.rol_id,OLD.sede_id,OLD.laboratorio_id)
 AND EXISTS(SELECT 1 FROM sesion_contextos WHERE usuario_rol_id=OLD.id) THEN
  RAISE EXCEPTION 'Cree otra asignacion; no cambie la identidad de un rol utilizado' USING ERRCODE='23514';
 END IF;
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

CREATE OR REPLACE FUNCTION public.aplicar_movimiento_inventario()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE q numeric:=NEW.cantidad; a numeric:=NEW.delta_disponible; p numeric:=NEW.delta_prestado;
 m numeric:=NEW.delta_mantenimiento; t numeric:=NEW.delta_transito; b numeric:=NEW.delta_baja; c numeric:=NEW.delta_consumido;
 es_retornable boolean; valido boolean:=false; recurso integer;
BEGIN
 SELECT e.recurso_id,r.retornable INTO recurso,es_retornable FROM existencias e JOIN recursos r ON r.id=e.recurso_id WHERE e.id=NEW.existencia_id;
 PERFORM 1 FROM recursos WHERE id=recurso FOR UPDATE;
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
 SELECT nextval('public.usuario_roles_id_seq'),cuenta,r.id,CURRENT_TIMESTAMP,true FROM roles r
 WHERE r.activo AND NOT EXISTS(SELECT 1 FROM usuario_roles a WHERE a.usuario_cedula=cuenta AND a.rol_id=r.id)
 ON CONFLICT DO NOTHING;
 GET DIAGNOSTICS nuevos=ROW_COUNT;
 IF nuevos+reactivados>0 THEN
  INSERT INTO auditoria(id,usuario_cedula,accion,entidad,entidad_id,detalle,fecha,resultado)
  VALUES(nextval('public.auditoria_id_seq'),NULL,'FULL_ACCESS_ROLE_SYNC','usuarios',cuenta,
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
DECLARE origen integer; limite numeric; acumulado numeric; recurso integer; contexto_usuario text;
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
     JOIN usuarios u ON u.cedula::text = s.usuario_cedula::text AND u.activo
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
 SELECT a.*,CASE WHEN a.entidad='usuarios' THEN a.entidad_id END AS usuario_objeto_cedula
 FROM auditoria a;

CREATE VIEW vista_auditoria_legible AS
SELECT a.id AS registro,a.fecha,coalesce(u.nombre,'Proceso del sistema') AS usuario,
 a.usuario_cedula AS cedula,r.nombre AS rol,coalesce(l.nombre,s.nombre,'General') AS ambito,
 a.accion,a.entidad,a.entidad_id AS registro_afectado,
 coalesce(a.referencia_legible,tu.nombre,ts.nombre,tl.nombre,tr.nombre,tp.descripcion,rc.nombre,
          rr.codigo||' — '||rr.nombre,CASE WHEN pr.id IS NOT NULL THEN 'Préstamo '||pr.id::text END,
          a.entidad||coalesce(' '||a.entidad_id,'')) AS referencia,
 a.resultado,a.sesion_id AS sesion,a.operacion_id AS operacion,a.detalle,a.antes,a.despues
FROM auditoria a
LEFT JOIN usuarios u ON u.cedula=a.usuario_cedula
LEFT JOIN sesion_contextos c ON c.id=a.contexto_id
LEFT JOIN usuario_roles ur ON ur.id=c.usuario_rol_id
LEFT JOIN roles r ON r.id=ur.rol_id
LEFT JOIN laboratorios l ON l.id=ur.laboratorio_id
LEFT JOIN sedes s ON s.id=ur.sede_id
LEFT JOIN usuarios tu ON a.entidad='usuarios' AND tu.cedula=a.entidad_id
LEFT JOIN sedes ts ON a.entidad='sedes' AND ts.id::text=a.entidad_id
LEFT JOIN laboratorios tl ON a.entidad='laboratorios' AND tl.id::text=a.entidad_id
LEFT JOIN roles tr ON a.entidad='roles' AND tr.id::text=a.entidad_id
LEFT JOIN permisos tp ON a.entidad='permisos' AND tp.id::text=a.entidad_id
LEFT JOIN categorias_recursos rc ON a.entidad='categorias_recursos' AND rc.id::text=a.entidad_id
LEFT JOIN recursos rr ON a.entidad='recursos' AND rr.id::text=a.entidad_id
LEFT JOIN prestamos pr ON a.entidad='prestamos' AND pr.id::text=a.entidad_id;

UPDATE auditoria a SET referencia_legible=u.nombre FROM usuarios u WHERE a.entidad='usuarios' AND u.cedula=a.entidad_id;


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

ALTER TABLE "permisos" ENABLE TRIGGER USER;

ALTER TABLE "prestamos" ENABLE TRIGGER USER;

ALTER TABLE "programas_academicos" ENABLE TRIGGER USER;

ALTER TABLE "recuperaciones_contrasena" ENABLE TRIGGER USER;

ALTER TABLE "recursos" ENABLE TRIGGER USER;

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

INSERT INTO auditoria(accion,entidad,referencia_legible,detalle,resultado) VALUES('SIMPLE_IDENTIFIERS_MIGRATION','base_de_datos','Identificadores numéricos y auditoría legible',jsonb_build_object('proceso_sistema',true,'datos_conservados',true),'SUCCESS');

COMMIT;
