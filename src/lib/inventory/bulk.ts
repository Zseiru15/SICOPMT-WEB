import {createHash} from "node:crypto";
import type {Prisma} from "@/generated/prisma/client";
import {getDatabase} from "@/lib/database/client";
import {inventoryActor} from "./access";
import {laboratoryAllowed} from "./scope";
import {parseInventoryCsv,MAX_IMPORT_UNITS} from "./bulk-parser";
import {inventoryBatchWriter,type InventoryWriteInput} from "./write";
import {date,fail,InventoryInputError,requestToken,text} from "./validation";
type Actor={sessionId:number;contextId:number};
export type ImportPreview={rows:{line:number;code:string;name:string;quantity:string;errors:string[]}[];valid:boolean;count:number};
function rowToken(batch:string,index:number){const hex=createHash("sha256").update(`${batch}:${index}`).digest("hex").slice(0,32).split("");hex[12]="4";hex[16]="8";const value=hex.join("");return `${value.slice(0,8)}-${value.slice(8,12)}-${value.slice(12,16)}-${value.slice(16,20)}-${value.slice(20)}`;}
async function prepare(tx:Prisma.TransactionClient,actor:Actor,source:string,site:string,laboratory:string,batch:string){
 const access=await inventoryActor(tx,actor,["recursos.leer","recursos.crear","existencias.actualizar.ajustar"]);
 if(!laboratoryAllowed(access.scope,site,laboratory)||!await tx.laboratory.findFirst({where:{siteCode:site,code:laboratory,active:true,sedes:{active:true}},select:{code:true}}))fail("Selecciona un laboratorio activo dentro de tu alcance.");
 const records=parseInventoryCsv(source),categories=await tx.resourceCategory.findMany({where:{active:true},select:{code:true,kind:true}}),subcategories=await tx.resourceSubcategory.findMany({where:{active:true},select:{code:true,categoryCode:true}});
 const existing=new Set((await tx.resource.findMany({where:{code:{in:records.map(row=>row.values.codigo)}},select:{code:true}})).map(resource=>resource.code));
 const allSerials=records.flatMap(row=>row.values.series.split("|").map(value=>value.trim()).filter(Boolean));
 if(allSerials.length>MAX_IMPORT_UNITS)fail("El archivo supera 5.000 series. Divide la carga.");
 const usedSerials=new Set((await tx.resourceUnit.findMany({where:{serialNumber:{in:allSerials}},select:{serialNumber:true}})).map(unit=>unit.serialNumber));
 const codes=new Set<string>(),series=new Set<string>();let unitCount=0;
 const inputs:InventoryWriteInput[]=[],rows:ImportPreview["rows"]=[];
 for(const [index,record] of records.entries()){
 const v=record.values,errors:string[]=[],category=categories.find(item=>item.code===v.categoria),tracking=v.seguimiento.toUpperCase(),returnable=v.retornable.toUpperCase(),serials=v.series.split("|").map(value=>value.trim()).filter(Boolean),quantity=v.cantidad.replace(",",".");
 if(!v.codigo||!/^[A-Za-z0-9][A-Za-z0-9._-]{0,59}$/.test(v.codigo))errors.push("Código obligatorio: hasta 60 letras, números, puntos, guiones o guiones bajos.");
 if(existing.has(v.codigo))errors.push("El código ya existe. Usa Ingresar existencias para recursos registrados.");
 if(codes.has(v.codigo))errors.push("Código repetido dentro del archivo.");codes.add(v.codigo);
 if(!category)errors.push("Categoría inexistente o inactiva.");
 if(v.subcategoria&&!subcategories.some(item=>item.code===v.subcategoria&&item.categoryCode===v.categoria))errors.push("Subcategoría inválida para esta categoría.");
 if(!["INDIVIDUAL","QUANTITY"].includes(tracking))errors.push("Seguimiento: INDIVIDUAL o QUANTITY.");
 if(!["SI","SÍ","NO"].includes(returnable))errors.push("Retornable: SI o NO.");
 if(category?.kind==="CONSUMIBLE"&&(tracking!=="QUANTITY"||returnable!=="NO"))errors.push("Los consumibles son QUANTITY y no retornables.");
 if(!/^\d{1,11}(?:\.\d{1,3})?$/.test(quantity)||Number(quantity)<=0)errors.push("Cantidad positiva con máximo 3 decimales.");
 if(tracking==="INDIVIDUAL"&&(!Number.isInteger(Number(quantity))||Number(quantity)>100))errors.push("Cantidad individual: entre 1 y 100 enteros.");
 unitCount+=tracking==="INDIVIDUAL"?Number(quantity):1;
 if(serials.length&&(tracking!=="INDIVIDUAL"||serials.length!==Number(quantity)))errors.push("Series: una por unidad individual, separadas por |, o todas vacías.");
 for(const serial of serials){if(serial.length>120||usedSerials.has(serial)||series.has(serial))errors.push("Serie repetida, registrada o de más de 120 caracteres.");series.add(serial);}
 const lot=Boolean(v.codigo_fabricante||v.fecha_fabricacion||v.fecha_vencimiento);
 if(lot&&!access.permissions.has("lotes.crear"))errors.push("Tu rol no puede crear lotes.");
 const input:InventoryWriteInput={requestId:rowToken(batch,index),code:v.codigo,name:v.nombre,category:v.categoria,subcategory:v.subcategoria,tracking,returnable:returnable==="NO"?"no":"yes",unit:v.unidad,quantity,brand:v.marca,model:v.modelo,description:v.descripcion,minimumStock:v.existencia_minima.replace(",","."),acquiredAt:v.fecha_adquisicion,manufacturerCode:v.codigo_fabricante,manufacturedAt:v.fecha_fabricacion,expiresAt:v.fecha_vencimiento,serials:serials.join("\n"),lotMode:lot?"new":"none",site,laboratory,reason:`Importación CSV · carga ${batch} · fila ${record.line}`};
 try{for(const [key,max,required] of [["name",180,true],["unit",30,true],["brand",100,false],["model",100,false],["description",4000,false],["manufacturerCode",120,false]] as const)text(input,key,max,required);
 const manufactured=date(input,"manufacturedAt"),expires=date(input,"expiresAt");date(input,"acquiredAt");if(manufactured&&expires&&expires<manufactured)fail("Vencimiento anterior a fabricación.");
 if(input.minimumStock&&!/^\d{1,11}(?:\.\d{1,3})?$/.test(input.minimumStock))fail("Existencia mínima inválida.");
 }catch(error){errors.push(error instanceof InventoryInputError?error.message:"Datos inválidos.");}
 rows.push({line:record.line,code:v.codigo,name:v.nombre,quantity,errors});inputs.push(input);
 }
 if(unitCount>MAX_IMPORT_UNITS)fail("La carga supera 5.000 unidades individuales/registros de existencias. Divide el archivo.");
 return {access,inputs,preview:{rows,valid:rows.every(row=>!row.errors.length),count:rows.length}};
}
export async function previewInventoryImport(actor:Actor,source:string,site:string,laboratory:string,batch:string){requestToken(batch);return getDatabase().$transaction(async tx=>(await prepare(tx,actor,source,site,laboratory,batch)).preview,{timeout:60000});}
export async function commitInventoryImport(actor:Actor,source:string,site:string,laboratory:string,batch:string){
 requestToken(batch);const key=`inventory-bulk:${actor.sessionId}:${batch}`,digest=createHash("sha256").update(JSON.stringify({source,site,laboratory})).digest("hex");
 return getDatabase().$transaction(async tx=>{
 const access=await inventoryActor(tx,actor,["recursos.leer","recursos.crear","existencias.actualizar.ajustar"]);
 await tx.$queryRaw`SELECT pg_advisory_xact_lock(hashtextextended(${key},0))::text`;
 const previous=await tx.auditEntry.findFirst({where:{sessionId:actor.sessionId,action:"INVENTORY_IMPORTED",detail:{path:["requestKey"],equals:key}}});
 if(previous){const info=previous.detail as {digest:string;count:number};if(info.digest!==digest)fail("La carga ya fue utilizada con otros datos. Vuelve a revisar el archivo.");return {count:info.count,repeated:true};}
 const {inputs,preview}=await prepare(tx,actor,source,site,laboratory,batch);
 if(!preview.valid){const row=preview.rows.find(item=>item.errors.length)!;fail(`Fila ${row.line}: ${row.errors.join(" ")}`);}
 const write=await inventoryBatchWriter(tx,actor);
 for(const [index,input] of inputs.entries()){try{await write(input);}catch(error){if(error instanceof InventoryInputError)fail(`Fila ${preview.rows[index].line}: ${error.message}`);throw error;}}
 await tx.auditEntry.create({data:{action:"INVENTORY_IMPORTED",entity:"recursos",referenceLabel:`Importación CSV de ${inputs.length} recursos`,userCountry:access.session.userCountry,userDocumentType:access.session.userDocumentType,userDocumentNumber:access.session.userDocumentNumber,sessionId:actor.sessionId,contextId:actor.contextId,detail:{requestKey:key,digest,count:inputs.length,site,laboratory,codes:inputs.map(input=>input.code)}}});
 return {count:inputs.length,repeated:false};
 },{timeout:300000,maxWait:5000});
}
