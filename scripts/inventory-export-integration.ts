import "dotenv/config";
import assert from "node:assert/strict";
import {randomBytes} from "node:crypto";
import {getDatabase} from "../src/lib/database/client";
import {exportInventory,MAXIMUM_EXPORT_RESOURCES} from "../src/lib/inventory/export";
import {InventoryInputError} from "../src/lib/inventory/validation";
import {csvCell,csvRow} from "../src/lib/inventory/csv";
async function main(){
 const url=new URL(process.env.DATABASE_URL??"");assert.equal(url.pathname,"/sicopmt_auth_test");assert.notEqual(url.port||"5432","5432");
 const db=getDatabase();try{
 assert.equal(csvCell('hola;"mundo"'),'"hola;""mundo"""');
 for(const value of ["=SUM(A1:A2)"," +cmd","@SUM(A1)","-1+2","\tformula"]){assert.ok(csvCell(value).startsWith('"\''));}
 assert.equal(csvRow(["áéñ",null]),'"áéñ";""\r\n');
 async function actor(documentNumber:string){const assignment=await db.userRole.findFirstOrThrow({where:{userDocumentNumber:documentNumber}});const session=await db.session.create({data:{userDocumentNumber:documentNumber,tokenHash:randomBytes(32).toString("hex"),expiresAt:new Date(Date.now()+3600000)}});const context=await db.sessionContext.create({data:{sessionId:session.id,assignmentId:assignment.id}});return {sessionId:session.id,contextId:context.id};}
 const admin=await actor("9900000081"),local=await actor("9900000082"),restricted=await actor("9900000084");
 const all=await exportInventory(admin,{});assert.ok(all.csv.startsWith("\uFEFF"));assert.ok(all.csv.includes('"Disponible"'));assert.ok(all.csv.includes("DETAIL-OTHER"));assert.equal(all.count,await db.resource.count());
 const filtered=await exportInventory(admin,{q:"WRITE-QTY",pagina:"99",porPagina:"1"});assert.equal(filtered.count,1);assert.ok(filtered.csv.includes("WRITE-QTY"));assert.ok(!filtered.csv.includes("WRITE-IND"));
 const scoped=await exportInventory(local,{sede:"OTHER"});assert.ok(!scoped.csv.includes("DETAIL-OTHER"));assert.ok(scoped.csv.includes("WRITE-QTY"));
 const tampered=await exportInventory(local,{laboratorio:JSON.stringify(["OTHER","LAB-2"])});assert.ok(!tampered.csv.includes("DETAIL-OTHER"));assert.equal(tampered.count,scoped.count);
 await assert.rejects(exportInventory(admin,{laboratorio:"not-json"}),InventoryInputError);
 const basic=await exportInventory(restricted,{});assert.ok(!basic.csv.includes('"Disponible"'));assert.ok(!basic.csv.includes('"Ubicaciones"'));assert.ok(!basic.csv.includes("DETAIL-OTHER"));
 assert.equal(await db.auditEntry.count({where:{sessionId:admin.sessionId,action:"INVENTORY_EXPORTED"}}),2);
 await db.session.update({where:{id:local.sessionId},data:{revokedAt:new Date()}});await assert.rejects(exportInventory(local,{}),InventoryInputError);
 const category=await db.resourceCategory.findUniqueOrThrow({where:{kind:"EQUIPO"}});
 await db.resource.createMany({data:Array.from({length:MAXIMUM_EXPORT_RESOURCES+1},(_,index)=>({code:`EXPORT-LIMIT-${index}`,name:`Límite ${index}`,categoryCode:category.code,tracking:"QUANTITY" as const,returnable:true,unit:"unidad"}))});
 await assert.rejects(exportInventory(admin,{}),error=>error instanceof InventoryInputError&&error.message.includes("5000"));
 assert.equal(await db.auditEntry.count({where:{sessionId:admin.sessionId,action:"INVENTORY_EXPORTED"}}),2);
 console.log("Exportación CSV: Unicode, celdas seguras, filtros, todas las páginas, alcance, permisos, auditoría, sesión revocada y límite correctos.");
 }finally{await db.$disconnect();}}
main().catch(error=>{console.error(error);process.exitCode=1;});
