"use server";
import { revalidatePath } from "next/cache";
import { requireSession } from "@/lib/security/admin-session";
import { InventoryInputError } from "@/lib/inventory/validation";
import { isInventoryOperation, operateInventory } from "@/lib/inventory/operations";
export type OperationState={ok:boolean;message:string};
export async function inventoryOperationAction(_state:OperationState,formData:FormData):Promise<OperationState>{
 const {session,context}=await requireSession();
 const input:Record<string,string>={};for(const [key,value]of formData)if(typeof value==="string"&&!key.startsWith("$ACTION_"))input[key]=value;
 if(!isInventoryOperation(input.action))return {ok:false,message:"La acción no está disponible."};
 try{
  const result=await operateInventory(input.action,{sessionId:session.id,contextId:context.id},input);
  revalidatePath("/areas/inventario");revalidatePath("/admin");
  return {ok:true,message:`${result.repeated?"La operación ya estaba registrada":"Operación guardada"}. Registro de trazabilidad ${result.operationId}.`};
 }catch(error){return {ok:false,message:error instanceof InventoryInputError?error.message:"No se completó la operación. No se guardaron cambios parciales; revisa los datos y vuelve a intentarlo."};}
}
