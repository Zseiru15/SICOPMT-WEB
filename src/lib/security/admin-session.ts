import "server-only";
import { cache } from "react";
import { assignmentLandingPath } from "./role-context";
import { connection } from "next/server";
import { redirect } from "next/navigation";
import { auth } from "@/auth";
import { getDatabase } from "@/lib/db";

export const requireSession = cache(async function requireSession() {
  await connection();
  const authenticated = await auth();
  if (!authenticated?.dbSessionId) redirect("/login");
  const db = getDatabase();
  const session = await db.session.findFirst({ where: { id: authenticated.dbSessionId, endedAt: null, revokedAt: null, expiresAt: { gt: new Date() }, usuarios: { active: true } }, include: { usuarios: { select: { name: true } } } });
  if (!session) redirect("/login");
  const context = await db.sessionContext.findFirst({ where: { sessionId: session.id, endedAt: null }, include: { assignmentIdRef: { include: { roles: true, sedes: true, laboratorios: true } } } });
  const assignment = context?.assignmentIdRef;
  if (!context || !assignment?.active || !assignment.roles.active) redirect("/login");
  const rows = await db.$queryRaw<{ permiso: string }[]>`SELECT permiso FROM vista_permisos_contexto WHERE contexto_id=${context.id}`;
  return { session, context, assignment, permissions: new Set(rows.map(row => row.permiso)), siteCode: assignment.roles.key === "ADMIN_SEDE" ? assignment.siteCode : null };
});

export async function requireAdmin() {
  const access = await requireSession();
  if (assignmentLandingPath(access.assignment) !== "/admin") redirect("/inicio");
  return access;
}
