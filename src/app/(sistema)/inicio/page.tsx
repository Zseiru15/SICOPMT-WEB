import { Suspense } from "react";
import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { requireSession } from "@/lib/security/admin-session";
import { assignmentLandingPath, assignmentScope } from "@/lib/security/role-context";
import { PageHeading } from "@/components/layout/page-heading";
import { SessionCard } from "@/components/auth/session-card";

export const metadata: Metadata = { title: "Inicio | SICOPMT WEB" };
async function RoleHome() {
  const { session, context, assignment } = await requireSession();
  if (assignmentLandingPath(assignment) === "/admin") redirect("/admin");
  return <><PageHeading eyebrow="TU ESPACIO EN SICOPMT WEB" title={`Bienvenido, ${session.usuarios.name.split(" ")[0]}.`} description="Has ingresado con el rol que seleccionaste." role={assignment.roles.name} scope={assignmentScope(assignment)} /><SessionCard name={session.usuarios.name} role={assignment.roles.name} scope={assignmentScope(assignment)} startedAt={session.startedAt} sessionId={session.id} contextId={context.id} /><p style={{ color: "var(--muted)", fontSize: ".8rem", marginTop: "1.5rem" }}>Las herramientas de este rol se habilitarán progresivamente.</p></>;
}
export default function HomePage() { return <Suspense fallback={<p style={{ color: "var(--muted)", fontSize: ".8rem", marginTop: "1.5rem" }}>Cargando tu inicio…</p>}><RoleHome /></Suspense>; }
