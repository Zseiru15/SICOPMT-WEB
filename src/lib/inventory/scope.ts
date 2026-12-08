import type { LoginAssignment } from "@/lib/security/role-context";
export function inventoryScope(assignment: LoginAssignment) {
 const global = assignment.roles.key === "ADMIN_INSTITUCIONAL" && !assignment.siteCode && !assignment.laboratoryCode;
 const site = assignment.laboratorySiteCode ?? assignment.siteCode;
 if (!global && !site) return null;
 return { global, site, laboratory: assignment.laboratoryCode };
}
export function laboratoryAllowed(scope: NonNullable<ReturnType<typeof inventoryScope>>, site: string, laboratory: string) {
 return scope.global || (scope.site === site && (!scope.laboratory || scope.laboratory === laboratory));
}
