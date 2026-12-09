import { inventoryIndicators } from "./indicators";
import type { Prisma } from "@/generated/prisma/client";
import { getDatabase } from "@/lib/database/client";
import { inventoryActor } from "./access";
import { InventoryInputError,fail } from "./validation";
import type { DetailSection,ResourceDetailResponse } from "./detail-types";
export const imageFormats=["image/jpeg","image/png","image/webp","image/gif","image/avif"];
export const maximumImageBytes=10*1024*1024;
type Actor={sessionId:number;contextId:number};
export function isDetailSection(value:string):value is DetailSection{return ["general","imagenes","existencias","movimientos"].includes(value);}
function imageScope(code:string,stockScope:Prisma.StockWhereInput,stockRead:boolean,lotRead:boolean):Prisma.ImageWhereInput{
 const relations:Prisma.ImageWhereInput[]=[{imagenes_recursos:{some:{code}}}];
 if(stockRead)relations.push({imagenes_unidades_recursos:{some:{unidades_recursos:{resourceCode:code,existencias:{some:stockScope}}}}});
 if(stockRead&&lotRead)relations.push({imagenes_lotes_recursos:{some:{lotes_recursos:{resourceCode:code,existencias_existencias_lote_codigoTolotes_recursos:{some:stockScope}}}}});
 return {OR:relations};
}
async function detailAccess(tx:Prisma.TransactionClient,actor:Actor,code:string,section:DetailSection){
 if(!code||code.length>60)fail("El recurso no está disponible.");
 const required=["recursos.leer",...(section==="existencias"?["existencias.leer"]:section==="movimientos"?["existencias.leer","movimientos.leer"]:[])];
 const access=await inventoryActor(tx,actor,required);
 const resource=await tx.resource.findFirst({where:{code,...(access.scope.global?{}:{existencias:{some:access.stockScope}})},include:{categorias_recursos:{select:{name:true}},subcategorias_recursos_recursos_subcategoria_codigoTosubcategorias_recursos:{select:{name:true}}}});
 if(!resource)throw new InventoryInputError("El recurso no está disponible en tu alcance.");
 return {...access,resource};
}
const movementNames:Record<string,string>={ENTRY:"Ingreso",DELIVERY:"Entrega",RETURN:"Devolución",CONSUMPTION:"Consumo",TRANSFER_OUT:"Salida por traslado",TRANSFER_IN:"Recepción o retorno de traslado",RETIREMENT:"Baja",MAINTENANCE_OUT:"Inicio de mantenimiento",MAINTENANCE_IN:"Fin de mantenimiento",ADJUSTMENT:"Ajuste"};
export async function readResourceDetail(actor:Actor,code:string,section:DetailSection,cursor:number|null=null):Promise<ResourceDetailResponse>{
 if(!isDetailSection(section)||(cursor!==null&&(!Number.isSafeInteger(cursor)||cursor<1)))fail("La consulta no es válida.");
 return getDatabase().$transaction(async tx=>{
  const {resource,permissions,stockScope}=await detailAccess(tx,actor,code,section);
  if(section==="general")return {section,nextCursor:null,general:{"Código":resource.code,"Nombre":resource.name,"Categoría":resource.categorias_recursos.name,"Subcategoría":resource.subcategorias_recursos_recursos_subcategoria_codigoTosubcategorias_recursos?.name??"—","Estado":resource.active?"Activo":"Inactivo","Descripción":resource.description??"—","Marca":resource.brand??"—","Modelo":resource.model??"—","Número de serie":resource.serialNumber??"—","Código de barras":resource.barcode??"—","RFID":resource.rfid??"—","Seguimiento":resource.tracking==="INDIVIDUAL"?"Individual":"Por cantidad","Retornable":resource.returnable?"Sí":"No","Unidad de medida":resource.unit,"Adquisición":resource.acquiredAt?.toISOString().slice(0,10)??"—","Vencimiento":resource.expiresAt?.toISOString().slice(0,10)??"—","Próximo mantenimiento":resource.maintenanceDueAt?.toISOString()??"—","Umbral de mantenimiento (segundos)":resource.maintenanceAfterSeconds?.toString()??"—","Existencia mínima":resource.minimumStock?.toString()??"—","Límite de préstamo (segundos)":resource.maximumLoanSeconds?.toString()??"—","Creado":resource.createdAt.toISOString(),"Actualizado":resource.updatedAt.toISOString()}};
  if(section==="existencias"){
   const rows=await tx.stock.findMany({where:{resourceCode:code,...stockScope,...(cursor?{id:{gt:cursor}}:{})},include:{laboratorios:{select:{name:true}},unidades_recursos:{select:{active:true,expiresAt:true,maintenanceDueAt:true}},lotes_recursos_existencias_lote_codigoTolotes_recursos:{select:{expiresAt:true}}},orderBy:{id:"asc"},take:21});
   const page=rows.slice(0,20);return {section,nextCursor:rows.length>20?page.at(-1)!.id:null,stocks:page.map(stock=>({id:stock.id,location:`${stock.laboratorios.name} · ${stock.laboratorySiteCode}`,lot:stock.lotCode??"—",unitCode:stock.unitCode??"—",available:stock.available.toString(),onLoan:stock.onLoan.toString(),maintenance:stock.inMaintenance.toString(),transit:stock.inTransit.toString(),retired:stock.retired.toString(),consumed:stock.consumed.toString(),unit:resource.unit,attention:inventoryIndicators({active:resource.active&&[stock.available,stock.onLoan,stock.inMaintenance,stock.inTransit].some(value=>value.greaterThan(0)),available:null,minimumStock:null,lotExpiresAt:permissions.has("lotes.leer")?stock.lotes_recursos_existencias_lote_codigoTolotes_recursos?.expiresAt?.toISOString().slice(0,10):null,unitExpiresAt:stock.unidades_recursos?.active?stock.unidades_recursos.expiresAt?.toISOString().slice(0,10):null,unitMaintenanceDueAt:stock.unidades_recursos?.active?stock.unidades_recursos.maintenanceDueAt?.toISOString():null})}))};
  }
  if(section==="movimientos"){
   const rows=await tx.inventoryMovement.findMany({where:{stockIdRef:{resourceCode:code,...stockScope},...(cursor?{id:{lt:cursor}}:{})},include:{usuarios:{select:{name:true}},contextIdRef:{select:{assignmentIdRef:{select:{roles:{select:{name:true}}}}}},stockIdRef:{select:{laboratorySiteCode:true,lotCode:true,unitCode:true,laboratorios:{select:{name:true}}}}},orderBy:{id:"desc"},take:21});
   const page=rows.slice(0,20);return {section,nextCursor:rows.length>20?page.at(-1)!.id:null,movements:page.map(m=>({id:m.id,type:movementNames[m.type]??m.type,quantity:m.quantity.toString(),unit:resource.unit,createdAt:m.createdAt.toISOString(),actor:m.usuarios.name,role:m.contextIdRef.assignmentIdRef.roles.name,location:`${m.stockIdRef.laboratorios.name} · ${m.stockIdRef.laboratorySiteCode}`,lot:m.stockIdRef.lotCode??"—",unitCode:m.stockIdRef.unitCode??"—",reason:m.reason,operationId:m.operationId,reference:m.transferItemId?`Detalle de traslado #${m.transferItemId}`:m.maintenanceItemId?`Detalle de mantenimiento #${m.maintenanceItemId}`:m.retirementItemId?`Detalle de baja #${m.retirementItemId}`:m.deliveryItemId?`Detalle de entrega #${m.deliveryItemId}`:m.returnItemId?`Detalle de devolución #${m.returnItemId}`:"Ingreso o ajuste de inventario"}))};
  }
  const rows=await tx.image.findMany({where:{...imageScope(code,stockScope,permissions.has("existencias.leer"),permissions.has("lotes.leer")),mimeType:{in:imageFormats},sizeBytes:{lte:maximumImageBytes},...(cursor?{id:{lt:cursor}}:{})},select:{id:true,originalName:true,createdAt:true},orderBy:{id:"desc"},take:9});
  const page=rows.slice(0,8);return {section,nextCursor:rows.length>8?page.at(-1)!.id:null,images:page.map(image=>({id:image.id,name:image.originalName,createdAt:image.createdAt.toISOString(),url:`/api/inventario/imagenes/${image.id}?recurso=${encodeURIComponent(code)}`}))};
 },{timeout:10000});
}
export async function readResourceImage(actor:Actor,code:string,id:number){
 if(!Number.isSafeInteger(id)||id<1)fail("La imagen no está disponible.");
 return getDatabase().$transaction(async tx=>{
  const {permissions,stockScope}=await detailAccess(tx,actor,code,"imagenes");
  const image=await tx.image.findFirst({where:{id,...imageScope(code,stockScope,permissions.has("existencias.leer"),permissions.has("lotes.leer")),mimeType:{in:imageFormats},sizeBytes:{lte:maximumImageBytes}},select:{id:true,mimeType:true,originalName:true}});
  if(!image)fail("La imagen no está disponible en tu alcance.");
  const rows=await tx.$queryRaw<{content:Uint8Array}[]>`SELECT contenido AS content FROM imagenes WHERE id=${id} AND octet_length(contenido)<=${maximumImageBytes}`;
  if(!rows[0])fail("La imagen supera el tamaño admitido.");
  return {...image,content:new Uint8Array(rows[0].content)};
 },{timeout:10000});
}
