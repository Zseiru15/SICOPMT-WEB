import "dotenv/config";
import assert from "node:assert/strict";
import { randomBytes } from "node:crypto";
import { getDatabase } from "../src/lib/database/client";

class VerificationRollback extends Error {}

async function main() {
  const db = getDatabase();
  const code = `V-${randomBytes(6).toString("hex")}`.toUpperCase();
  const documentNumber = `99${Date.now()}`;
  try {
    try {
      await db.$transaction(async (tx) => {
        const role = await tx.role.create({ data: { key: code, name: "Rol temporal de verificación" } });
        const user = await tx.user.create({
          data: { documentNumber, name: "Comprobación temporal", email: `${code.toLowerCase()}@example.invalid` },
        });
        await tx.userRole.create({ data: { userDocumentNumber: user.documentNumber, roleCode: role.code } });
        const loaded = await tx.user.findUniqueOrThrow({
          where: { documentCountry_documentType_documentNumber: { documentCountry: user.documentCountry, documentType: user.documentType, documentNumber: user.documentNumber } },
          include: { usuario_roles: { include: { roles: true } } },
        });
        assert.equal(loaded.usuario_roles[0].roles.key, code);
        assert.equal(loaded.passwordHash, null);
        throw new VerificationRollback();
      });
    } catch (error) {
      if (!(error instanceof VerificationRollback)) throw error;
    }
    assert.equal(await db.user.count({ where: { documentNumber } }), 0);
    console.log("Verificación correcta: escritura, lectura relacionada y rollback. No quedaron usuarios de prueba.");
  } finally { await db.$disconnect(); }
}

main().catch(() => {
  console.error("Falló la verificación de integración. Revisa conexión, migraciones.");
  process.exitCode = 1;
});
