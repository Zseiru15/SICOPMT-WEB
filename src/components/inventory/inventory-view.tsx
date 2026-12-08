import "server-only";
import Link from "next/link";
import { notFound } from "next/navigation";
import type { Prisma } from "@/generated/prisma/client";
import { getDatabase } from "@/lib/db";
import { requireSession } from "@/lib/security/admin-session";
import { assignmentScope } from "@/lib/security/role-context";
import { PageHeading } from "@/components/layout/page-heading";
import { TextField } from "@/components/ui/text-field";
import { SelectField } from "@/components/ui/select-field";
import { Button } from "@/components/ui/button";
import { InventoryTable, type InventoryRow } from "./inventory-table";
import styles from "./inventory.module.css";
export type InventorySearch = Record<string, string | string[] | undefined>;
const first = (value: string | string[] | undefined) => typeof value === "string" ? value : "";
export async function InventoryView({ searchParams }: { searchParams: Promise<InventorySearch> }) {
 const { assignment, permissions } = await requireSession();
 if (!permissions.has("recursos.leer")) return <section><h1>Inventario</h1><p>Tu rol actual no tiene permiso para consultar el listado de recursos.</p></section>;
 const filters = await searchParams;
 const q = first(filters.q).trim().slice(0,180);
 const kind = first(filters.categoria); const status = first(filters.estado); const availability = first(filters.disponibilidad);
 const stockRead = permissions.has("existencias.leer");
 const global = assignment.roles.key === "ADMIN_INSTITUCIONAL" && !assignment.siteCode && !assignment.laboratoryCode;
 const site = assignment.laboratorySiteCode ?? assignment.siteCode;
 if (!global && !site) notFound();
 const scope: Prisma.StockWhereInput = global ? {} : { laboratorySiteCode: site!, ...(assignment.laboratoryCode ? { laboratoryCode: assignment.laboratoryCode } : {}) };
 const base: Prisma.ResourceWhereInput = global ? {} : { existencias: { some: scope } };
 const conditions: Prisma.ResourceWhereInput[] = [base];
 if (q) conditions.push({ OR: ["code", "name", "brand", "model", "serialNumber"].map(field => ({ [field]: { contains: q, mode: "insensitive" } })) });
 if (kind === "EQUIPO" || kind === "CONSUMIBLE" || kind === "EXTRA") conditions.push({ categorias_recursos: { kind } });
 if (status === "activo" || status === "inactivo") conditions.push({ active: status === "activo" });
 if (stockRead && ["disponible", "prestado", "mantenimiento"].includes(availability)) {
  const state: Prisma.StockWhereInput = availability === "disponible" ? { available: { gt: 0 } } : availability === "prestado" ? { onLoan: { gt: 0 } } : { inMaintenance: { gt: 0 } };
  conditions.push({ existencias: { some: { AND: [scope, state] } } });
 }
 const db = getDatabase(); const where = { AND: conditions };
 const [total, active, available, maintenance, matched] = await Promise.all([
  db.resource.count({ where: base }), db.resource.count({ where: { AND: [base, { active: true }] } }),
  stockRead ? db.resource.count({ where: { AND: [base, { active: true }, { existencias: { some: { AND: [scope, { available: { gt: 0 } }] } } }] } }) : null,
  stockRead ? db.resource.count({ where: { AND: [base, { existencias: { some: { AND: [scope, { inMaintenance: { gt: 0 } }] } } }] } }) : null,
  db.resource.count({ where }),
 ]);
 const pages = Math.max(1,Math.ceil(matched/20)); const requested = Number(first(filters.pagina));
 const page = Math.min(pages,Number.isSafeInteger(requested) && requested > 0 ? requested : 1);
 const resources = await db.resource.findMany({ where, orderBy: [{ name: "asc" }, { code: "asc" }], take: 20, skip: (page-1)*20,
  include: { categorias_recursos: { select: { name: true } }, subcategorias_recursos_recursos_subcategoria_codigoTosubcategorias_recursos: { select: { name: true } }, existencias: { where: stockRead ? scope : { id: -1 }, include: { laboratorios: { select: { name: true } } }, orderBy: { id: "asc" } } } });
 const rows: InventoryRow[] = resources.map(resource => ({
  code: resource.code, name: resource.name, category: resource.categorias_recursos.name, active: resource.active, unit: resource.unit,
  available: stockRead ? resource.existencias.reduce((sum,stock) => sum + Number(stock.available),0) : null,
  locations: [...new Set(resource.existencias.map(stock => `${stock.laboratorios.name} · ${stock.laboratorySiteCode}`))],
  details: { "Código": resource.code, "Nombre": resource.name, "Categoría": resource.categorias_recursos.name, "Subcategoría": resource.subcategorias_recursos_recursos_subcategoria_codigoTosubcategorias_recursos?.name ?? "—", "Estado": resource.active ? "Activo" : "Inactivo", "Descripción": resource.description ?? "—", "Marca": resource.brand ?? "—", "Modelo": resource.model ?? "—", "Número de serie": resource.serialNumber ?? "—", "Código de barras": resource.barcode ?? "—", "RFID": resource.rfid ?? "—", "Seguimiento": resource.tracking === "INDIVIDUAL" ? "Individual" : "Por cantidad", "Retornable": resource.returnable ? "Sí" : "No", "Unidad de medida": resource.unit, "Adquisición": resource.acquiredAt?.toISOString().slice(0,10) ?? "—", "Vencimiento": resource.expiresAt?.toISOString().slice(0,10) ?? "—", "Próximo mantenimiento": resource.maintenanceDueAt?.toISOString() ?? "—", "Umbral de mantenimiento (segundos)": resource.maintenanceAfterSeconds?.toString() ?? "—", "Existencia mínima": resource.minimumStock?.toString() ?? "—", "Límite de préstamo (segundos)": resource.maximumLoanSeconds?.toString() ?? "—", "Creado": resource.createdAt.toISOString(), "Actualizado": resource.updatedAt.toISOString() },
  stocks: stockRead ? resource.existencias.map(stock => ({ location: `${stock.laboratorios.name} · ${stock.laboratorySiteCode}`, lot: stock.lotCode ?? "—", code: stock.unitCode ?? "—", available: stock.available.toString(), onLoan: stock.onLoan.toString(), maintenance: stock.inMaintenance.toString(), transit: stock.inTransit.toString(), retired: stock.retired.toString(), consumed: stock.consumed.toString() })) : [],
 }));
 const href = (target: number) => { const params = new URLSearchParams(); if(q) params.set("q",q); if(kind) params.set("categoria",kind); if(status) params.set("estado",status); if(stockRead && availability) params.set("disponibilidad",availability); params.set("pagina",String(target)); return `/areas/inventario?${params}`; };
 const summary = [{ label: "Recursos registrados", value: total }, { label: "Activos / inactivos", value: `${active} / ${total-active}` }, ...(stockRead ? [{ label: "Recursos con disponibilidad", value: available! }, { label: "Recursos en mantenimiento", value: maintenance! }] : [])];
 return <><PageHeading eyebrow="GESTIÓN DE RECURSOS" title="Inventario" description="Consulta tus recursos y gestiona cada elemento desde su fila." role={assignment.roles.name} scope={assignmentScope(assignment)} />
 <section className={styles.summary} aria-label="Resumen del inventario">{summary.map(item => <article key={item.label}><span>{item.label}</span><strong>{item.value}</strong></article>)}</section><p className={styles.note}>Resumen general de tu alcance. Un recurso puede tener unidades disponibles y otras en mantenimiento.</p>
 <section className={styles.panel} aria-labelledby="inventory-list-title"><div className={styles.listHeading}><div><h2 id="inventory-list-title">Listado de recursos</h2><p>{matched} resultado{matched === 1 ? "" : "s"}{total !== matched ? ` de ${total} recursos` : ""}</p></div></div>
 <form action="/areas/inventario" className={styles.filters}><TextField id="inventory-search" name="q" label="Buscar recurso" placeholder="Código, nombre, marca o serie" defaultValue={q} maxLength={180} /><SelectField id="inventory-category" name="categoria" label="Categoría" defaultValue={kind}><option value="">Todas las categorías</option><option value="EQUIPO">Equipos</option><option value="CONSUMIBLE">Consumibles</option><option value="EXTRA">Extras</option></SelectField><SelectField id="inventory-status" name="estado" label="Estado" defaultValue={status}><option value="">Todos los estados</option><option value="activo">Activo</option><option value="inactivo">Inactivo</option></SelectField>{stockRead && <SelectField id="inventory-availability" name="disponibilidad" label="Existencias" defaultValue={availability}><option value="">Todas</option><option value="disponible">Con disponibilidad</option><option value="prestado">En préstamo</option><option value="mantenimiento">En mantenimiento</option></SelectField>}<div className={styles.filterActions}><Button type="submit">Filtrar</Button><Link href="/areas/inventario">Limpiar</Link></div></form>
 <InventoryTable rows={rows} hasFilters={conditions.length > 1} stockRead={stockRead} actions={{ edit: permissions.has("recursos.actualizar"), deactivate: permissions.has("recursos.eliminar"), maintenance: permissions.has("mantenimientos.crear"), retire: permissions.has("bajas.crear"), transfer: permissions.has("traslados.crear") }} />
 <nav className={styles.pagination} aria-label="Paginación del inventario"><span>Página {page} de {pages} · 20 por página</span><div>{page > 1 && <Link href={href(page-1)}>Anterior</Link>}{page < pages && <Link href={href(page+1)}>Siguiente</Link>}</div></nav></section></>;
}
