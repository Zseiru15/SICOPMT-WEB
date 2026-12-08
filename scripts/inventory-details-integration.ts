import "dotenv/config";
import assert from "node:assert/strict";
import { randomBytes,randomUUID } from "node:crypto";
import { getDatabase } from "../src/lib/database/client";
import { readResourceDetail,readResourceImage,maximumImageBytes } from "../src/lib/inventory/details";
import { InventoryInputError } from "../src/lib/inventory/validation";
async function main(){
 const url=new URL(process.env.DATABASE_URL??"");assert.equal(url.pathname,"/sicopmt_auth_test");assert.notEqual(url.port||"5432","5432");
 const db=getDatabase();
 try{
  const role=await db.role.findUniqueOrThrow({where:{key:"ADMIN_INSTITUCIONAL"}});
  await db.rolePermission.upsert({where:{roleCode_permissionCode:{roleCode:role.code,permissionCode:"movimientos.leer"}},update:{},create:{roleCode:role.code,permissionCode:"movimientos.leer"}});
  const makeActor=async(document:string,assignmentId:number)=>{const session=await db.session.create({data:{userDocumentNumber:document,tokenHash:randomBytes(32).toString("hex"),expiresAt:new Date(Date.now()+3600000)}});const context=await db.sessionContext.create({data:{sessionId:session.id,assignmentId}});return {sessionId:session.id,contextId:context.id};};
  const adminAssignment=await db.userRole.findFirstOrThrow({where:{roleCode:role.code,userDocumentNumber:"9900000081"}});const actor=await makeActor("9900000081",adminAssignment.id);
  const localAssignment=await db.userRole.findFirstOrThrow({where:{userDocumentNumber:"9900000082",laboratorySiteCode:"YOPAL"}});const local=await makeActor("9900000082",localAssignment.id);
  for(const permissionCode of ["existencias.leer","movimientos.leer","lotes.leer"])await db.rolePermission.upsert({where:{roleCode_permissionCode:{roleCode:localAssignment.roleCode,permissionCode}},update:{},create:{roleCode:localAssignment.roleCode,permissionCode}});
  const passwordHash=(await db.user.findFirstOrThrow({where:{documentNumber:"9900000001"}})).passwordHash!;
  const readRole=await db.role.create({data:{key:"DETAIL_ONLY_TEST",name:"Consulta básica de prueba"}});await db.rolePermission.create({data:{roleCode:readRole.code,permissionCode:"recursos.leer"}});
  await db.user.create({data:{documentNumber:"9900000084",name:"Consulta ficticia",email:"consulta@example.invalid",active:true,passwordHash,profileStatus:"COMPLETE"}});
  const readAssignment=await db.userRole.create({data:{roleCode:readRole.code,userDocumentNumber:"9900000084",laboratorySiteCode:"YOPAL",laboratoryCode:"ELEC-01"}});const restricted=await makeActor("9900000084",readAssignment.id);
  const category=await db.resourceCategory.findUniqueOrThrow({where:{kind:"EQUIPO"}});
  await db.resource.create({data:{code:"DETAIL-OTHER",name:"Recurso externo ficticio",categoryCode:category.code,tracking:"QUANTITY",returnable:true,unit:"unidad"}});
  await db.stock.create({data:{resourceCode:"DETAIL-OTHER",laboratorySiteCode:"OTHER",laboratoryCode:"LAB-2"}});
  await db.$transaction(async tx=>{const operation=await tx.systemOperation.create({data:{description:"Paginación ficticia de detalle"}});for(let index=0;index<25;index++){const lot=await tx.resourceLot.create({data:{resourceCode:"WRITE-QTY",notes:`Lote de detalle ${index}`}});const stock=await tx.stock.create({data:{resourceCode:"WRITE-QTY",laboratorySiteCode:"YOPAL",laboratoryCode:"ELEC-01",lotCode:lot.code}});await tx.inventoryMovement.create({data:{type:"ENTRY",quantity:"1",availableDelta:"1",reason:`Movimiento ficticio ${index}`,operationId:operation.id,idempotencyKey:randomUUID(),stockId:stock.id,actorDocumentNumber:"9900000081",contextId:actor.contextId}});}});
  const content=Buffer.from("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aC1sAAAAASUVORK5CYII=","base64");
  let sampleImage=0;
  for(let index=0;index<10;index++){const image=await db.image.create({data:{content,mimeType:"image/png",originalName:`Prueba visual ${index+1}.png`,uploadedByCountry:"CO",uploadedByDocumentType:"CC",uploadedByDocumentNumber:"9900000081"}});await db.imageResource.create({data:{code:"WRITE-QTY",imageId:image.id}});sampleImage=image.id;}
  const makeImage=async(mimeType:string,name:string,sizeBytes?:number)=>db.image.create({data:{content:sizeBytes!==undefined?Buffer.alloc(sizeBytes):content,mimeType,originalName:name,uploadedByCountry:"CO",uploadedByDocumentType:"CC",uploadedByDocumentNumber:"9900000081"}});
  await assert.rejects(makeImage("image/svg+xml","No admitida.svg"));const svg={id:-1};
  const large=await makeImage("image/png","No admitida por tamaño.png",maximumImageBytes+1);await db.imageResource.create({data:{code:"WRITE-QTY",imageId:large.id}});
  const unit=await db.resourceUnit.create({data:{resourceCode:"WRITE-IND"}});await db.stock.create({data:{resourceCode:"WRITE-IND",laboratorySiteCode:"OTHER",laboratoryCode:"LAB-2",unitCode:unit.code}});const other=await makeImage("image/png","Unidad de otro laboratorio.png");await db.imageResourceUnit.create({data:{code:unit.code,imageId:other.id}});
  const general=await readResourceDetail(restricted,"WRITE-QTY","general");assert.equal(general.general?.Código,"WRITE-QTY");
  await assert.rejects(readResourceDetail(restricted,"WRITE-QTY","existencias"),InventoryInputError);await assert.rejects(readResourceDetail(restricted,"WRITE-QTY","movimientos"),InventoryInputError);
  await assert.rejects(readResourceDetail(local,"DETAIL-OTHER","general"),InventoryInputError);await assert.rejects(readResourceDetail(local,"DETAIL-OTHER","imagenes"),InventoryInputError);
  const stocks=await readResourceDetail(local,"WRITE-QTY","existencias");assert.equal(stocks.stocks?.length,20);assert.ok(stocks.nextCursor);const moreStocks=await readResourceDetail(local,"WRITE-QTY","existencias",stocks.nextCursor);assert.equal(moreStocks.stocks?.length,6);assert.ok(moreStocks.stocks?.every(item=>!stocks.stocks?.some(previous=>previous.id===item.id)));
  const history=await readResourceDetail(local,"WRITE-QTY","movimientos");assert.equal(history.movements?.length,20);assert.ok(history.nextCursor);const moreHistory=await readResourceDetail(local,"WRITE-QTY","movimientos",history.nextCursor);assert.ok(moreHistory.movements?.length);assert.ok(moreHistory.movements?.every(item=>!history.movements?.some(previous=>previous.id===item.id)));assert.ok(history.movements?.every(item=>item.location.includes("YOPAL")));
  const images=await readResourceDetail(local,"WRITE-QTY","imagenes");assert.equal(images.images?.length,8);assert.ok(images.nextCursor);const moreImages=await readResourceDetail(local,"WRITE-QTY","imagenes",images.nextCursor);assert.equal(moreImages.images?.length,2);assert.ok(![...images.images!,...moreImages.images!].some(item=>item.id===svg.id||item.id===large.id));
  assert.equal((await readResourceDetail(local,"WRITE-IND","imagenes")).images?.length,0);assert.ok((await readResourceDetail(actor,"WRITE-IND","imagenes")).images?.some(image=>image.id===other.id));
  const binary=await readResourceImage(local,"WRITE-QTY",sampleImage);assert.deepEqual(Buffer.from(binary.content),content);assert.equal(binary.mimeType,"image/png");
  await assert.rejects(readResourceImage(local,"WRITE-IND",sampleImage),InventoryInputError);await assert.rejects(readResourceImage(local,"WRITE-IND",other.id),InventoryInputError);await assert.rejects(readResourceImage(actor,"WRITE-QTY",svg.id),InventoryInputError);await assert.rejects(readResourceImage(actor,"WRITE-QTY",large.id),InventoryInputError);
  await db.session.update({where:{id:local.sessionId},data:{revokedAt:new Date()}});await assert.rejects(readResourceDetail(local,"WRITE-QTY","general"),InventoryInputError);
  console.log("Detalle: permisos independientes, alcance por laboratorio, paginación sin duplicados, metadatos sin binarios, imágenes originales privadas, formato/tamaño y sesión revocada correctos.");
 }finally{await db.$disconnect();}
}
main().catch(error=>{console.error(error);process.exitCode=1;});
