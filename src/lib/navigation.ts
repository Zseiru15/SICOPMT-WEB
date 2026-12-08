import type { IconName } from "@/components/ui/icon";
export type NavigationItem = { id: string; label: string; group: string; icon: IconName; href?: string };
type ModuleDefinition = NavigationItem & { sections: string[]; roles?: string[] };
const staff = ["ADMIN_INSTITUCIONAL", "ADMIN_SEDE", "ADMINISTRATIVO", "LABORATORISTA"];
const modules: ModuleDefinition[] = [
 { id: "inventory", label: "Listado de recursos", group: "Inventario", icon: "box", sections: ["recursos"], roles: staff },
 { id: "stock", label: "Existencias", group: "Inventario", icon: "grid", sections: ["existencias"], roles: staff },
 { id: "lots", label: "Lotes", group: "Inventario", icon: "layers", sections: ["lotes"], roles: staff },
 { id: "classification", label: "Categorías y subcategorías", group: "Inventario", icon: "palette", sections: ["categorias", "subcategorias"], roles: staff },
 { id: "maintenance", label: "Mantenimientos", group: "Inventario", icon: "wrench", sections: ["mantenimientos"], roles: staff },
 { id: "transfers", label: "Traslados", group: "Inventario", icon: "arrow", sections: ["traslados"], roles: staff },
 { id: "writeoffs", label: "Bajas", group: "Inventario", icon: "box", sections: ["bajas"], roles: staff },
 { id: "movements", label: "Movimientos", group: "Inventario", icon: "layers", sections: ["movimientos"], roles: staff },
 { id: "loans", label: "Solicitudes y préstamos", group: "Préstamos", icon: "layers", sections: ["prestamos"] },
 { id: "deliveries", label: "Entregas", group: "Préstamos", icon: "arrow", sections: ["entregas"] },
 { id: "returns", label: "Devoluciones", group: "Préstamos", icon: "check", sections: ["devoluciones"] },
 { id: "incidents", label: "Novedades", group: "Préstamos", icon: "eye", sections: ["novedades"] },
 { id: "people", label: "Usuarios y accesos", group: "Administración", icon: "users", sections: ["usuarios", "roles", "permisos"], roles: staff },
 { id: "organization", label: "Organización", group: "Administración", icon: "grid", sections: ["sedes", "laboratorios", "programas"], roles: staff },
 { id: "reports", label: "Reportes", group: "Administración", icon: "layers", sections: ["reportes"], roles: staff },
 { id: "alerts", label: "Alertas", group: "Control", icon: "eye", sections: ["alertas", "notificaciones"] },
 { id: "audit", label: "Auditoría y registros", group: "Control", icon: "shield", sections: ["auditoria", "logs_tecnicos", "seguridad", "sesiones"], roles: staff },
 { id: "settings", label: "Configuración", group: "Control", icon: "palette", sections: ["configuracion"], roles: staff },
];
export type NavigationArea = { id: string; label: string; description: string; icon: IconName; modules: NavigationItem[] };
const areas: Omit<NavigationArea, "modules">[] = [
 { id: "inventario", label: "Inventario", description: "Recursos, existencias y seguimiento de mantenimientos, bajas y traslados.", icon: "box" },
 { id: "prestamos", label: "Préstamos", description: "Solicitudes, entregas, devoluciones y novedades de tus préstamos.", icon: "layers" },
 { id: "administracion", label: "Administración", description: "Personas, accesos, organización institucional y reportes.", icon: "users" },
 { id: "control", label: "Control", description: "Alertas, trazabilidad y configuración del sistema.", icon: "shield" },
];
/** La visibilidad no sustituye los controles de cada página y acción en servidor. */
export function getNavigationAreas(role: string, permissions: ReadonlySet<string>): NavigationArea[] {
 const visible = modules.filter(item => (!item.roles || item.roles.includes(role)) && item.sections.some(section => [...permissions].some(permission => permission.startsWith(`${section}.`))));
 return areas.map(area => ({ ...area, modules: visible.filter(item => item.group === area.label).map(item => ({ id: item.id, label: item.id === "loans" && !staff.includes(role) ? "Mis préstamos" : item.label, group: item.group, icon: item.icon, href: item.href })) })).filter(area => area.modules.length > 0);
}
export function buildNavigation(role: string, permissions: ReadonlySet<string>, home: string): NavigationItem[] {
 return [
  { id: "home", label: "Inicio", group: "Principal", icon: "grid", href: home },
  ...getNavigationAreas(role, permissions).map(area => ({ id: area.id, label: area.label, group: "Áreas del sistema", icon: area.icon, href: `/areas/${area.id}` })),
  { id: "session", label: "Mi sesión", group: "Cuenta", icon: "shield", href: "/mi-sesion" },
 ];
}
export const moduleDescriptions: Record<string, string> = {
 loans: "Solicitudes, entregas, devoluciones y seguimiento de préstamos.",
 inventory: "Consulta de elementos y sus detalles. Sus acciones se habilitarán según los permisos del rol activo.",
 stock: "Disponibilidad y ubicación de los recursos por laboratorio.",
 lots: "Lotes de recursos y sus datos de ingreso y vencimiento.",
 classification: "Organización de los recursos por categorías y subcategorías.",
 movements: "Historial de entradas, salidas y cambios de existencias.",
 deliveries: "Registro de los elementos entregados y de las personas que participan.",
 returns: "Devoluciones parciales o completas de los elementos prestados.",
 incidents: "Observaciones y novedades asociadas a los préstamos y sus devoluciones.",
 maintenance: "Intervenciones y seguimiento del mantenimiento de los recursos.",
 transfers: "Envío y recepción de recursos entre laboratorios.",
 writeoffs: "Retiro de recursos y registro de sus motivos de baja.",
 people: "Usuarios, roles y permisos para cada contexto de trabajo.",
 organization: "Sedes, laboratorios y programas académicos.",
 reports: "Consulta y generación de reportes dentro de tu alcance.",
 alerts: "Avisos del sistema y recordatorios de préstamos.",
 audit: "Auditorías, sesiones, historial de seguridad y registros técnicos.",
 settings: "Preferencias y configuración institucional.",
};
