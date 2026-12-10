"use server";
import {revalidatePath} from "next/cache";
import {requireSession} from "@/lib/security/admin-session";
import {previewInventoryImport,commitInventoryImport,type ImportPreview} from "@/lib/inventory/bulk";
import {MAX_IMPORT_BYTES} from "@/lib/inventory/bulk-parser";
import {InventoryInputError} from "@/lib/inventory/validation";
export type BulkState={ok:boolean;message:string;preview?:ImportPreview;count?:number};
export async function inventoryImportAction(data:FormData):Promise<BulkState>{
 const {session,context}=await requireSession();
 try{const file=data.get("file");if(!(file instanceof File)||!file.name.toLowerCase().endsWith(".csv")||!file.size||file.size>MAX_IMPORT_BYTES)throw new InventoryInputError("Selecciona un archivo CSV de hasta 8 MB.");
 let source:string;try{source=new TextDecoder("utf-8",{fatal:true}).decode(await file.arrayBuffer());}catch{throw new InventoryInputError("Guarda el archivo como CSV UTF-8 desde Excel.");}
 const site=String(data.get("site")??""),laboratory=String(data.get("laboratory")??""),batch=String(data.get("batch")??""),actor={sessionId:session.id,contextId:context.id};
 if(data.get("mode")==="preview")return {ok:true,message:"Revisión completada.",preview:await previewInventoryImport(actor,source,site,laboratory,batch)};
 if(data.get("mode")!=="commit"||data.get("confirm")!=="yes")throw new InventoryInputError("Revisa el archivo y confirma la importación.");
 const result=await commitInventoryImport(actor,source,site,laboratory,batch);revalidatePath("/areas/inventario");revalidatePath("/admin");return {ok:true,message:`${result.repeated?"Esta carga ya estaba registrada":"Importación completada"}: ${result.count} recursos.`,count:result.count};
 }catch(error){return {ok:false,message:error instanceof InventoryInputError?error.message:"No se completó la importación. No se guardaron cambios parciales; revisa códigos y series duplicados o vuelve a revisar el archivo."};}
}
