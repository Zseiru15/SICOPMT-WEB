import { InventoryView, type InventorySearch } from "@/components/inventory/inventory-view";
import { Suspense } from "react";
import Link from "next/link";
import { notFound } from "next/navigation";
import { requireSession } from "@/lib/security/admin-session";
import { assignmentScope } from "@/lib/security/role-context";
import { getNavigationAreas, moduleDescriptions } from "@/lib/navigation";
import { PageHeading } from "@/components/layout/page-heading";
import { Icon } from "@/components/ui/icon";
import styles from "./page.module.css";
export const metadata = { title: "Áreas del sistema | SICOPMT WEB" };
type Props = { params: Promise<{ area: string }>; searchParams: Promise<InventorySearch> };
async function AreaContent({ params, searchParams }: Props) {
 const { area: areaId } = await params;
 const { assignment, permissions } = await requireSession();
 const area = getNavigationAreas(assignment.roles.key, permissions).find(item => item.id === areaId);
 if (!area) notFound();
 if (areaId === "inventario") return <InventoryView searchParams={searchParams} />;
 return <><PageHeading eyebrow="ÁREAS DEL SISTEMA" title={area.label} description={area.description} role={assignment.roles.name} scope={assignmentScope(assignment)} /><p className={styles.intro}>Opciones disponibles para tu rol y permisos actuales.</p><div className={styles.grid}>{area.modules.map(module => <article key={module.id} className={styles.card}><span className={styles.icon}><Icon name={module.icon} size={23} /></span><h2>{module.label}</h2><p>{moduleDescriptions[module.id]}</p>{module.href ? <Link href={module.href}>Abrir sección <Icon name="arrow" size={16} /></Link> : <span className={styles.pending}>Próximamente</span>}</article>)}</div></>;
}
export default function AreaPage(props: Props) { return <Suspense fallback={<p>Cargando las opciones del área…</p>}><AreaContent {...props} /></Suspense>; }
