import type {Prisma} from "@/generated/prisma/client";
import {getDatabase} from "@/lib/database/client";
import {inventoryActor} from "./access";
import {inventoryListFilters,inventoryListWhere} from "./list-query";
import {inventoryPriorityPage} from "./priority-page";
import {inventoryIndicatorDates} from "./indicator-dates";
import {inventoryIndicators} from "./indicators";
import {csvRow} from "./csv";
import {fail} from "./validation";
export const MAXIMUM_EXPORT_RESOURCES=5000;
export async function exportInventory(actor:{sessionId:number;contextId:number},input:Record<string,string>){
 return getDatabase().$transaction(async tx=>{
 const {session,context,scope,permissions}=await inventoryActor(tx,actor,["recursos.leer"]);
 const lock=await tx.$queryRaw<{locked:boolean}[]>`SELECT pg_try_advisory_xact_lock(hashtextextended(${`inventory-export:${session.id}`},0)) AS locked`;
 if(!lock[0].locked)fail("Ya hay una exportación en curso. Espera a que termine.");
 const stockRead=permissions.has("existencias.leer"),lotRead=permissions.has("lotes.leer");
 const selectedSite=scope.global?(input.sede??""):"",selectedLab=!scope.laboratory?(input.laboratorio??""):"";
 if(selectedSite&&!await tx.site.findUnique({where:{code:selectedSite},select:{code:true}}))fail("La sede no es válida.");
 let lab:{siteCode:string;code:string}|null=null;
 if(selectedLab){let pair:unknown;try{pair=JSON.parse(selectedLab);}catch{fail("El laboratorio no es válido.");}
 if(!Array.isArray(pair)||pair.length!==2||pair.some(value=>typeof value!=="string"))fail("El laboratorio no es válido.");
 lab=await tx.laboratory.findFirst({where:{siteCode:pair[0],code:pair[1],...(!scope.global?{siteCode:scope.site!}:selectedSite?{siteCode:selectedSite}:{})},select:{siteCode:true,code:true}});if(!lab)fail("El laboratorio está fuera del alcance seleccionado.");}
 const site=lab?.siteCode??(!scope.global?scope.site!:selectedSite||undefined),laboratory=scope.laboratory??lab?.code??undefined;
 const stockScope:Prisma.StockWhereInput={...(site?{laboratorySiteCode:site}:{}),...(laboratory?{laboratoryCode:laboratory}:{})};
 const base:Prisma.ResourceWhereInput=scope.global&&!site&&!laboratory?{}:{existencias:{some:stockScope}};
 const filters=inventoryListFilters(input),where={AND:inventoryListWhere(base,stockScope,stockRead,filters)};
 const total=await tx.resource.count({where});
 if(total>MAXIMUM_EXPORT_RESOURCES)fail(`La exportación admite hasta ${MAXIMUM_EXPORT_RESOURCES} recursos. Aplica filtros para reducir los ${total} resultados.`);
 const now=new Date(),codes=await inventoryPriorityPage(tx,{...filters,global:scope.global,site,laboratory,stockRead,lotRead,page:1,pageSize:total,now});
 const columns=["Código","Nombre","Categoría","Estado","Seguimiento","Unidad","Marca","Modelo",...(stockRead?["Disponible","Ubicaciones"]:[]),"Avisos","Vencimiento del recurso","Mantenimiento del recurso (Colombia)"];
 let csv="\uFEFF"+csvRow(columns);
 for(let offset=0;offset<codes.length;offset+=250){
 const batch=codes.slice(offset,offset+250);
 const resources=await tx.resource.findMany({where:{AND:[where,{code:{in:batch}}]},include:{categorias_recursos:{select:{name:true}},existencias:{where:stockRead?stockScope:{id:-1},select:{available:true,laboratorySiteCode:true,laboratorios:{select:{name:true}}}}}});
 const dates=await inventoryIndicatorDates(tx,resources.filter(resource=>resource.active).map(resource=>resource.code),stockScope,stockRead,lotRead);
 const byCode=new Map(resources.map(resource=>[resource.code,resource]));
 for(const code of batch){const resource=byCode.get(code);if(!resource)continue;
 const available=stockRead?resource.existencias.reduce((sum,stock)=>sum+Number(stock.available),0):null;
 const alerts=inventoryIndicators({active:resource.active,available,minimumStock:resource.minimumStock===null?null:Number(resource.minimumStock),expiresAt:resource.expiresAt?.toISOString(),maintenanceDueAt:resource.maintenanceDueAt?.toISOString(),...dates.get(code)},now);
 const due=resource.maintenanceDueAt?new Intl.DateTimeFormat("es-CO",{timeZone:"America/Bogota",dateStyle:"short",timeStyle:"short"}).format(resource.maintenanceDueAt):"";
 csv+=csvRow([code,resource.name,resource.categorias_recursos.name,resource.active?"Activo":"Inactivo",resource.tracking==="INDIVIDUAL"?"Individual":"Por cantidad",resource.unit,resource.brand,resource.model,...(stockRead?[available,[...new Set(resource.existencias.map(stock=>`${stock.laboratorios.name} · ${stock.laboratorySiteCode}`))].join(" | ")]:[]),alerts.map(alert=>alert.label).join(" | "),resource.expiresAt?.toISOString().slice(0,10)??"",due]);
 }
 }
 await tx.auditEntry.create({data:{action:"INVENTORY_EXPORTED",entity:"recursos",referenceLabel:`Exportación CSV de ${total} recursos`,userCountry:session.userCountry,userDocumentType:session.userDocumentType,userDocumentNumber:session.userDocumentNumber,sessionId:session.id,contextId:context.id,detail:{format:"CSV",count:total,filters:{...filters,site:site??null,laboratory:laboratory??null},source:"inventario"}}});
 return {csv,count:total,filename:`inventario-${now.toISOString().slice(0,10)}.csv`};
 },{isolationLevel:"RepeatableRead",timeout:30000,maxWait:5000});
}
