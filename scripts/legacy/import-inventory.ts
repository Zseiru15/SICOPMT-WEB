import "dotenv/config";
import assert from "node:assert/strict";
import { randomBytes, createHash } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { getDatabase } from "../../src/lib/database/client";
import type { Prisma } from "../../src/generated/prisma/client";
type Equipment = { id: number; nombre: string; codigo_interno: string; marca: string | null; modelo: string | null; numero_serie: string | null; codigo_barras: string | null; rfid_uid: string | null; fecha_adquisicion: string | null; estado: string; activo: boolean | number; categoria_id: number; umbral_mantenimiento_horas: number | null; [key: string]: unknown };
type Consumable = { id: number; nombre: string; descripcion: string | null; categoria: string | null; cantidad_total: number; cantidad_disponible: number; cantidad_prestada: number; cantidad_baja: number; unidad: string; activo: boolean | number; [key: string]: unknown };
type Payload = { sourceName: string; sourceSha256: string; equipos: Equipment[]; consumibles: Consumable[]; categorias: { id: number; nombre: string }[] };
const ENTITY = "inventario_pruebas_legacy";
const ACTION = "LEGACY_TEST_INVENTORY_IMPORT";
const clean = (value: unknown) => String(value ?? "").trim().normalize("NFC");
async function main() {
 const url = new URL(process.env.DATABASE_URL ?? "");
 if (!["127.0.0.1","localhost"].includes(url.hostname) || url.pathname !== "/sicopmt_web") throw new Error("La importación solo admite la base local sicopmt_web");
 const payload: Payload = JSON.parse(await readFile(".local-import/legacy/inventory-payload.json","utf8"));
 assert.equal(payload.equipos.length,143); assert.equal(payload.consumibles.length,112);
 const source = await readFile("../SICOPMT/SICOPMT_try2.0/SICOPMT.db");
 assert.equal(createHash("sha256").update(source).digest("hex"),payload.sourceSha256,"La fuente cambió; repetir la extracción de solo lectura");
 const db = getDatabase(); const commit = process.argv.includes("--apply");
 const serials = new Map<string,number>();
 for (const row of payload.equipos) if(clean(row.numero_serie)) { const key=clean(row.numero_serie).toUpperCase();serials.set(key,(serials.get(key) ?? 0)+1); }
 const administrator: { documentNumber: string } = JSON.parse(await readFile(".local-import/legacy/administrator.json", "utf8"));
 assert.match(administrator.documentNumber, /^\d{5,30}$/, "Configurar la identidad administradora local antes de importar");
 const owner = { userCountry: "CO", userDocumentType: "CC", userDocumentNumber: administrator.documentNumber };
 try {
  const result = await db.$transaction(async tx => {
   await tx.$queryRaw`SELECT pg_advisory_xact_lock(7362109)::text`;
   const previous = await tx.legacyReference.count({ where: { entity: ENTITY } });
   if(previous) {
    assert.equal(previous,255,"Importación incompleta: revisar antes de continuar");
    const audit=await tx.auditEntry.findFirstOrThrow({ where: { action: ACTION }, orderBy: { id: "asc" } });
    assert.equal((audit.detail as { sourceSha256?: string })?.sourceSha256,payload.sourceSha256,"El origen de una importación existente no coincide");
    return { imported: 0, preserved: previous };
   }
   const lab = await tx.laboratory.findUniqueOrThrow({ where: { siteCode_code: { siteCode: "YOPAL", code: "LAB_ELECTRONICA" } } });
   const assignment = await tx.userRole.findFirstOrThrow({ where: { userCountry: owner.userCountry, userDocumentType: owner.userDocumentType, userDocumentNumber: owner.userDocumentNumber, active: true, siteCode: null, laboratoryCode: null, roles: { key: "ADMIN_INSTITUCIONAL", active: true }, usuarios: { active: true } } });
   const session = await tx.session.create({ data: { ...owner, tokenHash: createHash("sha256").update(randomBytes(32)).digest("hex"), expiresAt: new Date(Date.now()+3600000), userAgent: "Proceso técnico autorizado: migración de inventario para pruebas; no es un inicio interactivo" } });
   const context = await tx.sessionContext.create({ data: { sessionId: session.id, assignmentId: assignment.id } });
   const operation = await tx.systemOperation.create({ data: { description: "Importación identificada de inventario anterior para pruebas" } });
   const categories = new Map<string,string>();
   for(const [kind,name] of [["EQUIPO","Equipos"],["CONSUMIBLE","Consumibles"]] as const) {
    const category=await tx.resourceCategory.upsert({ where: { kind }, update: {}, create: { kind,name } }); categories.set(kind,category.code);
   }
   const subcategories=new Map<string,string>();
   const subcategory = async (categoryCode: string, name: string) => {
    const key=`${categoryCode}:${name}`;if(subcategories.has(key)) return subcategories.get(key)!;
    const row=await tx.resourceSubcategory.upsert({ where: { categoryCode_name: { categoryCode,name } },update:{},create:{categoryCode,name} });subcategories.set(key,row.code);return row.code;
   };
   const actor={ actorCountry:owner.userCountry, actorDocumentType:owner.userDocumentType, actorDocumentNumber:owner.userDocumentNumber, contextId:context.id, operationId:operation.id };
   const importer={ registeredByCountry:owner.userCountry, registeredByDocumentType:owner.userDocumentType, registeredByDocumentNumber:owner.userDocumentNumber, contextId:context.id };
   let maintenanceId: number | undefined; let retirementId: number | undefined;
   for(const table of ["equipos","consumibles"] as const) for(const raw of payload[table]) {
    const equipment=table==="equipos" ? raw as Equipment : null;
    const consumable=table==="consumibles" ? raw as Consumable : null;
    const reference=`${table}:${raw.id}`; const code=equipment ? clean(equipment.codigo_interno) : `LEG-C-${String(raw.id).padStart(4,"0")}`;
    assert.ok(code && code.length<=60); assert.equal(await tx.resource.count({ where: { code } }),0,`Código ya existente: ${code}`);
    if(equipment) assert.ok(["DISPONIBLE","MANTENIMIENTO","BAJA"].includes(equipment.estado));
    if(consumable) { assert.equal(consumable.cantidad_prestada,0); assert.equal(consumable.cantidad_baja,0);assert.equal(consumable.cantidad_total,consumable.cantidad_disponible);assert.ok(Number.isSafeInteger(consumable.cantidad_total) && consumable.cantidad_total>=0); }
    const kind=equipment?"EQUIPO":"CONSUMIBLE"; const categoryCode=categories.get(kind)!;
    const previousCategory=equipment?payload.categorias.find(c=>c.id===equipment.categoria_id)?.nombre:consumable!.categoria;
    const subcategoryCode=previousCategory?await subcategory(categoryCode,clean(previousCategory).slice(0,120)):null;
    const originalName=clean(raw.nombre); const serial=equipment?clean(equipment.numero_serie):"";
    const duplicate=!!serial && serials.get(serial.toUpperCase())!>1;
    const notes=[consumable?.descripcion ?? "", "Importado del sistema anterior para pruebas. Laboratorio de Electrónica · Yopal.",originalName.length>180?`Nombre completo anterior: ${originalName}`:"",duplicate?`Serie anterior no exclusiva, pendiente de revisión: ${serial}`:"",consumable?"Clasificación y cantidades conservadas según la tabla anterior de consumibles; no se fusionaron posibles coincidencias.":`Estado heredado: ${equipment!.estado}.`].filter(Boolean).join("\n");
    const acquired=equipment?.fecha_adquisicion ? new Date(equipment.fecha_adquisicion) : null;
    if(acquired) assert.ok(!Number.isNaN(acquired.getTime()),"Fecha de adquisición inválida");
    await tx.resource.create({ data: { code,name:originalName.slice(0,180),description:notes,categoryCode,subcategoryCode,tracking:equipment?"INDIVIDUAL":"QUANTITY",returnable:!!equipment,unit:consumable?clean(consumable.unidad):"unidad",brand:equipment?.marca || null,model:equipment?.modelo || null,serialNumber:serial && !duplicate?serial:null,barcode:equipment?.codigo_barras || null,rfid:equipment?.rfid_uid || null,acquiredAt:acquired,maintenanceAfterSeconds:equipment?.umbral_mantenimiento_horas==null?null:BigInt(Math.round(equipment.umbral_mantenimiento_horas*3600)),active:!!raw.activo } });
    const unit=equipment?await tx.resourceUnit.create({ data: { code:`UNI-LEG-E-${String(raw.id).padStart(4,"0")}`, resourceCode:code,serialNumber:serial && !duplicate?serial:null,barcode:equipment.codigo_barras || null,rfid:equipment.rfid_uid || null,acquiredAt:acquired,active:!!raw.activo } }):null;
    const stock=await tx.stock.create({ data: { resourceCode:code,laboratorySiteCode:lab.siteCode,laboratoryCode:lab.code,unitCode:unit?.code } });
    const quantity=equipment?1:consumable!.cantidad_total;
    if(quantity>0) await tx.inventoryMovement.create({ data: { ...actor,type:"ENTRY",quantity,availableDelta:quantity,stockId:stock.id,idempotencyKey:`legacy-test:${reference}:entry`,reason:"Saldo inicial importado para pruebas; no representa una compra ni un ingreso histórico nuevo." } });
    if(equipment?.estado==="MANTENIMIENTO") {
     maintenanceId ??= (await tx.maintenance.create({ data: { ...importer,type:"CORRECTIVE",status:"IN_PROGRESS",description:"Conciliación del estado heredado de mantenimiento para pruebas. Tipo correctivo provisional por revisar; fecha de inicio, técnico y diagnóstico anteriores desconocidos." } })).id;
     const item=await tx.maintenanceItem.create({ data: { maintenanceId,stockId:stock.id,quantity:1,notes:`Estado heredado de equipos:${raw.id}. No se inventa fecha histórica.` } });
     await tx.inventoryMovement.create({ data: { ...actor,type:"MAINTENANCE_OUT",quantity:1,availableDelta:-1,maintenanceDelta:1,stockId:stock.id,maintenanceItemId:item.id,idempotencyKey:`legacy-test:${reference}:maintenance`,reason:"Conciliación de saldo inicial en mantenimiento según base anterior; registro de migración." } });
    }
    if(equipment?.estado==="BAJA") {
     retirementId ??= (await tx.retirement.create({ data: { ...importer,reason:"Conciliación de bajas heredadas para pruebas. No se conoce la fecha ni el responsable original; esta fecha corresponde a la migración." } })).id;
     const item=await tx.retirementItem.create({ data: { retirementId,stockId:stock.id,quantity:1,notes:clean(equipment.motivo_baja) || "Motivo anterior no registrado." } });
     await tx.inventoryMovement.create({ data: { ...actor,type:"RETIREMENT",quantity:1,availableDelta:-1,retiredDelta:1,stockId:stock.id,retirementItemId:item.id,idempotencyKey:`legacy-test:${reference}:retirement`,reason:"Conciliación de saldo inicial de baja según base anterior; registro de migración." } });
    }
    await tx.legacyReference.create({ data: { entity:ENTITY,previousReference:reference,currentReference:code } });
    await tx.auditEntry.create({ data: { ...owner,action:ACTION,entity:"recursos",entityId:code,referenceLabel:originalName.slice(0,250),sessionId:session.id,contextId:context.id,operationId:operation.id,detail:{ testData:true,sourceName:payload.sourceName,sourceSha256:payload.sourceSha256,sourceTable:table,sourceId:raw.id,originalRecord:raw,duplicateSerial:duplicate,classificationProvisional:!!consumable,systemProcess:"legacy-test-inventory-v1" } as Prisma.InputJsonValue } });
   }
   const counts=await tx.$queryRaw<{ disponible:string; mantenimiento:string; baja:string; filas:number }[]>`SELECT sum(disponible)::text AS disponible,sum(mantenimiento)::text AS mantenimiento,sum(baja)::text AS baja,count(*)::int AS filas FROM existencias e JOIN referencias_anteriores r ON r.referencia_actual=e.recurso_codigo WHERE r.entidad=${ENTITY}`;
   assert.deepEqual(counts[0],{disponible:"437.000",mantenimiento:"11.000",baja:"10.000",filas:255});
   assert.equal(await tx.legacyReference.count({where:{entity:ENTITY}}),255);
   await tx.session.update({ where:{id:session.id},data:{ endedAt:new Date(),revokedAt:new Date() } });
   const report={ imported:255,preserved:0,equipment:143,consumableRecords:112,consumableUnits:315,availableEquipment:122,maintenanceEquipment:11,retiredEquipment:10,duplicateSerialRows:5,operationId:operation.id,testData:true,sourceSha256:payload.sourceSha256 };
   if(!commit) { console.log(JSON.stringify({ rehearsal:"correcta; se revierte la transacción",...report }));throw new Error("ROLLBACK_REHEARSAL"); }
   return report;
  },{timeout:120000,maxWait:15000});
  console.log(JSON.stringify(result));
  if(commit && result.imported > 0) await writeFile(".local-import/legacy/inventory-import-result.json",JSON.stringify(result,null,2));
 } catch(error) { if(error instanceof Error && error.message==="ROLLBACK_REHEARSAL") return;throw error; }
 finally { await db.$disconnect(); }
}
main().catch(error => { console.error(error);process.exitCode=1; });


