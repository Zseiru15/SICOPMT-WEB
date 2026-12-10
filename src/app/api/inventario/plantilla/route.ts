import {requireSession} from "@/lib/security/admin-session";
import {IMPORT_HEADERS} from "@/lib/inventory/bulk-parser";
import {csvRow} from "@/lib/inventory/csv";
export async function GET(){const {permissions}=await requireSession();const headers={"Cache-Control":"private, no-store","X-Content-Type-Options":"nosniff"};
 if(!["recursos.leer","recursos.crear","existencias.actualizar.ajustar"].every(permission=>permissions.has(permission)))return Response.json({message:"No tienes permiso para importar recursos."},{status:403,headers});
 return new Response("\uFEFF"+csvRow([...IMPORT_HEADERS]),{headers:{...headers,"Content-Type":"text/csv; charset=utf-8","Content-Disposition":'attachment; filename="plantilla-recursos.csv"'}});
}
