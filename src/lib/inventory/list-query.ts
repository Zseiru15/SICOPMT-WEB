import type {Prisma} from "@/generated/prisma/client";
export type InventoryListFilters={q:string;kind:string;status:string;availability:string};
export function inventoryListFilters(input:Record<string,string|undefined>):InventoryListFilters{
 return {q:(input.q??"").trim().slice(0,180),kind:["EQUIPO","CONSUMIBLE","EXTRA"].includes(input.categoria??"")?input.categoria!:"",status:["activo","inactivo"].includes(input.estado??"")?input.estado!:"",availability:["disponible","prestado","mantenimiento"].includes(input.disponibilidad??"")?input.disponibilidad!:""};
}
export function inventoryListWhere(base:Prisma.ResourceWhereInput,scope:Prisma.StockWhereInput,stockRead:boolean,{q,kind,status,availability}:InventoryListFilters){
 const conditions:Prisma.ResourceWhereInput[]=[base];
 if(q)conditions.push({OR:["code","name","brand","model","serialNumber"].map(field=>({[field]:{contains:q,mode:"insensitive"}}))});
 if(kind==="EQUIPO"||kind==="CONSUMIBLE"||kind==="EXTRA")conditions.push({categorias_recursos:{kind}});
 if(status)conditions.push({active:status==="activo"});
 if(stockRead&&availability){const state:Prisma.StockWhereInput=availability==="disponible"?{available:{gt:0}}:availability==="prestado"?{onLoan:{gt:0}}:{inMaintenance:{gt:0}};conditions.push({existencias:{some:{AND:[scope,state]}}});}
 return conditions;
}
