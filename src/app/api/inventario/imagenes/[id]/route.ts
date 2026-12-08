import { requireSession } from "@/lib/security/admin-session";
import { readResourceImage } from "@/lib/inventory/details";
import { InventoryInputError } from "@/lib/inventory/validation";
export async function GET(request:Request,{params}:{params:Promise<{id:string}>}){
 const {session,context}=await requireSession();const {id}=await params,code=new URL(request.url).searchParams.get("recurso")??"";
 try{
  const image=await readResourceImage({sessionId:session.id,contextId:context.id},code,Number(id));
  return new Response(image.content,{headers:{"Content-Type":image.mimeType,"Content-Length":String(image.content.byteLength),"Cache-Control":"private, no-store","X-Content-Type-Options":"nosniff","Content-Disposition":`inline; filename*=UTF-8''${encodeURIComponent(image.originalName)}`}});
 }catch(error){return Response.json({message:error instanceof InventoryInputError?"Imagen no disponible.":"No se pudo cargar la imagen."},{status:error instanceof InventoryInputError?404:500,headers:{"Cache-Control":"private, no-store"}});}
}
