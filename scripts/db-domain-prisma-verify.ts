import "dotenv/config";
import assert from "node:assert/strict";
import { getDatabase } from "../src/lib/database/client";
async function main() {
const db = getDatabase();
try {
  const resource = await db.resource.findUniqueOrThrow({ where: { code: "TEST-EQ" }, include: { imagenes_recursos: { include: { imagenes: true } } } });
  assert.equal(resource.imagenes_recursos.length, 2);
  const user = await db.user.findUniqueOrThrow({ where: { documentCountry_documentType_documentNumber: { documentCountry: "VE", documentType: "PAS", documentNumber: "9876543210" } } });
  assert.equal(user.documentCountry, "VE");
  class Rollback extends Error {}
  try {
    await db.$transaction(async tx => {
      const photo = await tx.image.create({ data: { content: new Uint8Array([1, 2, 3]), mimeType: "image/png", originalName: "prueba.png", uploadedByCountry: "CO", uploadedByDocumentType: "CC", uploadedByDocumentNumber: "9876543210" } });
      assert.equal(photo.sizeBytes, 3);
      assert.deepEqual([...photo.content], [1, 2, 3]);
      throw new Rollback();
    });
  } catch (e) { if (!(e instanceof Rollback)) throw e; }
  console.log("Prisma: documento compuesto, multiples imagenes y bytea con tamaño calculado correctos.");
} finally { await db.$disconnect(); }
}
main().catch(() => { console.error("Falló la verificación Prisma de documentos e imágenes."); process.exitCode=1; });
