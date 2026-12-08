BEGIN;

CREATE TYPE "CrudOperation" AS ENUM ('CREAR','LEER','ACTUALIZAR','ELIMINAR');

ALTER TABLE permisos ADD COLUMN seccion varchar(60), ADD COLUMN operacion "CrudOperation", ADD COLUMN accion_especifica varchar(80);

CREATE TEMP TABLE permiso_equivalencias(antiguo text NOT NULL,nuevo text NOT NULL,PRIMARY KEY(antiguo,nuevo)) ON COMMIT DROP;

INSERT INTO permiso_equivalencias VALUES
('usuarios.ver','usuarios.leer'),
('usuarios.crear','usuarios.crear'),
('usuarios.editar','usuarios.actualizar'),
('usuarios.desactivar','usuarios.eliminar'),
('roles.ver','roles.leer'),
('roles.crear','roles.crear'),
('roles.editar','roles.actualizar'),
('roles.asignar','roles.actualizar.asignar'),
('permisos.ver','permisos.leer'),
('permisos.gestionar','permisos.crear'),
('permisos.gestionar','permisos.actualizar'),
('permisos.gestionar','permisos.eliminar'),
('sedes.ver','sedes.leer'),
('sedes.gestionar','sedes.crear'),
('sedes.gestionar','sedes.actualizar'),
('sedes.gestionar','sedes.eliminar'),
('laboratorios.ver','laboratorios.leer'),
('laboratorios.gestionar','laboratorios.crear'),
('laboratorios.gestionar','laboratorios.actualizar'),
('laboratorios.gestionar','laboratorios.eliminar'),
('programas.ver','programas.leer'),
('programas.gestionar','programas.crear'),
('programas.gestionar','programas.actualizar'),
('programas.gestionar','programas.eliminar'),
('categorias.ver','categorias.leer'),
('categorias.ver','subcategorias.leer'),
('categorias.gestionar','categorias.crear'),
('categorias.gestionar','categorias.actualizar'),
('categorias.gestionar','categorias.eliminar'),
('categorias.gestionar','subcategorias.crear'),
('categorias.gestionar','subcategorias.actualizar'),
('categorias.gestionar','subcategorias.eliminar'),
('recursos.ver','recursos.leer'),
('recursos.crear','recursos.crear'),
('recursos.editar','recursos.actualizar'),
('recursos.desactivar','recursos.eliminar'),
('lotes.ver','lotes.leer'),
('lotes.registrar','lotes.crear'),
('existencias.ver','existencias.leer'),
('existencias.ajustar','existencias.actualizar.ajustar'),
('movimientos.ver','movimientos.leer'),
('prestamos.ver_propios','prestamos.leer.propios'),
('prestamos.ver_laboratorio','prestamos.leer.laboratorio'),
('prestamos.solicitar','prestamos.crear'),
('prestamos.aprobar','prestamos.actualizar.aprobar'),
('prestamos.entregar','entregas.crear'),
('prestamos.agregar_elementos','prestamos.actualizar.agregar_elementos'),
('prestamos.cancelar','prestamos.eliminar'),
('devoluciones.recibir','devoluciones.crear'),
('devoluciones.recibir_sobrantes','devoluciones.crear.sobrantes'),
('novedades.ver','novedades.leer'),
('novedades.registrar','novedades.crear'),
('novedades.resolver','novedades.actualizar.resolver'),
('traslados.ver','traslados.leer'),
('traslados.solicitar','traslados.crear'),
('traslados.solicitar','traslados.actualizar.despachar'),
('traslados.recibir','traslados.actualizar.recibir'),
('bajas.ver','bajas.leer'),
('bajas.registrar','bajas.crear'),
('mantenimientos.ver','mantenimientos.leer'),
('mantenimientos.gestionar','mantenimientos.crear'),
('mantenimientos.gestionar','mantenimientos.actualizar'),
('mantenimientos.gestionar','mantenimientos.eliminar'),
('alertas.ver','alertas.leer'),
('alertas.atender','alertas.actualizar'),
('notificaciones.ver','notificaciones.leer'),
('notificaciones.configurar','notificaciones.actualizar.configurar'),
('auditoria.ver','auditoria.leer'),
('logs_tecnicos.ver','logs_tecnicos.leer'),
('seguridad.ver_historial_propio','seguridad.leer.propios'),
('seguridad.ver_historial_usuarios','seguridad.leer.usuarios'),
('seguridad.recuperacion_asistida','seguridad.crear.recuperacion_asistida'),
('sesiones.revocar','sesiones.eliminar'),
('configuracion.gestionar','configuracion.crear'),
('configuracion.gestionar','configuracion.leer'),
('configuracion.gestionar','configuracion.actualizar'),
('configuracion.gestionar','configuracion.eliminar'),
('reportes.ver','reportes.leer'),
('reportes.exportar','reportes.leer.exportar');

