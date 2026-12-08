import type { Prisma } from "@/generated/prisma/client";
import { assignmentAvailable } from "@/lib/security/role-context";
import { inventoryScope } from "./scope";
import { InventoryInputError } from "./validation";
export async function inventoryActor(tx: Prisma.TransactionClient, actor: {sessionId:number;contextId:number}, required: string[]) {
 await tx.$queryRaw`SELECT id FROM sesiones WHERE id=${actor.sessionId} FOR SHARE`;
 const session=await tx.session.findFirst({where:{id:actor.sessionId,endedAt:null,revokedAt:null,expiresAt:{gt:new Date()},usuarios:{active:true}}});
 const context=await tx.sessionContext.findFirst({where:{id:actor.contextId,sessionId:actor.sessionId,endedAt:null},include:{assignmentIdRef:{include:{roles:true,sedes:true,laboratorios:true}}}});
 if(!session||!context||!assignmentAvailable(context.assignmentIdRef)) throw new InventoryInputError("La sesión o el rol ya no están disponibles. Vuelve a iniciar sesión.");
 const scope=inventoryScope(context.assignmentIdRef);
 const permissions=new Set((await tx.$queryRaw<{permiso:string}[]>`SELECT permiso FROM vista_permisos_contexto WHERE contexto_id=${context.id}`).map(row=>row.permiso));
 if(!scope||required.some(permission=>!permissions.has(permission))) throw new InventoryInputError("Tu rol actual no tiene permiso para realizar esta operación.");
 const stockScope: Prisma.StockWhereInput=scope.global?{}:{laboratorySiteCode:scope.site!,...(scope.laboratory?{laboratoryCode:scope.laboratory}:{})};
 return {session,context,scope,permissions,stockScope};
}
