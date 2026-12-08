import { argon2id, hash, verify } from "argon2";

export function passwordMeetsPolicy(password: string): boolean {
  return [...password].length >= 8 && password.length <= 128 && /\p{Lu}/u.test(password) && /\p{Ll}/u.test(password) && /\p{N}/u.test(password) && /[^\p{L}\p{N}\s]/u.test(password);
}

export function hashPassword(password: string): Promise<string> {
  return hash(password, { type: argon2id, memoryCost: 19456, timeCost: 2, parallelism: 1, hashLength: 32 });
}

export async function verifyPassword(encoded: string, password: string): Promise<boolean> {
  if (!encoded.startsWith("$argon2id$")) return false;
  try { return await verify(encoded, password); } catch { return false; }
}
