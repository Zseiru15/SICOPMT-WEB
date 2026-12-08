import "server-only";
import { getDatabase } from "@/lib/db";
import { requireAdmin } from "./admin-session";

export async function getAdminDashboard() {
  const access = await requireAdmin();
  const { siteCode, permissions } = access;
  const db = getDatabase();
  const labScope = siteCode ? { siteCode } : {};
  const loanScope = siteCode ? { laboratorySiteCode: siteCode } : {};
  const [resources, loans, users, labs, recentLoans] = await Promise.all([
    permissions.has("recursos.leer") ? db.resource.count({ where: siteCode ? { existencias: { some: { laboratorySiteCode: siteCode } } } : {} }) : null,
    permissions.has("prestamos.leer") ? db.loan.count({ where: { ...loanScope, status: { in: ["REQUESTED", "APPROVED", "IN_PROGRESS", "PARTIALLY_RETURNED"] } } }) : null,
    permissions.has("usuarios.leer") ? db.user.count({ where: siteCode ? { usuario_roles: { some: { active: true, OR: [{ siteCode }, { laboratorySiteCode: siteCode }] } } } : {} }) : null,
    permissions.has("laboratorios.leer") ? db.laboratory.count({ where: { ...labScope, active: true } }) : null,
    permissions.has("prestamos.leer") ? db.loan.findMany({ where: loanScope, select: { id: true, status: true, requestedAt: true, laboratorios: { select: { name: true } } }, orderBy: { requestedAt: "desc" }, take: 5 }) : [],
  ]);
  return { ...access, counts: { resources, loans, users, labs }, recentLoans };
}
