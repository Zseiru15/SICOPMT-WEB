import { Suspense } from "react";
import { SessionCard } from "@/components/auth/session-card";
import { requireSession } from "@/lib/security/admin-session";
import { assignmentScope } from "@/lib/security/role-context";
export const metadata = { title: "Mi sesión | SICOPMT WEB" };
async function CurrentSession() {
 const { session, context, assignment } = await requireSession();
 return <div style={{ maxWidth: "46rem" }}><h1 style={{ fontSize: "1.8rem", marginBottom: ".7rem" }}>Mi sesión</h1><p style={{ color: "var(--muted)", fontSize: ".85rem", marginBottom: "1.8rem" }}>Consulta el rol y el alcance con los que estás trabajando.</p><SessionCard name={session.usuarios.name} role={assignment.roles.name} scope={assignmentScope(assignment)} startedAt={session.startedAt} sessionId={session.id} contextId={context.id} /></div>;
}
export default function SessionPage() { return <Suspense fallback={<p>Cargando tu sesión…</p>}><CurrentSession /></Suspense>; }
