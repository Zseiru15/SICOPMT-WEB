BEGIN;
-- CreateEnum
CREATE TYPE "OperationResult" AS ENUM ('SUCCESS', 'DENIED', 'FAILURE');

-- CreateEnum
CREATE TYPE "LogLevel" AS ENUM ('INFO', 'WARNING', 'ERROR', 'CRITICAL');

-- CreateEnum
CREATE TYPE "RecoveryMethod" AS ENUM ('EMAIL', 'ASSISTED');

-- CreateEnum
CREATE TYPE "ResourceKind" AS ENUM ('EQUIPO', 'CONSUMIBLE', 'EXTRA');

-- CreateEnum
CREATE TYPE "TrackingMode" AS ENUM ('INDIVIDUAL', 'QUANTITY');

-- CreateEnum
CREATE TYPE "LoanStatus" AS ENUM ('REQUESTED', 'APPROVED', 'IN_PROGRESS', 'PARTIALLY_RETURNED', 'CLOSED', 'CANCELLED', 'REJECTED');

-- CreateEnum
CREATE TYPE "ReturnCondition" AS ENUM ('GOOD', 'DAMAGED', 'INCOMPLETE');

-- CreateEnum
CREATE TYPE "IncidentStatus" AS ENUM ('OPEN', 'UNDER_REVIEW', 'RESOLVED');

-- CreateEnum
CREATE TYPE "TransferStatus" AS ENUM ('REQUESTED', 'IN_TRANSIT', 'RECEIVED', 'REJECTED', 'CANCELLED', 'DISCREPANCY');

-- CreateEnum
CREATE TYPE "MaintenanceType" AS ENUM ('PREVENTIVE', 'CORRECTIVE');

