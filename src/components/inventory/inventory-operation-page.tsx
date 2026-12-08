import "server-only";
import Link from "next/link";
import { randomUUID } from "node:crypto";
import { notFound } from "next/navigation";
import { getDatabase } from "@/lib/db";
import { requireSession } from "@/lib/security/admin-session";
import { inventoryScope } from "@/lib/inventory/scope";
import { isInventoryOperation,operationPermissions } from "@/lib/inventory/operations";
import { operationTitles } from "@/lib/inventory/operation-labels";
import { InventoryOperationForm } from "./inventory-operation-form";
import { PageHeading } from "@/components/layout/page-heading";
import { Notice } from "@/components/ui/notice";
import type { InventorySearch } from "./inventory-view";
import styles from "./inventory-write.module.css";
export async function InventoryOperationPage({searchParams}:{searchParams:Promise<InventorySearch>}){
 const search=await searchParams,action=typeof search.accion==="string"?search.accion:"",code=typeof search.recurso==="string"?search.recurso:"";
 if(!isInventoryOperation(action)||!code||code.length>60)notFound();
 const {assignment,permissions}=await requireSession();const scope=inventoryScope(assignment);
 if(!scope||!["recursos.leer",...operationPermissions[action]].every(permission=>permissions.has(permission)))return <><Notice tone="warning">Tu rol actual no tiene permiso para esta operación.</Notice><Link href="/areas/inventario">Volver al inventario</Link></>;
 const db=getDatabase(),stockScope=scope.global?{}:{laboratorySiteCode:scope.site!,...(scope.laboratory?{laboratoryCode:scope.laboratory}:{})};
 const receiving=action==="receive"||action==="reject";
 const resource=await db.resource.findUnique({where:{code},include:{categorias_recursos:{select:{name:true}},existencias:{where:permissions.has("existencias.leer")?stockScope:{id:-1},include:{laboratorios:{select:{name:true}}}}}});
 if(!resource||(!receiving&&!scope.global&&!await db.stock.findFirst({where:{resourceCode:code,...stockScope}})))notFound();
 if(["edit","deactivate","activate"].includes(action)&&!scope.global&&await db.stock.findFirst({where:{resourceCode:code,NOT:stockScope}}))return <><Notice tone="warning">Este catálogo es compartido con otros laboratorios. Solicita el cambio a un administrador con alcance completo.</Notice><Link href="/areas/inventario">Volver al inventario</Link></>;
 const transfers=receiving?await db.transfer.findMany({where:{status:"IN_TRANSIT",...(!scope.global?{destinationSiteCode:scope.site!,...(scope.laboratory?{destinationCode:scope.laboratory}:{})}:{}),fromTransferItemTransferId:{some:{stockIdRef:{resourceCode:code}}}},include:{fromTransferItemTransferId:{include:{stockIdRef:true}}},orderBy:{id:"asc"}}):[];
 if(receiving&&!transfers.length){
  const completedId=Number(search.proceso);
  if(!Number.isSafeInteger(completedId)||completedId<1||!await db.transfer.findFirst({where:{id:completedId,...(!scope.global?{destinationSiteCode:scope.site!,...(scope.laboratory?{destinationCode:scope.laboratory}:{})}:{}),fromTransferItemTransferId:{some:{stockIdRef:{resourceCode:code}}}}}))notFound();
 }
 const maintenance=action==="finish"?await db.maintenanceItem.findMany({where:{stockIdRef:{resourceCode:code,...stockScope},maintenanceIdRef:{status:"IN_PROGRESS"}},include:{maintenanceIdRef:true,stockIdRef:{include:{laboratorios:{select:{name:true}}}},fromInventoryMovementMaintenanceItemId:{where:{type:"MAINTENANCE_IN"}}},orderBy:{id:"asc"}}):[];
 const processes=receiving?transfers.filter(item=>item.fromTransferItemTransferId.length===1).map(item=>({id:item.id,label:`Traslado #${item.id} · ${item.originSiteCode}/${item.originCode} → ${item.destinationSiteCode}/${item.destinationCode}`,description:`Cantidad: ${item.fromTransferItemTransferId[0].quantity.toString()} ${resource.unit}. Unidad: ${item.fromTransferItemTransferId[0].stockIdRef.unitCode??"por cantidad"}. Lote: ${item.fromTransferItemTransferId[0].stockIdRef.lotCode??"sin lote"}. Observaciones del emisor: ${item.notes??"Sin observaciones"}. Otro responsable debe confirmar la recepción.`})):maintenance.flatMap(item=>{const returned=item.fromInventoryMovementMaintenanceItemId.reduce((sum,m)=>sum+Number(m.quantity),0),remaining=Number(item.quantity)-returned;return remaining>0?[{id:item.id,label:`Mantenimiento #${item.maintenanceId} · ${item.stockIdRef.laboratorios.name} · ${item.stockIdRef.unitCode??item.stockIdRef.lotCode??"Por cantidad"} · Pendiente: ${remaining}`,description:item.maintenanceIdRef.description}]:[];});
 const [laboratories,subcategories]=await Promise.all([action==="transfer"?db.laboratory.findMany({where:{active:true,sedes:{active:true}},select:{siteCode:true,code:true,name:true},orderBy:[{siteCode:"asc"},{name:"asc"}]}):Promise.resolve([]),action==="edit"?db.resourceSubcategory.findMany({where:{categoryCode:resource.categoryCode,active:true},select:{code:true,name:true},orderBy:{name:"asc"}}):Promise.resolve([])]);
 return <><PageHeading role={assignment.roles.name} eyebrow="INVENTARIO" title={operationTitles[action]} description="Revisa los datos antes de confirmar. La operación quedará registrada en el historial."/><section className={styles.operationPanel}><InventoryOperationForm key={`${action}:${code}:${typeof search.proceso==="string"?search.proceso:""}`} action={action} requestId={randomUUID()} processId={typeof search.proceso==="string"?search.proceso:""} resource={{code,name:resource.name,version:resource.updatedAt.toISOString(),unit:resource.unit,category:resource.categorias_recursos.name,individual:resource.tracking==="INDIVIDUAL",draft:{name:resource.name,brand:resource.brand??"",model:resource.model??"",description:resource.description??"",subcategory:resource.subcategoryCode??"",minimumStock:resource.minimumStock?.toString()??"",expiresAt:resource.expiresAt?.toISOString().slice(0,10)??"",maintenanceDueAt:resource.maintenanceDueAt?.toISOString().slice(0,10)??""}}} stocks={resource.existencias.filter(stock=>stock.available.greaterThan(0)).map(stock=>({id:stock.id,label:`${stock.laboratorios.name} · ${stock.laboratorySiteCode} · ${stock.unitCode??stock.lotCode??"Sin lote"}`,available:stock.available.toString(),individual:Boolean(stock.unitCode),site:stock.laboratorySiteCode,laboratory:stock.laboratoryCode}))} laboratories={laboratories.map(lab=>({site:lab.siteCode,code:lab.code,name:lab.name}))} subcategories={subcategories} processes={processes}/></section></>;
}
