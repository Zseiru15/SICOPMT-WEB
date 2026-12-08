import { createHash } from "node:crypto";
import { Prisma } from "@/generated/prisma/client";
import { getDatabase } from "@/lib/database/client";
import { inventoryActor } from "./access";
import { laboratoryAllowed } from "./scope";
import { fail,text,date,positiveQuantity,requestToken } from "./validation";
export const operationPermissions={edit:["recursos.actualizar"],deactivate:["recursos.eliminar"],activate:["recursos.actualizar"],maintenance:["mantenimientos.crear","existencias.leer"],finish:["mantenimientos.actualizar","mantenimientos.leer","existencias.leer"],retire:["bajas.crear","existencias.leer"],transfer:["traslados.crear","traslados.actualizar.despachar","existencias.leer"],receive:["traslados.actualizar.recibir","traslados.leer","existencias.leer"],reject:["traslados.actualizar.recibir","traslados.leer","existencias.leer"]} as const;
export type InventoryOperation=keyof typeof operationPermissions;
export function isInventoryOperation(value:string):value is InventoryOperation{return Object.hasOwn(operationPermissions,value);}
export async function operateInventory(action:InventoryOperation,actor:{sessionId:number;contextId:number},input:Record<string,string>){
 if(!isInventoryOperation(action))fail("La acción no está disponible.");
 const token=requestToken(text(input,"requestId",36,true)),code=text(input,"code",60,true),reason=text(input,"reason",2000,true);
 const key=`inventory-action:${actor.sessionId}:${token}`;
 const digest=createHash("sha256").update(JSON.stringify([action,Object.keys(input).sort().map(field=>[field,input[field]])])).digest("hex");
 const db=getDatabase();
 return db.$transaction(async tx=>{
  await tx.$queryRaw`SELECT pg_advisory_xact_lock(hashtextextended(${key},0))::text`;
  const {session,context,scope,stockScope}=await inventoryActor(tx,actor,["recursos.leer",...operationPermissions[action]]);
  const previous=await tx.auditEntry.findFirst({where:{sessionId:session.id,action:"INVENTORY_ACTION",detail:{path:["requestKey"],equals:key}}});
  if(previous){if((previous.detail as {digest?:string}).digest!==digest)fail("Este formulario ya fue utilizado. Abre uno nuevo.");return {operationId:previous.operationId!,repeated:true};}
  await tx.$queryRaw`SELECT codigo FROM recursos WHERE codigo=${code} FOR UPDATE`;
  const resource=await tx.resource.findUnique({where:{code}});if(!resource)fail("El recurso no está disponible.");
  const receiving=action==="receive"||action==="reject";
  if(!receiving&&!scope.global&&!await tx.stock.findFirst({where:{resourceCode:code,...stockScope}}))fail("El recurso está fuera de tu alcance.");
  if(["edit","deactivate","activate"].includes(action)&&!scope.global&&await tx.stock.findFirst({where:{resourceCode:code,NOT:stockScope}}))fail("Este catálogo es compartido con otros laboratorios. Un administrador con alcance completo debe modificarlo.");
  if(["maintenance","transfer"].includes(action)&&!resource.active)fail("Activa el recurso antes de iniciar esta operación.");
  const operation=await tx.systemOperation.create({data:{description:`Inventario: ${action} · ${code}`.slice(0,200)}});
  const registeredBy={registeredByCountry:session.userCountry,registeredByDocumentType:session.userDocumentType,registeredByDocumentNumber:session.userDocumentNumber,contextId:context.id};
  let movementIndex=0;
  const movement=async(stockId:number,data:Omit<Prisma.InventoryMovementUncheckedCreateInput,"stockId"|"operationId"|"idempotencyKey"|"actorCountry"|"actorDocumentType"|"actorDocumentNumber"|"contextId">)=>tx.inventoryMovement.create({data:{...data,stockId,operationId:operation.id,idempotencyKey:`${key}:${movementIndex++}`,actorCountry:session.userCountry,actorDocumentType:session.userDocumentType,actorDocumentNumber:session.userDocumentNumber,contextId:context.id}});
  const before:Prisma.InputJsonObject={name:resource.name,active:resource.active,brand:resource.brand,model:resource.model,description:resource.description,subcategoryCode:resource.subcategoryCode,minimumStock:resource.minimumStock?.toString()??null,expiresAt:resource.expiresAt?.toISOString()??null,maintenanceDueAt:resource.maintenanceDueAt?.toISOString()??null};
  let result:Prisma.InputJsonObject={};
  if(action==="edit"||action==="deactivate"||action==="activate"){
   if(text(input,"version",40,true)!==resource.updatedAt.toISOString())fail("El recurso cambió mientras lo revisabas. Recarga antes de guardar.");
   if(action==="edit"){
    const subcategoryCode=text(input,"subcategory",40);
    if(subcategoryCode&&!await tx.resourceSubcategory.findFirst({where:{code:subcategoryCode,categoryCode:resource.categoryCode,active:true}}))fail("La subcategoría no corresponde a la categoría del recurso.");
    const minimumStock=text(input,"minimumStock",15);
    if(minimumStock&&!/^\d{1,11}(?:\.\d{1,3})?$/.test(minimumStock))fail("Revisa la existencia mínima.");
    const due=date(input,"maintenanceDueAt");
    const updated=await tx.resource.update({where:{code},data:{name:text(input,"name",180,true),brand:text(input,"brand",100)||null,model:text(input,"model",100)||null,description:text(input,"description",4000)||null,subcategoryCode:subcategoryCode||null,minimumStock:minimumStock||null,expiresAt:date(input,"expiresAt"),maintenanceDueAt:due}});
    result={name:updated.name,brand:updated.brand,model:updated.model,description:updated.description,subcategoryCode:updated.subcategoryCode,minimumStock:updated.minimumStock?.toString()??null,expiresAt:updated.expiresAt?.toISOString()??null,maintenanceDueAt:updated.maintenanceDueAt?.toISOString()??null};
   }else{
    if(input.confirm!=="yes")fail("Confirma el cambio de estado.");
    if(action==="deactivate"&&(await tx.stock.findFirst({where:{resourceCode:code,OR:[{onLoan:{gt:0}},{inMaintenance:{gt:0}},{inTransit:{gt:0}}]}})||await tx.loanItem.findFirst({where:{resourceCode:code,loanIdRef:{status:{in:["REQUESTED","APPROVED","IN_PROGRESS","PARTIALLY_RETURNED"]}}}})))fail("Finaliza los préstamos, mantenimientos o traslados pendientes antes de desactivar el recurso.");
    await tx.resource.update({where:{code},data:{active:action==="activate"}});result={active:action==="activate"};
   }
  }else if(action==="receive"||action==="reject"){
   const id=Number(input.processId);if(!Number.isSafeInteger(id)||id<1)fail("Selecciona un traslado válido.");
   await tx.$queryRaw`SELECT id FROM traslados WHERE id=${id} FOR UPDATE`;
   const transfer=await tx.transfer.findUnique({where:{id},include:{fromTransferItemTransferId:{include:{stockIdRef:true}}}});
   if(!transfer||transfer.fromTransferItemTransferId.length!==1||transfer.fromTransferItemTransferId[0].stockIdRef.resourceCode!==code||!laboratoryAllowed(scope,transfer.destinationSiteCode,transfer.destinationCode))fail("El traslado no está disponible en tu laboratorio de destino.");
   if(transfer.status!=="IN_TRANSIT")fail("Este traslado ya fue atendido.");
   if(transfer.requestedByCountry===session.userCountry&&transfer.requestedByDocumentType===session.userDocumentType&&transfer.requestedByDocumentNumber===session.userDocumentNumber)fail("Otro responsable debe revisar y recibir el traslado.");
   if(input.confirm!=="yes")fail("Confirma que revisaste las unidades y observaciones del traslado.");
   const item=transfer.fromTransferItemTransferId[0],source=item.stockIdRef,q=item.quantity;
   if(source.inTransit.lessThan(q))fail("El saldo en tránsito no coincide con el traslado. Requiere revisión.");
   if(action==="receive"&&!await tx.laboratory.findFirst({where:{siteCode:transfer.destinationSiteCode,code:transfer.destinationCode,active:true,sedes:{active:true}}}))fail("El laboratorio de destino no está activo.");
   await movement(source.id,{type:"TRANSFER_IN",quantity:q,transitDelta:q.negated(),reason,transferItemId:item.id});
   let destination=source;
   if(action==="receive"){
    const identity={resourceCode:code,laboratorySiteCode:transfer.destinationSiteCode,laboratoryCode:transfer.destinationCode,lotCode:source.lotCode,unitCode:source.unitCode};
    destination=await tx.stock.findFirst({where:identity})??await tx.stock.create({data:identity});
   }
   await movement(destination.id,{type:"TRANSFER_IN",quantity:q,availableDelta:q,reason,transferItemId:item.id});
   await tx.transferItem.update({where:{id:item.id},data:{receivedQuantity:action==="receive"?q:"0"}});
   await tx.transfer.update({where:{id},data:{status:action==="receive"?"RECEIVED":"REJECTED",receivedAt:new Date(),receivedByCountry:session.userCountry,receivedByDocumentType:session.userDocumentType,receivedByDocumentNumber:session.userDocumentNumber,receptionNotes:reason}});
   result={transferId:id,quantity:q.toString(),destinationStock:destination.id,status:action==="receive"?"RECEIVED":"REJECTED"};
  }else if(action==="finish"){
   const id=Number(input.processId);if(!Number.isSafeInteger(id)||id<1)fail("Selecciona un mantenimiento válido.");
   const item=await tx.maintenanceItem.findUnique({where:{id},include:{stockIdRef:true,maintenanceIdRef:true}});
   if(!item||item.stockIdRef.resourceCode!==code||!laboratoryAllowed(scope,item.stockIdRef.laboratorySiteCode,item.stockIdRef.laboratoryCode))fail("El mantenimiento está fuera de tu alcance.");
   if(item.maintenanceIdRef.status!=="IN_PROGRESS")fail("El mantenimiento ya no está en curso.");
   const movements=await tx.inventoryMovement.aggregate({where:{maintenanceItemId:id,type:"MAINTENANCE_IN"},_sum:{quantity:true}});
   const remaining=item.quantity.minus(movements._sum.quantity??0);
   if(!remaining.greaterThan(0)||item.stockIdRef.inMaintenance.lessThan(remaining))fail("El detalle ya fue finalizado o su saldo requiere revisión.");
   await movement(item.stockId,{type:"MAINTENANCE_IN",quantity:remaining,availableDelta:remaining,maintenanceDelta:remaining.negated(),reason,maintenanceItemId:id});
   const items=await tx.maintenanceItem.findMany({where:{maintenanceId:item.maintenanceId},include:{fromInventoryMovementMaintenanceItemId:{where:{type:"MAINTENANCE_IN"}}}});
   if(items.every(detail=>detail.fromInventoryMovementMaintenanceItemId.reduce((sum,m)=>sum.plus(m.quantity),new Prisma.Decimal(0)).equals(detail.quantity)))await tx.maintenance.update({where:{id:item.maintenanceId},data:{status:"COMPLETED",endedAt:new Date()}});
   result={maintenanceId:item.maintenanceId,detailId:id,quantity:remaining.toString()};
  }else{
   const stockId=Number(input.stockId);if(!Number.isSafeInteger(stockId)||stockId<1)fail("Selecciona una existencia válida.");
   const stock=await tx.stock.findFirst({where:{id:stockId,resourceCode:code,...stockScope}});if(!stock)fail("La existencia está fuera de tu alcance.");
   const q=new Prisma.Decimal(positiveQuantity(text(input,"quantity",15,true)));
   if(stock.unitCode&&!q.equals(1))fail("Una unidad individual se gestiona completa, con cantidad 1.");
   if(stock.available.lessThan(q))fail(`Solo hay ${stock.available.toString()} ${resource.unit} disponibles en esa existencia. Recarga y ajusta la cantidad.`);
   if(action==="maintenance"){
    if(!resource.returnable)fail("Los consumibles no se envían a mantenimiento.");
    if(input.maintenanceType!=="PREVENTIVE"&&input.maintenanceType!=="CORRECTIVE")fail("Selecciona el tipo de mantenimiento.");
    const maintenance=await tx.maintenance.create({data:{...registeredBy,type:input.maintenanceType,status:"IN_PROGRESS",startedAt:new Date(),technician:text(input,"technician",200)||null,description:reason}});
    const item=await tx.maintenanceItem.create({data:{maintenanceId:maintenance.id,stockId:stock.id,quantity:q,notes:reason}});
    await movement(stock.id,{type:"MAINTENANCE_OUT",quantity:q,availableDelta:q.negated(),maintenanceDelta:q,reason,maintenanceItemId:item.id});result={maintenanceId:maintenance.id,detailId:item.id,quantity:q.toString(),stockId:stock.id};
   }else if(action==="retire"){
    if(input.confirm!=="yes")fail("Confirma la baja de las unidades seleccionadas.");
    const retirement=await tx.retirement.create({data:{...registeredBy,reason}});
    const item=await tx.retirementItem.create({data:{retirementId:retirement.id,stockId:stock.id,quantity:q,notes:reason}});
    await movement(stock.id,{type:"RETIREMENT",quantity:q,availableDelta:q.negated(),retiredDelta:q,reason,retirementItemId:item.id});result={retirementId:retirement.id,quantity:q.toString(),stockId:stock.id};
   }else{
    const destinationSite=text(input,"destinationSite",30,true),destinationCode=text(input,"destinationCode",40,true);
    if(destinationSite===stock.laboratorySiteCode&&destinationCode===stock.laboratoryCode)fail("Selecciona un laboratorio de destino diferente al origen.");
    if(!await tx.laboratory.findFirst({where:{siteCode:destinationSite,code:destinationCode,active:true,sedes:{active:true}}}))fail("El laboratorio de destino no está activo.");
    const [{dispatchedAt}]=await tx.$queryRaw<{dispatchedAt:Date}[]>`SELECT clock_timestamp()::timestamptz(3) AS "dispatchedAt"`;
    const transfer=await tx.transfer.create({data:{requestedAt:dispatchedAt,originSiteCode:stock.laboratorySiteCode,originCode:stock.laboratoryCode,destinationSiteCode:destinationSite,destinationCode,requestedByCountry:session.userCountry,requestedByDocumentType:session.userDocumentType,requestedByDocumentNumber:session.userDocumentNumber,contextId:context.id,notes:reason,status:"IN_TRANSIT",sentAt:dispatchedAt}});
    const item=await tx.transferItem.create({data:{transferId:transfer.id,stockId:stock.id,quantity:q,notes:reason}});
    await movement(stock.id,{type:"TRANSFER_OUT",quantity:q,availableDelta:q.negated(),transitDelta:q,reason,transferItemId:item.id});result={transferId:transfer.id,quantity:q.toString(),destinationSite,destinationCode,status:"IN_TRANSIT"};
   }
  }
  await tx.auditEntry.create({data:{action:"INVENTORY_ACTION",entity:"recursos",entityId:code,referenceLabel:`${code} — ${resource.name}`.slice(0,250),userCountry:session.userCountry,userDocumentType:session.userDocumentType,userDocumentNumber:session.userDocumentNumber,sessionId:session.id,contextId:context.id,operationId:operation.id,before,after:result,detail:{requestKey:key,digest,action,reason}}});
  return {operationId:operation.id,repeated:false};
 },{timeout:20000});
}
