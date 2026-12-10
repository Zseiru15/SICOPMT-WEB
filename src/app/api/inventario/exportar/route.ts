import {requireSession} from "@/lib/security/admin-session";
import {exportInventory} from "@/lib/inventory/export";
import {InventoryInputError} from "@/lib/inventory/validation";
const headers={"Cache-Control":"private, no-store","X-Content-Type-Options":"nosniff"};
export async function GET(request:Request){
 const {session,context}=await requireSession();
 const search=new URL(request.url).searchParams;
 const input=Object.fromEntries(["q","categoria","estado","disponibilidad","sede","laboratorio"].map(key=>[key,(search.get(key)??"").slice(0,300)]));
 try{const result=await exportInventory({sessionId:session.id,contextId:context.id},input);return new Response(result.csv,{headers:{...headers,"Content-Type":"text/csv; charset=utf-8","Content-Disposition":`attachment; filename="${result.filename}"`}});}
 catch(error){return Response.json({message:error instanceof InventoryInputError?error.message:"No se pudo exportar el inventario. Inténtalo de nuevo."},{status:error instanceof InventoryInputError?400:500,headers});}
}
