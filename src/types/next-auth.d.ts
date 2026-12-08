import "next-auth";
declare module "next-auth" {
  interface User { dbSessionId: number; dbToken: string; landingPath: "/admin" | "/inicio"; }
  interface Session { dbExpiresAt: string; serverNow: string; dbSessionId: number; landingPath: "/admin" | "/inicio"; }
}
