BEGIN;

LOCK TABLE "alertas","auditoria","bajas","categorias_recursos","configuraciones","detalle_bajas","detalle_devoluciones","detalle_entregas","detalle_mantenimientos","detalle_prestamos","detalle_traslados","devoluciones","entregas","eventos_seguridad","existencias","imagenes","imagenes_bajas","imagenes_devoluciones","imagenes_entregas","imagenes_laboratorios","imagenes_lotes_recursos","imagenes_mantenimientos","imagenes_novedades","imagenes_recursos","imagenes_traslados","imagenes_unidades_recursos","imagenes_usuarios","intentos_notificacion","laboratorios","logs_tecnicos","lotes_recursos","mantenimientos","movimientos_inventario","notificaciones","novedades","operaciones_sistema","periodos_usuario_programa","permisos","prestamos","programas_academicos","recuperaciones_contrasena","recursos","referencias_anteriores","rol_permisos","roles","sedes","sesion_contextos","sesiones","subcategorias_recursos","traslados","unidades_recursos","usuario_programas","usuario_rol_permisos","usuario_roles","usuarios","vinculaciones_usuario" IN ACCESS EXCLUSIVE MODE;

DROP VIEW "vista_permisos_contexto";

DROP VIEW "vista_auditoria_usuarios";

DROP VIEW "vista_auditoria_legible";

DROP VIEW "vista_unidades_recursos";

DROP VIEW "vista_prestamos_detalle";

ALTER SEQUENCE "alertas_id_seq" OWNED BY NONE;

ALTER SEQUENCE "auditoria_id_seq" OWNED BY NONE;

ALTER SEQUENCE "bajas_id_seq" OWNED BY NONE;

ALTER SEQUENCE "detalle_bajas_id_seq" OWNED BY NONE;

ALTER SEQUENCE "detalle_devoluciones_id_seq" OWNED BY NONE;

ALTER SEQUENCE "detalle_entregas_id_seq" OWNED BY NONE;

ALTER SEQUENCE "detalle_mantenimientos_id_seq" OWNED BY NONE;

ALTER SEQUENCE "detalle_prestamos_id_seq" OWNED BY NONE;

ALTER SEQUENCE "detalle_traslados_id_seq" OWNED BY NONE;

ALTER SEQUENCE "devoluciones_id_seq" OWNED BY NONE;

ALTER SEQUENCE "entregas_id_seq" OWNED BY NONE;

ALTER SEQUENCE "eventos_seguridad_id_seq" OWNED BY NONE;

ALTER SEQUENCE "existencias_id_seq" OWNED BY NONE;

ALTER SEQUENCE "imagenes_id_seq" OWNED BY NONE;

ALTER SEQUENCE "intentos_notificacion_id_seq" OWNED BY NONE;

ALTER SEQUENCE "logs_tecnicos_id_seq" OWNED BY NONE;

ALTER SEQUENCE "mantenimientos_id_seq" OWNED BY NONE;

ALTER SEQUENCE "movimientos_inventario_id_seq" OWNED BY NONE;

ALTER SEQUENCE "notificaciones_id_seq" OWNED BY NONE;

ALTER SEQUENCE "novedades_id_seq" OWNED BY NONE;

ALTER SEQUENCE "operaciones_sistema_id_seq" OWNED BY NONE;

ALTER SEQUENCE "periodos_usuario_programa_id_seq" OWNED BY NONE;

ALTER SEQUENCE "prestamos_id_seq" OWNED BY NONE;

ALTER SEQUENCE "recuperaciones_contrasena_id_seq" OWNED BY NONE;

ALTER SEQUENCE "sesion_contextos_id_seq" OWNED BY NONE;

ALTER SEQUENCE "sesiones_id_seq" OWNED BY NONE;

ALTER SEQUENCE "traslados_id_seq" OWNED BY NONE;

ALTER SEQUENCE "usuario_roles_id_seq" OWNED BY NONE;

ALTER SEQUENCE "vinculaciones_usuario_id_seq" OWNED BY NONE;

CREATE TABLE "__pk_alertas"("id" integer DEFAULT nextval('alertas_id_seq'::regclass) NOT NULL,"tipo" character varying(80) NOT NULL,"estado" "AlertStatus" DEFAULT 'OPEN'::"AlertStatus" NOT NULL,"mensaje" text NOT NULL,"clave_deduplicacion" character varying(180) NOT NULL,"resuelto_en" timestamp(3) with time zone,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"recurso_codigo" text,"lote_codigo" text,"detalle_prestamo_id" integer,"resuelto_por_documento" character varying(30),"resuelto_por_pais" character varying(2),"resuelto_por_tipo_documento" character varying(20));

INSERT INTO "__pk_alertas"("id","tipo","estado","mensaje","clave_deduplicacion","resuelto_en","creado_en","recurso_codigo","lote_codigo","detalle_prestamo_id","resuelto_por_documento","resuelto_por_pais","resuelto_por_tipo_documento") SELECT "id","tipo","estado","mensaje","clave_deduplicacion","resuelto_en","creado_en","recurso_codigo","lote_codigo","detalle_prestamo_id","resuelto_por_documento","resuelto_por_pais","resuelto_por_tipo_documento" FROM "alertas";

CREATE TABLE "__pk_auditoria"("id" integer DEFAULT nextval('auditoria_id_seq'::regclass) NOT NULL,"usuario_documento" character varying(30),"accion" character varying(80) NOT NULL,"entidad" character varying(80) NOT NULL,"entidad_id" character varying(120),"detalle" jsonb,"fecha" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"antes" jsonb,"contexto_id" integer,"operacion_id" integer,"despues" jsonb,"resultado" "OperationResult" DEFAULT 'SUCCESS'::"OperationResult" NOT NULL,"sesion_id" integer,"referencia_legible" character varying(250),"usuario_pais" character varying(2),"usuario_tipo_documento" character varying(20));

INSERT INTO "__pk_auditoria"("id","usuario_documento","accion","entidad","entidad_id","detalle","fecha","antes","contexto_id","operacion_id","despues","resultado","sesion_id","referencia_legible","usuario_pais","usuario_tipo_documento") SELECT "id","usuario_documento","accion","entidad","entidad_id","detalle","fecha","antes","contexto_id","operacion_id","despues","resultado","sesion_id","referencia_legible","usuario_pais","usuario_tipo_documento" FROM "auditoria";

