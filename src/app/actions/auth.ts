"use server";
import { AuthError } from "next-auth";
import { cookies } from "next/headers";
import { signIn, signOut } from "@/auth";
import { beginLogin, cancelLoginChallenge, lookupRolesForIdentity } from "@/lib/security/login-service";
import type { LoginRoleLookup, LoginState } from "@/lib/security/login-types";

const failed: LoginState = { message: "No pudimos iniciar sesión. Revisa tus datos o vuelve a intentarlo más tarde." };
export async function lookupLoginRoles(country: string, type: string, number: string): Promise<LoginRoleLookup> {
  if (typeof country !== "string" || typeof type !== "string" || typeof number !== "string" || number.length > 30) return { status: "missing", roles: [] };
  try { return await lookupRolesForIdentity({ documentCountry: country.trim().toUpperCase(), documentType: type.trim().toUpperCase(), documentNumber: number.trim() }); }
  catch { return { status: "error", roles: [] }; }
}
export async function loginAction(_state: LoginState, formData: FormData): Promise<LoginState> {
  const value = (key: string) => typeof formData.get(key) === "string" ? formData.get(key) as string : "";
  const jar = await cookies();const oldToken = jar.get("sicopmt.login")?.value;
  if (oldToken) await cancelLoginChallenge(oldToken);
  jar.delete("sicopmt.login");
  try {
    const prepared = await beginLogin({ documentCountry: value("documentCountry").trim().toUpperCase(), documentType: value("documentType").trim().toUpperCase(), documentNumber: value("documentNumber").trim(), password: value("password") });
    if (!prepared) return failed;
    const submitted = value("assignmentId");
    const selected = submitted ? prepared.roles.find(role => role.id === Number(submitted)) : prepared.roles.length === 1 ? prepared.roles[0] : undefined;
    if (!selected) {
      await cancelLoginChallenge(prepared.challengeToken);
      return { message: "Selecciona uno de los roles disponibles para esta cuenta." };
    }
    await signIn("credentials", { challenge: prepared.challengeToken, assignment: String(selected.id), redirectTo: "/inicio" });
    return failed;
  } catch (error) {
    if (error instanceof AuthError) return failed;
    throw error;
  }
}
export async function logoutAction() {
  const jar = await cookies();const token = jar.get("sicopmt.login")?.value;
  if (token) await cancelLoginChallenge(token);
  jar.delete("sicopmt.login");
  await signOut({ redirectTo: "/login" });
}
