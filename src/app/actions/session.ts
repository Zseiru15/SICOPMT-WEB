"use server";
import { updateSession } from "@/auth";
export async function extendSessionAction() {
 const renewal: Parameters<typeof updateSession>[0] & { extendSession: true } = { extendSession: true };
 const session = await updateSession(renewal);
 if (!session?.dbSessionId || !session.dbExpiresAt) return { status: "expired" as const };
 return { status: "ok" as const, sessionId: session.dbSessionId, expiresAt: session.dbExpiresAt, serverNow: new Date().toISOString() };
}

