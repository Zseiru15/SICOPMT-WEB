import type { Prisma } from "@/generated/prisma/client";

export type LoginAssignment = Prisma.UserRoleGetPayload<{ include: { roles: true; sedes: true; laboratorios: true } }>;
export function assignmentAvailable(assignment: LoginAssignment): boolean {
  return assignment.active && assignment.roles.active && (!assignment.siteCode || Boolean(assignment.sedes?.active)) && (!assignment.laboratoryCode || Boolean(assignment.laboratorios?.active));
}
export function assignmentLandingPath(assignment: LoginAssignment): "/admin" | "/inicio" {
  const institutional = assignment.roles.key === "ADMIN_INSTITUCIONAL" && !assignment.siteCode && !assignment.laboratoryCode;
  const siteAdmin = assignment.roles.key === "ADMIN_SEDE" && Boolean(assignment.siteCode && assignment.sedes?.active && !assignment.laboratoryCode);
  return institutional || siteAdmin ? "/admin" : "/inicio";
}
export function assignmentScope(assignment: LoginAssignment): string {
  return assignment.laboratorios ? `${assignment.laboratorios.name} · ${assignment.laboratorySiteCode}` : assignment.sedes?.name ?? "General";
}
