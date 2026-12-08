import "server-only";
import { extendLiveSession } from "@/lib/security/extend-session";
import NextAuth from "next-auth";
import { assignmentLandingPath } from "@/lib/security/role-context";
import Credentials from "next-auth/providers/credentials";
import { authenticateUser, completeLogin, closeLoginSession, findLiveSession, SESSION_SECONDS } from "@/lib/security/login-service";

export const { handlers, auth, signIn, signOut, unstable_update: updateSession } = NextAuth({
  pages: { signIn: "/login", error: "/login" },
  session: { strategy: "jwt", maxAge: SESSION_SECONDS },
  providers: [Credentials({
    credentials: { challenge: {}, assignment: {}, documentCountry: {}, documentType: {}, documentNumber: {}, password: {} },
    async authorize(credentials, request) {
      const value = (name: keyof typeof credentials) => typeof credentials[name] === "string" ? credentials[name] as string : "";
      const challenge = value("challenge");
      if (challenge) {
        const selected = value("assignment");
        return completeLogin(challenge, selected ? Number(selected) : null, request.headers.get("user-agent"));
      }
      return authenticateUser({ documentCountry: value("documentCountry").trim().toUpperCase(), documentType: value("documentType").trim().toUpperCase(), documentNumber: value("documentNumber").trim(), password: value("password") }, request.headers.get("user-agent"));
    },
  })],
  callbacks: {
    async jwt({ token, user, trigger, session }) {
      if (user) { token.dbSessionId = user.dbSessionId; token.dbToken = user.dbToken; token.landingPath = user.landingPath; }
      if (typeof token.dbSessionId !== "number" || typeof token.dbToken !== "string") return null;
      if (trigger === "update" && session?.extendSession === true) {
        const extended = await extendLiveSession(token.dbSessionId, token.dbToken);
        if (!extended) return null;
      }
      const live = await findLiveSession(token.dbSessionId, token.dbToken);
      if (!live) return null;
      token.dbExpiresAt = live.expiresAt.toISOString();
      token.landingPath = assignmentLandingPath(live.fromSessionContextSessionId[0].assignmentIdRef);
      return token;
    },
    session({ session, token }) {
      // Session proof stays in Auth.js' encrypted HttpOnly JWT, never in the DTO.
      session.dbExpiresAt = typeof token.dbExpiresAt === "string" ? token.dbExpiresAt : "";

      session.serverNow = new Date().toISOString();
      session.dbSessionId = typeof token.dbSessionId === "number" ? token.dbSessionId : 0;
      session.landingPath = token.landingPath === "/admin" ? "/admin" : "/inicio";
      return { ...session, expires: session.dbExpiresAt };
    },
  },
  events: {
    async signOut(message) {
      if ("token" in message && typeof message.token?.dbSessionId === "number" && typeof message.token.dbToken === "string") await closeLoginSession(message.token.dbSessionId, message.token.dbToken);
    },
  },
});


