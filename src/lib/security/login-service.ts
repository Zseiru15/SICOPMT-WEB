import "server-only";
import { createHash, createHmac, randomBytes } from "node:crypto";
import { getDatabase } from "@/lib/database/client";
import type { Prisma } from "@/generated/prisma/client";
import { assignmentAvailable, assignmentLandingPath, assignmentScope } from "./role-context";
import { hashPassword, verifyPassword } from "./password";

import { SESSION_SECONDS } from "./session-policy";
export { SESSION_SECONDS } from "./session-policy";
let dummyHash: Promise<string> | undefined;
const getDummyHash = () => dummyHash ??= hashPassword(randomBytes(32).toString("hex"));
export type LoginIdentity = { documentCountry: string; documentType: string; documentNumber: string; password: string };
export const digestToken = (token: string) => createHash("sha256").update(token).digest("hex");

export async function beginLogin(input: LoginIdentity) {
  const { documentCountry, documentType, documentNumber, password } = input;
  if (!/^[A-Z]{2}$/.test(documentCountry) || !/^[A-Z][A-Z0-9_-]{0,19}$/.test(documentType) || !/^[A-Za-z0-9][A-Za-z0-9 ./-]{0,29}$/.test(documentNumber) || !password || password.length > 128) return null;
  const secret = process.env.AUTH_SECRET;
  if (!secret) throw new Error("Authentication is not configured");
  // Persistent limit, coordinated between concurrent requests and server instances.
  const attemptKey = createHmac("sha256", secret).update(JSON.stringify([documentCountry, documentType, documentNumber])).digest("hex");
  const db = getDatabase();
  return db.$transaction(async tx => {
    await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${attemptKey}))`;
    const failures = await tx.auditEntry.count({ where: { action: "AUTH_LOGIN_FAILED", entityId: attemptKey, createdAt: { gt: new Date(Date.now() - 15 * 60_000) } } });
    if (failures >= 10) return null;
    await tx.$queryRaw`SELECT numero_documento FROM usuarios WHERE pais_documento=${documentCountry} AND tipo_documento=${documentType} AND numero_documento=${documentNumber} FOR UPDATE`;
    const user = await tx.user.findUnique({
      where: { documentCountry_documentType_documentNumber: { documentCountry, documentType, documentNumber } },
      include: { country: true, documentTypeCatalog: true },
    });
    const validPassword = await verifyPassword(user?.passwordHash ?? await getDummyHash(), password);
    const eligible = user && validPassword && user.active && user.country.active && user.documentTypeCatalog.active
      ? await availableAssignments(tx, { userCountry: documentCountry, userDocumentType: documentType, userDocumentNumber: documentNumber })
      : [];
    if (!user || !eligible.length) {
      await tx.auditEntry.create({ data: { action: "AUTH_LOGIN_FAILED", entity: "acceso", entityId: attemptKey, result: "DENIED", detail: { reason: "credentials_or_access_unavailable" } } });
      return null;
    }
    const challengeToken = randomBytes(32).toString("base64url");
    const expiresAt = new Date(Date.now() + 5 * 60_000);
    const challenge = await tx.loginChallenge.create({ data: { tokenHash: digestToken(challengeToken), userCountry: documentCountry, userDocumentType: documentType, userDocumentNumber: documentNumber, passwordChangedAt: user.passwordChangedAt, expiresAt } });
    await tx.auditEntry.create({ data: { userCountry: documentCountry, userDocumentType: documentType, userDocumentNumber: documentNumber, action: "AUTH_CREDENTIALS_VERIFIED", entity: "accesos_pendientes", entityId: String(challenge.id), referenceLabel: "Identidad validada; selección de rol pendiente" } });
    return { challengeToken, expiresAt, roles: eligible.map(a => ({ id: a.id, name: a.roles.name, scope: assignmentScope(a) })) };
  }, { timeout: 15_000 });
}

async function availableAssignments(tx: Prisma.TransactionClient, identity: { userCountry: string; userDocumentType: string; userDocumentNumber: string }) {
  const assignments = await tx.userRole.findMany({ where: { ...identity, active: true, roles: { active: true } }, include: { roles: true, sedes: true, laboratorios: true }, orderBy: { id: "asc" } });
  return assignments.filter(assignmentAvailable);
}

/** Public identifier lookup requested by the login UI; never returns profile or password data. */
export async function lookupRolesForIdentity(identity: Omit<LoginIdentity, "password">) {
  const { documentCountry, documentType, documentNumber } = identity;
  if (!/^[A-Z]{2}$/.test(documentCountry) || !/^[A-Z][A-Z0-9_-]{0,19}$/.test(documentType) || !/^[A-Za-z0-9][A-Za-z0-9 ./-]{0,29}$/.test(documentNumber)) return { status: "missing" as const, roles: [] };
  const db = getDatabase();
  const user = await db.user.findUnique({ where: { documentCountry_documentType_documentNumber: identity }, select: { active: true, country: { select: { active: true } }, documentTypeCatalog: { select: { active: true } } } });
  if (!user) return { status: "missing" as const, roles: [] };
  if (!user.active || !user.country.active || !user.documentTypeCatalog.active) return { status: "unavailable" as const, roles: [] };
  const assignments = await availableAssignments(db, { userCountry: documentCountry, userDocumentType: documentType, userDocumentNumber: documentNumber });
  return { status: assignments.length ? "found" as const : "unavailable" as const, roles: assignments.map(a => ({ id: a.id, name: a.roles.name, scope: assignmentScope(a) })) };
}

export async function cancelLoginChallenge(token: string) {
  if (!/^[A-Za-z0-9_-]{43}$/.test(token)) return;
  await getDatabase().loginChallenge.updateMany({ where: { tokenHash: digestToken(token), consumedAt: null, cancelledAt: null }, data: { cancelledAt: new Date() } });
}

export async function completeLogin(token: string, assignmentId: number | null, userAgent: string | null = null) {
  if (!/^[A-Za-z0-9_-]{43}$/.test(token) || (assignmentId !== null && (!Number.isSafeInteger(assignmentId) || assignmentId < 1))) return null;
  return getDatabase().$transaction(async tx => {
    await tx.$queryRaw`SELECT id FROM accesos_pendientes WHERE token_hash=${digestToken(token)} FOR UPDATE`;
    const challenge = await tx.loginChallenge.findUnique({ where: { tokenHash: digestToken(token) } });
    if (!challenge || challenge.consumedAt || challenge.cancelledAt || challenge.expiresAt <= new Date()) return null;
    const identity = { userCountry: challenge.userCountry, userDocumentType: challenge.userDocumentType, userDocumentNumber: challenge.userDocumentNumber };
    await tx.$queryRaw`SELECT numero_documento FROM usuarios WHERE pais_documento=${identity.userCountry} AND tipo_documento=${identity.userDocumentType} AND numero_documento=${identity.userDocumentNumber} FOR UPDATE`;
    const user = await tx.user.findUnique({ where: { documentCountry_documentType_documentNumber: { documentCountry: identity.userCountry, documentType: identity.userDocumentType, documentNumber: identity.userDocumentNumber } }, include: { country: true, documentTypeCatalog: true } });
    if (!user?.active || !user.country.active || !user.documentTypeCatalog.active || (user.passwordChangedAt?.getTime() ?? null) !== (challenge.passwordChangedAt?.getTime() ?? null)) return null;
    const assignments = await availableAssignments(tx, identity);
    const assignment = assignmentId === null ? (assignments.length === 1 ? assignments[0] : undefined) : assignments.find(a => a.id === assignmentId);
    if (!assignment) return null;
    await tx.loginChallenge.update({ where: { id: challenge.id }, data: { consumedAt: new Date() } });
    const dbToken = randomBytes(32).toString("base64url");
    const session = await tx.session.create({ data: { ...identity, tokenHash: digestToken(dbToken), expiresAt: new Date(Date.now() + SESSION_SECONDS * 1000), userAgent: userAgent?.slice(0, 500) ?? null } });
    const context = await tx.sessionContext.create({ data: { sessionId: session.id, assignmentId: assignment.id } });
    await tx.auditEntry.create({ data: { ...identity, action: "AUTH_LOGIN", entity: "sesiones", entityId: String(session.id), referenceLabel: "Inicio de sesión", sessionId: session.id, contextId: context.id, detail: { role: assignment.roleCode, assignmentId: assignment.id, challengeId: challenge.id } } });
    await tx.securityEvent.create({ data: { ...identity, type: "LOGIN", result: "SUCCESS", sessionId: session.id } });
    return { id: `${identity.userCountry}:${identity.userDocumentType}:${identity.userDocumentNumber}`, name: user.name, dbSessionId: session.id, dbToken, landingPath: assignmentLandingPath(assignment) };
  }, { timeout: 15_000 });
}

/** Single-role API login: multiple assignments always require explicit selection. */
export async function authenticateUser(input: LoginIdentity, userAgent: string | null = null) {
  const prepared = await beginLogin(input);
  if (!prepared || prepared.roles.length !== 1) return null;
  return completeLogin(prepared.challengeToken, prepared.roles[0].id, userAgent);
}

export async function findLiveSession(id: number, token: string) {
  if (!Number.isSafeInteger(id) || id < 1 || !/^[A-Za-z0-9_-]{43}$/.test(token)) return null;
  const session = await getDatabase().session.findFirst({
    where: { id, tokenHash: digestToken(token), endedAt: null, revokedAt: null, expiresAt: { gt: new Date() }, usuarios: { active: true } },
    include: { usuarios: { select: { name: true } }, fromSessionContextSessionId: { where: { endedAt: null }, include: { assignmentIdRef: { include: { roles: true, sedes: true, laboratorios: true } } } } },
  });
  const assignment = session?.fromSessionContextSessionId[0]?.assignmentIdRef;
  return assignment && assignmentAvailable(assignment) ? session : null;
}

export async function closeLoginSession(id: number, token: string) {
  const db = getDatabase();
  await db.$transaction(async tx => {
    const session = await tx.session.findFirst({ where: { id, tokenHash: digestToken(token), endedAt: null, revokedAt: null } });
    if (!session) return;
    const context = await tx.sessionContext.findFirst({ where: { sessionId: id, endedAt: null } });
    await tx.auditEntry.create({ data: { userCountry: session.userCountry, userDocumentType: session.userDocumentType, userDocumentNumber: session.userDocumentNumber, action: "AUTH_LOGOUT", entity: "sesiones", entityId: String(id), referenceLabel: "Cierre de sesión", sessionId: id, contextId: context?.id } });
    // Database trigger closes the open role context and writes SESSION_CLOSED.
    await tx.session.update({ where: { id }, data: { endedAt: new Date() } });
  });
}
