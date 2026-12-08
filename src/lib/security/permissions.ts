/** Permisos independientes: leer nunca implica crear, actualizar, eliminar ni acciones especiales.
 * El ámbito del rol y la propiedad del registro se validan además en el servidor.
 * Eliminar significa baja lógica/anulación. Los hechos históricos permanecen inmutables.
 */
export type CrudOperation = "CREAR" | "LEER" | "ACTUALIZAR" | "ELIMINAR";
export type PermissionDefinition = {
  readonly code: string; readonly section: string; readonly operation: CrudOperation;
  readonly specificAction: string | null; readonly description: string;
};
export const crudOperations = ["CREAR", "LEER", "ACTUALIZAR", "ELIMINAR"] as const;
export const permissionSections = [
  {
    "code": "usuarios",
    "label": "Usuarios"
  },
  {
    "code": "roles",
    "label": "Roles"
  },
  {
    "code": "permisos",
    "label": "Permisos"
  },
  {
    "code": "sedes",
    "label": "Sedes"
  },
  {
    "code": "laboratorios",
    "label": "Laboratorios"
  },
  {
    "code": "programas",
    "label": "Programas académicos"
  },
  {
    "code": "categorias",
    "label": "Categorías de recursos"
  },
  {
    "code": "subcategorias",
    "label": "Subcategorías de recursos"
  },
  {
    "code": "recursos",
    "label": "Recursos"
  },
  {
    "code": "lotes",
    "label": "Lotes"
  },
  {
    "code": "existencias",
    "label": "Existencias"
  },
  {
    "code": "movimientos",
    "label": "Movimientos de inventario"
  },
  {
    "code": "prestamos",
    "label": "Préstamos"
  },
  {
    "code": "entregas",
    "label": "Entregas"
  },
  {
    "code": "devoluciones",
    "label": "Devoluciones"
  },
  {
    "code": "novedades",
    "label": "Novedades"
  },
  {
    "code": "traslados",
    "label": "Traslados"
  },
  {
    "code": "bajas",
    "label": "Bajas"
  },
  {
    "code": "mantenimientos",
    "label": "Mantenimientos"
  },
  {
    "code": "alertas",
    "label": "Alertas"
  },
  {
    "code": "notificaciones",
    "label": "Notificaciones"
  },
  {
    "code": "auditoria",
    "label": "Auditoría"
  },
  {
    "code": "logs_tecnicos",
    "label": "Logs técnicos"
  },
  {
    "code": "seguridad",
    "label": "Historial de seguridad"
  },
  {
    "code": "sesiones",
    "label": "Sesiones"
  },
  {
    "code": "configuracion",
    "label": "Configuración institucional"
  },
  {
    "code": "reportes",
    "label": "Reportes"
  }
] as const;
export const permissionDefinitions = [
  {
    "code": "usuarios.crear",
    "section": "usuarios",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: usuarios"
  },
  {
    "code": "usuarios.leer",
    "section": "usuarios",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: usuarios"
  },
  {
    "code": "usuarios.actualizar",
    "section": "usuarios",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: usuarios"
  },
  {
    "code": "usuarios.eliminar",
    "section": "usuarios",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): usuarios"
  },
  {
    "code": "roles.crear",
    "section": "roles",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: roles"
  },
  {
    "code": "roles.leer",
    "section": "roles",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: roles"
  },
  {
    "code": "roles.actualizar",
    "section": "roles",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: roles"
  },
  {
    "code": "roles.eliminar",
    "section": "roles",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): roles"
  },
  {
    "code": "permisos.crear",
    "section": "permisos",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: permisos"
  },
  {
    "code": "permisos.leer",
    "section": "permisos",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: permisos"
  },
  {
    "code": "permisos.actualizar",
    "section": "permisos",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: permisos"
  },
  {
    "code": "permisos.eliminar",
    "section": "permisos",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): permisos"
  },
  {
    "code": "sedes.crear",
    "section": "sedes",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: sedes"
  },
  {
    "code": "sedes.leer",
    "section": "sedes",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: sedes"
  },
  {
    "code": "sedes.actualizar",
    "section": "sedes",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: sedes"
  },
  {
    "code": "sedes.eliminar",
    "section": "sedes",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): sedes"
  },
  {
    "code": "laboratorios.crear",
    "section": "laboratorios",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: laboratorios"
  },
  {
    "code": "laboratorios.leer",
    "section": "laboratorios",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: laboratorios"
  },
  {
    "code": "laboratorios.actualizar",
    "section": "laboratorios",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: laboratorios"
  },
  {
    "code": "laboratorios.eliminar",
    "section": "laboratorios",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): laboratorios"
  },
  {
    "code": "programas.crear",
    "section": "programas",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: programas académicos"
  },
  {
    "code": "programas.leer",
    "section": "programas",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: programas académicos"
  },
  {
    "code": "programas.actualizar",
    "section": "programas",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: programas académicos"
  },
  {
    "code": "programas.eliminar",
    "section": "programas",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): programas académicos"
  },
  {
    "code": "categorias.crear",
    "section": "categorias",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: categorías de recursos"
  },
  {
    "code": "categorias.leer",
    "section": "categorias",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: categorías de recursos"
  },
  {
    "code": "categorias.actualizar",
    "section": "categorias",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: categorías de recursos"
  },
  {
    "code": "categorias.eliminar",
    "section": "categorias",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): categorías de recursos"
  },
  {
    "code": "subcategorias.crear",
    "section": "subcategorias",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: subcategorías de recursos"
  },
  {
    "code": "subcategorias.leer",
    "section": "subcategorias",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: subcategorías de recursos"
  },
  {
    "code": "subcategorias.actualizar",
    "section": "subcategorias",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: subcategorías de recursos"
  },
  {
    "code": "subcategorias.eliminar",
    "section": "subcategorias",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): subcategorías de recursos"
  },
  {
    "code": "recursos.crear",
    "section": "recursos",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: recursos"
  },
  {
    "code": "recursos.leer",
    "section": "recursos",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: recursos"
  },
  {
    "code": "recursos.actualizar",
    "section": "recursos",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: recursos"
  },
  {
    "code": "recursos.eliminar",
    "section": "recursos",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): recursos"
  },
  {
    "code": "lotes.crear",
    "section": "lotes",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: lotes"
  },
  {
    "code": "lotes.leer",
    "section": "lotes",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: lotes"
  },
  {
    "code": "lotes.actualizar",
    "section": "lotes",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: lotes"
  },
  {
    "code": "lotes.eliminar",
    "section": "lotes",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): lotes"
  },
  {
    "code": "existencias.leer",
    "section": "existencias",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: existencias"
  },
  {
    "code": "movimientos.leer",
    "section": "movimientos",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: movimientos de inventario"
  },
  {
    "code": "prestamos.crear",
    "section": "prestamos",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: préstamos"
  },
  {
    "code": "prestamos.leer",
    "section": "prestamos",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: préstamos"
  },
  {
    "code": "prestamos.actualizar",
    "section": "prestamos",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: préstamos"
  },
  {
    "code": "prestamos.eliminar",
    "section": "prestamos",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): préstamos"
  },
  {
    "code": "entregas.crear",
    "section": "entregas",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: entregas"
  },
  {
    "code": "entregas.leer",
    "section": "entregas",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: entregas"
  },
  {
    "code": "devoluciones.crear",
    "section": "devoluciones",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: devoluciones"
  },
  {
    "code": "devoluciones.leer",
    "section": "devoluciones",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: devoluciones"
  },
  {
    "code": "novedades.crear",
    "section": "novedades",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: novedades"
  },
  {
    "code": "novedades.leer",
    "section": "novedades",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: novedades"
  },
  {
    "code": "novedades.actualizar",
    "section": "novedades",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: novedades"
  },
  {
    "code": "novedades.eliminar",
    "section": "novedades",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): novedades"
  },
  {
    "code": "traslados.crear",
    "section": "traslados",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: traslados"
  },
  {
    "code": "traslados.leer",
    "section": "traslados",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: traslados"
  },
  {
    "code": "traslados.actualizar",
    "section": "traslados",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: traslados"
  },
  {
    "code": "traslados.eliminar",
    "section": "traslados",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): traslados"
  },
  {
    "code": "bajas.crear",
    "section": "bajas",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: bajas"
  },
  {
    "code": "bajas.leer",
    "section": "bajas",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: bajas"
  },
  {
    "code": "bajas.actualizar",
    "section": "bajas",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: bajas"
  },
  {
    "code": "bajas.eliminar",
    "section": "bajas",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): bajas"
  },
  {
    "code": "mantenimientos.crear",
    "section": "mantenimientos",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: mantenimientos"
  },
  {
    "code": "mantenimientos.leer",
    "section": "mantenimientos",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: mantenimientos"
  },
  {
    "code": "mantenimientos.actualizar",
    "section": "mantenimientos",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: mantenimientos"
  },
  {
    "code": "mantenimientos.eliminar",
    "section": "mantenimientos",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): mantenimientos"
  },
  {
    "code": "alertas.crear",
    "section": "alertas",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: alertas"
  },
  {
    "code": "alertas.leer",
    "section": "alertas",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: alertas"
  },
  {
    "code": "alertas.actualizar",
    "section": "alertas",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: alertas"
  },
  {
    "code": "alertas.eliminar",
    "section": "alertas",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): alertas"
  },
  {
    "code": "notificaciones.crear",
    "section": "notificaciones",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: notificaciones"
  },
  {
    "code": "notificaciones.leer",
    "section": "notificaciones",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: notificaciones"
  },
  {
    "code": "notificaciones.actualizar",
    "section": "notificaciones",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: notificaciones"
  },
  {
    "code": "notificaciones.eliminar",
    "section": "notificaciones",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): notificaciones"
  },
  {
    "code": "auditoria.leer",
    "section": "auditoria",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: auditoría"
  },
  {
    "code": "logs_tecnicos.leer",
    "section": "logs_tecnicos",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: logs técnicos"
  },
  {
    "code": "seguridad.leer",
    "section": "seguridad",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: historial de seguridad"
  },
  {
    "code": "sesiones.leer",
    "section": "sesiones",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: sesiones"
  },
  {
    "code": "sesiones.eliminar",
    "section": "sesiones",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): sesiones"
  },
  {
    "code": "configuracion.crear",
    "section": "configuracion",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: configuración institucional"
  },
  {
    "code": "configuracion.leer",
    "section": "configuracion",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: configuración institucional"
  },
  {
    "code": "configuracion.actualizar",
    "section": "configuracion",
    "operation": "ACTUALIZAR",
    "specificAction": null,
    "description": "Actualizar: configuración institucional"
  },
  {
    "code": "configuracion.eliminar",
    "section": "configuracion",
    "operation": "ELIMINAR",
    "specificAction": null,
    "description": "Eliminar (desactivar o anular conservando historial): configuración institucional"
  },
  {
    "code": "reportes.crear",
    "section": "reportes",
    "operation": "CREAR",
    "specificAction": null,
    "description": "Crear: reportes"
  },
  {
    "code": "reportes.leer",
    "section": "reportes",
    "operation": "LEER",
    "specificAction": null,
    "description": "Leer: reportes"
  },
  {
    "code": "roles.actualizar.asignar",
    "section": "roles",
    "operation": "ACTUALIZAR",
    "specificAction": "asignar",
    "description": "Asignar roles y ámbitos"
  },
  {
    "code": "existencias.actualizar.ajustar",
    "section": "existencias",
    "operation": "ACTUALIZAR",
    "specificAction": "ajustar",
    "description": "Registrar ajustes mediante movimientos de inventario"
  },
  {
    "code": "prestamos.leer.propios",
    "section": "prestamos",
    "operation": "LEER",
    "specificAction": "propios",
    "description": "Leer préstamos propios"
  },
  {
    "code": "prestamos.leer.laboratorio",
    "section": "prestamos",
    "operation": "LEER",
    "specificAction": "laboratorio",
    "description": "Leer préstamos del ámbito asignado"
  },
  {
    "code": "prestamos.actualizar.aprobar",
    "section": "prestamos",
    "operation": "ACTUALIZAR",
    "specificAction": "aprobar",
    "description": "Aprobar o rechazar solicitudes"
  },
  {
    "code": "prestamos.actualizar.agregar_elementos",
    "section": "prestamos",
    "operation": "ACTUALIZAR",
    "specificAction": "agregar_elementos",
    "description": "Agregar elementos a un préstamo abierto"
  },
  {
    "code": "devoluciones.crear.sobrantes",
    "section": "devoluciones",
    "operation": "CREAR",
    "specificAction": "sobrantes",
    "description": "Recibir sobrantes de consumibles sin usar"
  },
  {
    "code": "novedades.actualizar.resolver",
    "section": "novedades",
    "operation": "ACTUALIZAR",
    "specificAction": "resolver",
    "description": "Resolver novedades"
  },
  {
    "code": "traslados.actualizar.despachar",
    "section": "traslados",
    "operation": "ACTUALIZAR",
    "specificAction": "despachar",
    "description": "Despachar traslados solicitados"
  },
  {
    "code": "traslados.actualizar.recibir",
    "section": "traslados",
    "operation": "ACTUALIZAR",
    "specificAction": "recibir",
    "description": "Aceptar o rechazar recepciones"
  },
  {
    "code": "notificaciones.actualizar.configurar",
    "section": "notificaciones",
    "operation": "ACTUALIZAR",
    "specificAction": "configurar",
    "description": "Configurar recordatorios"
  },
  {
    "code": "seguridad.leer.propios",
    "section": "seguridad",
    "operation": "LEER",
    "specificAction": "propios",
    "description": "Leer historial de seguridad propio"
  },
  {
    "code": "seguridad.leer.usuarios",
    "section": "seguridad",
    "operation": "LEER",
    "specificAction": "usuarios",
    "description": "Leer historial de seguridad de otros usuarios"
  },
  {
    "code": "seguridad.crear.recuperacion_asistida",
    "section": "seguridad",
    "operation": "CREAR",
    "specificAction": "recuperacion_asistida",
    "description": "Iniciar recuperación asistida tras verificar identidad"
  },
  {
    "code": "reportes.leer.exportar",
    "section": "reportes",
    "operation": "LEER",
    "specificAction": "exportar",
    "description": "Exportar reportes del ámbito autorizado"
  }
] as const satisfies readonly PermissionDefinition[];
export type PermissionCode = (typeof permissionDefinitions)[number]["code"];
export const permissionCatalog = permissionDefinitions.map(p => [p.code, p.description] as const);

/** Matriz uniforme de cuatro columnas. Una celda vacía no autoriza operaciones inexistentes. */
export function getPermissionMatrix() {
  return permissionSections.map(section => ({
    ...section,
    operations: crudOperations.map(operation => ({
      operation,
      permissions: permissionDefinitions.filter(p => p.section === section.code && p.operation === operation),
    })),
  }));
}
