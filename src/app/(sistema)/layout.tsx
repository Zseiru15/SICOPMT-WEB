import { Suspense, type ReactNode } from "react";
import { AppShell } from "@/components/layout/app-shell";
import { requireSession } from "@/lib/security/admin-session";
import { assignmentLandingPath, assignmentScope } from "@/lib/security/role-context";
import { buildNavigation } from "@/lib/navigation";
async function ProtectedShell({ children }: { children: ReactNode }) {
 const { session, assignment, permissions } = await requireSession();
 const home = assignmentLandingPath(assignment);
 return <AppShell sessionClock={{ sessionId: session.id, expiresAt: session.expiresAt.toISOString(), serverNow: new Date().toISOString() }} name={session.usuarios.name} role={assignment.roles.name} scope={assignmentScope(assignment)} home={home} navigation={buildNavigation(assignment.roles.key, permissions, home)}>{children}</AppShell>;
}
export default function SystemLayout({ children }: { children: ReactNode }) {
 return <Suspense fallback={<p role="status" style={{ padding: "3rem", color: "var(--muted)" }}>Verificando tu acceso…</p>}><ProtectedShell>{children}</ProtectedShell></Suspense>;
}
