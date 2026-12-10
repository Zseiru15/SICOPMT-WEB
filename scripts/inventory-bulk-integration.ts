import "dotenv/config";
import assert from "node:assert/strict";
import {randomBytes,randomUUID} from "node:crypto";
import {getDatabase} from "../src/lib/database/client";
import {IMPORT_HEADERS,parseInventoryCsv,MAX_IMPORT_ROWS} from "../src/lib/inventory/bulk-parser";
import {previewInventoryImport,commitInventoryImport} from "../src/lib/inventory/bulk";
import {InventoryInputError} from "../src/lib/inventory/validation";
import {csvRow} from "../src/lib/inventory/csv";
function file(rows:Record<string,string>[],delimiter=";"){const quote=(value:string)=>'"'+value.replace(/"/g,'""')+'"';return "\uFEFF"+[IMPORT_HEADERS.map(quote).join(delimiter),...rows.map(row=>IMPORT_HEADERS.map(key=>quote(row[key]??"")).join(delimiter))].join("\r\n");}
async function main(){const url=new URL(process.env.DATABASE_URL??"");assert.equal(url.pathname,"/sicopmt_auth_test");assert.notEqual(url.port||"5432","5432");const db=getDatabase();try{
 const category=await db.resourceCategory.findUniqueOrThrow({where:{kind:"EQUIPO"}});
 const row=(code:string,extra:Record<string,string>={})=>({codigo:code,nombre:'Sensor; "preciso"\nCon acento á',categoria:category.code,seguimiento:"QUANTITY",retornable:"SI",unidad:"unidad",cantidad:"2,5",...extra});
 assert.equal(parseInventoryCsv(file(Array.from({length:MAX_IMPORT_ROWS},(_,i)=>row(`PARSE-${i}`)))).length,5000);
 assert.equal(parseInventoryCsv(file([row("P1")]))[0].values.nombre,row("P1").nombre);assert.equal(parseInventoryCsv(file([row("P1")],","))[0].values.cantidad,"2,5");
 assert.throws(()=>parseInventoryCsv(csvRow([...IMPORT_HEADERS])),InventoryInputError);assert.throws(()=>parseInventoryCsv('codigo,nombre\nA,B'),InventoryInputError);assert.throws(()=>parseInventoryCsv(file([row("P1")])+',"unfinished'),InventoryInputError);assert.throws(()=>parseInventoryCsv(file(Array.from({length:MAX_IMPORT_ROWS+1},(_,i)=>row(`P${i}`)))),InventoryInputError);
 async function actor(documentNumber:string){const assignment=await db.userRole.findFirstOrThrow({where:{userDocumentNumber:documentNumber}});const session=await db.session.create({data:{userDocumentNumber:documentNumber,tokenHash:randomBytes(32).toString("hex"),expiresAt:new Date(Date.now()+3600000)}});const context=await db.sessionContext.create({data:{sessionId:session.id,assignmentId:assignment.id}});return {sessionId:session.id,contextId:context.id};}
 const admin=await actor("9900000081"),local=await actor("9900000082");
 const source=file([row("BULK-001"),row("BULK-002",{seguimiento:"INDIVIDUAL",cantidad:"2",series:"BULK-SER-1|BULK-SER-2",fecha_fabricacion:"2026-01-01",fecha_vencimiento:"2028-01-01"})]),batch=randomUUID(),before=await db.resource.count();
 const preview=await previewInventoryImport(admin,source,"YOPAL","ELEC-01",batch);assert.ok(preview.valid);assert.equal(preview.count,2);assert.equal(await db.resource.count(),before);
 await assert.rejects(previewInventoryImport(local,source,"YOPAL","ELEC-01",batch),InventoryInputError);
 const invalid=await previewInventoryImport(admin,file([row("SAME"),row("SAME",{fecha_fabricacion:"2026-02-30"})]),"YOPAL","ELEC-01",randomUUID());assert.ok(!invalid.valid);assert.ok(invalid.rows[1].errors.length>=2);
 const result=await commitInventoryImport(admin,source,"YOPAL","ELEC-01",batch);assert.equal(result.count,2);assert.equal(await db.resource.count(),before+2);assert.equal(await db.inventoryMovement.count({where:{stockIdRef:{resourceCode:{in:["BULK-001","BULK-002"]}}}}),3);assert.equal(await db.resourceUnit.count({where:{resourceCode:"BULK-002"}}),2);
 assert.equal((await commitInventoryImport(admin,source,"YOPAL","ELEC-01",batch)).repeated,true);assert.equal(await db.resource.count(),before+2);
 await assert.rejects(commitInventoryImport(admin,source+"\n","YOPAL","ELEC-01",batch),InventoryInputError);
 const duplicate=await previewInventoryImport(admin,source,"YOPAL","ELEC-01",randomUUID());assert.ok(!duplicate.valid);assert.ok(duplicate.rows.every(row=>row.errors.length));
 assert.equal(await db.auditEntry.count({where:{sessionId:admin.sessionId,action:"INVENTORY_IMPORTED"}}),1);
 // Inject a database failure on row two, solely in the disposable test database.
 await db.$executeRawUnsafe(`CREATE FUNCTION test_bulk_failure() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN IF NEW.codigo = 'BULK-FAIL' THEN RAISE EXCEPTION 'synthetic bulk failure'; END IF; RETURN NEW; END $$`);
 await db.$executeRawUnsafe(`CREATE TRIGGER test_bulk_failure BEFORE INSERT ON recursos FOR EACH ROW EXECUTE FUNCTION test_bulk_failure()`);
 await assert.rejects(commitInventoryImport(admin,file([row("BULK-ROLLBACK"),row("BULK-FAIL")]),"YOPAL","ELEC-01",randomUUID()));
 assert.equal(await db.resource.count({where:{code:{in:["BULK-ROLLBACK","BULK-FAIL"]}}}),0);assert.equal(await db.stock.count({where:{resourceCode:"BULK-ROLLBACK"}}),0);assert.equal(await db.auditEntry.count({where:{entityId:"BULK-ROLLBACK"}}),0);
 const large=file(Array.from({length:MAX_IMPORT_ROWS},(_,i)=>row(`BULK-SCALE-${i}`,{nombre:`Recurso masivo ${i}`,cantidad:"1"})));
 const largeBatch=randomUUID(),started=Date.now();const largePreview=await previewInventoryImport(admin,large,"YOPAL","ELEC-01",largeBatch);assert.ok(largePreview.valid);assert.equal(largePreview.count,5000);
 const imported=await commitInventoryImport(admin,large,"YOPAL","ELEC-01",largeBatch);assert.equal(imported.count,5000);assert.equal(await db.resource.count({where:{code:{startsWith:"BULK-SCALE-"}}}),5000);
 assert.equal(await db.inventoryMovement.count({where:{stockIdRef:{resourceCode:{startsWith:"BULK-SCALE-"}}}}),5000);
 console.log(`Carga real de 5.000 recursos en base temporal: ${((Date.now()-started)/1000).toFixed(1)} segundos; recursos y movimientos completos.`);
 await db.session.update({where:{id:admin.sessionId},data:{revokedAt:new Date()}});await assert.rejects(previewInventoryImport(admin,source,"YOPAL","ELEC-01",randomUUID()),InventoryInputError);
 console.log("Importación CSV: lectura con comillas y Unicode, límites, revisión sin escrituras, validaciones por fila, permisos, lotes, unidades, movimientos, auditoría, reintento sin duplicados y rollback completo correctos.");
 }finally{await db.$disconnect();}}
main().catch(error=>{console.error(error);process.exitCode=1;});