CREATE TEMP TABLE permisos_crud_definidos(codigo text PRIMARY KEY,seccion text,operacion "CrudOperation",accion_especifica text,descripcion text) ON COMMIT DROP;

INSERT INTO permisos_crud_definidos VALUES
('usuarios.crear','usuarios','CREAR',NULL,'Crear: usuarios'),
('usuarios.leer','usuarios','LEER',NULL,'Leer: usuarios'),
('usuarios.actualizar','usuarios','ACTUALIZAR',NULL,'Actualizar: usuarios'),
('usuarios.eliminar','usuarios','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): usuarios'),
('roles.crear','roles','CREAR',NULL,'Crear: roles'),
('roles.leer','roles','LEER',NULL,'Leer: roles'),
('roles.actualizar','roles','ACTUALIZAR',NULL,'Actualizar: roles'),
('roles.eliminar','roles','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): roles'),
('permisos.crear','permisos','CREAR',NULL,'Crear: permisos'),
('permisos.leer','permisos','LEER',NULL,'Leer: permisos'),
('permisos.actualizar','permisos','ACTUALIZAR',NULL,'Actualizar: permisos'),
('permisos.eliminar','permisos','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): permisos'),
('sedes.crear','sedes','CREAR',NULL,'Crear: sedes'),
('sedes.leer','sedes','LEER',NULL,'Leer: sedes'),
('sedes.actualizar','sedes','ACTUALIZAR',NULL,'Actualizar: sedes'),
('sedes.eliminar','sedes','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): sedes'),
('laboratorios.crear','laboratorios','CREAR',NULL,'Crear: laboratorios'),
('laboratorios.leer','laboratorios','LEER',NULL,'Leer: laboratorios'),
('laboratorios.actualizar','laboratorios','ACTUALIZAR',NULL,'Actualizar: laboratorios'),
('laboratorios.eliminar','laboratorios','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): laboratorios'),
('programas.crear','programas','CREAR',NULL,'Crear: programas académicos'),
('programas.leer','programas','LEER',NULL,'Leer: programas académicos'),
('programas.actualizar','programas','ACTUALIZAR',NULL,'Actualizar: programas académicos'),
('programas.eliminar','programas','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): programas académicos'),
('categorias.crear','categorias','CREAR',NULL,'Crear: categorías de recursos'),
('categorias.leer','categorias','LEER',NULL,'Leer: categorías de recursos'),
('categorias.actualizar','categorias','ACTUALIZAR',NULL,'Actualizar: categorías de recursos'),
('categorias.eliminar','categorias','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): categorías de recursos'),
('subcategorias.crear','subcategorias','CREAR',NULL,'Crear: subcategorías de recursos'),
('subcategorias.leer','subcategorias','LEER',NULL,'Leer: subcategorías de recursos'),
('subcategorias.actualizar','subcategorias','ACTUALIZAR',NULL,'Actualizar: subcategorías de recursos'),
('subcategorias.eliminar','subcategorias','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): subcategorías de recursos'),
('recursos.crear','recursos','CREAR',NULL,'Crear: recursos'),
('recursos.leer','recursos','LEER',NULL,'Leer: recursos'),
('recursos.actualizar','recursos','ACTUALIZAR',NULL,'Actualizar: recursos'),
('recursos.eliminar','recursos','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): recursos'),
('lotes.crear','lotes','CREAR',NULL,'Crear: lotes'),
('lotes.leer','lotes','LEER',NULL,'Leer: lotes'),
('lotes.actualizar','lotes','ACTUALIZAR',NULL,'Actualizar: lotes'),
('lotes.eliminar','lotes','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): lotes'),
('existencias.leer','existencias','LEER',NULL,'Leer: existencias'),
('movimientos.leer','movimientos','LEER',NULL,'Leer: movimientos de inventario'),
('prestamos.crear','prestamos','CREAR',NULL,'Crear: préstamos'),
('prestamos.leer','prestamos','LEER',NULL,'Leer: préstamos'),
('prestamos.actualizar','prestamos','ACTUALIZAR',NULL,'Actualizar: préstamos'),
('prestamos.eliminar','prestamos','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): préstamos'),
('entregas.crear','entregas','CREAR',NULL,'Crear: entregas'),
('entregas.leer','entregas','LEER',NULL,'Leer: entregas'),
('devoluciones.crear','devoluciones','CREAR',NULL,'Crear: devoluciones'),
('devoluciones.leer','devoluciones','LEER',NULL,'Leer: devoluciones'),
('novedades.crear','novedades','CREAR',NULL,'Crear: novedades'),
('novedades.leer','novedades','LEER',NULL,'Leer: novedades'),
('novedades.actualizar','novedades','ACTUALIZAR',NULL,'Actualizar: novedades'),
('novedades.eliminar','novedades','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): novedades'),
('traslados.crear','traslados','CREAR',NULL,'Crear: traslados'),
('traslados.leer','traslados','LEER',NULL,'Leer: traslados'),
('traslados.actualizar','traslados','ACTUALIZAR',NULL,'Actualizar: traslados'),
('traslados.eliminar','traslados','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): traslados'),
('bajas.crear','bajas','CREAR',NULL,'Crear: bajas'),
('bajas.leer','bajas','LEER',NULL,'Leer: bajas'),
('bajas.actualizar','bajas','ACTUALIZAR',NULL,'Actualizar: bajas'),
('bajas.eliminar','bajas','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): bajas'),
('mantenimientos.crear','mantenimientos','CREAR',NULL,'Crear: mantenimientos'),
('mantenimientos.leer','mantenimientos','LEER',NULL,'Leer: mantenimientos'),
('mantenimientos.actualizar','mantenimientos','ACTUALIZAR',NULL,'Actualizar: mantenimientos'),
('mantenimientos.eliminar','mantenimientos','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): mantenimientos'),
('alertas.crear','alertas','CREAR',NULL,'Crear: alertas'),
('alertas.leer','alertas','LEER',NULL,'Leer: alertas'),
('alertas.actualizar','alertas','ACTUALIZAR',NULL,'Actualizar: alertas'),
('alertas.eliminar','alertas','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): alertas'),
('notificaciones.crear','notificaciones','CREAR',NULL,'Crear: notificaciones'),
('notificaciones.leer','notificaciones','LEER',NULL,'Leer: notificaciones'),
('notificaciones.actualizar','notificaciones','ACTUALIZAR',NULL,'Actualizar: notificaciones'),
('notificaciones.eliminar','notificaciones','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): notificaciones'),
('auditoria.leer','auditoria','LEER',NULL,'Leer: auditoría'),
('logs_tecnicos.leer','logs_tecnicos','LEER',NULL,'Leer: logs técnicos'),
('seguridad.leer','seguridad','LEER',NULL,'Leer: historial de seguridad'),
('sesiones.leer','sesiones','LEER',NULL,'Leer: sesiones'),
('sesiones.eliminar','sesiones','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): sesiones'),
('configuracion.crear','configuracion','CREAR',NULL,'Crear: configuración institucional'),
('configuracion.leer','configuracion','LEER',NULL,'Leer: configuración institucional'),
('configuracion.actualizar','configuracion','ACTUALIZAR',NULL,'Actualizar: configuración institucional'),
('configuracion.eliminar','configuracion','ELIMINAR',NULL,'Eliminar (desactivar o anular conservando historial): configuración institucional'),
('reportes.crear','reportes','CREAR',NULL,'Crear: reportes'),
('reportes.leer','reportes','LEER',NULL,'Leer: reportes'),
('roles.actualizar.asignar','roles','ACTUALIZAR','asignar','Asignar roles y ámbitos'),
('existencias.actualizar.ajustar','existencias','ACTUALIZAR','ajustar','Registrar ajustes mediante movimientos de inventario'),
('prestamos.leer.propios','prestamos','LEER','propios','Leer préstamos propios'),
('prestamos.leer.laboratorio','prestamos','LEER','laboratorio','Leer préstamos del ámbito asignado'),
('prestamos.actualizar.aprobar','prestamos','ACTUALIZAR','aprobar','Aprobar o rechazar solicitudes'),
('prestamos.actualizar.agregar_elementos','prestamos','ACTUALIZAR','agregar_elementos','Agregar elementos a un préstamo abierto'),
('devoluciones.crear.sobrantes','devoluciones','CREAR','sobrantes','Recibir sobrantes de consumibles sin usar'),
('novedades.actualizar.resolver','novedades','ACTUALIZAR','resolver','Resolver novedades'),
('traslados.actualizar.despachar','traslados','ACTUALIZAR','despachar','Despachar traslados solicitados'),
('traslados.actualizar.recibir','traslados','ACTUALIZAR','recibir','Aceptar o rechazar recepciones'),
('notificaciones.actualizar.configurar','notificaciones','ACTUALIZAR','configurar','Configurar recordatorios'),
('seguridad.leer.propios','seguridad','LEER','propios','Leer historial de seguridad propio'),
('seguridad.leer.usuarios','seguridad','LEER','usuarios','Leer historial de seguridad de otros usuarios'),
('seguridad.crear.recuperacion_asistida','seguridad','CREAR','recuperacion_asistida','Iniciar recuperación asistida tras verificar identidad'),
('reportes.leer.exportar','reportes','LEER','exportar','Exportar reportes del ámbito autorizado');

DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM permisos p WHERE NOT EXISTS(SELECT 1 FROM permiso_equivalencias m WHERE m.antiguo=p.codigo) AND NOT EXISTS(SELECT 1 FROM permisos_crud_definidos d WHERE d.codigo=p.codigo)) THEN
  RAISE EXCEPTION 'Existe un permiso no revisado; definir su equivalencia antes de migrar';
 END IF;
END $$;

-- Crear las claves nuevas sin destruir las antiguas ni sus referencias históricas.
INSERT INTO permisos(id,codigo,descripcion,activo,seccion,operacion,accion_especifica)
SELECT gen_random_uuid(),codigo,descripcion,true,seccion,operacion,accion_especifica FROM permisos_crud_definidos
ON CONFLICT(codigo) DO UPDATE SET descripcion=EXCLUDED.descripcion,seccion=EXCLUDED.seccion,operacion=EXCLUDED.operacion,accion_especifica=EXCLUDED.accion_especifica;

INSERT INTO rol_permisos(id,rol_id,permiso_id,creado_en)
SELECT gen_random_uuid(),rol_id,nuevo_id,CURRENT_TIMESTAMP FROM (
 SELECT DISTINCT r.rol_id,n.id nuevo_id FROM rol_permisos r JOIN permisos a ON a.id=r.permiso_id
 JOIN permiso_equivalencias m ON m.antiguo=a.codigo JOIN permisos n ON n.codigo=m.nuevo
) migrados ON CONFLICT(rol_id,permiso_id) DO NOTHING;

