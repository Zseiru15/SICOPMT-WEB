import type { Prisma,PrismaClient } from "@/generated/prisma/client";
type Database=PrismaClient|Prisma.TransactionClient;
export async function inventoryIndicatorDates(db:Database,codes:string[],scope:Prisma.StockWhereInput,stockRead:boolean,lotRead:boolean){
 if(!stockRead||!codes.length)return new Map<string,{lotExpiresAt:string|null;unitExpiresAt:string|null;unitMaintenanceDueAt:string|null}>();
 const operational:Prisma.StockWhereInput={AND:[scope,{OR:[{available:{gt:0}},{onLoan:{gt:0}},{inMaintenance:{gt:0}},{inTransit:{gt:0}}]}]};
 // At most one aggregated result per resource; no queries or full unit lists per row.
 const [units,lots]=await Promise.all([
  db.resourceUnit.groupBy({by:["resourceCode"],where:{resourceCode:{in:codes},active:true,existencias:{some:operational}},_min:{expiresAt:true,maintenanceDueAt:true}}),
  lotRead?db.resourceLot.groupBy({by:["resourceCode"],where:{resourceCode:{in:codes},existencias_existencias_lote_codigoTolotes_recursos:{some:operational}},_min:{expiresAt:true}}):Promise.resolve([]),
 ]);
 const dates=new Map(codes.map(code=>[code,{lotExpiresAt:null as string|null,unitExpiresAt:null as string|null,unitMaintenanceDueAt:null as string|null}]));
 for(const row of units){const target=dates.get(row.resourceCode)!;target.unitExpiresAt=row._min.expiresAt?.toISOString().slice(0,10)??null;target.unitMaintenanceDueAt=row._min.maintenanceDueAt?.toISOString()??null;}
 for(const row of lots)dates.get(row.resourceCode)!.lotExpiresAt=row._min.expiresAt?.toISOString().slice(0,10)??null;
 return dates;
}
