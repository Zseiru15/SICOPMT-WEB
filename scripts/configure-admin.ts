import "dotenv/config";
import { randomBytes } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { emitKeypressEvents, type Key } from "node:readline";
import { getDatabase } from "../src/lib/database/client";
import { hashPassword, passwordMeetsPolicy } from "../src/lib/security/password";

class SetupError extends Error {}

async function readSecret(label: string): Promise<string> {
  if (!process.stdin.isTTY) throw new SetupError("Ejecuta este comando en una terminal interactiva.");
  emitKeypressEvents(process.stdin);
  const wasRaw = process.stdin.isRaw;
  process.stdin.setRawMode(true);process.stdin.resume();process.stdout.write(label);
  return new Promise((resolve, reject) => {
    let value = "";
    const finish = () => { process.stdin.off("keypress", onKey);process.stdin.setRawMode(wasRaw);process.stdin.pause();process.stdout.write("\n"); };
    function onKey(text: string, key: Key) {
      if (key.ctrl && key.name === "c") { finish();reject(new SetupError("Configuración cancelada.")); }
      else if (key.name === "return" || key.name === "enter") { finish();resolve(value); }
      else if (key.name === "backspace") { const chars = [...value];if (chars.length) { chars.pop();value = chars.join("");process.stdout.write("\b \b"); } }
      else if (!key.ctrl && !key.meta && text && !/[\x00-\x1f\x7f]/.test(text)) { if ((value + text).length <= 128) { value += text;process.stdout.write("*".repeat([...text].length)); } }
    }
    process.stdin.on("keypress", onKey);
  });
}

async function main() {
  const url = new URL(process.env.DATABASE_URL ?? "");
  if (!["localhost", "127.0.0.1"].includes(url.hostname) || url.pathname !== "/sicopmt_web") throw new SetupError("Este configurador corresponde únicamente a la base local sicopmt_web.");
  if (!process.env.AUTH_SECRET?.trim()) {
    const source = await readFile(".env", "utf8");
    const secret = randomBytes(32).toString("base64url");
    const line = "AUTH_SECRET=" + secret;
    const next = /^AUTH_SECRET=.*$/m.test(source) ? source.replace(/^AUTH_SECRET=.*$/m, () => line) : source + "\n" + line + "\n";
    await writeFile(".env", next, { encoding: "utf8", mode: 0o600 });
    process.env.AUTH_SECRET = secret;
  }
  const db = getDatabase();
  try {
    const owners = await db.user.findMany({ where: { fullAccess: true } });
    if (owners.length !== 1) throw new SetupError("Debe existir una única cuenta personal con acceso total.");
    const owner = owners[0];
    if (owner.passwordHash) throw new SetupError("La cuenta ya tiene contraseña. Este comando solo permite la activación inicial.");
    if (owner.profileStatus !== "COMPLETE") throw new SetupError("Completa el perfil antes de activar la cuenta.");
    console.log(`Activación inicial de SICOPMT WEB: ${owner.name}`);
    console.log("La contraseña debe tener al menos 8 caracteres, mayúscula, minúscula, número y símbolo. No se muestra ni se guarda en texto.");
    const password = await readSecret("Nueva contraseña: ");
    if (!passwordMeetsPolicy(password)) throw new SetupError("La contraseña no cumple los requisitos indicados.");
    if (password !== await readSecret("Repite la contraseña: ")) throw new SetupError("Las contraseñas no coinciden.");
    const passwordHash = await hashPassword(password);
    await db.$transaction(async tx => {
      await tx.$queryRaw`SELECT numero_documento FROM usuarios WHERE pais_documento=${owner.documentCountry} AND tipo_documento=${owner.documentType} AND numero_documento=${owner.documentNumber} FOR UPDATE`;
      const identity = { documentCountry: owner.documentCountry, documentType: owner.documentType, documentNumber: owner.documentNumber };
      const current = await tx.user.findUniqueOrThrow({ where: { documentCountry_documentType_documentNumber: identity } });
      if (current.passwordHash) throw new SetupError("La cuenta ya fue activada; no se modificó la contraseña.");
      await tx.user.update({ where: { documentCountry_documentType_documentNumber: identity }, data: { passwordHash, passwordChangedAt: new Date(), active: true } });
      await tx.session.updateMany({ where: { userCountry: owner.documentCountry, userDocumentType: owner.documentType, userDocumentNumber: owner.documentNumber, endedAt: null }, data: { endedAt: new Date(), revokedAt: new Date() } });
      await tx.auditEntry.create({ data: { action: "PASSWORD_INITIALIZED", entity: "usuarios", entityId: `${owner.documentCountry}:${owner.documentType}:${owner.documentNumber}`, referenceLabel: owner.name, detail: { channel: "LOCAL_CLI", systemProcess: true, previousSessionsRevoked: true } } });
      await tx.securityEvent.create({ data: { userCountry: owner.documentCountry, userDocumentType: owner.documentType, userDocumentNumber: owner.documentNumber, type: "PASSWORD_INITIALIZED", result: "SUCCESS", detail: { channel: "LOCAL_CLI" } } });
    });
    console.log("Cuenta activada. Puedes iniciar sesión en http://localhost:3000/login con tu documento y la contraseña que acabas de establecer.");
  } finally { await db.$disconnect(); }
}
main().catch(error => { console.error(error instanceof SetupError ? error.message : "No se completó la activación. No se muestran credenciales.");process.exitCode = 1; });
