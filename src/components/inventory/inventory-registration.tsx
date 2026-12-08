import "server-only";
import { randomUUID } from "node:crypto";
import { requireSession } from "@/lib/security/admin-session";
import { getDatabase } from "@/lib/db";
import { inventoryScope } from "@/lib/inventory/scope";
import { InventoryWriteControls } from "./inventory-write-controls";
export async function InventoryRegistration() {
 const { assignment, permissions } = await requireSession();
 const scope = inventoryScope(assignment);
 if (!scope || !permissions.has("recursos.leer") || !permissions.has("existencias.actualizar.ajustar")) return null;
 const db = getDatabase();
 const [laboratories,categories,subcategories,resources] = await Promise.all([
  db.laboratory.findMany({ where: { active: true, sedes: { active: true }, ...(!scope.global ? { siteCode: scope.site!, ...(scope.laboratory ? { code: scope.laboratory } : {}) } : {}) }, select: { siteCode: true, code: true, name: true, sedes: { select: { name: true } } }, orderBy: [{ siteCode: "asc" },{ name: "asc" }] }),
  db.resourceCategory.findMany({ where: { active: true }, select: { code: true, name: true, kind: true }, orderBy: { name: "asc" } }),
  db.resourceSubcategory.findMany({ where: { active: true, categorias_recursos: { active: true } }, select: { code: true, name: true, categoryCode: true }, orderBy: { name: "asc" } }),
  db.resource.findMany({ where: { active: true, ...(scope.global ? {} : { existencias: { some: { laboratorySiteCode: scope.site!, ...(scope.laboratory ? { laboratoryCode: scope.laboratory } : {}) } } }) }, select: { code: true, name: true, tracking: true }, orderBy: { name: "asc" }, take: 500 }),
 ]);
 return <InventoryWriteControls canCreate={permissions.has("recursos.crear")} canCreateLot={permissions.has("lotes.crear")} canReadLot={permissions.has("lotes.leer")} categories={categories} subcategories={subcategories} laboratories={laboratories.map(lab=>({ site: lab.siteCode, code: lab.code, name: lab.name, siteName: lab.sedes.name }))} resources={resources} createRequest={randomUUID()} entryRequest={randomUUID()} />;
}