-- Conservar denegaciones, incluso cuando varias claves anteriores convergen.
INSERT INTO usuario_rol_permisos(id,usuario_rol_id,permiso_id,permitido,motivo,creado_en,otorgado_por_id)
SELECT gen_random_uuid(),usuario_rol_id,nuevo_id,bool_and(permitido),
 'Migración CRUD; razones y actores originales conservados en las asignaciones previas',
 CURRENT_TIMESTAMP,(array_agg(otorgado_por_id ORDER BY creado_en,id))[1]
FROM (
 SELECT u.*,n.id nuevo_id FROM usuario_rol_permisos u JOIN permisos a ON a.id=u.permiso_id
 JOIN permiso_equivalencias m ON m.antiguo=a.codigo JOIN permisos n ON n.codigo=m.nuevo
) migrados GROUP BY usuario_rol_id,nuevo_id
ON CONFLICT(usuario_rol_id,permiso_id) DO UPDATE
 SET permitido=usuario_rol_permisos.permitido AND EXCLUDED.permitido;

-- Las claves anteriores quedan desactivadas, con sección/operación para consulta histórica.
UPDATE permisos p SET seccion=coalesce(p.seccion,split_part(p.codigo,'.',1)),
 operacion=coalesce(p.operacion,(SELECT d.operacion FROM permiso_equivalencias m JOIN permisos_crud_definidos d ON d.codigo=m.nuevo WHERE m.antiguo=p.codigo ORDER BY m.nuevo LIMIT 1)),
 activo=false
WHERE NOT EXISTS(SELECT 1 FROM permisos_crud_definidos d WHERE d.codigo=p.codigo);
ALTER TABLE permisos ALTER COLUMN seccion SET NOT NULL,ALTER COLUMN operacion SET NOT NULL;
CREATE INDEX permisos_seccion_operacion_idx ON permisos(seccion,operacion);
ALTER TABLE permisos ADD CONSTRAINT permiso_codigo_crud CHECK (
 NOT activo OR (split_part(codigo,'.',1)=seccion AND split_part(codigo,'.',2)=lower(operacion::text)
 AND codigo=seccion||'.'||lower(operacion::text)||CASE WHEN accion_especifica IS NULL THEN '' ELSE '.'||accion_especifica END));

INSERT INTO auditoria(id,accion,entidad,detalle,fecha,resultado)
VALUES(gen_random_uuid(),'PERMISSION_CATALOG_CRUD_MIGRATION','permisos',
 jsonb_build_object('proceso_sistema',true,'claves_nuevas',(SELECT count(*) FROM permisos_crud_definidos),'asignaciones_preservadas',true,'denegaciones_preservadas',true,'borrado_historico',false),CURRENT_TIMESTAMP,'SUCCESS');
COMMIT;
