import { getDatabase } from "@/lib/database/client";
import { digestToken } from "./login-service";
import { assignmentAvailable } from "./role-context";
import { SESSION_SECONDS, SESSION_WARNING_SECONDS } from "./session-policy";
/** El identificador y la prueba proceden del JWT validado; nunca del formulario del cliente. */
export async function extendLiveSession(id: number, proof: string): Promise<Date | null> {
 if (!Number.isSafeInteger(id) || id < 1 || !/^[A-Za-z0-9_-]{43}$/.test(proof)) return null;
 return getDatabase().$transaction(async tx => {
  await tx.$queryRaw`SELECT id FROM sesiones WHERE id=${id} FOR UPDATE`;
  const now = new Date();
  const session = await tx.session.findFirst({ where: { id, tokenHash: digestToken(proof), endedAt: null, revokedAt: null, expiresAt: { gt: now }, usuarios: { active: true } }, include: { usuarios: { include: { country: true, documentTypeCatalog: true } }, fromSessionContextSessionId: { where: { endedAt: null }, include: { assignmentIdRef: { include: { roles: true, sedes: true, laboratorios: true } } } } } });
  const context = session?.fromSessionContextSessionId[0];
  if (!session || !context || !assignmentAvailable(context.assignmentIdRef) || !session.usuarios.country.active || !session.usuarios.documentTypeCatalog.active) return null;
  // Adelantar el reloj del navegador o repetir la petición no extiende el acceso fuera de esta ventana.
  if (session.expiresAt.getTime()-now.getTime() > SESSION_WARNING_SECONDS*1000) return session.expiresAt;
  const expiresAt = new Date(now.getTime()+SESSION_SECONDS*1000);
  await tx.session.update({ where: { id }, data: { expiresAt, lastSeenAt: now } });
  await tx.auditEntry.create({ data: { userCountry: session.userCountry, userDocumentType: session.userDocumentType, userDocumentNumber: session.userDocumentNumber, sessionId: id, contextId: context.id, action: "AUTH_SESSION_EXTENDED", entity: "sesiones", entityId: String(id), referenceLabel: "Extensión de sesión solicitada por el usuario", before: { expiresAt: session.expiresAt.toISOString() }, after: { expiresAt: expiresAt.toISOString() } } });
  return expiresAt;
 });
}
