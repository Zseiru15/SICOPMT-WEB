import "dotenv/config";
import { readFile } from "node:fs/promises";
import { getDatabase } from "../../src/lib/database/client";
import { permissionDefinitions } from "../../src/lib/security/permissions";

async function main() {
  const config: { name: string; documentNumber: string; email: string | null; phone?: string; grantAllRolesAndPermissions: boolean } = JSON.parse(await readFile(".local-import/legacy/administrator.json", "utf8"));
  if (!config.name || !/^\d{5,30}$/.test(config.documentNumber) || !config.grantAllRolesAndPermissions) throw new Error("Invalid administrator configuration");
  if (config.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(config.email)) throw new Error("Invalid email");
  if (!process.argv.includes("--apply")) { console.log("Cuenta personal preparada, sin contraseña ni verificación de correo inventadas."); return; }
  const url = new URL(process.env.DATABASE_URL ?? "");
  if (!["127.0.0.1", "localhost"].includes(url.hostname) || url.pathname !== "/sicopmt_web") throw new Error("Unexpected database");
  const db = getDatabase();
  try {
    const result = await db.$transaction(async tx => {
      for (const permission of permissionDefinitions) await tx.permission.upsert({ where: { code: permission.code }, update: {}, create: { ...permission } });
      let user = await tx.user.findUnique({ where: { documentCountry_documentType_documentNumber: { documentCountry: "CO", documentType: "CC", documentNumber: config.documentNumber } } });
      const existing = Boolean(user);
      if (!user) {
        const matches = await tx.user.findMany({ where: { name: { equals: config.name, mode: "insensitive" } } });
        if (matches.length) throw new Error("Existing identity requires manual reconciliation");
        user = await tx.user.create({ data: { phone: config.phone ?? null, name: config.name, documentNumber: config.documentNumber, email: config.email?.trim().toLowerCase() ?? null, profileStatus: config.email ? "COMPLETE" : "PENDING", active: false, fullAccess: true } });
      } else {
        if (user.name.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toUpperCase() !== config.name.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toUpperCase()) throw new Error("Identity conflict");
        if (!user.fullAccess) user = await tx.user.update({ where: { documentCountry_documentType_documentNumber: { documentCountry: user.documentCountry, documentType: user.documentType, documentNumber: user.documentNumber } }, data: { fullAccess: true } });
      }
      // Idempotent: also covers a role that was added while the account was being configured.
      await tx.$executeRaw`SELECT sincronizar_roles_acceso_total(${user.documentCountry}::text,${user.documentType}::text,${user.documentNumber}::text)`;
      if (!existing) {
        const operation = await tx.systemOperation.create({ data: { description: "Configuración de cuenta personal administradora" } });
        await tx.auditEntry.create({ data: { action: "PERSONAL_ADMIN_BOOTSTRAP", entity: "usuarios", entityId: `${user.documentCountry}:${user.documentType}:${user.documentNumber}`, referenceLabel: user.name, operationId: operation.id, detail: { systemProcess: true, authorizedByUser: true, allCurrentAndFutureRoles: true, allCurrentAndFuturePermissions: true, loginDisabledUntilPasswordSet: true, emailVerified: false } } });
      }
      const roles = await tx.userRole.count({ where: { userCountry: user.documentCountry, userDocumentType: user.documentType, userDocumentNumber: user.documentNumber, active: true } });
      const permissions = await tx.permission.count({ where: { active: true } });
      return { personalAdministratorConfigured: true, roles, permissions, active: user.active, passwordSet: Boolean(user.passwordHash), emailVerified: Boolean(user.emailVerifiedAt) };
    }, { isolationLevel: "Serializable", timeout: 30000 });
    console.log(JSON.stringify(result));
  } finally { await db.$disconnect(); }
}
main().catch(() => { console.error("No se completó la configuración administrativa. Revisar posibles conflictos de identidad o de esquema localmente; no se muestran datos personales ni credenciales."); process.exitCode = 1; });