-- CreateEnum
CREATE TYPE "MaintenanceStatus" AS ENUM ('PLANNED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "MovementType" AS ENUM ('ENTRY', 'DELIVERY', 'RETURN', 'CONSUMPTION', 'TRANSFER_OUT', 'TRANSFER_IN', 'RETIREMENT', 'MAINTENANCE_OUT', 'MAINTENANCE_IN', 'ADJUSTMENT');

-- CreateEnum
CREATE TYPE "AlertStatus" AS ENUM ('OPEN', 'ACKNOWLEDGED', 'RESOLVED');

-- CreateEnum
CREATE TYPE "NotificationStatus" AS ENUM ('PENDING', 'PROCESSING', 'SENT', 'FAILED', 'CANCELLED');

-- AlterTable
ALTER TABLE "usuarios" ADD COLUMN     "cedula" VARCHAR(30) NOT NULL,
ADD COLUMN     "contrasena_cambiada_en" TIMESTAMPTZ(3),
ADD COLUMN     "correo_verificado_en" TIMESTAMPTZ(3),
ADD COLUMN     "telefono" VARCHAR(30);

-- AlterTable
ALTER TABLE "roles" ADD COLUMN     "activo" BOOLEAN NOT NULL DEFAULT true;

-- AlterTable
ALTER TABLE "usuario_roles" ADD COLUMN     "activo" BOOLEAN NOT NULL DEFAULT true;

-- AlterTable
ALTER TABLE "auditoria" ADD COLUMN     "antes" JSONB,
ADD COLUMN     "contexto_id" UUID,
ADD COLUMN     "correlacion_id" UUID,
ADD COLUMN     "despues" JSONB,
ADD COLUMN     "resultado" "OperationResult" NOT NULL DEFAULT 'SUCCESS',
ADD COLUMN     "sesion_id" UUID;

-- CreateTable
CREATE TABLE "programas_academicos" (
    "id" UUID NOT NULL,
    "codigo" VARCHAR(40) NOT NULL,
    "nombre" VARCHAR(150) NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "sede_id" UUID NOT NULL,

    CONSTRAINT "programas_academicos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "usuario_programas" (
    "id" UUID NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "usuario_id" UUID NOT NULL,
    "programa_id" UUID NOT NULL,

    CONSTRAINT "usuario_programas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "vinculaciones_usuario" (
    "id" UUID NOT NULL,
    "tipo" VARCHAR(40) NOT NULL,
    "inicio" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "fin" TIMESTAMPTZ(3),
    "usuario_id" UUID NOT NULL,
    "sede_id" UUID,

    CONSTRAINT "vinculaciones_usuario_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permisos" (
    "id" UUID NOT NULL,
    "codigo" VARCHAR(100) NOT NULL,
    "descripcion" VARCHAR(250) NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "permisos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rol_permisos" (
    "id" UUID NOT NULL,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "rol_id" UUID NOT NULL,
    "permiso_id" UUID NOT NULL,

    CONSTRAINT "rol_permisos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "usuario_rol_permisos" (
    "id" UUID NOT NULL,
    "permitido" BOOLEAN NOT NULL,
    "motivo" VARCHAR(500) NOT NULL,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "usuario_rol_id" UUID NOT NULL,
    "permiso_id" UUID NOT NULL,
    "otorgado_por_id" UUID NOT NULL,

    CONSTRAINT "usuario_rol_permisos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sesiones" (
    "id" UUID NOT NULL,
    "token_hash" VARCHAR(128) NOT NULL,
    "inicio" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "ultima_actividad" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expira_en" TIMESTAMPTZ(3) NOT NULL,
    "fin" TIMESTAMPTZ(3),
    "revocada_en" TIMESTAMPTZ(3),
    "ip" VARCHAR(45),
    "agente" VARCHAR(500),
    "usuario_id" UUID NOT NULL,

    CONSTRAINT "sesiones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sesion_contextos" (
    "id" UUID NOT NULL,
    "inicio" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "fin" TIMESTAMPTZ(3),
    "sesion_id" UUID NOT NULL,
    "usuario_rol_id" UUID NOT NULL,

    CONSTRAINT "sesion_contextos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "logs_tecnicos" (
    "id" UUID NOT NULL,
    "nivel" "LogLevel" NOT NULL,
    "codigo" VARCHAR(100) NOT NULL,
    "mensaje" TEXT NOT NULL,
    "detalle" JSONB,
    "correlacion_id" UUID,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sesion_id" UUID,
    "contexto_id" UUID,

    CONSTRAINT "logs_tecnicos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "recuperaciones_contrasena" (
    "id" UUID NOT NULL,
    "metodo" "RecoveryMethod" NOT NULL,
    "token_hash" VARCHAR(128) NOT NULL,
    "expira_en" TIMESTAMPTZ(3) NOT NULL,
    "usado_en" TIMESTAMPTZ(3),
    "revocado_en" TIMESTAMPTZ(3),
    "verificacion_identidad" VARCHAR(500),
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "usuario_id" UUID NOT NULL,
    "iniciado_por_id" UUID,

    CONSTRAINT "recuperaciones_contrasena_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "eventos_seguridad" (
    "id" UUID NOT NULL,
    "tipo" VARCHAR(80) NOT NULL,
    "metodo" "RecoveryMethod",
    "resultado" "OperationResult" NOT NULL,
    "correlacion_id" UUID,
    "detalle" JSONB,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "usuario_id" UUID NOT NULL,
    "actor_id" UUID,
    "recuperacion_id" UUID,
    "sesion_id" UUID,

    CONSTRAINT "eventos_seguridad_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categorias_recursos" (
    "id" UUID NOT NULL,
    "codigo" "ResourceKind" NOT NULL,
    "nombre" VARCHAR(100) NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "categorias_recursos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "subcategorias_recursos" (
    "id" UUID NOT NULL,
    "nombre" VARCHAR(120) NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "categoria_id" UUID NOT NULL,

    CONSTRAINT "subcategorias_recursos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "recursos" (
    "id" UUID NOT NULL,
    "codigo" VARCHAR(60) NOT NULL,
    "nombre" VARCHAR(180) NOT NULL,
    "descripcion" TEXT,
    "seguimiento" "TrackingMode" NOT NULL,
    "retornable" BOOLEAN NOT NULL,
    "unidad" VARCHAR(30) NOT NULL,
    "marca" VARCHAR(100),
    "modelo" VARCHAR(100),
    "numero_serie" VARCHAR(120),
    "codigo_barras" VARCHAR(120),
    "rfid" VARCHAR(120),
    "adquisicion" DATE,
    "vencimiento" DATE,
    "proximo_mantenimiento" TIMESTAMPTZ(3),
    "umbral_mantenimiento_segundos" BIGINT,
    "existencia_minima" DECIMAL(14,3),
    "limite_prestamo_segundos" INTEGER,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMPTZ(3) NOT NULL,
    "categoria_id" UUID NOT NULL,
    "subcategoria_id" UUID,

    CONSTRAINT "recursos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lotes_recursos" (
    "id" UUID NOT NULL,
    "codigo_lote" VARCHAR(100),
    "fabricacion" DATE,
    "ingreso" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "vencimiento" DATE,
    "cantidad_ingreso" DECIMAL(14,3) NOT NULL,
    "observaciones" TEXT,
    "recurso_id" UUID NOT NULL,
    "recibido_por_id" UUID NOT NULL,
    "laboratorio_ingreso_id" UUID NOT NULL,

    CONSTRAINT "lotes_recursos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "existencias" (
    "id" UUID NOT NULL,
    "disponible" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "prestado" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "mantenimiento" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "en_transito" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "baja" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "consumido" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "actualizado_en" TIMESTAMPTZ(3) NOT NULL,
    "recurso_id" UUID NOT NULL,
    "lote_id" UUID,
    "laboratorio_id" UUID NOT NULL,

    CONSTRAINT "existencias_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "prestamos" (
    "id" UUID NOT NULL,
    "numero" BIGSERIAL NOT NULL,
    "estado" "LoanStatus" NOT NULL DEFAULT 'REQUESTED',
    "solicitado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "aprobado_en" TIMESTAMPTZ(3),
    "cerrado_en" TIMESTAMPTZ(3),
    "observaciones" TEXT,
    "solicitante_id" UUID NOT NULL,
    "aprobado_por_id" UUID,
    "laboratorio_id" UUID NOT NULL,
    "contexto_id" UUID NOT NULL,

    CONSTRAINT "prestamos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detalle_prestamos" (
    "id" UUID NOT NULL,
    "cantidad_solicitada" DECIMAL(14,3) NOT NULL,
    "devolucion_prevista" TIMESTAMPTZ(3),
    "requiere_devolucion" BOOLEAN NOT NULL,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "prestamo_id" UUID NOT NULL,
    "recurso_id" UUID NOT NULL,
    "agregado_por_id" UUID NOT NULL,

    CONSTRAINT "detalle_prestamos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "entregas" (
    "id" UUID NOT NULL,
    "entregado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "observaciones" TEXT,
    "prestamo_id" UUID NOT NULL,
    "entregado_por_id" UUID NOT NULL,
    "recibido_por_id" UUID NOT NULL,
    "contexto_id" UUID NOT NULL,

    CONSTRAINT "entregas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detalle_entregas" (
    "id" UUID NOT NULL,
    "cantidad" DECIMAL(14,3) NOT NULL,
    "condicion_salida" TEXT,
    "entrega_id" UUID NOT NULL,
    "detalle_prestamo_id" UUID NOT NULL,
    "existencia_id" UUID NOT NULL,

    CONSTRAINT "detalle_entregas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "devoluciones" (
    "id" UUID NOT NULL,
    "devuelto_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "observaciones" TEXT,
    "prestamo_id" UUID NOT NULL,
    "devuelto_por_id" UUID NOT NULL,
    "recibido_por_id" UUID NOT NULL,
    "contexto_id" UUID NOT NULL,

    CONSTRAINT "devoluciones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detalle_devoluciones" (
    "id" UUID NOT NULL,
    "cantidad" DECIMAL(14,3) NOT NULL,
    "condicion" "ReturnCondition" NOT NULL,
    "observaciones" TEXT,
    "devolucion_id" UUID NOT NULL,
    "detalle_entrega_id" UUID NOT NULL,

    CONSTRAINT "detalle_devoluciones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "novedades" (
    "id" UUID NOT NULL,
    "descripcion" TEXT NOT NULL,
    "estado" "IncidentStatus" NOT NULL DEFAULT 'OPEN',
    "resolucion" TEXT,
    "resuelto_en" TIMESTAMPTZ(3),
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "detalle_devolucion_id" UUID,
    "detalle_prestamo_id" UUID NOT NULL,
    "prestatario_id" UUID NOT NULL,
    "reportado_por_id" UUID NOT NULL,

    CONSTRAINT "novedades_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "traslados" (
    "id" UUID NOT NULL,
    "estado" "TransferStatus" NOT NULL DEFAULT 'REQUESTED',
    "solicitado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "enviado_en" TIMESTAMPTZ(3),
    "recibido_en" TIMESTAMPTZ(3),
    "observaciones_salida" TEXT,
    "observaciones_recepcion" TEXT,
    "laboratorio_origen_id" UUID NOT NULL,
    "laboratorio_destino_id" UUID NOT NULL,
    "solicitado_por_id" UUID NOT NULL,
    "recibido_por_id" UUID,
    "contexto_id" UUID NOT NULL,

    CONSTRAINT "traslados_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detalle_traslados" (
    "id" UUID NOT NULL,
    "cantidad_enviada" DECIMAL(14,3) NOT NULL,
    "cantidad_recibida" DECIMAL(14,3),
    "observaciones" TEXT,
    "traslado_id" UUID NOT NULL,
    "existencia_origen_id" UUID NOT NULL,

    CONSTRAINT "detalle_traslados_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "bajas" (
    "id" UUID NOT NULL,
    "motivo" TEXT NOT NULL,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "registrado_por_id" UUID NOT NULL,
    "contexto_id" UUID NOT NULL,

    CONSTRAINT "bajas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detalle_bajas" (
    "id" UUID NOT NULL,
    "cantidad" DECIMAL(14,3) NOT NULL,
    "observaciones" TEXT,
    "baja_id" UUID NOT NULL,
    "existencia_id" UUID NOT NULL,

    CONSTRAINT "detalle_bajas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mantenimientos" (
    "id" UUID NOT NULL,
    "tipo" "MaintenanceType" NOT NULL,
    "estado" "MaintenanceStatus" NOT NULL DEFAULT 'PLANNED',
    "programado_en" TIMESTAMPTZ(3),
    "inicio" TIMESTAMPTZ(3),
    "fin" TIMESTAMPTZ(3),
    "tecnico" VARCHAR(200),
    "descripcion" TEXT NOT NULL,
    "costo" DECIMAL(14,2),
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "registrado_por_id" UUID NOT NULL,
    "contexto_id" UUID NOT NULL,

    CONSTRAINT "mantenimientos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detalle_mantenimientos" (
    "id" UUID NOT NULL,
    "cantidad" DECIMAL(14,3) NOT NULL,
    "observaciones" TEXT,
    "mantenimiento_id" UUID NOT NULL,
    "existencia_id" UUID NOT NULL,

    CONSTRAINT "detalle_mantenimientos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "movimientos_inventario" (
    "id" UUID NOT NULL,
    "tipo" "MovementType" NOT NULL,
    "cantidad" DECIMAL(14,3) NOT NULL,
    "delta_disponible" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "delta_prestado" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "delta_mantenimiento" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "delta_transito" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "delta_baja" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "delta_consumido" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "motivo" TEXT NOT NULL,
    "correlacion_id" UUID NOT NULL,
    "clave_idempotencia" VARCHAR(180) NOT NULL,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "existencia_id" UUID NOT NULL,
    "actor_id" UUID NOT NULL,
    "contexto_id" UUID NOT NULL,
    "detalle_entrega_id" UUID,
    "detalle_devolucion_id" UUID,
    "detalle_traslado_id" UUID,
    "detalle_baja_id" UUID,
    "detalle_mantenimiento_id" UUID,

    CONSTRAINT "movimientos_inventario_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "alertas" (
    "id" UUID NOT NULL,
    "tipo" VARCHAR(80) NOT NULL,
    "estado" "AlertStatus" NOT NULL DEFAULT 'OPEN',
    "mensaje" TEXT NOT NULL,
    "clave_deduplicacion" VARCHAR(180) NOT NULL,
    "resuelto_en" TIMESTAMPTZ(3),
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "recurso_id" UUID,
    "lote_id" UUID,
    "detalle_prestamo_id" UUID,
    "resuelto_por_id" UUID,

    CONSTRAINT "alertas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notificaciones" (
    "id" UUID NOT NULL,
    "canal" VARCHAR(30) NOT NULL DEFAULT 'EMAIL',
    "estado" "NotificationStatus" NOT NULL DEFAULT 'PENDING',
    "destinatario" VARCHAR(254) NOT NULL,
    "programada_en" TIMESTAMPTZ(3) NOT NULL,
    "enviada_en" TIMESTAMPTZ(3),
    "clave_idempotencia" VARCHAR(180) NOT NULL,
    "creado_en" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "alerta_id" UUID NOT NULL,
    "usuario_id" UUID NOT NULL,

    CONSTRAINT "notificaciones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "intentos_notificacion" (
    "id" UUID NOT NULL,
    "fecha" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "exito" BOOLEAN NOT NULL,
    "codigo_error" VARCHAR(100),
    "referencia_proveedor" VARCHAR(200),
    "notificacion_id" UUID NOT NULL,

    CONSTRAINT "intentos_notificacion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "configuraciones" (
    "id" UUID NOT NULL,
    "clave" VARCHAR(100) NOT NULL,
    "valor" JSONB NOT NULL,
    "actualizado_en" TIMESTAMPTZ(3) NOT NULL,
    "actualizado_por_id" UUID NOT NULL,

    CONSTRAINT "configuraciones_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "programas_academicos_codigo_key" ON "programas_academicos"("codigo");

-- CreateIndex
CREATE INDEX "programas_academicos_sede_id_idx" ON "programas_academicos"("sede_id");

-- CreateIndex
CREATE INDEX "usuario_programas_usuario_id_idx" ON "usuario_programas"("usuario_id");

-- CreateIndex
CREATE INDEX "usuario_programas_programa_id_idx" ON "usuario_programas"("programa_id");

-- CreateIndex
CREATE UNIQUE INDEX "usuario_programas_usuario_id_programa_id_key" ON "usuario_programas"("usuario_id", "programa_id");

-- CreateIndex
CREATE INDEX "vinculaciones_usuario_usuario_id_idx" ON "vinculaciones_usuario"("usuario_id");

-- CreateIndex
CREATE INDEX "vinculaciones_usuario_sede_id_idx" ON "vinculaciones_usuario"("sede_id");

-- CreateIndex
CREATE UNIQUE INDEX "permisos_codigo_key" ON "permisos"("codigo");

-- CreateIndex
CREATE INDEX "rol_permisos_rol_id_idx" ON "rol_permisos"("rol_id");

-- CreateIndex
CREATE INDEX "rol_permisos_permiso_id_idx" ON "rol_permisos"("permiso_id");

-- CreateIndex
CREATE UNIQUE INDEX "rol_permisos_rol_id_permiso_id_key" ON "rol_permisos"("rol_id", "permiso_id");

-- CreateIndex
CREATE INDEX "usuario_rol_permisos_usuario_rol_id_idx" ON "usuario_rol_permisos"("usuario_rol_id");

-- CreateIndex
CREATE INDEX "usuario_rol_permisos_permiso_id_idx" ON "usuario_rol_permisos"("permiso_id");

-- CreateIndex
CREATE INDEX "usuario_rol_permisos_otorgado_por_id_idx" ON "usuario_rol_permisos"("otorgado_por_id");

-- CreateIndex
CREATE UNIQUE INDEX "usuario_rol_permisos_usuario_rol_id_permiso_id_key" ON "usuario_rol_permisos"("usuario_rol_id", "permiso_id");

-- CreateIndex
CREATE UNIQUE INDEX "sesiones_token_hash_key" ON "sesiones"("token_hash");

-- CreateIndex
CREATE INDEX "sesiones_usuario_id_idx" ON "sesiones"("usuario_id");

-- CreateIndex
CREATE INDEX "sesion_contextos_sesion_id_idx" ON "sesion_contextos"("sesion_id");

-- CreateIndex
CREATE INDEX "sesion_contextos_usuario_rol_id_idx" ON "sesion_contextos"("usuario_rol_id");

-- CreateIndex
CREATE INDEX "logs_tecnicos_creado_en_nivel_idx" ON "logs_tecnicos"("creado_en", "nivel");

-- CreateIndex
CREATE INDEX "logs_tecnicos_correlacion_id_idx" ON "logs_tecnicos"("correlacion_id");

-- CreateIndex
CREATE INDEX "logs_tecnicos_sesion_id_idx" ON "logs_tecnicos"("sesion_id");

-- CreateIndex
CREATE INDEX "logs_tecnicos_contexto_id_idx" ON "logs_tecnicos"("contexto_id");

-- CreateIndex
CREATE UNIQUE INDEX "recuperaciones_contrasena_token_hash_key" ON "recuperaciones_contrasena"("token_hash");

-- CreateIndex
CREATE INDEX "recuperaciones_contrasena_usuario_id_idx" ON "recuperaciones_contrasena"("usuario_id");

-- CreateIndex
CREATE INDEX "recuperaciones_contrasena_iniciado_por_id_idx" ON "recuperaciones_contrasena"("iniciado_por_id");

-- CreateIndex
CREATE INDEX "eventos_seguridad_usuario_id_idx" ON "eventos_seguridad"("usuario_id");

-- CreateIndex
CREATE INDEX "eventos_seguridad_actor_id_idx" ON "eventos_seguridad"("actor_id");

-- CreateIndex
CREATE INDEX "eventos_seguridad_recuperacion_id_idx" ON "eventos_seguridad"("recuperacion_id");

-- CreateIndex
CREATE INDEX "eventos_seguridad_sesion_id_idx" ON "eventos_seguridad"("sesion_id");

-- CreateIndex
CREATE UNIQUE INDEX "categorias_recursos_codigo_key" ON "categorias_recursos"("codigo");

-- CreateIndex
CREATE INDEX "subcategorias_recursos_categoria_id_idx" ON "subcategorias_recursos"("categoria_id");

-- CreateIndex
CREATE UNIQUE INDEX "subcategorias_recursos_categoria_id_nombre_key" ON "subcategorias_recursos"("categoria_id", "nombre");

-- CreateIndex
CREATE UNIQUE INDEX "subcategorias_recursos_id_categoria_id_key" ON "subcategorias_recursos"("id", "categoria_id");

-- CreateIndex
CREATE UNIQUE INDEX "recursos_codigo_key" ON "recursos"("codigo");

-- CreateIndex
CREATE UNIQUE INDEX "recursos_numero_serie_key" ON "recursos"("numero_serie");

-- CreateIndex
CREATE UNIQUE INDEX "recursos_codigo_barras_key" ON "recursos"("codigo_barras");

-- CreateIndex
CREATE UNIQUE INDEX "recursos_rfid_key" ON "recursos"("rfid");

-- CreateIndex
CREATE INDEX "recursos_categoria_id_idx" ON "recursos"("categoria_id");

-- CreateIndex
CREATE INDEX "recursos_subcategoria_id_idx" ON "recursos"("subcategoria_id");

-- CreateIndex
CREATE UNIQUE INDEX "recursos_id_categoria_id_key" ON "recursos"("id", "categoria_id");

-- CreateIndex
CREATE INDEX "lotes_recursos_recurso_id_idx" ON "lotes_recursos"("recurso_id");

-- CreateIndex
CREATE INDEX "lotes_recursos_recibido_por_id_idx" ON "lotes_recursos"("recibido_por_id");

-- CreateIndex
CREATE INDEX "lotes_recursos_laboratorio_ingreso_id_idx" ON "lotes_recursos"("laboratorio_ingreso_id");

-- CreateIndex
CREATE UNIQUE INDEX "lotes_recursos_id_recurso_id_key" ON "lotes_recursos"("id", "recurso_id");

-- CreateIndex
CREATE INDEX "existencias_recurso_id_idx" ON "existencias"("recurso_id");

-- CreateIndex
CREATE INDEX "existencias_lote_id_idx" ON "existencias"("lote_id");

-- CreateIndex
CREATE INDEX "existencias_laboratorio_id_idx" ON "existencias"("laboratorio_id");

-- CreateIndex
CREATE UNIQUE INDEX "existencias_id_recurso_id_key" ON "existencias"("id", "recurso_id");

-- CreateIndex
CREATE UNIQUE INDEX "prestamos_numero_key" ON "prestamos"("numero");

-- CreateIndex
CREATE INDEX "prestamos_solicitante_id_idx" ON "prestamos"("solicitante_id");

-- CreateIndex
CREATE INDEX "prestamos_aprobado_por_id_idx" ON "prestamos"("aprobado_por_id");

-- CreateIndex
CREATE INDEX "prestamos_laboratorio_id_idx" ON "prestamos"("laboratorio_id");

-- CreateIndex
CREATE INDEX "prestamos_contexto_id_idx" ON "prestamos"("contexto_id");

-- CreateIndex
CREATE INDEX "detalle_prestamos_prestamo_id_idx" ON "detalle_prestamos"("prestamo_id");

-- CreateIndex
CREATE INDEX "detalle_prestamos_recurso_id_idx" ON "detalle_prestamos"("recurso_id");

-- CreateIndex
CREATE INDEX "detalle_prestamos_agregado_por_id_idx" ON "detalle_prestamos"("agregado_por_id");

-- CreateIndex
CREATE UNIQUE INDEX "detalle_prestamos_id_prestamo_id_recurso_id_key" ON "detalle_prestamos"("id", "prestamo_id", "recurso_id");

-- CreateIndex
CREATE INDEX "entregas_prestamo_id_idx" ON "entregas"("prestamo_id");

-- CreateIndex
CREATE INDEX "entregas_entregado_por_id_idx" ON "entregas"("entregado_por_id");

-- CreateIndex
CREATE INDEX "entregas_recibido_por_id_idx" ON "entregas"("recibido_por_id");

-- CreateIndex
CREATE INDEX "entregas_contexto_id_idx" ON "entregas"("contexto_id");

-- CreateIndex
CREATE UNIQUE INDEX "entregas_id_prestamo_id_key" ON "entregas"("id", "prestamo_id");

-- CreateIndex
CREATE INDEX "detalle_entregas_entrega_id_idx" ON "detalle_entregas"("entrega_id");

-- CreateIndex
CREATE INDEX "detalle_entregas_detalle_prestamo_id_idx" ON "detalle_entregas"("detalle_prestamo_id");

-- CreateIndex
CREATE INDEX "detalle_entregas_existencia_id_idx" ON "detalle_entregas"("existencia_id");

-- CreateIndex
CREATE UNIQUE INDEX "detalle_entregas_id_detalle_prestamo_id_key" ON "detalle_entregas"("id", "detalle_prestamo_id");

-- CreateIndex
CREATE INDEX "devoluciones_prestamo_id_idx" ON "devoluciones"("prestamo_id");

-- CreateIndex
CREATE INDEX "devoluciones_devuelto_por_id_idx" ON "devoluciones"("devuelto_por_id");

-- CreateIndex
CREATE INDEX "devoluciones_recibido_por_id_idx" ON "devoluciones"("recibido_por_id");

-- CreateIndex
CREATE INDEX "devoluciones_contexto_id_idx" ON "devoluciones"("contexto_id");

-- CreateIndex
CREATE UNIQUE INDEX "devoluciones_id_prestamo_id_key" ON "devoluciones"("id", "prestamo_id");

-- CreateIndex
CREATE INDEX "detalle_devoluciones_devolucion_id_idx" ON "detalle_devoluciones"("devolucion_id");

-- CreateIndex
CREATE INDEX "detalle_devoluciones_detalle_entrega_id_idx" ON "detalle_devoluciones"("detalle_entrega_id");

-- CreateIndex
CREATE INDEX "novedades_detalle_devolucion_id_idx" ON "novedades"("detalle_devolucion_id");

-- CreateIndex
CREATE INDEX "novedades_detalle_prestamo_id_idx" ON "novedades"("detalle_prestamo_id");

-- CreateIndex
CREATE INDEX "novedades_prestatario_id_idx" ON "novedades"("prestatario_id");

-- CreateIndex
CREATE INDEX "novedades_reportado_por_id_idx" ON "novedades"("reportado_por_id");

-- CreateIndex
CREATE INDEX "traslados_laboratorio_origen_id_idx" ON "traslados"("laboratorio_origen_id");

-- CreateIndex
CREATE INDEX "traslados_laboratorio_destino_id_idx" ON "traslados"("laboratorio_destino_id");

-- CreateIndex
CREATE INDEX "traslados_solicitado_por_id_idx" ON "traslados"("solicitado_por_id");

-- CreateIndex
CREATE INDEX "traslados_recibido_por_id_idx" ON "traslados"("recibido_por_id");

-- CreateIndex
CREATE INDEX "traslados_contexto_id_idx" ON "traslados"("contexto_id");

-- CreateIndex
CREATE INDEX "detalle_traslados_traslado_id_idx" ON "detalle_traslados"("traslado_id");

-- CreateIndex
CREATE INDEX "detalle_traslados_existencia_origen_id_idx" ON "detalle_traslados"("existencia_origen_id");

-- CreateIndex
CREATE INDEX "bajas_registrado_por_id_idx" ON "bajas"("registrado_por_id");

-- CreateIndex
CREATE INDEX "bajas_contexto_id_idx" ON "bajas"("contexto_id");

-- CreateIndex
CREATE INDEX "detalle_bajas_baja_id_idx" ON "detalle_bajas"("baja_id");

-- CreateIndex
CREATE INDEX "detalle_bajas_existencia_id_idx" ON "detalle_bajas"("existencia_id");

-- CreateIndex
CREATE INDEX "mantenimientos_registrado_por_id_idx" ON "mantenimientos"("registrado_por_id");

-- CreateIndex
CREATE INDEX "mantenimientos_contexto_id_idx" ON "mantenimientos"("contexto_id");

-- CreateIndex
CREATE INDEX "detalle_mantenimientos_mantenimiento_id_idx" ON "detalle_mantenimientos"("mantenimiento_id");

-- CreateIndex
CREATE INDEX "detalle_mantenimientos_existencia_id_idx" ON "detalle_mantenimientos"("existencia_id");

-- CreateIndex
CREATE UNIQUE INDEX "movimientos_inventario_clave_idempotencia_key" ON "movimientos_inventario"("clave_idempotencia");

-- CreateIndex
CREATE INDEX "movimientos_inventario_creado_en_idx" ON "movimientos_inventario"("creado_en");

-- CreateIndex
CREATE INDEX "movimientos_inventario_correlacion_id_idx" ON "movimientos_inventario"("correlacion_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_existencia_id_idx" ON "movimientos_inventario"("existencia_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_actor_id_idx" ON "movimientos_inventario"("actor_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_contexto_id_idx" ON "movimientos_inventario"("contexto_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_detalle_entrega_id_idx" ON "movimientos_inventario"("detalle_entrega_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_detalle_devolucion_id_idx" ON "movimientos_inventario"("detalle_devolucion_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_detalle_traslado_id_idx" ON "movimientos_inventario"("detalle_traslado_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_detalle_baja_id_idx" ON "movimientos_inventario"("detalle_baja_id");

-- CreateIndex
CREATE INDEX "movimientos_inventario_detalle_mantenimiento_id_idx" ON "movimientos_inventario"("detalle_mantenimiento_id");

-- CreateIndex
CREATE UNIQUE INDEX "alertas_clave_deduplicacion_key" ON "alertas"("clave_deduplicacion");

-- CreateIndex
CREATE INDEX "alertas_recurso_id_idx" ON "alertas"("recurso_id");

-- CreateIndex
CREATE INDEX "alertas_lote_id_idx" ON "alertas"("lote_id");

-- CreateIndex
CREATE INDEX "alertas_detalle_prestamo_id_idx" ON "alertas"("detalle_prestamo_id");

-- CreateIndex
CREATE INDEX "alertas_resuelto_por_id_idx" ON "alertas"("resuelto_por_id");

-- CreateIndex
CREATE UNIQUE INDEX "notificaciones_clave_idempotencia_key" ON "notificaciones"("clave_idempotencia");

-- CreateIndex
CREATE INDEX "notificaciones_estado_programada_en_idx" ON "notificaciones"("estado", "programada_en");

-- CreateIndex
CREATE INDEX "notificaciones_alerta_id_idx" ON "notificaciones"("alerta_id");

-- CreateIndex
CREATE INDEX "notificaciones_usuario_id_idx" ON "notificaciones"("usuario_id");

-- CreateIndex
CREATE INDEX "intentos_notificacion_notificacion_id_idx" ON "intentos_notificacion"("notificacion_id");

-- CreateIndex
CREATE UNIQUE INDEX "configuraciones_clave_key" ON "configuraciones"("clave");

-- CreateIndex
CREATE INDEX "configuraciones_actualizado_por_id_idx" ON "configuraciones"("actualizado_por_id");

-- CreateIndex
CREATE UNIQUE INDEX "usuarios_cedula_key" ON "usuarios"("cedula");

-- CreateIndex
CREATE INDEX "auditoria_usuario_id_idx" ON "auditoria"("usuario_id");

-- CreateIndex
CREATE INDEX "auditoria_fecha_idx" ON "auditoria"("fecha");

-- CreateIndex
CREATE INDEX "auditoria_correlacion_id_idx" ON "auditoria"("correlacion_id");

-- CreateIndex
CREATE INDEX "auditoria_sesion_id_idx" ON "auditoria"("sesion_id");

-- CreateIndex
CREATE INDEX "auditoria_contexto_id_idx" ON "auditoria"("contexto_id");

-- AddForeignKey
ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_sesion_id_fkey" FOREIGN KEY ("sesion_id") REFERENCES "sesiones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "programas_academicos" ADD CONSTRAINT "programas_academicos_sede_id_fkey" FOREIGN KEY ("sede_id") REFERENCES "sedes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "usuario_programas" ADD CONSTRAINT "usuario_programas_programa_id_fkey" FOREIGN KEY ("programa_id") REFERENCES "programas_academicos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "vinculaciones_usuario" ADD CONSTRAINT "vinculaciones_usuario_sede_id_fkey" FOREIGN KEY ("sede_id") REFERENCES "sedes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_rol_id_fkey" FOREIGN KEY ("rol_id") REFERENCES "roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rol_permisos" ADD CONSTRAINT "rol_permisos_permiso_id_fkey" FOREIGN KEY ("permiso_id") REFERENCES "permisos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_usuario_rol_id_fkey" FOREIGN KEY ("usuario_rol_id") REFERENCES "usuario_roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_permiso_id_fkey" FOREIGN KEY ("permiso_id") REFERENCES "permisos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "usuario_rol_permisos" ADD CONSTRAINT "usuario_rol_permisos_otorgado_por_id_fkey" FOREIGN KEY ("otorgado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sesiones" ADD CONSTRAINT "sesiones_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_sesion_id_fkey" FOREIGN KEY ("sesion_id") REFERENCES "sesiones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sesion_contextos" ADD CONSTRAINT "sesion_contextos_usuario_rol_id_fkey" FOREIGN KEY ("usuario_rol_id") REFERENCES "usuario_roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_sesion_id_fkey" FOREIGN KEY ("sesion_id") REFERENCES "sesiones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "logs_tecnicos" ADD CONSTRAINT "logs_tecnicos_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "recuperaciones_contrasena" ADD CONSTRAINT "recuperaciones_contrasena_iniciado_por_id_fkey" FOREIGN KEY ("iniciado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_recuperacion_id_fkey" FOREIGN KEY ("recuperacion_id") REFERENCES "recuperaciones_contrasena"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "eventos_seguridad" ADD CONSTRAINT "eventos_seguridad_sesion_id_fkey" FOREIGN KEY ("sesion_id") REFERENCES "sesiones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subcategorias_recursos" ADD CONSTRAINT "subcategorias_recursos_categoria_id_fkey" FOREIGN KEY ("categoria_id") REFERENCES "categorias_recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "recursos" ADD CONSTRAINT "recursos_categoria_id_fkey" FOREIGN KEY ("categoria_id") REFERENCES "categorias_recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "recursos" ADD CONSTRAINT "recursos_subcategoria_id_fkey" FOREIGN KEY ("subcategoria_id") REFERENCES "subcategorias_recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_recurso_id_fkey" FOREIGN KEY ("recurso_id") REFERENCES "recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_recibido_por_id_fkey" FOREIGN KEY ("recibido_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lotes_recursos" ADD CONSTRAINT "lotes_recursos_laboratorio_ingreso_id_fkey" FOREIGN KEY ("laboratorio_ingreso_id") REFERENCES "laboratorios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "existencias" ADD CONSTRAINT "existencias_recurso_id_fkey" FOREIGN KEY ("recurso_id") REFERENCES "recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "existencias" ADD CONSTRAINT "existencias_lote_id_fkey" FOREIGN KEY ("lote_id") REFERENCES "lotes_recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "existencias" ADD CONSTRAINT "existencias_laboratorio_id_fkey" FOREIGN KEY ("laboratorio_id") REFERENCES "laboratorios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_solicitante_id_fkey" FOREIGN KEY ("solicitante_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_aprobado_por_id_fkey" FOREIGN KEY ("aprobado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_laboratorio_id_fkey" FOREIGN KEY ("laboratorio_id") REFERENCES "laboratorios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prestamos" ADD CONSTRAINT "prestamos_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_prestamo_id_fkey" FOREIGN KEY ("prestamo_id") REFERENCES "prestamos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_recurso_id_fkey" FOREIGN KEY ("recurso_id") REFERENCES "recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_prestamos" ADD CONSTRAINT "detalle_prestamos_agregado_por_id_fkey" FOREIGN KEY ("agregado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "entregas" ADD CONSTRAINT "entregas_prestamo_id_fkey" FOREIGN KEY ("prestamo_id") REFERENCES "prestamos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "entregas" ADD CONSTRAINT "entregas_entregado_por_id_fkey" FOREIGN KEY ("entregado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "entregas" ADD CONSTRAINT "entregas_recibido_por_id_fkey" FOREIGN KEY ("recibido_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "entregas" ADD CONSTRAINT "entregas_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_entrega_id_fkey" FOREIGN KEY ("entrega_id") REFERENCES "entregas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_detalle_prestamo_id_fkey" FOREIGN KEY ("detalle_prestamo_id") REFERENCES "detalle_prestamos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_entregas" ADD CONSTRAINT "detalle_entregas_existencia_id_fkey" FOREIGN KEY ("existencia_id") REFERENCES "existencias"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_prestamo_id_fkey" FOREIGN KEY ("prestamo_id") REFERENCES "prestamos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_devuelto_por_id_fkey" FOREIGN KEY ("devuelto_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_recibido_por_id_fkey" FOREIGN KEY ("recibido_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devoluciones" ADD CONSTRAINT "devoluciones_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_devolucion_id_fkey" FOREIGN KEY ("devolucion_id") REFERENCES "devoluciones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_devoluciones" ADD CONSTRAINT "detalle_devoluciones_detalle_entrega_id_fkey" FOREIGN KEY ("detalle_entrega_id") REFERENCES "detalle_entregas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_devolucion_id_fkey" FOREIGN KEY ("detalle_devolucion_id") REFERENCES "detalle_devoluciones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "novedades" ADD CONSTRAINT "novedades_detalle_prestamo_id_fkey" FOREIGN KEY ("detalle_prestamo_id") REFERENCES "detalle_prestamos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "novedades" ADD CONSTRAINT "novedades_prestatario_id_fkey" FOREIGN KEY ("prestatario_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "novedades" ADD CONSTRAINT "novedades_reportado_por_id_fkey" FOREIGN KEY ("reportado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_origen_id_fkey" FOREIGN KEY ("laboratorio_origen_id") REFERENCES "laboratorios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "traslados" ADD CONSTRAINT "traslados_laboratorio_destino_id_fkey" FOREIGN KEY ("laboratorio_destino_id") REFERENCES "laboratorios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "traslados" ADD CONSTRAINT "traslados_solicitado_por_id_fkey" FOREIGN KEY ("solicitado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "traslados" ADD CONSTRAINT "traslados_recibido_por_id_fkey" FOREIGN KEY ("recibido_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "traslados" ADD CONSTRAINT "traslados_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_traslado_id_fkey" FOREIGN KEY ("traslado_id") REFERENCES "traslados"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_traslados" ADD CONSTRAINT "detalle_traslados_existencia_origen_id_fkey" FOREIGN KEY ("existencia_origen_id") REFERENCES "existencias"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bajas" ADD CONSTRAINT "bajas_registrado_por_id_fkey" FOREIGN KEY ("registrado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bajas" ADD CONSTRAINT "bajas_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_baja_id_fkey" FOREIGN KEY ("baja_id") REFERENCES "bajas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_bajas" ADD CONSTRAINT "detalle_bajas_existencia_id_fkey" FOREIGN KEY ("existencia_id") REFERENCES "existencias"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_registrado_por_id_fkey" FOREIGN KEY ("registrado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mantenimientos" ADD CONSTRAINT "mantenimientos_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_mantenimiento_id_fkey" FOREIGN KEY ("mantenimiento_id") REFERENCES "mantenimientos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_mantenimientos" ADD CONSTRAINT "detalle_mantenimientos_existencia_id_fkey" FOREIGN KEY ("existencia_id") REFERENCES "existencias"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_existencia_id_fkey" FOREIGN KEY ("existencia_id") REFERENCES "existencias"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_contexto_id_fkey" FOREIGN KEY ("contexto_id") REFERENCES "sesion_contextos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_entrega_id_fkey" FOREIGN KEY ("detalle_entrega_id") REFERENCES "detalle_entregas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_devolucion_id_fkey" FOREIGN KEY ("detalle_devolucion_id") REFERENCES "detalle_devoluciones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_traslado_id_fkey" FOREIGN KEY ("detalle_traslado_id") REFERENCES "detalle_traslados"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_baja_id_fkey" FOREIGN KEY ("detalle_baja_id") REFERENCES "detalle_bajas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "movimientos_inventario" ADD CONSTRAINT "movimientos_inventario_detalle_mantenimiento_id_fkey" FOREIGN KEY ("detalle_mantenimiento_id") REFERENCES "detalle_mantenimientos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alertas" ADD CONSTRAINT "alertas_recurso_id_fkey" FOREIGN KEY ("recurso_id") REFERENCES "recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alertas" ADD CONSTRAINT "alertas_lote_id_fkey" FOREIGN KEY ("lote_id") REFERENCES "lotes_recursos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alertas" ADD CONSTRAINT "alertas_detalle_prestamo_id_fkey" FOREIGN KEY ("detalle_prestamo_id") REFERENCES "detalle_prestamos"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "alertas" ADD CONSTRAINT "alertas_resuelto_por_id_fkey" FOREIGN KEY ("resuelto_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_alerta_id_fkey" FOREIGN KEY ("alerta_id") REFERENCES "alertas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notificaciones" ADD CONSTRAINT "notificaciones_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "intentos_notificacion" ADD CONSTRAINT "intentos_notificacion_notificacion_id_fkey" FOREIGN KEY ("notificacion_id") REFERENCES "notificaciones"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "configuraciones" ADD CONSTRAINT "configuraciones_actualizado_por_id_fkey" FOREIGN KEY ("actualizado_por_id") REFERENCES "usuarios"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

COMMIT;
