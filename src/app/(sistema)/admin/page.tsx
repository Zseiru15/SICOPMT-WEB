import type { Metadata } from "next";
import { Suspense } from "react";
import { SessionCard } from "@/components/auth/session-card";
import { PageHeading } from "@/components/layout/page-heading";
import { Badge } from "@/components/ui/badge";
import { Icon, type IconName } from "@/components/ui/icon";
import { getAdminDashboard } from "@/lib/security/admin-dashboard";
import styles from "./page.module.css";

export const metadata: Metadata = { title: "Inicio de administración | SICOPMT WEB" };
const formatDate = (date: Date) => new Intl.DateTimeFormat("es-CO", { dateStyle: "medium", timeStyle: "short", timeZone: "America/Bogota" }).format(date);
const loanStatuses: Record<string, string> = { REQUESTED: "Solicitado", APPROVED: "Aprobado", IN_PROGRESS: "En préstamo", PARTIALLY_RETURNED: "Devolución parcial", CLOSED: "Cerrado", CANCELLED: "Cancelado", REJECTED: "Rechazado" };

async function AdminHome() {
  const data = await getAdminDashboard();
  const { session, context, assignment, counts, permissions, recentLoans } = data;
  const cards: { label: string; value: number | null; icon: IconName; detail: string }[] = [
    { label: "Recursos registrados", value: counts.resources, icon: "box", detail: "Catálogo de inventario" },
    { label: "Préstamos abiertos", value: counts.loans, icon: "layers", detail: "Solicitudes y préstamos en curso" },
    { label: "Usuarios registrados", value: counts.users, icon: "shield", detail: "Perfiles dentro de tu alcance" },
    { label: "Laboratorios activos", value: counts.labs, icon: "grid", detail: "Espacios habilitados" },
  ];
  return (
    <>
          <PageHeading eyebrow="PANEL DE ADMINISTRACIÓN" title={`Bienvenido, ${session.usuarios.name.split(" ")[0]}.`} description="Una mirada a tus laboratorios y a lo que sucede en el sistema." role={assignment.roles.name} scope={assignment.sedes?.name ?? "Alcance institucional"} />
          <section className={styles.stats} aria-label="Resumen del sistema">
            {cards.filter(card => card.value !== null).map(card => <article className={styles.stat} key={card.label}><span className={styles.statIcon}><Icon name={card.icon} size={21} /></span><p>{card.label}</p><strong>{card.value === null ? "—" : new Intl.NumberFormat("es-CO").format(card.value)}</strong><span>{card.value === null ? "Sin permiso de consulta" : card.detail}</span></article>)}
          </section>
          <div className={styles.mainGrid}>
            {permissions.has("prestamos.leer") && <section className={styles.panel} aria-labelledby="recent-title"><div className={styles.panelHeading}><div><p className={styles.eyebrow}>ACTIVIDAD</p><h2 id="recent-title">Últimos préstamos</h2></div><Icon name="layers" /></div>
              {recentLoans.length ? <ul className={styles.loanList}>{recentLoans.map(loan => <li key={loan.id}><div><strong>Préstamo #{loan.id}</strong><span>{loan.laboratorios.name} · {formatDate(loan.requestedAt)}</span></div><Badge>{loanStatuses[loan.status]}</Badge></li>)}</ul> : <div className={styles.empty}><span className={styles.emptyIcon}><Icon name="layers" size={28} /></span><h3>Todo listo para comenzar</h3><p>Aún no hay préstamos registrados en tu alcance. Aquí aparecerá la actividad cuando comience la operación.</p></div>}
            </section>}
            <SessionCard name={session.usuarios.name} role={assignment.roles.name} scope={assignment.sedes?.name ?? "Institucional"} startedAt={session.startedAt} sessionId={session.id} contextId={context.id} />
          </div>
    </>
  );
}

export default function AdminPage() { return <Suspense fallback={<p className={styles.emptyText}>Cargando el resumen…</p>}><AdminHome /></Suspense>; }
