import "dotenv/config";
import assert from "node:assert/strict";
import { getDatabase } from "../src/lib/database/client";
async function main() {
const url = new URL(process.env.DATABASE_URL ?? "");
assert.equal(url.pathname,"/sicopmt_auth_test"); assert.notEqual(url.port || "5432","5432");
const db = getDatabase();
try {
 const category = await db.resourceCategory.create({ data: { kind: "EQUIPO", name: "Equipos de prueba" } });
 await db.resource.createMany({ data: Array.from({ length: 21 },(_,i) => ({ code: `PRUEBA-${String(i+1).padStart(3,"0")}`, name: `Recurso de prueba ${String(i+1).padStart(2,"0")}`, categoryCode: category.code, tracking: "QUANTITY" as const, returnable: true, unit: "unidad", active: i !== 20, description: "Descripción de prueba para consulta de solo lectura.", brand: "Marca de prueba" })) });
 const role = await db.role.findUniqueOrThrow({ where: { key: "ADMIN_INSTITUCIONAL" } });
 await db.rolePermission.create({ data: { roleCode: role.code, permissionCode: "existencias.leer" } });
 console.log("Inventario ficticio: 21 recursos para filtros y paginación.");
} finally { await db.$disconnect(); }

}
main().catch(error => { console.error(error); process.exitCode = 1; });