CREATE TABLE "__pk_bajas"("id" integer DEFAULT nextval('bajas_id_seq'::regclass) NOT NULL,"motivo" text NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"registrado_por_documento" character varying(30) NOT NULL,"contexto_id" integer NOT NULL,"registrado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"registrado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_bajas"("id","motivo","creado_en","registrado_por_documento","contexto_id","registrado_por_pais","registrado_por_tipo_documento") SELECT "id","motivo","creado_en","registrado_por_documento","contexto_id","registrado_por_pais","registrado_por_tipo_documento" FROM "bajas";

CREATE TABLE "__pk_categorias_recursos"("codigo" character varying(40) DEFAULT generar_codigo('CAT-','categorias_recursos_codigo_seq'::regclass,3) NOT NULL,"tipo" "ResourceKind" NOT NULL,"nombre" character varying(100) NOT NULL,"activo" boolean DEFAULT true NOT NULL);

INSERT INTO "__pk_categorias_recursos"("codigo","tipo","nombre","activo") SELECT "codigo","tipo","nombre","activo" FROM "categorias_recursos";

CREATE TABLE "__pk_configuraciones"("clave" character varying(100) NOT NULL,"valor" jsonb NOT NULL,"actualizado_en" timestamp(3) with time zone NOT NULL,"actualizado_por_documento" character varying(30) NOT NULL,"actualizado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"actualizado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_configuraciones"("clave","valor","actualizado_en","actualizado_por_documento","actualizado_por_pais","actualizado_por_tipo_documento") SELECT "clave","valor","actualizado_en","actualizado_por_documento","actualizado_por_pais","actualizado_por_tipo_documento" FROM "configuraciones";

CREATE TABLE "__pk_detalle_bajas"("id" integer DEFAULT nextval('detalle_bajas_id_seq'::regclass) NOT NULL,"cantidad" numeric(14,3) NOT NULL,"observaciones" text,"baja_id" integer NOT NULL,"existencia_id" integer NOT NULL);

INSERT INTO "__pk_detalle_bajas"("id","cantidad","observaciones","baja_id","existencia_id") SELECT "id","cantidad","observaciones","baja_id","existencia_id" FROM "detalle_bajas";

CREATE TABLE "__pk_detalle_devoluciones"("id" integer DEFAULT nextval('detalle_devoluciones_id_seq'::regclass) NOT NULL,"cantidad" numeric(14,3) NOT NULL,"condicion" "ReturnCondition" NOT NULL,"observaciones" text,"devolucion_id" integer NOT NULL,"detalle_entrega_id" integer NOT NULL,"sin_uso" boolean DEFAULT false NOT NULL);

INSERT INTO "__pk_detalle_devoluciones"("id","cantidad","condicion","observaciones","devolucion_id","detalle_entrega_id","sin_uso") SELECT "id","cantidad","condicion","observaciones","devolucion_id","detalle_entrega_id","sin_uso" FROM "detalle_devoluciones";

CREATE TABLE "__pk_detalle_entregas"("id" integer DEFAULT nextval('detalle_entregas_id_seq'::regclass) NOT NULL,"cantidad" numeric(14,3) NOT NULL,"condicion_salida" text,"entrega_id" integer NOT NULL,"detalle_prestamo_id" integer NOT NULL,"existencia_id" integer NOT NULL);

INSERT INTO "__pk_detalle_entregas"("id","cantidad","condicion_salida","entrega_id","detalle_prestamo_id","existencia_id") SELECT "id","cantidad","condicion_salida","entrega_id","detalle_prestamo_id","existencia_id" FROM "detalle_entregas";

CREATE TABLE "__pk_detalle_mantenimientos"("id" integer DEFAULT nextval('detalle_mantenimientos_id_seq'::regclass) NOT NULL,"cantidad" numeric(14,3) NOT NULL,"observaciones" text,"mantenimiento_id" integer NOT NULL,"existencia_id" integer NOT NULL);

INSERT INTO "__pk_detalle_mantenimientos"("id","cantidad","observaciones","mantenimiento_id","existencia_id") SELECT "id","cantidad","observaciones","mantenimiento_id","existencia_id" FROM "detalle_mantenimientos";

CREATE TABLE "__pk_detalle_prestamos"("id" integer DEFAULT nextval('detalle_prestamos_id_seq'::regclass) NOT NULL,"cantidad_solicitada" numeric(14,3) NOT NULL,"devolucion_prevista" timestamp(3) with time zone,"requiere_devolucion" boolean NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"prestamo_id" integer NOT NULL,"recurso_codigo" text NOT NULL,"agregado_por_documento" character varying(30) NOT NULL,"agregado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"agregado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_detalle_prestamos"("id","cantidad_solicitada","devolucion_prevista","requiere_devolucion","creado_en","prestamo_id","recurso_codigo","agregado_por_documento","agregado_por_pais","agregado_por_tipo_documento") SELECT "id","cantidad_solicitada","devolucion_prevista","requiere_devolucion","creado_en","prestamo_id","recurso_codigo","agregado_por_documento","agregado_por_pais","agregado_por_tipo_documento" FROM "detalle_prestamos";

CREATE TABLE "__pk_detalle_traslados"("id" integer DEFAULT nextval('detalle_traslados_id_seq'::regclass) NOT NULL,"cantidad_enviada" numeric(14,3) NOT NULL,"cantidad_recibida" numeric(14,3),"observaciones" text,"traslado_id" integer NOT NULL,"existencia_origen_id" integer NOT NULL);

INSERT INTO "__pk_detalle_traslados"("id","cantidad_enviada","cantidad_recibida","observaciones","traslado_id","existencia_origen_id") SELECT "id","cantidad_enviada","cantidad_recibida","observaciones","traslado_id","existencia_origen_id" FROM "detalle_traslados";

CREATE TABLE "__pk_devoluciones"("id" integer DEFAULT nextval('devoluciones_id_seq'::regclass) NOT NULL,"devuelto_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"observaciones" text,"prestamo_id" integer NOT NULL,"devuelto_por_documento" character varying(30) NOT NULL,"recibido_por_documento" character varying(30) NOT NULL,"contexto_id" integer NOT NULL,"devuelto_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"devuelto_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL,"recibido_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"recibido_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_devoluciones"("id","devuelto_en","observaciones","prestamo_id","devuelto_por_documento","recibido_por_documento","contexto_id","devuelto_por_pais","devuelto_por_tipo_documento","recibido_por_pais","recibido_por_tipo_documento") SELECT "id","devuelto_en","observaciones","prestamo_id","devuelto_por_documento","recibido_por_documento","contexto_id","devuelto_por_pais","devuelto_por_tipo_documento","recibido_por_pais","recibido_por_tipo_documento" FROM "devoluciones";

CREATE TABLE "__pk_entregas"("id" integer DEFAULT nextval('entregas_id_seq'::regclass) NOT NULL,"entregado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"observaciones" text,"prestamo_id" integer NOT NULL,"entregado_por_documento" character varying(30) NOT NULL,"recibido_por_documento" character varying(30) NOT NULL,"contexto_id" integer NOT NULL,"entregado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"entregado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL,"recibido_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"recibido_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_entregas"("id","entregado_en","observaciones","prestamo_id","entregado_por_documento","recibido_por_documento","contexto_id","entregado_por_pais","entregado_por_tipo_documento","recibido_por_pais","recibido_por_tipo_documento") SELECT "id","entregado_en","observaciones","prestamo_id","entregado_por_documento","recibido_por_documento","contexto_id","entregado_por_pais","entregado_por_tipo_documento","recibido_por_pais","recibido_por_tipo_documento" FROM "entregas";

CREATE TABLE "__pk_eventos_seguridad"("id" integer DEFAULT nextval('eventos_seguridad_id_seq'::regclass) NOT NULL,"tipo" character varying(80) NOT NULL,"metodo" "RecoveryMethod","resultado" "OperationResult" NOT NULL,"operacion_id" integer,"detalle" jsonb,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"usuario_documento" character varying(30) NOT NULL,"actor_documento" character varying(30),"recuperacion_id" integer,"sesion_id" integer,"actor_pais" character varying(2),"actor_tipo_documento" character varying(20),"usuario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"usuario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_eventos_seguridad"("id","tipo","metodo","resultado","operacion_id","detalle","creado_en","usuario_documento","actor_documento","recuperacion_id","sesion_id","actor_pais","actor_tipo_documento","usuario_pais","usuario_tipo_documento") SELECT "id","tipo","metodo","resultado","operacion_id","detalle","creado_en","usuario_documento","actor_documento","recuperacion_id","sesion_id","actor_pais","actor_tipo_documento","usuario_pais","usuario_tipo_documento" FROM "eventos_seguridad";

CREATE TABLE "__pk_existencias"("id" integer DEFAULT nextval('existencias_id_seq'::regclass) NOT NULL,"disponible" numeric(14,3) DEFAULT 0 NOT NULL,"prestado" numeric(14,3) DEFAULT 0 NOT NULL,"mantenimiento" numeric(14,3) DEFAULT 0 NOT NULL,"en_transito" numeric(14,3) DEFAULT 0 NOT NULL,"baja" numeric(14,3) DEFAULT 0 NOT NULL,"consumido" numeric(14,3) DEFAULT 0 NOT NULL,"actualizado_en" timestamp(3) with time zone NOT NULL,"recurso_codigo" text NOT NULL,"lote_codigo" text,"laboratorio_codigo" text NOT NULL,"laboratorio_sede_codigo" text NOT NULL,"unidad_codigo" character varying(40));

INSERT INTO "__pk_existencias"("id","disponible","prestado","mantenimiento","en_transito","baja","consumido","actualizado_en","recurso_codigo","lote_codigo","laboratorio_codigo","laboratorio_sede_codigo","unidad_codigo") SELECT "id","disponible","prestado","mantenimiento","en_transito","baja","consumido","actualizado_en","recurso_codigo","lote_codigo","laboratorio_codigo","laboratorio_sede_codigo","unidad_codigo" FROM "existencias";

CREATE TABLE "__pk_imagenes"("id" integer DEFAULT nextval('imagenes_id_seq'::regclass) NOT NULL,"contenido" bytea NOT NULL,"formato" character varying(100) NOT NULL,"nombre_original" character varying(255) NOT NULL,"tamano_bytes" integer GENERATED ALWAYS AS (octet_length(contenido)) STORED,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"subida_por_pais" character varying(2) NOT NULL,"subida_por_tipo_documento" character varying(20) NOT NULL,"subida_por_documento" character varying(30) NOT NULL);

INSERT INTO "__pk_imagenes"("id","contenido","formato","nombre_original","creado_en","subida_por_pais","subida_por_tipo_documento","subida_por_documento") SELECT "id","contenido","formato","nombre_original","creado_en","subida_por_pais","subida_por_tipo_documento","subida_por_documento" FROM "imagenes";

CREATE TABLE "__pk_imagenes_bajas"("id" integer NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_bajas"("id","imagen_id","orden","principal","descripcion") SELECT "id","imagen_id","orden","principal","descripcion" FROM "imagenes_bajas";

CREATE TABLE "__pk_imagenes_devoluciones"("id" integer NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_devoluciones"("id","imagen_id","orden","principal","descripcion") SELECT "id","imagen_id","orden","principal","descripcion" FROM "imagenes_devoluciones";

CREATE TABLE "__pk_imagenes_entregas"("id" integer NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_entregas"("id","imagen_id","orden","principal","descripcion") SELECT "id","imagen_id","orden","principal","descripcion" FROM "imagenes_entregas";

CREATE TABLE "__pk_imagenes_laboratorios"("sede_codigo" text NOT NULL,"codigo" text NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_laboratorios"("sede_codigo","codigo","imagen_id","orden","principal","descripcion") SELECT "sede_codigo","codigo","imagen_id","orden","principal","descripcion" FROM "imagenes_laboratorios";

CREATE TABLE "__pk_imagenes_lotes_recursos"("codigo_lote" text NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_lotes_recursos"("codigo_lote","imagen_id","orden","principal","descripcion") SELECT "codigo_lote","imagen_id","orden","principal","descripcion" FROM "imagenes_lotes_recursos";

CREATE TABLE "__pk_imagenes_mantenimientos"("id" integer NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_mantenimientos"("id","imagen_id","orden","principal","descripcion") SELECT "id","imagen_id","orden","principal","descripcion" FROM "imagenes_mantenimientos";

CREATE TABLE "__pk_imagenes_novedades"("id" integer NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_novedades"("id","imagen_id","orden","principal","descripcion") SELECT "id","imagen_id","orden","principal","descripcion" FROM "imagenes_novedades";

CREATE TABLE "__pk_imagenes_recursos"("codigo" text NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_recursos"("codigo","imagen_id","orden","principal","descripcion") SELECT "codigo","imagen_id","orden","principal","descripcion" FROM "imagenes_recursos";

CREATE TABLE "__pk_imagenes_traslados"("id" integer NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_traslados"("id","imagen_id","orden","principal","descripcion") SELECT "id","imagen_id","orden","principal","descripcion" FROM "imagenes_traslados";

CREATE TABLE "__pk_imagenes_unidades_recursos"("codigo" text NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_unidades_recursos"("codigo","imagen_id","orden","principal","descripcion") SELECT "codigo","imagen_id","orden","principal","descripcion" FROM "imagenes_unidades_recursos";

CREATE TABLE "__pk_imagenes_usuarios"("pais_documento" text NOT NULL,"tipo_documento" text NOT NULL,"numero_documento" text NOT NULL,"imagen_id" integer NOT NULL,"orden" integer DEFAULT 0 NOT NULL,"principal" boolean DEFAULT false NOT NULL,"descripcion" text);

INSERT INTO "__pk_imagenes_usuarios"("pais_documento","tipo_documento","numero_documento","imagen_id","orden","principal","descripcion") SELECT "pais_documento","tipo_documento","numero_documento","imagen_id","orden","principal","descripcion" FROM "imagenes_usuarios";

CREATE TABLE "__pk_intentos_notificacion"("id" integer DEFAULT nextval('intentos_notificacion_id_seq'::regclass) NOT NULL,"fecha" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"exito" boolean NOT NULL,"codigo_error" character varying(100),"referencia_proveedor" character varying(200),"notificacion_id" integer NOT NULL);

INSERT INTO "__pk_intentos_notificacion"("id","fecha","exito","codigo_error","referencia_proveedor","notificacion_id") SELECT "id","fecha","exito","codigo_error","referencia_proveedor","notificacion_id" FROM "intentos_notificacion";

CREATE TABLE "__pk_laboratorios"("sede_codigo" text NOT NULL,"codigo" character varying(40) NOT NULL,"nombre" character varying(150) NOT NULL,"ubicacion" character varying(200),"activo" boolean DEFAULT true NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"actualizado_en" timestamp(3) with time zone NOT NULL);

INSERT INTO "__pk_laboratorios"("sede_codigo","codigo","nombre","ubicacion","activo","creado_en","actualizado_en") SELECT "sede_codigo","codigo","nombre","ubicacion","activo","creado_en","actualizado_en" FROM "laboratorios";

CREATE TABLE "__pk_logs_tecnicos"("id" integer DEFAULT nextval('logs_tecnicos_id_seq'::regclass) NOT NULL,"nivel" "LogLevel" NOT NULL,"codigo" character varying(100) NOT NULL,"mensaje" text NOT NULL,"detalle" jsonb,"operacion_id" integer,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"sesion_id" integer,"contexto_id" integer);

INSERT INTO "__pk_logs_tecnicos"("id","nivel","codigo","mensaje","detalle","operacion_id","creado_en","sesion_id","contexto_id") SELECT "id","nivel","codigo","mensaje","detalle","operacion_id","creado_en","sesion_id","contexto_id" FROM "logs_tecnicos";

CREATE TABLE "__pk_lotes_recursos"("codigo_lote" character varying(100) DEFAULT generar_codigo('LOT-','lotes_recursos_codigo_seq'::regclass,6) NOT NULL,"fabricacion" date,"vencimiento" date,"observaciones" text,"recurso_codigo" text NOT NULL,"codigo_fabricante" character varying(120));

INSERT INTO "__pk_lotes_recursos"("codigo_lote","fabricacion","vencimiento","observaciones","recurso_codigo","codigo_fabricante") SELECT "codigo_lote","fabricacion","vencimiento","observaciones","recurso_codigo","codigo_fabricante" FROM "lotes_recursos";

CREATE TABLE "__pk_mantenimientos"("id" integer DEFAULT nextval('mantenimientos_id_seq'::regclass) NOT NULL,"tipo" "MaintenanceType" NOT NULL,"estado" "MaintenanceStatus" DEFAULT 'PLANNED'::"MaintenanceStatus" NOT NULL,"programado_en" timestamp(3) with time zone,"inicio" timestamp(3) with time zone,"fin" timestamp(3) with time zone,"tecnico" character varying(200),"descripcion" text NOT NULL,"costo" numeric(14,2),"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"registrado_por_documento" character varying(30) NOT NULL,"contexto_id" integer NOT NULL,"registrado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"registrado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_mantenimientos"("id","tipo","estado","programado_en","inicio","fin","tecnico","descripcion","costo","creado_en","registrado_por_documento","contexto_id","registrado_por_pais","registrado_por_tipo_documento") SELECT "id","tipo","estado","programado_en","inicio","fin","tecnico","descripcion","costo","creado_en","registrado_por_documento","contexto_id","registrado_por_pais","registrado_por_tipo_documento" FROM "mantenimientos";

CREATE TABLE "__pk_movimientos_inventario"("id" integer DEFAULT nextval('movimientos_inventario_id_seq'::regclass) NOT NULL,"tipo" "MovementType" NOT NULL,"cantidad" numeric(14,3) NOT NULL,"delta_disponible" numeric(14,3) DEFAULT 0 NOT NULL,"delta_prestado" numeric(14,3) DEFAULT 0 NOT NULL,"delta_mantenimiento" numeric(14,3) DEFAULT 0 NOT NULL,"delta_transito" numeric(14,3) DEFAULT 0 NOT NULL,"delta_baja" numeric(14,3) DEFAULT 0 NOT NULL,"delta_consumido" numeric(14,3) DEFAULT 0 NOT NULL,"motivo" text NOT NULL,"operacion_id" integer NOT NULL,"clave_idempotencia" character varying(180) NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"existencia_id" integer NOT NULL,"actor_documento" character varying(30) NOT NULL,"contexto_id" integer NOT NULL,"detalle_entrega_id" integer,"detalle_devolucion_id" integer,"detalle_traslado_id" integer,"detalle_baja_id" integer,"detalle_mantenimiento_id" integer,"actor_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"actor_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_movimientos_inventario"("id","tipo","cantidad","delta_disponible","delta_prestado","delta_mantenimiento","delta_transito","delta_baja","delta_consumido","motivo","operacion_id","clave_idempotencia","creado_en","existencia_id","actor_documento","contexto_id","detalle_entrega_id","detalle_devolucion_id","detalle_traslado_id","detalle_baja_id","detalle_mantenimiento_id","actor_pais","actor_tipo_documento") SELECT "id","tipo","cantidad","delta_disponible","delta_prestado","delta_mantenimiento","delta_transito","delta_baja","delta_consumido","motivo","operacion_id","clave_idempotencia","creado_en","existencia_id","actor_documento","contexto_id","detalle_entrega_id","detalle_devolucion_id","detalle_traslado_id","detalle_baja_id","detalle_mantenimiento_id","actor_pais","actor_tipo_documento" FROM "movimientos_inventario";

CREATE TABLE "__pk_notificaciones"("id" integer DEFAULT nextval('notificaciones_id_seq'::regclass) NOT NULL,"canal" character varying(30) DEFAULT 'EMAIL'::character varying NOT NULL,"estado" "NotificationStatus" DEFAULT 'PENDING'::"NotificationStatus" NOT NULL,"destinatario" character varying(254) NOT NULL,"programada_en" timestamp(3) with time zone NOT NULL,"enviada_en" timestamp(3) with time zone,"clave_idempotencia" character varying(180) NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"alerta_id" integer NOT NULL,"usuario_documento" character varying(30) NOT NULL,"usuario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"usuario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_notificaciones"("id","canal","estado","destinatario","programada_en","enviada_en","clave_idempotencia","creado_en","alerta_id","usuario_documento","usuario_pais","usuario_tipo_documento") SELECT "id","canal","estado","destinatario","programada_en","enviada_en","clave_idempotencia","creado_en","alerta_id","usuario_documento","usuario_pais","usuario_tipo_documento" FROM "notificaciones";

CREATE TABLE "__pk_novedades"("id" integer DEFAULT nextval('novedades_id_seq'::regclass) NOT NULL,"descripcion" text NOT NULL,"estado" "IncidentStatus" DEFAULT 'OPEN'::"IncidentStatus" NOT NULL,"resolucion" text,"resuelto_en" timestamp(3) with time zone,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"detalle_devolucion_id" integer,"detalle_prestamo_id" integer NOT NULL,"prestatario_documento" character varying(30) NOT NULL,"reportado_por_documento" character varying(30) NOT NULL,"prestatario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"prestatario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL,"reportado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"reportado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_novedades"("id","descripcion","estado","resolucion","resuelto_en","creado_en","detalle_devolucion_id","detalle_prestamo_id","prestatario_documento","reportado_por_documento","prestatario_pais","prestatario_tipo_documento","reportado_por_pais","reportado_por_tipo_documento") SELECT "id","descripcion","estado","resolucion","resuelto_en","creado_en","detalle_devolucion_id","detalle_prestamo_id","prestatario_documento","reportado_por_documento","prestatario_pais","prestatario_tipo_documento","reportado_por_pais","reportado_por_tipo_documento" FROM "novedades";

CREATE TABLE "__pk_operaciones_sistema"("id" integer DEFAULT nextval('operaciones_sistema_id_seq'::regclass) NOT NULL,"descripcion" character varying(200),"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL);

INSERT INTO "__pk_operaciones_sistema"("id","descripcion","creado_en") SELECT "id","descripcion","creado_en" FROM "operaciones_sistema";

CREATE TABLE "__pk_periodos_usuario_programa"("id" integer DEFAULT nextval('periodos_usuario_programa_id_seq'::regclass) NOT NULL,"usuario_pais" character varying(2) NOT NULL,"usuario_tipo_documento" character varying(20) NOT NULL,"usuario_documento" character varying(30) NOT NULL,"programa_codigo" text NOT NULL,"inicio" timestamp(3) with time zone,"fin" timestamp(3) with time zone,"observaciones" text);

INSERT INTO "__pk_periodos_usuario_programa"("id","usuario_pais","usuario_tipo_documento","usuario_documento","programa_codigo","inicio","fin","observaciones") SELECT "id","usuario_pais","usuario_tipo_documento","usuario_documento","programa_codigo","inicio","fin","observaciones" FROM "periodos_usuario_programa";

CREATE TABLE "__pk_permisos"("codigo" character varying(100) NOT NULL,"descripcion" character varying(250) NOT NULL,"activo" boolean DEFAULT true NOT NULL,"seccion" character varying(60) NOT NULL,"operacion" "CrudOperation" NOT NULL,"accion_especifica" character varying(80));

INSERT INTO "__pk_permisos"("codigo","descripcion","activo","seccion","operacion","accion_especifica") SELECT "codigo","descripcion","activo","seccion","operacion","accion_especifica" FROM "permisos";

CREATE TABLE "__pk_prestamos"("id" integer DEFAULT nextval('prestamos_id_seq'::regclass) NOT NULL,"estado" "LoanStatus" DEFAULT 'REQUESTED'::"LoanStatus" NOT NULL,"solicitado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"aprobado_en" timestamp(3) with time zone,"cerrado_en" timestamp(3) with time zone,"observaciones" text,"solicitante_documento" character varying(30) NOT NULL,"aprobado_por_documento" character varying(30),"laboratorio_codigo" text NOT NULL,"contexto_id" integer NOT NULL,"laboratorio_sede_codigo" text NOT NULL,"aprobado_por_pais" character varying(2),"aprobado_por_tipo_documento" character varying(20),"solicitante_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"solicitante_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_prestamos"("id","estado","solicitado_en","aprobado_en","cerrado_en","observaciones","solicitante_documento","aprobado_por_documento","laboratorio_codigo","contexto_id","laboratorio_sede_codigo","aprobado_por_pais","aprobado_por_tipo_documento","solicitante_pais","solicitante_tipo_documento") SELECT "id","estado","solicitado_en","aprobado_en","cerrado_en","observaciones","solicitante_documento","aprobado_por_documento","laboratorio_codigo","contexto_id","laboratorio_sede_codigo","aprobado_por_pais","aprobado_por_tipo_documento","solicitante_pais","solicitante_tipo_documento" FROM "prestamos";

CREATE TABLE "__pk_programas_academicos"("codigo" character varying(40) NOT NULL,"nombre" character varying(150) NOT NULL,"activo" boolean DEFAULT true NOT NULL,"sede_codigo" text NOT NULL);

INSERT INTO "__pk_programas_academicos"("codigo","nombre","activo","sede_codigo") SELECT "codigo","nombre","activo","sede_codigo" FROM "programas_academicos";

CREATE TABLE "__pk_recuperaciones_contrasena"("id" integer DEFAULT nextval('recuperaciones_contrasena_id_seq'::regclass) NOT NULL,"metodo" "RecoveryMethod" NOT NULL,"token_hash" character varying(128) NOT NULL,"expira_en" timestamp(3) with time zone NOT NULL,"usado_en" timestamp(3) with time zone,"revocado_en" timestamp(3) with time zone,"verificacion_identidad" character varying(500),"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"usuario_documento" character varying(30) NOT NULL,"iniciado_por_documento" character varying(30),"iniciado_por_pais" character varying(2),"iniciado_por_tipo_documento" character varying(20),"usuario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"usuario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_recuperaciones_contrasena"("id","metodo","token_hash","expira_en","usado_en","revocado_en","verificacion_identidad","creado_en","usuario_documento","iniciado_por_documento","iniciado_por_pais","iniciado_por_tipo_documento","usuario_pais","usuario_tipo_documento") SELECT "id","metodo","token_hash","expira_en","usado_en","revocado_en","verificacion_identidad","creado_en","usuario_documento","iniciado_por_documento","iniciado_por_pais","iniciado_por_tipo_documento","usuario_pais","usuario_tipo_documento" FROM "recuperaciones_contrasena";

CREATE TABLE "__pk_recursos"("codigo" character varying(60) NOT NULL,"nombre" character varying(180) NOT NULL,"descripcion" text,"seguimiento" "TrackingMode" NOT NULL,"retornable" boolean NOT NULL,"unidad" character varying(30) NOT NULL,"marca" character varying(100),"modelo" character varying(100),"numero_serie" character varying(120),"codigo_barras" character varying(120),"rfid" character varying(120),"adquisicion" date,"vencimiento" date,"proximo_mantenimiento" timestamp(3) with time zone,"umbral_mantenimiento_segundos" bigint,"existencia_minima" numeric(14,3),"limite_prestamo_segundos" integer,"activo" boolean DEFAULT true NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"actualizado_en" timestamp(3) with time zone NOT NULL,"categoria_codigo" text NOT NULL,"subcategoria_codigo" text);

INSERT INTO "__pk_recursos"("codigo","nombre","descripcion","seguimiento","retornable","unidad","marca","modelo","numero_serie","codigo_barras","rfid","adquisicion","vencimiento","proximo_mantenimiento","umbral_mantenimiento_segundos","existencia_minima","limite_prestamo_segundos","activo","creado_en","actualizado_en","categoria_codigo","subcategoria_codigo") SELECT "codigo","nombre","descripcion","seguimiento","retornable","unidad","marca","modelo","numero_serie","codigo_barras","rfid","adquisicion","vencimiento","proximo_mantenimiento","umbral_mantenimiento_segundos","existencia_minima","limite_prestamo_segundos","activo","creado_en","actualizado_en","categoria_codigo","subcategoria_codigo" FROM "recursos";

CREATE TABLE "__pk_referencias_anteriores"("entidad" character varying(80) NOT NULL,"referencia_anterior" character varying(120) NOT NULL,"referencia_actual" character varying(120) NOT NULL,"migrado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL);

INSERT INTO "__pk_referencias_anteriores"("entidad","referencia_anterior","referencia_actual","migrado_en") SELECT "entidad","referencia_anterior","referencia_actual","migrado_en" FROM "referencias_anteriores";

CREATE TABLE "__pk_rol_permisos"("rol_codigo" text NOT NULL,"permiso_codigo" text NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL);

INSERT INTO "__pk_rol_permisos"("rol_codigo","permiso_codigo","creado_en") SELECT "rol_codigo","permiso_codigo","creado_en" FROM "rol_permisos";

CREATE TABLE "__pk_roles"("codigo" character varying(40) DEFAULT generar_codigo('ROL-','roles_codigo_seq'::regclass,3) NOT NULL,"clave" character varying(40) NOT NULL,"nombre" character varying(100) NOT NULL,"activo" boolean DEFAULT true NOT NULL);

INSERT INTO "__pk_roles"("codigo","clave","nombre","activo") SELECT "codigo","clave","nombre","activo" FROM "roles";

CREATE TABLE "__pk_sedes"("codigo" character varying(30) NOT NULL,"nombre" character varying(120) NOT NULL,"ciudad" character varying(100) NOT NULL,"activa" boolean DEFAULT true NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"actualizado_en" timestamp(3) with time zone NOT NULL);

INSERT INTO "__pk_sedes"("codigo","nombre","ciudad","activa","creado_en","actualizado_en") SELECT "codigo","nombre","ciudad","activa","creado_en","actualizado_en" FROM "sedes";

CREATE TABLE "__pk_sesion_contextos"("id" integer DEFAULT nextval('sesion_contextos_id_seq'::regclass) NOT NULL,"inicio" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"fin" timestamp(3) with time zone,"sesion_id" integer NOT NULL,"usuario_rol_id" integer NOT NULL);

INSERT INTO "__pk_sesion_contextos"("id","inicio","fin","sesion_id","usuario_rol_id") SELECT "id","inicio","fin","sesion_id","usuario_rol_id" FROM "sesion_contextos";

CREATE TABLE "__pk_sesiones"("id" integer DEFAULT nextval('sesiones_id_seq'::regclass) NOT NULL,"token_hash" character varying(128) NOT NULL,"inicio" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"ultima_actividad" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"expira_en" timestamp(3) with time zone NOT NULL,"fin" timestamp(3) with time zone,"revocada_en" timestamp(3) with time zone,"ip" character varying(45),"agente" character varying(500),"usuario_documento" character varying(30) NOT NULL,"usuario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"usuario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_sesiones"("id","token_hash","inicio","ultima_actividad","expira_en","fin","revocada_en","ip","agente","usuario_documento","usuario_pais","usuario_tipo_documento") SELECT "id","token_hash","inicio","ultima_actividad","expira_en","fin","revocada_en","ip","agente","usuario_documento","usuario_pais","usuario_tipo_documento" FROM "sesiones";

CREATE TABLE "__pk_subcategorias_recursos"("codigo" character varying(40) DEFAULT generar_codigo('SUB-','subcategorias_recursos_codigo_seq'::regclass,3) NOT NULL,"nombre" character varying(120) NOT NULL,"activo" boolean DEFAULT true NOT NULL,"categoria_codigo" text NOT NULL);

INSERT INTO "__pk_subcategorias_recursos"("codigo","nombre","activo","categoria_codigo") SELECT "codigo","nombre","activo","categoria_codigo" FROM "subcategorias_recursos";

CREATE TABLE "__pk_traslados"("id" integer DEFAULT nextval('traslados_id_seq'::regclass) NOT NULL,"estado" "TransferStatus" DEFAULT 'REQUESTED'::"TransferStatus" NOT NULL,"solicitado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"enviado_en" timestamp(3) with time zone,"recibido_en" timestamp(3) with time zone,"observaciones_salida" text,"observaciones_recepcion" text,"laboratorio_origen_codigo" text NOT NULL,"laboratorio_destino_codigo" text NOT NULL,"solicitado_por_documento" character varying(30) NOT NULL,"recibido_por_documento" character varying(30),"contexto_id" integer NOT NULL,"laboratorio_destino_sede_codigo" text NOT NULL,"laboratorio_origen_sede_codigo" text NOT NULL,"recibido_por_pais" character varying(2),"recibido_por_tipo_documento" character varying(20),"solicitado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"solicitado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_traslados"("id","estado","solicitado_en","enviado_en","recibido_en","observaciones_salida","observaciones_recepcion","laboratorio_origen_codigo","laboratorio_destino_codigo","solicitado_por_documento","recibido_por_documento","contexto_id","laboratorio_destino_sede_codigo","laboratorio_origen_sede_codigo","recibido_por_pais","recibido_por_tipo_documento","solicitado_por_pais","solicitado_por_tipo_documento") SELECT "id","estado","solicitado_en","enviado_en","recibido_en","observaciones_salida","observaciones_recepcion","laboratorio_origen_codigo","laboratorio_destino_codigo","solicitado_por_documento","recibido_por_documento","contexto_id","laboratorio_destino_sede_codigo","laboratorio_origen_sede_codigo","recibido_por_pais","recibido_por_tipo_documento","solicitado_por_pais","solicitado_por_tipo_documento" FROM "traslados";

CREATE TABLE "__pk_unidades_recursos"("codigo" character varying(40) DEFAULT generar_codigo('UNI-','unidades_recursos_codigo_seq'::regclass,6) NOT NULL,"recurso_codigo" text NOT NULL,"lote_codigo" text,"numero_serie" character varying(120),"codigo_barras" character varying(120),"rfid" character varying(120),"adquisicion" date,"vencimiento" date,"proximo_mantenimiento" timestamp(3) with time zone,"activo" boolean DEFAULT true NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL);

INSERT INTO "__pk_unidades_recursos"("codigo","recurso_codigo","lote_codigo","numero_serie","codigo_barras","rfid","adquisicion","vencimiento","proximo_mantenimiento","activo","creado_en") SELECT "codigo","recurso_codigo","lote_codigo","numero_serie","codigo_barras","rfid","adquisicion","vencimiento","proximo_mantenimiento","activo","creado_en" FROM "unidades_recursos";

CREATE TABLE "__pk_usuario_programas"("usuario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"usuario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL,"usuario_documento" character varying(30) NOT NULL,"programa_codigo" text NOT NULL,"activo" boolean DEFAULT true NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL);

INSERT INTO "__pk_usuario_programas"("usuario_pais","usuario_tipo_documento","usuario_documento","programa_codigo","activo","creado_en") SELECT "usuario_pais","usuario_tipo_documento","usuario_documento","programa_codigo","activo","creado_en" FROM "usuario_programas";

CREATE TABLE "__pk_usuario_rol_permisos"("usuario_rol_id" integer NOT NULL,"permiso_codigo" text NOT NULL,"permitido" boolean NOT NULL,"motivo" character varying(500) NOT NULL,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"otorgado_por_documento" character varying(30) NOT NULL,"otorgado_por_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"otorgado_por_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_usuario_rol_permisos"("usuario_rol_id","permiso_codigo","permitido","motivo","creado_en","otorgado_por_documento","otorgado_por_pais","otorgado_por_tipo_documento") SELECT "usuario_rol_id","permiso_codigo","permitido","motivo","creado_en","otorgado_por_documento","otorgado_por_pais","otorgado_por_tipo_documento" FROM "usuario_rol_permisos";

CREATE TABLE "__pk_usuario_roles"("id" integer DEFAULT nextval('usuario_roles_id_seq'::regclass) NOT NULL,"usuario_documento" character varying(30) NOT NULL,"rol_codigo" text NOT NULL,"sede_codigo" text,"laboratorio_codigo" text,"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"activo" boolean DEFAULT true NOT NULL,"laboratorio_sede_codigo" text,"usuario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"usuario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_usuario_roles"("id","usuario_documento","rol_codigo","sede_codigo","laboratorio_codigo","creado_en","activo","laboratorio_sede_codigo","usuario_pais","usuario_tipo_documento") SELECT "id","usuario_documento","rol_codigo","sede_codigo","laboratorio_codigo","creado_en","activo","laboratorio_sede_codigo","usuario_pais","usuario_tipo_documento" FROM "usuario_roles";

CREATE TABLE "__pk_usuarios"("pais_documento" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL,"numero_documento" character varying(30) NOT NULL,"nombre" character varying(150) NOT NULL,"correo" character varying(254),"contrasena_hash" character varying(255),"activo" boolean DEFAULT false NOT NULL,"fecha_consentimiento" timestamp(3) with time zone,"version_consentimiento" character varying(40),"creado_en" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"actualizado_en" timestamp(3) with time zone NOT NULL,"contrasena_cambiada_en" timestamp(3) with time zone,"correo_verificado_en" timestamp(3) with time zone,"telefono" character varying(30),"estado_perfil" "UserProfileStatus" DEFAULT 'PENDING'::"UserProfileStatus" NOT NULL,"acceso_total" boolean DEFAULT false NOT NULL);

INSERT INTO "__pk_usuarios"("pais_documento","tipo_documento","numero_documento","nombre","correo","contrasena_hash","activo","fecha_consentimiento","version_consentimiento","creado_en","actualizado_en","contrasena_cambiada_en","correo_verificado_en","telefono","estado_perfil","acceso_total") SELECT "pais_documento","tipo_documento","numero_documento","nombre","correo","contrasena_hash","activo","fecha_consentimiento","version_consentimiento","creado_en","actualizado_en","contrasena_cambiada_en","correo_verificado_en","telefono","estado_perfil","acceso_total" FROM "usuarios";

CREATE TABLE "__pk_vinculaciones_usuario"("id" integer DEFAULT nextval('vinculaciones_usuario_id_seq'::regclass) NOT NULL,"tipo" character varying(40) NOT NULL,"inicio" timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,"fin" timestamp(3) with time zone,"usuario_documento" character varying(30) NOT NULL,"sede_codigo" text,"usuario_pais" character varying(2) DEFAULT 'CO'::character varying NOT NULL,"usuario_tipo_documento" character varying(20) DEFAULT 'CC'::character varying NOT NULL);

INSERT INTO "__pk_vinculaciones_usuario"("id","tipo","inicio","fin","usuario_documento","sede_codigo","usuario_pais","usuario_tipo_documento") SELECT "id","tipo","inicio","fin","usuario_documento","sede_codigo","usuario_pais","usuario_tipo_documento" FROM "vinculaciones_usuario";

DROP TABLE "alertas","auditoria","bajas","categorias_recursos","configuraciones","detalle_bajas","detalle_devoluciones","detalle_entregas","detalle_mantenimientos","detalle_prestamos","detalle_traslados","devoluciones","entregas","eventos_seguridad","existencias","imagenes","imagenes_bajas","imagenes_devoluciones","imagenes_entregas","imagenes_laboratorios","imagenes_lotes_recursos","imagenes_mantenimientos","imagenes_novedades","imagenes_recursos","imagenes_traslados","imagenes_unidades_recursos","imagenes_usuarios","intentos_notificacion","laboratorios","logs_tecnicos","lotes_recursos","mantenimientos","movimientos_inventario","notificaciones","novedades","operaciones_sistema","periodos_usuario_programa","permisos","prestamos","programas_academicos","recuperaciones_contrasena","recursos","referencias_anteriores","rol_permisos","roles","sedes","sesion_contextos","sesiones","subcategorias_recursos","traslados","unidades_recursos","usuario_programas","usuario_rol_permisos","usuario_roles","usuarios","vinculaciones_usuario" CASCADE;

ALTER TABLE "__pk_alertas" RENAME TO "alertas";

ALTER TABLE "__pk_auditoria" RENAME TO "auditoria";

ALTER TABLE "__pk_bajas" RENAME TO "bajas";

ALTER TABLE "__pk_categorias_recursos" RENAME TO "categorias_recursos";

ALTER TABLE "__pk_configuraciones" RENAME TO "configuraciones";

ALTER TABLE "__pk_detalle_bajas" RENAME TO "detalle_bajas";

ALTER TABLE "__pk_detalle_devoluciones" RENAME TO "detalle_devoluciones";

ALTER TABLE "__pk_detalle_entregas" RENAME TO "detalle_entregas";

ALTER TABLE "__pk_detalle_mantenimientos" RENAME TO "detalle_mantenimientos";

ALTER TABLE "__pk_detalle_prestamos" RENAME TO "detalle_prestamos";

ALTER TABLE "__pk_detalle_traslados" RENAME TO "detalle_traslados";

ALTER TABLE "__pk_devoluciones" RENAME TO "devoluciones";

ALTER TABLE "__pk_entregas" RENAME TO "entregas";

ALTER TABLE "__pk_eventos_seguridad" RENAME TO "eventos_seguridad";

ALTER TABLE "__pk_existencias" RENAME TO "existencias";

ALTER TABLE "__pk_imagenes" RENAME TO "imagenes";

ALTER TABLE "__pk_imagenes_bajas" RENAME TO "imagenes_bajas";

ALTER TABLE "__pk_imagenes_devoluciones" RENAME TO "imagenes_devoluciones";

ALTER TABLE "__pk_imagenes_entregas" RENAME TO "imagenes_entregas";

ALTER TABLE "__pk_imagenes_laboratorios" RENAME TO "imagenes_laboratorios";

ALTER TABLE "__pk_imagenes_lotes_recursos" RENAME TO "imagenes_lotes_recursos";

ALTER TABLE "__pk_imagenes_mantenimientos" RENAME TO "imagenes_mantenimientos";

ALTER TABLE "__pk_imagenes_novedades" RENAME TO "imagenes_novedades";

ALTER TABLE "__pk_imagenes_recursos" RENAME TO "imagenes_recursos";

ALTER TABLE "__pk_imagenes_traslados" RENAME TO "imagenes_traslados";

ALTER TABLE "__pk_imagenes_unidades_recursos" RENAME TO "imagenes_unidades_recursos";

ALTER TABLE "__pk_imagenes_usuarios" RENAME TO "imagenes_usuarios";

ALTER TABLE "__pk_intentos_notificacion" RENAME TO "intentos_notificacion";

ALTER TABLE "__pk_laboratorios" RENAME TO "laboratorios";

ALTER TABLE "__pk_logs_tecnicos" RENAME TO "logs_tecnicos";

ALTER TABLE "__pk_lotes_recursos" RENAME TO "lotes_recursos";

ALTER TABLE "__pk_mantenimientos" RENAME TO "mantenimientos";

ALTER TABLE "__pk_movimientos_inventario" RENAME TO "movimientos_inventario";

ALTER TABLE "__pk_notificaciones" RENAME TO "notificaciones";

ALTER TABLE "__pk_novedades" RENAME TO "novedades";

ALTER TABLE "__pk_operaciones_sistema" RENAME TO "operaciones_sistema";

ALTER TABLE "__pk_periodos_usuario_programa" RENAME TO "periodos_usuario_programa";

ALTER TABLE "__pk_permisos" RENAME TO "permisos";

ALTER TABLE "__pk_prestamos" RENAME TO "prestamos";

ALTER TABLE "__pk_programas_academicos" RENAME TO "programas_academicos";

ALTER TABLE "__pk_recuperaciones_contrasena" RENAME TO "recuperaciones_contrasena";

ALTER TABLE "__pk_recursos" RENAME TO "recursos";

ALTER TABLE "__pk_referencias_anteriores" RENAME TO "referencias_anteriores";

ALTER TABLE "__pk_rol_permisos" RENAME TO "rol_permisos";

ALTER TABLE "__pk_roles" RENAME TO "roles";

ALTER TABLE "__pk_sedes" RENAME TO "sedes";

ALTER TABLE "__pk_sesion_contextos" RENAME TO "sesion_contextos";

ALTER TABLE "__pk_sesiones" RENAME TO "sesiones";

ALTER TABLE "__pk_subcategorias_recursos" RENAME TO "subcategorias_recursos";

ALTER TABLE "__pk_traslados" RENAME TO "traslados";

ALTER TABLE "__pk_unidades_recursos" RENAME TO "unidades_recursos";

ALTER TABLE "__pk_usuario_programas" RENAME TO "usuario_programas";

ALTER TABLE "__pk_usuario_rol_permisos" RENAME TO "usuario_rol_permisos";

ALTER TABLE "__pk_usuario_roles" RENAME TO "usuario_roles";

ALTER TABLE "__pk_usuarios" RENAME TO "usuarios";

ALTER TABLE "__pk_vinculaciones_usuario" RENAME TO "vinculaciones_usuario";

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_pkey" PRIMARY KEY (id);

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_pkey" PRIMARY KEY (id);

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_pkey" PRIMARY KEY (id);

ALTER TABLE "categorias_recursos" ADD CONSTRAINT "categorias_recursos_pkey" PRIMARY KEY (codigo);

ALTER TABLE "configuraciones" ADD CONSTRAINT "configuraciones_pkey" PRIMARY KEY (clave);

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_pkey" PRIMARY KEY (id);

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_pkey" PRIMARY KEY (id);

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_pkey" PRIMARY KEY (id);

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_pkey" PRIMARY KEY (id);

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_pkey" PRIMARY KEY (id);

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_pkey" PRIMARY KEY (id);

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_pkey" PRIMARY KEY (id);

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_pkey" PRIMARY KEY (id);

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_pkey" PRIMARY KEY (id);

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_pkey" PRIMARY KEY (id);

ALTER TABLE "imagenes_bajas" ADD CONSTRAINT "imagenes_bajas_pkey" PRIMARY KEY (id, imagen_id);

ALTER TABLE "imagenes_devoluciones" ADD CONSTRAINT "imagenes_devoluciones_pkey" PRIMARY KEY (id, imagen_id);

ALTER TABLE "imagenes_entregas" ADD CONSTRAINT "imagenes_entregas_pkey" PRIMARY KEY (id, imagen_id);

ALTER TABLE "imagenes_laboratorios" ADD CONSTRAINT "imagenes_laboratorios_pkey" PRIMARY KEY (sede_codigo, codigo, imagen_id);

ALTER TABLE "imagenes_lotes_recursos" ADD CONSTRAINT "imagenes_lotes_recursos_pkey" PRIMARY KEY (codigo_lote, imagen_id);

ALTER TABLE "imagenes_mantenimientos" ADD CONSTRAINT "imagenes_mantenimientos_pkey" PRIMARY KEY (id, imagen_id);

ALTER TABLE "imagenes_novedades" ADD CONSTRAINT "imagenes_novedades_pkey" PRIMARY KEY (id, imagen_id);

ALTER TABLE "imagenes" ADD CONSTRAINT "imagenes_pkey" PRIMARY KEY (id);

ALTER TABLE "imagenes_recursos" ADD CONSTRAINT "imagenes_recursos_pkey" PRIMARY KEY (codigo, imagen_id);

ALTER TABLE "imagenes_traslados" ADD CONSTRAINT "imagenes_traslados_pkey" PRIMARY KEY (id, imagen_id);

ALTER TABLE "imagenes_unidades_recursos" ADD CONSTRAINT "imagenes_unidades_recursos_pkey" PRIMARY KEY (codigo, imagen_id);

ALTER TABLE "imagenes_usuarios" ADD CONSTRAINT "imagenes_usuarios_pkey" PRIMARY KEY (pais_documento, tipo_documento, numero_documento, imagen_id);

ALTER TABLE "intentos_notificacion" ADD CONSTRAINT "intentos_notificacion_pkey" PRIMARY KEY (id);

ALTER TABLE "laboratorios" ADD CONSTRAINT "laboratorios_pkey" PRIMARY KEY (sede_codigo, codigo);

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_pkey" PRIMARY KEY (id);

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_pkey" PRIMARY KEY (codigo_lote);

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_pkey" PRIMARY KEY (id);

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_pkey" PRIMARY KEY (id);

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_pkey" PRIMARY KEY (id);

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_pkey" PRIMARY KEY (id);

ALTER TABLE "operaciones_sistema" ADD CONSTRAINT "operaciones_sistema_pkey" PRIMARY KEY (id);

ALTER TABLE "periodos_usuario_programa" ADD CONSTRAINT "periodos_usuario_programa_pkey" PRIMARY KEY (id);

ALTER TABLE "permisos" ADD CONSTRAINT "permisos_pkey" PRIMARY KEY (codigo);

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_pkey" PRIMARY KEY (id);

ALTER TABLE "programas_academicos" ADD CONSTRAINT "programas_academicos_pkey" PRIMARY KEY (codigo);

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_pkey" PRIMARY KEY (id);

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_pkey" PRIMARY KEY (codigo);

ALTER TABLE "referencias_anteriores" ADD CONSTRAINT "referencias_anteriores_pkey" PRIMARY KEY (entidad, referencia_anterior);

ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_pkey" PRIMARY KEY (rol_codigo, permiso_codigo);

ALTER TABLE "roles" ADD CONSTRAINT "roles_pkey" PRIMARY KEY (codigo);

ALTER TABLE "sedes" ADD CONSTRAINT "sedes_pkey" PRIMARY KEY (codigo);

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_pkey" PRIMARY KEY (id);

ALTER TABLE "sesiones" ADD CONSTRAINT "sesiones_pkey" PRIMARY KEY (id);

ALTER TABLE "subcategorias_recursos" ADD CONSTRAINT "subcategorias_recursos_pkey" PRIMARY KEY (codigo);

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_pkey" PRIMARY KEY (id);

ALTER TABLE "unidades_recursos" ADD CONSTRAINT "unidades_recursos_pkey" PRIMARY KEY (codigo);

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_pkey" PRIMARY KEY (usuario_pais, usuario_tipo_documento, usuario_documento, programa_codigo);

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_pkey" PRIMARY KEY (usuario_rol_id, permiso_codigo);

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_pkey" PRIMARY KEY (id);

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_pkey" PRIMARY KEY (pais_documento, tipo_documento, numero_documento);

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_pkey" PRIMARY KEY (id);

ALTER TABLE "unidades_recursos" ADD CONSTRAINT "unidades_recursos_codigo_barras_key" UNIQUE (codigo_barras);

ALTER TABLE "unidades_recursos" ADD CONSTRAINT "unidades_recursos_codigo_recurso_codigo_key" UNIQUE (codigo, recurso_codigo);

ALTER TABLE "unidades_recursos" ADD CONSTRAINT "unidades_recursos_numero_serie_key" UNIQUE (numero_serie);

ALTER TABLE "unidades_recursos" ADD CONSTRAINT "unidades_recursos_rfid_key" UNIQUE (rfid);

ALTER TABLE "alertas" ADD CONSTRAINT "alerta_objetivo" CHECK ((num_nonnulls(recurso_codigo, lote_codigo, detalle_prestamo_id) >= 1));

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "baja_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "contexto_fechas" CHECK (((fin IS NULL) OR (fin >= inicio)));

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "devolucion_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "devolucion_sin_uso_buen_estado" CHECK (((NOT sin_uso) OR (condicion = 'GOOD'::"ReturnCondition")));

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "entrega_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_no_negativas" CHECK ((LEAST(disponible, prestado, mantenimiento, en_transito, baja, consumido) >= (0)::numeric));

ALTER TABLE "imagenes_bajas" ADD CONSTRAINT "imagenes_bajas_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes" ADD CONSTRAINT "imagenes_contenido_check" CHECK ((octet_length(contenido) > 0));

ALTER TABLE "imagenes_devoluciones" ADD CONSTRAINT "imagenes_devoluciones_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_entregas" ADD CONSTRAINT "imagenes_entregas_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes" ADD CONSTRAINT "imagenes_formato_check" CHECK (((formato)::text = ANY (ARRAY[('image/jpeg'::character varying)::text, ('image/png'::character varying)::text, ('image/webp'::character varying)::text, ('image/gif'::character varying)::text, ('image/avif'::character varying)::text])));

ALTER TABLE "imagenes_laboratorios" ADD CONSTRAINT "imagenes_laboratorios_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_lotes_recursos" ADD CONSTRAINT "imagenes_lotes_recursos_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_mantenimientos" ADD CONSTRAINT "imagenes_mantenimientos_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_novedades" ADD CONSTRAINT "imagenes_novedades_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_recursos" ADD CONSTRAINT "imagenes_recursos_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_traslados" ADD CONSTRAINT "imagenes_traslados_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_unidades_recursos" ADD CONSTRAINT "imagenes_unidades_recursos_orden_check" CHECK ((orden >= 0));

ALTER TABLE "imagenes_usuarios" ADD CONSTRAINT "imagenes_usuarios_orden_check" CHECK ((orden >= 0));

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lote_fechas" CHECK (((vencimiento IS NULL) OR (fabricacion IS NULL) OR (vencimiento >= fabricacion)));

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "mantenimiento_cantidad_positiva" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimiento_fechas_costo" CHECK ((((fin IS NULL) OR ((inicio IS NOT NULL) AND (fin >= inicio))) AND ((costo IS NULL) OR (costo >= (0)::numeric))));

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimiento_cantidad" CHECK ((cantidad > (0)::numeric));

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimiento_tipo_origen" CHECK ((((tipo = ANY (ARRAY['ENTRY'::"MovementType", 'ADJUSTMENT'::"MovementType"])) AND (num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id) = 0)) OR ((tipo = ANY (ARRAY['DELIVERY'::"MovementType", 'CONSUMPTION'::"MovementType"])) AND (detalle_entrega_id IS NOT NULL)) OR ((tipo = 'RETURN'::"MovementType") AND (detalle_devolucion_id IS NOT NULL)) OR ((tipo = ANY (ARRAY['TRANSFER_OUT'::"MovementType", 'TRANSFER_IN'::"MovementType"])) AND (detalle_traslado_id IS NOT NULL)) OR ((tipo = 'RETIREMENT'::"MovementType") AND (detalle_baja_id IS NOT NULL)) OR ((tipo = ANY (ARRAY['MAINTENANCE_OUT'::"MovementType", 'MAINTENANCE_IN'::"MovementType"])) AND (detalle_mantenimiento_id IS NOT NULL))));

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimiento_un_origen" CHECK ((num_nonnulls(detalle_entrega_id, detalle_devolucion_id, detalle_traslado_id, detalle_baja_id, detalle_mantenimiento_id) <= 1));

ALTER TABLE "periodos_usuario_programa" ADD CONSTRAINT "periodos_usuario_programa_check" CHECK (((fin IS NULL) OR ((inicio IS NOT NULL) AND (fin >= inicio))));

ALTER TABLE "permisos" ADD CONSTRAINT "permiso_codigo_crud" CHECK (((NOT activo) OR ((split_part((codigo)::text, '.'::text, 1) = (seccion)::text) AND (split_part((codigo)::text, '.'::text, 2) = lower((operacion)::text)) AND ((codigo)::text = ((((seccion)::text || '.'::text) || lower((operacion)::text)) ||
CASE
    WHEN (accion_especifica IS NULL) THEN ''::text
    ELSE ('.'::text || (accion_especifica)::text)
END)))));

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamo_fechas" CHECK ((((aprobado_en IS NULL) OR ((aprobado_por_documento IS NOT NULL) AND (aprobado_en >= solicitado_en))) AND ((cerrado_en IS NULL) OR (cerrado_en >= solicitado_en))));

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperacion_asistida_actor" CHECK (((metodo <> 'ASSISTED'::"RecoveryMethod") OR ((iniciado_por_documento IS NOT NULL) AND (verificacion_identidad IS NOT NULL))));

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperacion_fechas" CHECK (((expira_en > creado_en) AND ((usado_en IS NULL) OR (usado_en >= creado_en))));

ALTER TABLE "recursos" ADD CONSTRAINT "recurso_limites" CHECK ((((existencia_minima IS NULL) OR (existencia_minima >= (0)::numeric)) AND ((limite_prestamo_segundos IS NULL) OR (limite_prestamo_segundos > 0)) AND ((umbral_mantenimiento_segundos IS NULL) OR (umbral_mantenimiento_segundos > 0))));

ALTER TABLE "sesiones" ADD CONSTRAINT "sesion_fechas" CHECK (((expira_en > inicio) AND (ultima_actividad >= inicio) AND ((fin IS NULL) OR (fin >= inicio))));

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "solicitud_cantidad_positiva" CHECK ((cantidad_solicitada > (0)::numeric));

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "traslado_cantidades" CHECK (((cantidad_enviada > (0)::numeric) AND ((cantidad_recibida IS NULL) OR ((cantidad_recibida >= (0)::numeric) AND (cantidad_recibida <= cantidad_enviada)))));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_fechas" CHECK ((((enviado_en IS NULL) OR (enviado_en >= solicitado_en)) AND ((recibido_en IS NULL) OR ((enviado_en IS NOT NULL) AND (recibido_en >= enviado_en)))));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_laboratorios_distintos" CHECK (((laboratorio_origen_sede_codigo <> laboratorio_destino_sede_codigo) OR (laboratorio_origen_codigo <> laboratorio_destino_codigo)));

ALTER TABLE "traslados" ADD CONSTRAINT "traslado_recepcion_completa" CHECK (((estado <> ALL (ARRAY['RECEIVED'::"TransferStatus", 'DISCREPANCY'::"TransferStatus"])) OR ((recibido_por_documento IS NOT NULL) AND (recibido_en IS NOT NULL))));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuario_acceso_completo" CHECK (((NOT activo) OR ((estado_perfil = 'COMPLETE'::"UserProfileStatus") AND (contrasena_hash IS NOT NULL))));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuario_documento_valido" CHECK ((((pais_documento)::text ~ '^[A-Z]{2}$'::text) AND ((tipo_documento)::text ~ '^[A-Z][A-Z0-9_-]{0,19}$'::text) AND ((numero_documento)::text ~ '^[A-Za-z0-9][A-Za-z0-9 ./-]{0,29}$'::text) AND ((numero_documento)::text = btrim((numero_documento)::text))));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuario_perfil_completo" CHECK (((estado_perfil <> 'COMPLETE'::"UserProfileStatus") OR ((numero_documento IS NOT NULL) AND (correo IS NOT NULL))));

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_un_solo_alcance" CHECK ((num_nonnulls(sede_codigo, laboratorio_codigo) <= 1));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_consentimiento_completo" CHECK (((fecha_consentimiento IS NULL) = (version_consentimiento IS NULL)));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_correo_normalizado" CHECK ((((correo)::text = lower(btrim((correo)::text))) AND (length((correo)::text) > 0)));

ALTER TABLE "usuarios" ADD CONSTRAINT "usuarios_hash_argon2id" CHECK (((contrasena_hash IS NULL) OR ((contrasena_hash)::text ~~ '$argon2id$%'::text)));

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculacion_fechas" CHECK (((fin IS NULL) OR (fin >= inicio)));

CREATE INDEX auditoria_contexto_id_idx ON public.auditoria USING btree (contexto_id);

CREATE INDEX auditoria_entidad_entidad_id_idx ON public.auditoria USING btree (entidad, entidad_id);

CREATE INDEX auditoria_fecha_idx ON public.auditoria USING btree (fecha);

CREATE INDEX auditoria_operacion_id_idx ON public.auditoria USING btree (operacion_id);

CREATE INDEX auditoria_sesion_id_idx ON public.auditoria USING btree (sesion_id);

CREATE INDEX auditoria_usuario_cedula_fecha_idx ON public.auditoria USING btree (usuario_documento, fecha);

CREATE INDEX auditoria_usuario_cedula_idx ON public.auditoria USING btree (usuario_documento);

CREATE INDEX bajas_contexto_id_idx ON public.bajas USING btree (contexto_id);

CREATE INDEX bajas_registrado_por_cedula_idx ON public.bajas USING btree (registrado_por_documento);

CREATE UNIQUE INDEX categorias_recursos_codigo_key ON public.categorias_recursos USING btree (tipo);

CREATE INDEX configuraciones_actualizado_por_cedula_idx ON public.configuraciones USING btree (actualizado_por_documento);

CREATE UNIQUE INDEX configuraciones_clave_key ON public.configuraciones USING btree (clave);

CREATE INDEX detalle_bajas_baja_id_idx ON public.detalle_bajas USING btree (baja_id);

CREATE INDEX detalle_bajas_existencia_id_idx ON public.detalle_bajas USING btree (existencia_id);

CREATE INDEX detalle_devoluciones_detalle_entrega_id_idx ON public.detalle_devoluciones USING btree (detalle_entrega_id);

CREATE INDEX detalle_devoluciones_devolucion_id_idx ON public.detalle_devoluciones USING btree (devolucion_id);

CREATE INDEX detalle_entregas_detalle_prestamo_id_idx ON public.detalle_entregas USING btree (detalle_prestamo_id);

CREATE INDEX detalle_entregas_entrega_id_idx ON public.detalle_entregas USING btree (entrega_id);

CREATE INDEX detalle_entregas_existencia_id_idx ON public.detalle_entregas USING btree (existencia_id);

CREATE UNIQUE INDEX detalle_entregas_id_detalle_prestamo_id_key ON public.detalle_entregas USING btree (id, detalle_prestamo_id);

CREATE INDEX detalle_mantenimientos_existencia_id_idx ON public.detalle_mantenimientos USING btree (existencia_id);

CREATE INDEX detalle_mantenimientos_mantenimiento_id_idx ON public.detalle_mantenimientos USING btree (mantenimiento_id);

CREATE INDEX detalle_traslados_existencia_origen_id_idx ON public.detalle_traslados USING btree (existencia_origen_id);

CREATE INDEX detalle_traslados_traslado_id_idx ON public.detalle_traslados USING btree (traslado_id);

CREATE INDEX devoluciones_contexto_id_idx ON public.devoluciones USING btree (contexto_id);

CREATE INDEX devoluciones_devuelto_por_cedula_idx ON public.devoluciones USING btree (devuelto_por_documento);

CREATE UNIQUE INDEX devoluciones_id_prestamo_id_key ON public.devoluciones USING btree (id, prestamo_id);

CREATE INDEX devoluciones_prestamo_id_idx ON public.devoluciones USING btree (prestamo_id);

CREATE INDEX devoluciones_recibido_por_cedula_idx ON public.devoluciones USING btree (recibido_por_documento);

CREATE INDEX entregas_contexto_id_idx ON public.entregas USING btree (contexto_id);

CREATE INDEX entregas_entregado_por_cedula_idx ON public.entregas USING btree (entregado_por_documento);

CREATE UNIQUE INDEX entregas_id_prestamo_id_key ON public.entregas USING btree (id, prestamo_id);

CREATE INDEX entregas_prestamo_id_idx ON public.entregas USING btree (prestamo_id);

CREATE INDEX entregas_recibido_por_cedula_idx ON public.entregas USING btree (recibido_por_documento);

CREATE INDEX eventos_seguridad_actor_cedula_idx ON public.eventos_seguridad USING btree (actor_documento);

CREATE INDEX eventos_seguridad_recuperacion_id_idx ON public.eventos_seguridad USING btree (recuperacion_id);

CREATE INDEX eventos_seguridad_sesion_id_idx ON public.eventos_seguridad USING btree (sesion_id);

CREATE INDEX eventos_seguridad_usuario_cedula_idx ON public.eventos_seguridad USING btree (usuario_documento);

CREATE INDEX intentos_notificacion_notificacion_id_idx ON public.intentos_notificacion USING btree (notificacion_id);

CREATE INDEX logs_tecnicos_contexto_id_idx ON public.logs_tecnicos USING btree (contexto_id);

CREATE INDEX logs_tecnicos_creado_en_nivel_idx ON public.logs_tecnicos USING btree (creado_en, nivel);

CREATE INDEX logs_tecnicos_operacion_id_idx ON public.logs_tecnicos USING btree (operacion_id);

CREATE INDEX logs_tecnicos_sesion_id_idx ON public.logs_tecnicos USING btree (sesion_id);

CREATE INDEX mantenimientos_contexto_id_idx ON public.mantenimientos USING btree (contexto_id);

CREATE INDEX mantenimientos_registrado_por_cedula_idx ON public.mantenimientos USING btree (registrado_por_documento);

CREATE INDEX movimientos_inventario_actor_cedula_idx ON public.movimientos_inventario USING btree (actor_documento);

CREATE UNIQUE INDEX movimientos_inventario_clave_idempotencia_key ON public.movimientos_inventario USING btree (clave_idempotencia);

CREATE INDEX movimientos_inventario_contexto_id_idx ON public.movimientos_inventario USING btree (contexto_id);

CREATE INDEX movimientos_inventario_creado_en_idx ON public.movimientos_inventario USING btree (creado_en);

CREATE INDEX movimientos_inventario_detalle_baja_id_idx ON public.movimientos_inventario USING btree (detalle_baja_id);

CREATE INDEX movimientos_inventario_detalle_devolucion_id_idx ON public.movimientos_inventario USING btree (detalle_devolucion_id);

CREATE INDEX movimientos_inventario_detalle_entrega_id_idx ON public.movimientos_inventario USING btree (detalle_entrega_id);

CREATE INDEX movimientos_inventario_detalle_mantenimiento_id_idx ON public.movimientos_inventario USING btree (detalle_mantenimiento_id);

CREATE INDEX movimientos_inventario_detalle_traslado_id_idx ON public.movimientos_inventario USING btree (detalle_traslado_id);

CREATE INDEX movimientos_inventario_existencia_id_idx ON public.movimientos_inventario USING btree (existencia_id);

CREATE INDEX movimientos_inventario_operacion_id_idx ON public.movimientos_inventario USING btree (operacion_id);

CREATE INDEX notificaciones_alerta_id_idx ON public.notificaciones USING btree (alerta_id);

CREATE UNIQUE INDEX notificaciones_clave_idempotencia_key ON public.notificaciones USING btree (clave_idempotencia);

CREATE INDEX notificaciones_estado_programada_en_idx ON public.notificaciones USING btree (estado, programada_en);

CREATE INDEX notificaciones_usuario_cedula_idx ON public.notificaciones USING btree (usuario_documento);

CREATE INDEX novedades_detalle_devolucion_id_idx ON public.novedades USING btree (detalle_devolucion_id);

CREATE INDEX novedades_detalle_prestamo_id_idx ON public.novedades USING btree (detalle_prestamo_id);

CREATE INDEX novedades_prestatario_cedula_idx ON public.novedades USING btree (prestatario_documento);

CREATE INDEX novedades_reportado_por_cedula_idx ON public.novedades USING btree (reportado_por_documento);

CREATE UNIQUE INDEX permisos_codigo_key ON public.permisos USING btree (codigo);

CREATE INDEX permisos_seccion_operacion_idx ON public.permisos USING btree (seccion, operacion);

CREATE INDEX recuperaciones_contrasena_iniciado_por_cedula_idx ON public.recuperaciones_contrasena USING btree (iniciado_por_documento);

CREATE UNIQUE INDEX recuperaciones_contrasena_token_hash_key ON public.recuperaciones_contrasena USING btree (token_hash);

CREATE INDEX recuperaciones_contrasena_usuario_cedula_idx ON public.recuperaciones_contrasena USING btree (usuario_documento);

CREATE INDEX referencias_anteriores_entidad_referencia_actual_idx ON public.referencias_anteriores USING btree (entidad, referencia_actual);

CREATE UNIQUE INDEX referencias_anteriores_entidad_referencia_anterior_key ON public.referencias_anteriores USING btree (entidad, referencia_anterior);

CREATE UNIQUE INDEX roles_codigo_key ON public.roles USING btree (clave);

CREATE UNIQUE INDEX sedes_codigo_key ON public.sedes USING btree (codigo);

CREATE INDEX sesion_contextos_sesion_id_idx ON public.sesion_contextos USING btree (sesion_id);

CREATE INDEX sesion_contextos_usuario_rol_id_idx ON public.sesion_contextos USING btree (usuario_rol_id);

CREATE UNIQUE INDEX sesion_un_contexto_abierto ON public.sesion_contextos USING btree (sesion_id) WHERE (fin IS NULL);

CREATE UNIQUE INDEX sesiones_token_hash_key ON public.sesiones USING btree (token_hash);

CREATE INDEX sesiones_usuario_cedula_idx ON public.sesiones USING btree (usuario_documento);

CREATE INDEX sesiones_vigencia ON public.sesiones USING btree (usuario_documento, expira_en) WHERE ((revocada_en IS NULL) AND (fin IS NULL));

CREATE UNIQUE INDEX usuarios_correo_key ON public.usuarios USING btree (correo);

CREATE INDEX usuarios_perfiles_pendientes ON public.usuarios USING btree (estado_perfil) WHERE (estado_perfil = 'PENDING'::"UserProfileStatus");

CREATE UNIQUE INDEX alertas_clave_deduplicacion_key ON public.alertas USING btree (clave_deduplicacion);

CREATE INDEX alertas_detalle_prestamo_id_idx ON public.alertas USING btree (detalle_prestamo_id);

CREATE INDEX alertas_resuelto_por_cedula_idx ON public.alertas USING btree (resuelto_por_documento);

CREATE INDEX alertas_lote_id_idx ON public.alertas USING btree (lote_codigo);

CREATE INDEX alertas_recurso_id_idx ON public.alertas USING btree (recurso_codigo);

CREATE INDEX detalle_prestamos_agregado_por_cedula_idx ON public.detalle_prestamos USING btree (agregado_por_documento);

CREATE INDEX detalle_prestamos_prestamo_id_idx ON public.detalle_prestamos USING btree (prestamo_id);

CREATE UNIQUE INDEX detalle_prestamos_id_prestamo_id_recurso_id_key ON public.detalle_prestamos USING btree (id, prestamo_id, recurso_codigo);

CREATE INDEX detalle_prestamos_recurso_id_idx ON public.detalle_prestamos USING btree (recurso_codigo);

CREATE INDEX existencias_laboratorio_id_idx ON public.existencias USING btree (laboratorio_codigo);

CREATE INDEX existencias_lote_id_idx ON public.existencias USING btree (lote_codigo);

CREATE UNIQUE INDEX existencias_id_recurso_id_key ON public.existencias USING btree (id, recurso_codigo);

CREATE INDEX existencias_recurso_id_idx ON public.existencias USING btree (recurso_codigo);

CREATE UNIQUE INDEX laboratorios_sede_id_codigo_key ON public.laboratorios USING btree (sede_codigo, codigo);

CREATE INDEX laboratorios_sede_id_idx ON public.laboratorios USING btree (sede_codigo);

CREATE INDEX lotes_recursos_recurso_id_idx ON public.lotes_recursos USING btree (recurso_codigo);

CREATE INDEX prestamos_aprobado_por_cedula_idx ON public.prestamos USING btree (aprobado_por_documento);

CREATE INDEX prestamos_contexto_id_idx ON public.prestamos USING btree (contexto_id);

CREATE INDEX prestamos_solicitante_cedula_idx ON public.prestamos USING btree (solicitante_documento);

CREATE INDEX prestamos_laboratorio_id_idx ON public.prestamos USING btree (laboratorio_codigo);

CREATE UNIQUE INDEX programas_academicos_codigo_key ON public.programas_academicos USING btree (codigo);

CREATE INDEX programas_academicos_sede_id_idx ON public.programas_academicos USING btree (sede_codigo);

CREATE UNIQUE INDEX recursos_codigo_barras_key ON public.recursos USING btree (codigo_barras);

CREATE UNIQUE INDEX recursos_codigo_key ON public.recursos USING btree (codigo);

CREATE UNIQUE INDEX recursos_numero_serie_key ON public.recursos USING btree (numero_serie);

CREATE UNIQUE INDEX recursos_rfid_key ON public.recursos USING btree (rfid);

CREATE INDEX recursos_categoria_id_idx ON public.recursos USING btree (categoria_codigo);

CREATE INDEX recursos_subcategoria_id_idx ON public.recursos USING btree (subcategoria_codigo);

CREATE INDEX rol_permisos_permiso_id_idx ON public.rol_permisos USING btree (permiso_codigo);

CREATE INDEX rol_permisos_rol_id_idx ON public.rol_permisos USING btree (rol_codigo);

CREATE UNIQUE INDEX rol_permisos_rol_id_permiso_id_key ON public.rol_permisos USING btree (rol_codigo, permiso_codigo);

CREATE INDEX subcategorias_recursos_categoria_id_idx ON public.subcategorias_recursos USING btree (categoria_codigo);

CREATE UNIQUE INDEX subcategorias_recursos_categoria_id_nombre_key ON public.subcategorias_recursos USING btree (categoria_codigo, nombre);

CREATE INDEX traslados_contexto_id_idx ON public.traslados USING btree (contexto_id);

CREATE INDEX traslados_recibido_por_cedula_idx ON public.traslados USING btree (recibido_por_documento);

CREATE INDEX traslados_solicitado_por_cedula_idx ON public.traslados USING btree (solicitado_por_documento);

CREATE INDEX traslados_laboratorio_destino_id_idx ON public.traslados USING btree (laboratorio_destino_codigo);

CREATE INDEX traslados_laboratorio_origen_id_idx ON public.traslados USING btree (laboratorio_origen_codigo);

CREATE INDEX usuario_programas_usuario_cedula_idx ON public.usuario_programas USING btree (usuario_documento);

CREATE INDEX usuario_programas_programa_id_idx ON public.usuario_programas USING btree (programa_codigo);

CREATE INDEX usuario_rol_permisos_otorgado_por_cedula_idx ON public.usuario_rol_permisos USING btree (otorgado_por_documento);

CREATE INDEX usuario_rol_permisos_usuario_rol_id_idx ON public.usuario_rol_permisos USING btree (usuario_rol_id);

CREATE INDEX usuario_rol_permisos_permiso_id_idx ON public.usuario_rol_permisos USING btree (permiso_codigo);

CREATE UNIQUE INDEX usuario_rol_permisos_usuario_rol_id_permiso_id_key ON public.usuario_rol_permisos USING btree (usuario_rol_id, permiso_codigo);

CREATE INDEX usuario_roles_usuario_cedula_idx ON public.usuario_roles USING btree (usuario_documento);

CREATE INDEX usuario_roles_laboratorio_id_idx ON public.usuario_roles USING btree (laboratorio_codigo);

CREATE INDEX usuario_roles_rol_id_idx ON public.usuario_roles USING btree (rol_codigo);

CREATE INDEX usuario_roles_sede_id_idx ON public.usuario_roles USING btree (sede_codigo);

CREATE INDEX vinculaciones_usuario_usuario_cedula_idx ON public.vinculaciones_usuario USING btree (usuario_documento);

CREATE INDEX vinculaciones_usuario_sede_id_idx ON public.vinculaciones_usuario USING btree (sede_codigo);

CREATE UNIQUE INDEX lotes_recursos_codigo_lote_recurso_codigo_natural_key ON public.lotes_recursos USING btree (codigo_lote, recurso_codigo);

CREATE UNIQUE INDEX subcategorias_recursos_codigo_categoria_codigo_natural_key ON public.subcategorias_recursos USING btree (codigo, categoria_codigo);

CREATE UNIQUE INDEX laboratorio_nombre_sede_key ON public.laboratorios USING btree (sede_codigo, lower(btrim((nombre)::text)));

CREATE UNIQUE INDEX usuario_roles_asignacion_unica ON public.usuario_roles USING btree (usuario_pais, usuario_tipo_documento, usuario_documento, rol_codigo, COALESCE(sede_codigo, ''::text), COALESCE(laboratorio_sede_codigo, ''::text), COALESCE(laboratorio_codigo, ''::text));

CREATE UNIQUE INDEX existencias_ubicacion_lote_unidad_key ON public.existencias USING btree (recurso_codigo, laboratorio_sede_codigo, laboratorio_codigo, lote_codigo, unidad_codigo) NULLS NOT DISTINCT;

CREATE UNIQUE INDEX detalle_traslado_existencia_key ON public.detalle_traslados USING btree (traslado_id, existencia_origen_id);

CREATE UNIQUE INDEX detalle_baja_existencia_key ON public.detalle_bajas USING btree (baja_id, existencia_id);

CREATE UNIQUE INDEX detalle_mantenimiento_existencia_key ON public.detalle_mantenimientos USING btree (mantenimiento_id, existencia_id);

CREATE UNIQUE INDEX imagenes_usuarios_principal_key ON public.imagenes_usuarios USING btree (pais_documento, tipo_documento, numero_documento) WHERE principal;

CREATE INDEX imagenes_usuarios_imagen_idx ON public.imagenes_usuarios USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_recursos_principal_key ON public.imagenes_recursos USING btree (codigo) WHERE principal;

CREATE INDEX imagenes_recursos_imagen_idx ON public.imagenes_recursos USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_unidades_recursos_principal_key ON public.imagenes_unidades_recursos USING btree (codigo) WHERE principal;

CREATE INDEX imagenes_unidades_recursos_imagen_idx ON public.imagenes_unidades_recursos USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_lotes_recursos_principal_key ON public.imagenes_lotes_recursos USING btree (codigo_lote) WHERE principal;

CREATE INDEX imagenes_lotes_recursos_imagen_idx ON public.imagenes_lotes_recursos USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_laboratorios_principal_key ON public.imagenes_laboratorios USING btree (sede_codigo, codigo) WHERE principal;

CREATE INDEX imagenes_laboratorios_imagen_idx ON public.imagenes_laboratorios USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_entregas_principal_key ON public.imagenes_entregas USING btree (id) WHERE principal;

CREATE INDEX imagenes_entregas_imagen_idx ON public.imagenes_entregas USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_devoluciones_principal_key ON public.imagenes_devoluciones USING btree (id) WHERE principal;

CREATE INDEX imagenes_devoluciones_imagen_idx ON public.imagenes_devoluciones USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_novedades_principal_key ON public.imagenes_novedades USING btree (id) WHERE principal;

CREATE INDEX imagenes_novedades_imagen_idx ON public.imagenes_novedades USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_mantenimientos_principal_key ON public.imagenes_mantenimientos USING btree (id) WHERE principal;

CREATE INDEX imagenes_mantenimientos_imagen_idx ON public.imagenes_mantenimientos USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_bajas_principal_key ON public.imagenes_bajas USING btree (id) WHERE principal;

CREATE INDEX imagenes_bajas_imagen_idx ON public.imagenes_bajas USING btree (imagen_id);

CREATE UNIQUE INDEX imagenes_traslados_principal_key ON public.imagenes_traslados USING btree (id) WHERE principal;

CREATE INDEX imagenes_traslados_imagen_idx ON public.imagenes_traslados USING btree (imagen_id);

CREATE UNIQUE INDEX contexto_activo_por_sesion_key ON public.sesion_contextos USING btree (sesion_id) WHERE (fin IS NULL);

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_detalle_prestamo_id_fkey" FOREIGN KEY (detalle_prestamo_id) REFERENCES detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_lote_id_fkey" FOREIGN KEY (lote_codigo) REFERENCES lotes_recursos(codigo_lote) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_recurso_id_fkey" FOREIGN KEY (recurso_codigo) REFERENCES recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "alertas" ADD CONSTRAINT "alertas_resuelto_por_cedula_fkey" FOREIGN KEY (resuelto_por_pais, resuelto_por_tipo_documento, resuelto_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_operacion_id_fkey" FOREIGN KEY (operacion_id) REFERENCES operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "bajas" ADD CONSTRAINT "bajas_registrado_por_cedula_fkey" FOREIGN KEY (registrado_por_pais, registrado_por_tipo_documento, registrado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "configuraciones" ADD CONSTRAINT "configuraciones_actualizado_por_cedula_fkey" FOREIGN KEY (actualizado_por_pais, actualizado_por_tipo_documento, actualizado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_baja_id_fkey" FOREIGN KEY (baja_id) REFERENCES bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_detalle_entrega_id_fkey" FOREIGN KEY (detalle_entrega_id) REFERENCES detalle_entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_devolucion_id_fkey" FOREIGN KEY (devolucion_id) REFERENCES devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_detalle_prestamo_id_fkey" FOREIGN KEY (detalle_prestamo_id) REFERENCES detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_entrega_id_fkey" FOREIGN KEY (entrega_id) REFERENCES entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_mantenimiento_id_fkey" FOREIGN KEY (mantenimiento_id) REFERENCES mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_agregado_por_cedula_fkey" FOREIGN KEY (agregado_por_pais, agregado_por_tipo_documento, agregado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_prestamo_id_fkey" FOREIGN KEY (prestamo_id) REFERENCES prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_recurso_id_fkey" FOREIGN KEY (recurso_codigo) REFERENCES recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_existencia_origen_id_fkey" FOREIGN KEY (existencia_origen_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_traslado_id_fkey" FOREIGN KEY (traslado_id) REFERENCES traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_devuelto_por_cedula_fkey" FOREIGN KEY (devuelto_por_pais, devuelto_por_tipo_documento, devuelto_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_prestamo_id_fkey" FOREIGN KEY (prestamo_id) REFERENCES prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_recibido_por_cedula_fkey" FOREIGN KEY (recibido_por_pais, recibido_por_tipo_documento, recibido_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_entregado_por_cedula_fkey" FOREIGN KEY (entregado_por_pais, entregado_por_tipo_documento, entregado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_prestamo_id_fkey" FOREIGN KEY (prestamo_id) REFERENCES prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "entregas" ADD CONSTRAINT "entregas_recibido_por_cedula_fkey" FOREIGN KEY (recibido_por_pais, recibido_por_tipo_documento, recibido_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_actor_cedula_fkey" FOREIGN KEY (actor_pais, actor_tipo_documento, actor_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_operacion_id_fkey" FOREIGN KEY (operacion_id) REFERENCES operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_recuperacion_id_fkey" FOREIGN KEY (recuperacion_id) REFERENCES recuperaciones_contrasena(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencia_lote_coherente" FOREIGN KEY (lote_codigo, recurso_codigo) REFERENCES lotes_recursos(codigo_lote, recurso_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencia_unidad_recurso_fkey" FOREIGN KEY (unidad_codigo, recurso_codigo) REFERENCES unidades_recursos(codigo, recurso_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_laboratorio_id_fkey" FOREIGN KEY (laboratorio_sede_codigo, laboratorio_codigo) REFERENCES laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_lote_id_fkey" FOREIGN KEY (lote_codigo) REFERENCES lotes_recursos(codigo_lote) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "existencias" ADD CONSTRAINT "existencias_recurso_id_fkey" FOREIGN KEY (recurso_codigo) REFERENCES recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_bajas" ADD CONSTRAINT "imagenes_bajas_id_fkey" FOREIGN KEY (id) REFERENCES bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_bajas" ADD CONSTRAINT "imagenes_bajas_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_devoluciones" ADD CONSTRAINT "imagenes_devoluciones_id_fkey" FOREIGN KEY (id) REFERENCES devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_devoluciones" ADD CONSTRAINT "imagenes_devoluciones_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_entregas" ADD CONSTRAINT "imagenes_entregas_id_fkey" FOREIGN KEY (id) REFERENCES entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_entregas" ADD CONSTRAINT "imagenes_entregas_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_laboratorios" ADD CONSTRAINT "imagenes_laboratorios_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_laboratorios" ADD CONSTRAINT "imagenes_laboratorios_sede_codigo_codigo_fkey" FOREIGN KEY (sede_codigo, codigo) REFERENCES laboratorios(sede_codigo, codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_lotes_recursos" ADD CONSTRAINT "imagenes_lotes_recursos_codigo_lote_fkey" FOREIGN KEY (codigo_lote) REFERENCES lotes_recursos(codigo_lote) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_lotes_recursos" ADD CONSTRAINT "imagenes_lotes_recursos_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_mantenimientos" ADD CONSTRAINT "imagenes_mantenimientos_id_fkey" FOREIGN KEY (id) REFERENCES mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_mantenimientos" ADD CONSTRAINT "imagenes_mantenimientos_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_novedades" ADD CONSTRAINT "imagenes_novedades_id_fkey" FOREIGN KEY (id) REFERENCES novedades(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_novedades" ADD CONSTRAINT "imagenes_novedades_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_recursos" ADD CONSTRAINT "imagenes_recursos_codigo_fkey" FOREIGN KEY (codigo) REFERENCES recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_recursos" ADD CONSTRAINT "imagenes_recursos_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes" ADD CONSTRAINT "imagenes_subida_por_pais_subida_por_tipo_documento_subida__fkey" FOREIGN KEY (subida_por_pais, subida_por_tipo_documento, subida_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_traslados" ADD CONSTRAINT "imagenes_traslados_id_fkey" FOREIGN KEY (id) REFERENCES traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_traslados" ADD CONSTRAINT "imagenes_traslados_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_unidades_recursos" ADD CONSTRAINT "imagenes_unidades_recursos_codigo_fkey" FOREIGN KEY (codigo) REFERENCES unidades_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "imagenes_unidades_recursos" ADD CONSTRAINT "imagenes_unidades_recursos_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_usuarios" ADD CONSTRAINT "imagenes_usuarios_imagen_id_fkey" FOREIGN KEY (imagen_id) REFERENCES imagenes(id) ON DELETE RESTRICT;

ALTER TABLE "imagenes_usuarios" ADD CONSTRAINT "imagenes_usuarios_pais_documento_tipo_documento_numero_doc_fkey" FOREIGN KEY (pais_documento, tipo_documento, numero_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "intentos_notificacion" ADD CONSTRAINT "intentos_notificacion_notificacion_id_fkey" FOREIGN KEY (notificacion_id) REFERENCES notificaciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "laboratorios" ADD CONSTRAINT "laboratorios_sede_id_fkey" FOREIGN KEY (sede_codigo) REFERENCES sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_operacion_id_fkey" FOREIGN KEY (operacion_id) REFERENCES operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_recurso_id_fkey" FOREIGN KEY (recurso_codigo) REFERENCES recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_registrado_por_cedula_fkey" FOREIGN KEY (registrado_por_pais, registrado_por_tipo_documento, registrado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_actor_cedula_fkey" FOREIGN KEY (actor_pais, actor_tipo_documento, actor_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_baja_id_fkey" FOREIGN KEY (detalle_baja_id) REFERENCES detalle_bajas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_devolucion_id_fkey" FOREIGN KEY (detalle_devolucion_id) REFERENCES detalle_devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_entrega_id_fkey" FOREIGN KEY (detalle_entrega_id) REFERENCES detalle_entregas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_mantenimiento_id_fkey" FOREIGN KEY (detalle_mantenimiento_id) REFERENCES detalle_mantenimientos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_traslado_id_fkey" FOREIGN KEY (detalle_traslado_id) REFERENCES detalle_traslados(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_existencia_id_fkey" FOREIGN KEY (existencia_id) REFERENCES existencias(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_operacion_id_fkey" FOREIGN KEY (operacion_id) REFERENCES operaciones_sistema(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_alerta_id_fkey" FOREIGN KEY (alerta_id) REFERENCES alertas(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_devolucion_id_fkey" FOREIGN KEY (detalle_devolucion_id) REFERENCES detalle_devoluciones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_prestamo_id_fkey" FOREIGN KEY (detalle_prestamo_id) REFERENCES detalle_prestamos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_prestatario_cedula_fkey" FOREIGN KEY (prestatario_pais, prestatario_tipo_documento, prestatario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "novedades" ADD CONSTRAINT "novedades_reportado_por_cedula_fkey" FOREIGN KEY (reportado_por_pais, reportado_por_tipo_documento, reportado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "periodos_usuario_programa" ADD CONSTRAINT "periodos_usuario_programa_usuario_pais_usuario_tipo_docume_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento, programa_codigo) REFERENCES usuario_programas(usuario_pais, usuario_tipo_documento, usuario_documento, programa_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_aprobado_por_cedula_fkey" FOREIGN KEY (aprobado_por_pais, aprobado_por_tipo_documento, aprobado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_laboratorio_id_fkey" FOREIGN KEY (laboratorio_sede_codigo, laboratorio_codigo) REFERENCES laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_solicitante_cedula_fkey" FOREIGN KEY (solicitante_pais, solicitante_tipo_documento, solicitante_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "programas_academicos" ADD CONSTRAINT "programas_academicos_sede_id_fkey" FOREIGN KEY (sede_codigo) REFERENCES sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_iniciado_por_cedula_fkey" FOREIGN KEY (iniciado_por_pais, iniciado_por_tipo_documento, iniciado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recursos" ADD CONSTRAINT "recurso_subcategoria_coherente" FOREIGN KEY (subcategoria_codigo, categoria_codigo) REFERENCES subcategorias_recursos(codigo, categoria_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_categoria_id_fkey" FOREIGN KEY (categoria_codigo) REFERENCES categorias_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "recursos" ADD CONSTRAINT "recursos_subcategoria_id_fkey" FOREIGN KEY (subcategoria_codigo) REFERENCES subcategorias_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_permiso_id_fkey" FOREIGN KEY (permiso_codigo) REFERENCES permisos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_rol_id_fkey" FOREIGN KEY (rol_codigo) REFERENCES roles(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_sesion_id_fkey" FOREIGN KEY (sesion_id) REFERENCES sesiones(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_usuario_rol_id_fkey" FOREIGN KEY (usuario_rol_id) REFERENCES usuario_roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "sesiones" ADD CONSTRAINT "sesiones_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "subcategorias_recursos" ADD CONSTRAINT "subcategorias_recursos_categoria_id_fkey" FOREIGN KEY (categoria_codigo) REFERENCES categorias_recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_contexto_id_fkey" FOREIGN KEY (contexto_id) REFERENCES sesion_contextos(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_destino_id_fkey" FOREIGN KEY (laboratorio_destino_sede_codigo, laboratorio_destino_codigo) REFERENCES laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_origen_id_fkey" FOREIGN KEY (laboratorio_origen_sede_codigo, laboratorio_origen_codigo) REFERENCES laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_recibido_por_cedula_fkey" FOREIGN KEY (recibido_por_pais, recibido_por_tipo_documento, recibido_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "traslados" ADD CONSTRAINT "traslados_solicitado_por_cedula_fkey" FOREIGN KEY (solicitado_por_pais, solicitado_por_tipo_documento, solicitado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "unidades_recursos" ADD CONSTRAINT "unidades_recursos_lote_codigo_recurso_codigo_fkey" FOREIGN KEY (lote_codigo, recurso_codigo) REFERENCES lotes_recursos(codigo_lote, recurso_codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "unidades_recursos" ADD CONSTRAINT "unidades_recursos_recurso_codigo_fkey" FOREIGN KEY (recurso_codigo) REFERENCES recursos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_programa_id_fkey" FOREIGN KEY (programa_codigo) REFERENCES programas_academicos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_otorgado_por_cedula_fkey" FOREIGN KEY (otorgado_por_pais, otorgado_por_tipo_documento, otorgado_por_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_permiso_id_fkey" FOREIGN KEY (permiso_codigo) REFERENCES permisos(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_usuario_rol_id_fkey" FOREIGN KEY (usuario_rol_id) REFERENCES usuario_roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_laboratorio_id_fkey" FOREIGN KEY (laboratorio_sede_codigo, laboratorio_codigo) REFERENCES laboratorios(sede_codigo, codigo) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_rol_id_fkey" FOREIGN KEY (rol_codigo) REFERENCES roles(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_sede_id_fkey" FOREIGN KEY (sede_codigo) REFERENCES sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "usuario_roles" ADD CONSTRAINT "usuario_roles_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_sede_id_fkey" FOREIGN KEY (sede_codigo) REFERENCES sedes(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_usuario_cedula_fkey" FOREIGN KEY (usuario_pais, usuario_tipo_documento, usuario_documento) REFERENCES usuarios(pais_documento, tipo_documento, numero_documento) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER SEQUENCE "alertas_id_seq" OWNED BY "alertas"."id";

ALTER SEQUENCE "auditoria_id_seq" OWNED BY "auditoria"."id";

ALTER SEQUENCE "bajas_id_seq" OWNED BY "bajas"."id";

ALTER SEQUENCE "detalle_bajas_id_seq" OWNED BY "detalle_bajas"."id";

ALTER SEQUENCE "detalle_devoluciones_id_seq" OWNED BY "detalle_devoluciones"."id";

ALTER SEQUENCE "detalle_entregas_id_seq" OWNED BY "detalle_entregas"."id";

ALTER SEQUENCE "detalle_mantenimientos_id_seq" OWNED BY "detalle_mantenimientos"."id";

ALTER SEQUENCE "detalle_prestamos_id_seq" OWNED BY "detalle_prestamos"."id";

ALTER SEQUENCE "detalle_traslados_id_seq" OWNED BY "detalle_traslados"."id";

ALTER SEQUENCE "devoluciones_id_seq" OWNED BY "devoluciones"."id";

ALTER SEQUENCE "entregas_id_seq" OWNED BY "entregas"."id";

ALTER SEQUENCE "eventos_seguridad_id_seq" OWNED BY "eventos_seguridad"."id";

ALTER SEQUENCE "existencias_id_seq" OWNED BY "existencias"."id";

ALTER SEQUENCE "imagenes_id_seq" OWNED BY "imagenes"."id";

ALTER SEQUENCE "intentos_notificacion_id_seq" OWNED BY "intentos_notificacion"."id";

ALTER SEQUENCE "logs_tecnicos_id_seq" OWNED BY "logs_tecnicos"."id";

ALTER SEQUENCE "mantenimientos_id_seq" OWNED BY "mantenimientos"."id";

ALTER SEQUENCE "movimientos_inventario_id_seq" OWNED BY "movimientos_inventario"."id";

ALTER SEQUENCE "notificaciones_id_seq" OWNED BY "notificaciones"."id";

ALTER SEQUENCE "novedades_id_seq" OWNED BY "novedades"."id";

ALTER SEQUENCE "operaciones_sistema_id_seq" OWNED BY "operaciones_sistema"."id";

ALTER SEQUENCE "periodos_usuario_programa_id_seq" OWNED BY "periodos_usuario_programa"."id";

ALTER SEQUENCE "prestamos_id_seq" OWNED BY "prestamos"."id";

ALTER SEQUENCE "recuperaciones_contrasena_id_seq" OWNED BY "recuperaciones_contrasena"."id";

ALTER SEQUENCE "sesion_contextos_id_seq" OWNED BY "sesion_contextos"."id";

ALTER SEQUENCE "sesiones_id_seq" OWNED BY "sesiones"."id";

ALTER SEQUENCE "traslados_id_seq" OWNED BY "traslados"."id";

ALTER SEQUENCE "usuario_roles_id_seq" OWNED BY "usuario_roles"."id";

ALTER SEQUENCE "vinculaciones_usuario_id_seq" OWNED BY "vinculaciones_usuario"."id";

CREATE TRIGGER auditoria_no_truncar BEFORE TRUNCATE ON public.auditoria FOR EACH STATEMENT EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER auditoria_solo_insercion BEFORE DELETE OR UPDATE ON public.auditoria FOR EACH ROW EXECUTE FUNCTION auditoria_impedir_modificacion();

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.categorias_recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER detalle_devolucion_valido BEFORE INSERT ON public.detalle_devoluciones FOR EACH ROW EXECUTE FUNCTION validar_detalle_devolucion();

CREATE CONSTRAINT TRIGGER devolucion_movimiento_completo AFTER INSERT ON public.detalle_devoluciones DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verificar_movimiento_completo();

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.detalle_devoluciones FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER detalle_entrega_valido BEFORE INSERT ON public.detalle_entregas FOR EACH ROW EXECUTE FUNCTION validar_detalle_entrega();

CREATE CONSTRAINT TRIGGER entrega_movimiento_completo AFTER INSERT ON public.detalle_entregas DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verificar_movimiento_completo();

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.detalle_entregas FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER detalle_prestado_protegido BEFORE UPDATE ON public.detalle_prestamos FOR EACH ROW EXECUTE FUNCTION proteger_detalle_prestado();

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.devoluciones FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER entrega_receptor_valido BEFORE INSERT ON public.entregas FOR EACH ROW EXECUTE FUNCTION validar_entrega();

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.entregas FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.eventos_seguridad FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER existencias_protegidas BEFORE INSERT OR UPDATE ON public.existencias FOR EACH ROW EXECUTE FUNCTION proteger_existencias();

CREATE TRIGGER imagen_original_inmutable BEFORE UPDATE ON public.imagenes FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.intentos_notificacion FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.laboratorios FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.logs_tecnicos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.lotes_recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo_lote');

CREATE TRIGGER historial_inmutable BEFORE DELETE OR UPDATE ON public.movimientos_inventario FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE TRIGGER movimiento_actualiza_saldos AFTER INSERT ON public.movimientos_inventario FOR EACH ROW EXECUTE FUNCTION aplicar_movimiento_inventario();

CREATE TRIGGER movimiento_origen_valido BEFORE INSERT ON public.movimientos_inventario FOR EACH ROW EXECUTE FUNCTION validar_origen_movimiento();

CREATE TRIGGER novedad_prestatario_valido BEFORE INSERT OR UPDATE ON public.novedades FOR EACH ROW EXECUTE FUNCTION validar_novedad_prestatario();

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.permisos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER categoria_recurso_valida BEFORE INSERT OR UPDATE ON public.recursos FOR EACH ROW EXECUTE FUNCTION validar_categoria_recurso();

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.roles FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER rol_nuevo_acceso_total AFTER INSERT OR UPDATE OF activo ON public.roles FOR EACH ROW EXECUTE FUNCTION actualizar_roles_acceso_total();

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.sedes FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER contexto_usuario_valido BEFORE INSERT OR UPDATE ON public.sesion_contextos FOR EACH ROW EXECUTE FUNCTION validar_contexto_sesion();

CREATE TRIGGER sesion_cierra_contextos AFTER UPDATE OF fin, revocada_en ON public.sesiones FOR EACH ROW EXECUTE FUNCTION cerrar_contextos_sesion();

CREATE TRIGGER codigo_permanente BEFORE UPDATE ON public.subcategorias_recursos FOR EACH ROW EXECUTE FUNCTION impedir_cambio_codigo('codigo');

CREATE TRIGGER unidad_identidad_protegida BEFORE UPDATE ON public.unidades_recursos FOR EACH ROW EXECUTE FUNCTION proteger_unidad_usada();

CREATE TRIGGER asignacion_usada_inmutable BEFORE UPDATE ON public.usuario_roles FOR EACH ROW EXECUTE FUNCTION proteger_asignacion_usada();

CREATE TRIGGER cuenta_acceso_total_roles AFTER INSERT OR UPDATE OF acceso_total ON public.usuarios FOR EACH ROW EXECUTE FUNCTION actualizar_cuenta_acceso_total();

CREATE VIEW "vista_permisos_contexto" AS  SELECT c.id AS contexto_id,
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
   FROM (((((((sesion_contextos c
     JOIN sesiones s ON ((s.id = c.sesion_id)))
     JOIN usuarios u ON ((((u.pais_documento)::text = (s.usuario_pais)::text) AND ((u.tipo_documento)::text = (s.usuario_tipo_documento)::text) AND ((u.numero_documento)::text = (s.usuario_documento)::text) AND u.activo)))
     JOIN usuario_roles a ON (((a.id = c.usuario_rol_id) AND a.activo)))
     JOIN roles r ON ((((r.codigo)::text = a.rol_codigo) AND r.activo)))
     JOIN permisos p ON (p.activo))
     LEFT JOIN rol_permisos rp ON (((rp.rol_codigo = a.rol_codigo) AND (rp.permiso_codigo = (p.codigo)::text))))
     LEFT JOIN usuario_rol_permisos up ON (((up.usuario_rol_id = a.id) AND (up.permiso_codigo = (p.codigo)::text))))
  WHERE ((c.fin IS NULL) AND (s.fin IS NULL) AND (s.revocada_en IS NULL) AND (s.expira_en > CURRENT_TIMESTAMP) AND COALESCE(up.permitido, (u.acceso_total OR (rp.permiso_codigo IS NOT NULL))));;

CREATE VIEW "vista_auditoria_usuarios" AS  SELECT id,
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
   FROM auditoria a;;

CREATE VIEW "vista_auditoria_legible" AS  SELECT a.id AS registro,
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
   FROM ((((((((((((auditoria a
     LEFT JOIN usuarios u ON ((((u.pais_documento)::text = (a.usuario_pais)::text) AND ((u.tipo_documento)::text = (a.usuario_tipo_documento)::text) AND ((u.numero_documento)::text = (a.usuario_documento)::text))))
     LEFT JOIN sesion_contextos c ON ((c.id = a.contexto_id)))
     LEFT JOIN usuario_roles ur ON ((ur.id = c.usuario_rol_id)))
     LEFT JOIN roles r ON (((r.codigo)::text = ur.rol_codigo)))
     LEFT JOIN laboratorios l ON (((l.sede_codigo = ur.laboratorio_sede_codigo) AND ((l.codigo)::text = ur.laboratorio_codigo))))
     LEFT JOIN sedes s ON (((s.codigo)::text = ur.sede_codigo)))
     LEFT JOIN usuarios tu ON ((((a.entidad)::text = 'usuarios'::text) AND ((((((tu.pais_documento)::text || ':'::text) || (tu.tipo_documento)::text) || ':'::text) || (tu.numero_documento)::text) = (a.entidad_id)::text))))
     LEFT JOIN sedes ts ON ((((a.entidad)::text = 'sedes'::text) AND ((ts.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN roles tr ON ((((a.entidad)::text = 'roles'::text) AND ((tr.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN permisos tp ON ((((a.entidad)::text = 'permisos'::text) AND ((tp.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN categorias_recursos rc ON ((((a.entidad)::text = 'categorias_recursos'::text) AND ((rc.codigo)::text = (a.entidad_id)::text))))
     LEFT JOIN recursos rr ON ((((a.entidad)::text = 'recursos'::text) AND ((rr.codigo)::text = (a.entidad_id)::text))));;

CREATE VIEW "vista_unidades_recursos" AS  SELECT u.codigo AS unidad,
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
   FROM ((unidades_recursos u
     JOIN recursos r ON (((r.codigo)::text = u.recurso_codigo)))
     LEFT JOIN existencias e ON (((e.unidad_codigo)::text = (u.codigo)::text)));;

CREATE VIEW "vista_prestamos_detalle" AS  SELECT d.id AS detalle_prestamo_id,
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
   FROM (((detalle_prestamos d
     JOIN prestamos p ON ((p.id = d.prestamo_id)))
     LEFT JOIN LATERAL ( SELECT sum(detalle_entregas.cantidad) AS entregado
           FROM detalle_entregas
          WHERE (detalle_entregas.detalle_prestamo_id = d.id)) e ON (true))
     LEFT JOIN LATERAL ( SELECT sum(vd.cantidad) AS devuelto
           FROM (detalle_devoluciones vd
             JOIN detalle_entregas ed ON ((ed.id = vd.detalle_entrega_id)))
          WHERE (ed.detalle_prestamo_id = d.id)) v ON (true));;

ALTER TABLE periodos_usuario_programa DROP CONSTRAINT periodos_usuario_programa_check;

ALTER TABLE periodos_usuario_programa ADD CONSTRAINT periodos_usuario_programa_check CHECK(inicio IS NULL OR fin IS NULL OR fin>=inicio);

CREATE UNIQUE INDEX periodo_programa_abierto_key ON periodos_usuario_programa(usuario_pais,usuario_tipo_documento,usuario_documento,programa_codigo) WHERE fin IS NULL;

CREATE FUNCTION proteger_contexto_historico() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 IF TG_OP='DELETE' OR ROW(NEW.sesion_id,NEW.usuario_rol_id,NEW.inicio) IS DISTINCT FROM ROW(OLD.sesion_id,OLD.usuario_rol_id,OLD.inicio) OR (OLD.fin IS NOT NULL AND NEW.fin IS DISTINCT FROM OLD.fin) THEN RAISE EXCEPTION 'El contexto conserva sesion, rol e intervalo historico' USING ERRCODE='23000'; END IF;
 RETURN NEW; END $$;
CREATE TRIGGER contexto_historico_protegido BEFORE DELETE OR UPDATE ON sesion_contextos FOR EACH ROW EXECUTE FUNCTION proteger_contexto_historico();

INSERT INTO auditoria(accion,entidad,referencia_legible,detalle) VALUES('PRIMARY_KEY_COLUMN_ORDER','base_de_datos','Columnas de claves primarias al inicio de cada tabla',jsonb_build_object('tablas',56,'datos_conservados',true));

COMMIT;
