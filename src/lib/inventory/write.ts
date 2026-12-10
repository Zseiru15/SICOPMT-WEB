import type {Prisma} from "@/generated/prisma/client";
import { createHash } from "node:crypto";
import { getDatabase } from "@/lib/database/client";
import { inventoryActor } from "./access";
import { InventoryInputError, fail, text, date } from "./validation";
export { InventoryInputError };
import { laboratoryAllowed } from "./scope";

export type InventoryWriteState = { ok: boolean; message: string; resourceCode?: string; operationId?: number };
export type InventoryWriteInput = Record<string,string>;
/** Session/context identifiers are supplied by the authenticated server action, never by form fields. */
async function saveInventory(mode: "create" | "entry", actor: { sessionId: number; contextId: number }, input: InventoryWriteInput, transaction?:Prisma.TransactionClient, batchAccess?:Awaited<ReturnType<typeof inventoryActor>>) {
 const requestId = text(input,"requestId",36,true);
 if (!/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(requestId)) fail("Actualiza el formulario e intenta de nuevo.");
 const code = text(input,"code",60,true);
 if (!/^[A-Za-z0-9][A-Za-z0-9._-]*$/.test(code)) fail("El código admite letras, números, puntos, guiones y guiones bajos.");
 const site = text(input,"site",30,true), laboratory = text(input,"laboratory",40,true);
 const quantity = text(input,"quantity",15,true);
 if (!/^\d{1,11}(?:\.\d{1,3})?$/.test(quantity) || Number(quantity)<=0) fail("La cantidad debe ser positiva, con máximo tres decimales.");
 const reason = text(input,"reason",2000,true);
 const lotMode = text(input,"lotMode",10,true);
 if (!["none","new","existing"].includes(lotMode)) fail("Selecciona cómo registrar el lote.");
 const existingLot = text(input,"lotCode",100);
 const manufacturerCode = text(input,"manufacturerCode",120);
 const manufacturedAt = date(input,"manufacturedAt"), expiresAt = date(input,"expiresAt"), acquiredAt = date(input,"acquiredAt");
 if (manufacturedAt && expiresAt && expiresAt<manufacturedAt) fail("El vencimiento no puede ser anterior a la fabricación.");
 if (lotMode!=="new" && (manufacturerCode || manufacturedAt || expiresAt)) fail("Las fechas y el código de fabricante requieren un lote nuevo.");
 const serials = text(input,"serials",12500).split(/\r?\n/).map(value=>value.trim()).filter(Boolean);
 if (serials.some(value=>value.length>120) || new Set(serials).size!==serials.length) fail("Las series deben ser únicas y no superar 120 caracteres.");
 const normalized: InventoryWriteInput = { ...input, requestId, code, site, laboratory, quantity, reason };
 const digest = createHash("sha256").update(JSON.stringify(Object.keys(normalized).sort().map(key=>[key,normalized[key]]))).digest("hex");
 const key = `inventory:${actor.sessionId}:${requestId}`;
 const db = getDatabase();
 const execute=async (tx:Prisma.TransactionClient) => {
  // Serialize duplicate submissions and keep the session open until the operation completes.
  if(!batchAccess)await tx.$queryRaw`SELECT pg_advisory_xact_lock(hashtextextended(${key},0))::text`;
  const {session,context,scope,permissions} = batchAccess ?? await inventoryActor(tx,actor,["recursos.leer","existencias.actualizar.ajustar",...(mode==="create" ? ["recursos.crear"] : [])]);
  if (!laboratoryAllowed(scope,site,laboratory)) fail("El laboratorio de destino está fuera de tu alcance.");
  const previous = batchAccess ? null : await tx.auditEntry.findFirst({ where: { sessionId: session.id, action: { in: ["RESOURCE_CREATED","STOCK_ENTRY"] }, detail: { path: ["requestKey"], equals: key } } });
  if (previous) {
   if ((previous.detail as { digest?: string }).digest!==digest || previous.action!==(mode==="create" ? "RESOURCE_CREATED" : "STOCK_ENTRY")) fail("Este formulario ya fue utilizado. Abre uno nuevo para registrar otra operación.");
   return { resourceCode: code, operationId: previous.operationId!, repeated: true };
  }
  const lab = await tx.laboratory.findFirst({ where: { siteCode: site, code: laboratory, active: true, sedes: { active: true } } });
  if (!lab) fail("Selecciona un laboratorio y una sede activos.");
  let resource;
  if (mode==="create") {
   const categoryCode = text(input,"category",40,true), subcategoryCode = text(input,"subcategory",40);
   const category = await tx.resourceCategory.findFirst({ where: { code: categoryCode, active: true } });
   if (!category) fail("Selecciona una categoría activa.");
   if (subcategoryCode && !await tx.resourceSubcategory.findFirst({ where: { code: subcategoryCode, categoryCode, active: true } })) fail("La subcategoría no corresponde a la categoría elegida.");
   const tracking = text(input,"tracking",12,true);
   if (tracking!=="INDIVIDUAL" && tracking!=="QUANTITY") fail("Selecciona el tipo de seguimiento.");
   if (category.kind==="CONSUMIBLE" && (tracking!=="QUANTITY" || input.returnable!=="no")) fail("Los consumibles se registran por cantidad y sin devolución ordinaria.");
   if (!["yes","no"].includes(input.returnable)) fail("Indica si el recurso requiere devolución.");
   const minimumStock = text(input,"minimumStock",15);
   if (minimumStock && !/^\d{1,11}(?:\.\d{1,3})?$/.test(minimumStock)) fail("Revisa la existencia mínima.");
   resource = await tx.resource.create({ data: { code, name: text(input,"name",180,true), categoryCode, subcategoryCode: subcategoryCode || null, tracking, returnable: input.returnable==="yes", unit: text(input,"unit",30,true), brand: text(input,"brand",100)||null, model: text(input,"model",100)||null, description: text(input,"description",4000)||null, minimumStock: minimumStock || null, acquiredAt } });
  } else {
   await tx.$queryRaw`SELECT codigo FROM recursos WHERE codigo=${code} FOR UPDATE`;
   resource = await tx.resource.findFirst({ where: { code, active: true, ...(scope.global ? {} : { existencias: { some: { laboratorySiteCode: scope.site!, ...(scope.laboratory ? { laboratoryCode: scope.laboratory } : {}) } } }) } });
   if (!resource) fail("El recurso no está activo o no pertenece a tu alcance.");
  }
  await tx.$queryRaw`SELECT codigo FROM recursos WHERE codigo=${code} FOR UPDATE`;
  const individual = resource.tracking==="INDIVIDUAL";
  if (individual && (!Number.isInteger(Number(quantity)) || Number(quantity)>100)) fail("Ingresa entre 1 y 100 unidades individuales por operación.");
  if (individual && serials.length && serials.length!==Number(quantity)) fail("Escribe una serie por cada unidad, o deja todas las series vacías.");
  if (!individual && serials.length) fail("Las series por unidad solo aplican al seguimiento individual.");
  let lotCode: string | null = null;
  if (lotMode==="new") {
   if (!permissions.has("lotes.crear")) fail("Tu rol no tiene permiso para crear lotes.");
   const lot = await tx.resourceLot.create({ data: { resourceCode: code, manufacturedAt, expiresAt, manufacturerCode: manufacturerCode||null, notes: reason } });
   lotCode = lot.code;
  } else if (lotMode==="existing") {
   if (!permissions.has("lotes.leer")) fail("Tu rol no tiene permiso para consultar lotes.");
   const lot = await tx.resourceLot.findFirst({ where: { code: existingLot, resourceCode: code } });
   if (!lot) fail("El lote indicado no pertenece a este recurso.");
   lotCode = lot.code;
  }
  const operation = await tx.systemOperation.create({ data: { description: mode==="create" ? "Registro de recurso con ingreso inicial" : "Ingreso de existencias" } });
  const stocks: number[] = [], units: string[] = [];
  for (let index=0;index<(individual ? Number(quantity) : 1);index++) {
   const unit = individual ? await tx.resourceUnit.create({ data: { resourceCode: code, lotCode, serialNumber: serials[index]||null, acquiredAt } }) : null;
   if (unit) units.push(unit.code);
   let stock = !unit ? await tx.stock.findFirst({ where: { resourceCode: code, laboratorySiteCode: site, laboratoryCode: laboratory, lotCode, unitCode: null } }) : null;
   if (!stock) stock = await tx.stock.create({ data: { resourceCode: code, laboratorySiteCode: site, laboratoryCode: laboratory, lotCode, unitCode: unit?.code??null } });
   await tx.inventoryMovement.create({ data: { type: "ENTRY", quantity: individual ? "1" : quantity, availableDelta: individual ? "1" : quantity, reason, operationId: operation.id, idempotencyKey: `${key}:${index}`, stockId: stock.id, actorCountry: session.userCountry, actorDocumentType: session.userDocumentType, actorDocumentNumber: session.userDocumentNumber, contextId: context.id } });
   stocks.push(stock.id);
  }
  await tx.auditEntry.create({ data: { action: mode==="create" ? "RESOURCE_CREATED" : "STOCK_ENTRY", entity: "recursos", entityId: code, referenceLabel: `${code} — ${resource.name}`.slice(0,250), userCountry: session.userCountry, userDocumentType: session.userDocumentType, userDocumentNumber: session.userDocumentNumber, sessionId: session.id, contextId: context.id, operationId: operation.id, detail: { requestKey: key, digest, quantity, site, laboratory, lotCode, stocks, units, reason, acquiredAt: acquiredAt?.toISOString()??null }, after: { code, name: resource.name, tracking: resource.tracking, returnable: resource.returnable, categoryCode: resource.categoryCode, subcategoryCode: resource.subcategoryCode, unit: resource.unit, brand: resource.brand, model: resource.model, description: resource.description, minimumStock: resource.minimumStock?.toString()??null } } });
  return { resourceCode: code, operationId: operation.id, repeated: false };
 };
 return transaction?execute(transaction):db.$transaction(execute,{timeout:20000});
}

export function writeInventory(mode:"create"|"entry",actor:{sessionId:number;contextId:number},input:InventoryWriteInput,transaction?:Prisma.TransactionClient){return saveInventory(mode,actor,input,transaction);}
/** Only used within the locked, all-or-nothing import transaction. No client-supplied access. */
export async function inventoryBatchWriter(tx:Prisma.TransactionClient,actor:{sessionId:number;contextId:number}){
 const access=await inventoryActor(tx,actor,["recursos.leer","recursos.crear","existencias.actualizar.ajustar"]);
 return (input:InventoryWriteInput)=>saveInventory("create",actor,input,tx,access);
}
