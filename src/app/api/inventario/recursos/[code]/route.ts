import { requireSession } from "@/lib/security/admin-session";
import { isDetailSection,readResourceDetail } from "@/lib/inventory/details";
import { InventoryInputError } from "@/lib/inventory/validation";
const headers={"Cache-Control":"private, no-store"};
export async function GET(request:Request,{params}:{params:Promise<{code:string}>}){
 const {session,context}=await requireSession();
 const {code}=await params,url=new URL(request.url),section=url.searchParams.get("seccion")??"general",raw=url.searchParams.get("cursor"),cursor=raw?Number(raw):null;
 if(!isDetailSection(section)||(cursor!==null&&(!Number.isSafeInteger(cursor)||cursor<1)))return Response.json({message:"Consulta inválida."},{status:400,headers});
 try{return Response.json(await readResourceDetail({sessionId:session.id,contextId:context.id},code,section,cursor),{headers});}
 catch(error){return Response.json({message:error instanceof InventoryInputError?error.message:"No se pudo cargar el detalle. Inténtalo de nuevo."},{status:error instanceof InventoryInputError?403:500,headers});}
}
