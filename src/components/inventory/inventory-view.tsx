import "server-only";
import { inventoryPriorityPage } from "@/lib/inventory/priority-page";
import { inventoryIndicators } from "@/lib/inventory/indicators";
import { inventoryIndicatorDates } from "@/lib/inventory/indicator-dates";
import { ActiveFilters, type ActiveFilter } from "@/components/ui/active-filters";
import { InventoryTransferInbox } from "./inventory-transfer-inbox";
import { InventoryRegistration } from "./inventory-registration";
import { inventoryScope } from "@/lib/inventory/scope";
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
import { Pagination } from "@/components/ui/pagination";
import { InventoryLocationFilters } from "./inventory-location-filters";
import styles from "./inventory.module.css";
export type InventorySearch = Record<string, string | string[] | undefined>;
const first = (value: string | string[] | undefined) => typeof value === "string" ? value : "";
export async function InventoryView({ searchParams }: { searchParams: Promise<InventorySearch> }) {
 const { assignment, permissions } = await requireSession();
 if (!permissions.has("recursos.leer")) return <section><h1>Inventario</h1><p>Tu rol actual no tiene permiso para consultar el listado de recursos.</p></section>;
 const filters = await searchParams;
 const q = first(filters.q).trim().slice(0,180);
 const categoryNames: Record<string,string> = { EQUIPO: "Equipos", CONSUMIBLE: "Consumibles", EXTRA: "Extras" };
 const statusNames: Record<string,string> = { activo: "Activo", inactivo: "Inactivo" };
 const availabilityNames: Record<string,string> = { disponible: "Con disponibilidad", prestado: "En préstamo", mantenimiento: "En mantenimiento" };
 const kind = Object.hasOwn(categoryNames, first(filters.categoria)) ? first(filters.categoria) : "";
 const status = Object.hasOwn(statusNames, first(filters.estado)) ? first(filters.estado) : "";
 const availability = Object.hasOwn(availabilityNames, first(filters.disponibilidad)) ? first(filters.disponibilidad) : "";
 const stockRead = permissions.has("existencias.leer");
 const accessScope = inventoryScope(assignment);
 if (!accessScope) notFound();
 const { global, site } = accessScope;
 const db = getDatabase();
 const [sites, laboratories] = await Promise.all([
  global ? db.site.findMany({ select: { code: true, name: true }, orderBy: { name: "asc" } }) : Promise.resolve([]),
  !assignment.laboratoryCode ? db.laboratory.findMany({ where: global ? {} : { siteCode: site! }, select: { siteCode: true, code: true, name: true }, orderBy: [{ siteCode: "asc" }, { name: "asc" }] }) : Promise.resolve([]),
 ]);
 const selectedSite = global ? first(filters.sede) : "";
 const selectedLaboratory = !assignment.laboratoryCode ? first(filters.laboratorio) : "";
 if (selectedSite && !sites.some(item => item.code === selectedSite)) notFound();
 const laboratory = selectedLaboratory ? laboratories.find(item => JSON.stringify([item.siteCode,item.code]) === selectedLaboratory && (!selectedSite || item.siteCode === selectedSite)) : undefined;
 if (selectedLaboratory && !laboratory) notFound();
 const scope: Prisma.StockWhereInput = {
  ...(!global ? { laboratorySiteCode: site! } : selectedSite ? { laboratorySiteCode: selectedSite } : {}),
  ...(assignment.laboratoryCode ? { laboratoryCode: assignment.laboratoryCode } : {}),
  ...(laboratory ? { laboratorySiteCode: laboratory.siteCode, laboratoryCode: laboratory.code } : {}),
 };
 const locationFiltered = Boolean(selectedSite || laboratory);
 const base: Prisma.ResourceWhereInput = global && !locationFiltered ? {} : { existencias: { some: scope } };
 const conditions: Prisma.ResourceWhereInput[] = [base];
 if (q) conditions.push({ OR: ["code", "name", "brand", "model", "serialNumber"].map(field => ({ [field]: { contains: q, mode: "insensitive" } })) });
 if (kind === "EQUIPO" || kind === "CONSUMIBLE" || kind === "EXTRA") conditions.push({ categorias_recursos: { kind } });
 if (status === "activo" || status === "inactivo") conditions.push({ active: status === "activo" });
 if (stockRead && ["disponible", "prestado", "mantenimiento"].includes(availability)) {
  const state: Prisma.StockWhereInput = availability === "disponible" ? { available: { gt: 0 } } : availability === "prestado" ? { onLoan: { gt: 0 } } : { inMaintenance: { gt: 0 } };
  conditions.push({ existencias: { some: { AND: [scope, state] } } });
 }
 const where = { AND: conditions };
 const totalCount = Promise.resolve(db.resource.count({ where: base }));
 const [total, active, available, maintenance, matched] = await Promise.all([
  totalCount, db.resource.count({ where: { AND: [base, { active: true }] } }),
  stockRead ? db.resource.count({ where: { AND: [base, { active: true }, { existencias: { some: { AND: [scope, { available: { gt: 0 } }] } } }] } }) : null,
  stockRead ? db.resource.count({ where: { AND: [base, { existencias: { some: { AND: [scope, { inMaintenance: { gt: 0 } }] } } }] } }) : null,
  conditions.length === 1 ? totalCount : db.resource.count({ where }),
 ]);
 const requestedSize = Number(first(filters.porPagina));
 const pageSize = [20,50,100].includes(requestedSize) ? requestedSize : 20;
 const pages = Math.max(1,Math.ceil(matched/pageSize)); const requested = Number(first(filters.pagina));
 const page = Math.min(pages,Number.isSafeInteger(requested) && requested > 0 ? requested : 1);
 const indicatorNow=new Date();
 const pageCodes=await inventoryPriorityPage(db,{site:scope.laboratorySiteCode as string|undefined,laboratory:scope.laboratoryCode as string|undefined,global,stockRead,lotRead:permissions.has("lotes.leer"),q,kind,status,availability,page,pageSize,now:indicatorNow});
 const resources = await db.resource.findMany({ where:{AND:[where,{code:{in:pageCodes}}]},
  include: { categorias_recursos: { select: { name: true } }, subcategorias_recursos_recursos_subcategoria_codigoTosubcategorias_recursos: { select: { name: true } }, existencias: { where: stockRead ? scope : { id: -1 }, select: { available: true, laboratorySiteCode: true, laboratorios: { select: { name: true } } }, orderBy: { id: "asc" } } } });
 const indicatorDates=await inventoryIndicatorDates(db,resources.filter(resource=>resource.active).map(resource=>resource.code),scope,stockRead,permissions.has("lotes.leer"));
 resources.sort((a,b)=>pageCodes.indexOf(a.code)-pageCodes.indexOf(b.code));
 const rows: InventoryRow[] = resources.map(resource => ({
  code: resource.code, name: resource.name, category: resource.categorias_recursos.name, active: resource.active, unit: resource.unit,
  available: stockRead ? resource.existencias.reduce((sum,stock) => sum + Number(stock.available),0) : null,
  locations: [...new Set(resource.existencias.map(stock => `${stock.laboratorios.name} · ${stock.laboratorySiteCode}`))],
  attention: inventoryIndicators({active:resource.active,available:stockRead?resource.existencias.reduce((sum,stock)=>sum+Number(stock.available),0):null,minimumStock:resource.minimumStock===null?null:Number(resource.minimumStock),expiresAt:resource.expiresAt?.toISOString().slice(0,10),maintenanceDueAt:resource.maintenanceDueAt?.toISOString(),...indicatorDates.get(resource.code)},indicatorNow),
  brand: resource.brand, trackingLabel: resource.tracking === "INDIVIDUAL" ? "Individual" : "Por cantidad",
 }));
 const paginationFilters: Record<string,string> = {};
 if(selectedSite) paginationFilters.sede = selectedSite;
 if(selectedLaboratory) paginationFilters.laboratorio = selectedLaboratory;
 if(q) paginationFilters.q = q;
 if(kind) paginationFilters.categoria = kind;
 if(status) paginationFilters.estado = status;
 if(stockRead && availability) paginationFilters.disponibilidad = availability;
 const activeFilters: ActiveFilter[] = [];
 if(selectedSite) activeFilters.push({key:"sede",label:"Sede",value:selectedSite,displayValue:sites.find(item=>item.code===selectedSite)!.name});
 if(laboratory) activeFilters.push({key:"laboratorio",label:"Laboratorio",value:selectedLaboratory,displayValue:`${laboratory.name} · ${laboratory.siteCode}`});
 if(q) activeFilters.push({key:"q",label:"Búsqueda",value:q,displayValue:q});
 if(kind) activeFilters.push({key:"categoria",label:"Categoría",value:kind,displayValue:categoryNames[kind]});
 if(status) activeFilters.push({key:"estado",label:"Estado",value:status,displayValue:statusNames[status]});
 if(stockRead && availability) activeFilters.push({key:"disponibilidad",label:"Existencias",value:availability,displayValue:availabilityNames[availability]});
 const clearHref = `/areas/inventario?porPagina=${pageSize}`;
 const summary = [{ label: "Recursos registrados", value: total }, { label: "Activos / inactivos", value: `${active} / ${total-active}` }, ...(stockRead ? [{ label: "Recursos con disponibilidad", value: available! }, { label: "Recursos en mantenimiento", value: maintenance! }] : [])];
 return <><PageHeading eyebrow="GESTIÓN DE RECURSOS" title="Inventario" description="Consulta tus recursos y gestiona cada elemento desde su fila." role={assignment.roles.name} scope={assignmentScope(assignment)} />
 <section className={styles.summary} aria-label="Resumen del inventario">{summary.map(item => <article key={item.label}><span>{item.label}</span><strong>{item.value}</strong></article>)}</section><p className={styles.note}>Resumen del alcance y la ubicación seleccionados. Un recurso puede tener unidades disponibles y otras en mantenimiento.</p>
 <InventoryTransferInbox />
 <section className={styles.panel} aria-labelledby="inventory-list-title"><div className={styles.listHeading}><div><h2 id="inventory-list-title">Listado de recursos</h2><p role="status">{matched} {matched === 1 ? "recurso encontrado" : "recursos encontrados"}{total !== matched ? ` de ${total} en este alcance` : ""}</p></div><InventoryRegistration /></div>
 <form action="/areas/inventario" className={styles.filters}><input type="hidden" name="porPagina" value={pageSize} /><InventoryLocationFilters key={`${selectedSite}:${selectedLaboratory}`} sites={sites} laboratories={laboratories} showSites={global} showLaboratories={!assignment.laboratoryCode} selectedSite={selectedSite} selectedLaboratory={selectedLaboratory} /><TextField id="inventory-search" name="q" label="Buscar recurso" placeholder="Código, nombre, marca o serie" defaultValue={q} maxLength={180} /><SelectField id="inventory-category" name="categoria" label="Categoría" defaultValue={kind}><option value="">Todas las categorías</option><option value="EQUIPO">Equipos</option><option value="CONSUMIBLE">Consumibles</option><option value="EXTRA">Extras</option></SelectField><SelectField id="inventory-status" name="estado" label="Estado" defaultValue={status}><option value="">Todos los estados</option><option value="activo">Activo</option><option value="inactivo">Inactivo</option></SelectField>{stockRead && <SelectField id="inventory-availability" name="disponibilidad" label="Existencias" defaultValue={availability}><option value="">Todas</option><option value="disponible">Con disponibilidad</option><option value="prestado">En préstamo</option><option value="mantenimiento">En mantenimiento</option></SelectField>}<div className={styles.filterActions}><Button type="submit">Filtrar</Button><Link prefetch={false} href={clearHref}>Limpiar</Link></div></form>
 <ActiveFilters pathname="/areas/inventario" filters={activeFilters} pageSize={pageSize} />
 <p className={styles.note} style={{paddingInline:"1.5rem"}}>Orden: avisos urgentes primero, luego preventivos y después recursos sin avisos; por nombre dentro de cada grupo. Indicadores: vencimientos hasta 30 días y mantenimientos hasta 7 días. {rows.filter(row=>row.attention.length).length} recursos con avisos en esta página. Las fechas de lotes y unidades consideran existencias vigentes; las bajas y consumos no generan esos avisos.</p>
 <InventoryTable rows={rows} hasFilters={conditions.length > 1 || locationFiltered} stockRead={stockRead} historyRead={stockRead && permissions.has("movimientos.leer")} actions={{ edit: permissions.has("recursos.actualizar"), deactivate: permissions.has("recursos.eliminar"), maintenance: stockRead && permissions.has("mantenimientos.crear"), finish: stockRead && permissions.has("mantenimientos.leer") && permissions.has("mantenimientos.actualizar"), retire: stockRead && permissions.has("bajas.crear"), transfer: stockRead && permissions.has("traslados.crear") && permissions.has("traslados.actualizar.despachar") }} />
 <Pagination pathname="/areas/inventario" filters={paginationFilters} page={page} pages={pages} pageSize={pageSize} total={matched} /></section></>;
}
