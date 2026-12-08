"use server";
import { revalidatePath } from "next/cache";
import { requireSession } from "@/lib/security/admin-session";
import { InventoryInputError, writeInventory, type InventoryWriteState } from "@/lib/inventory/write";
async function save(mode: "create" | "entry", formData: FormData): Promise<InventoryWriteState> {
 const { session, context } = await requireSession();
 const input: Record<string,string> = {};
 for (const [key,value] of formData) if (typeof value==="string" && !key.startsWith("$ACTION_")) input[key] = value;
 try {
  const result = await writeInventory(mode,{ sessionId: session.id, contextId: context.id },input);
  revalidatePath("/areas/inventario");
  revalidatePath("/admin");
  return { ok: true, message: `${result.repeated ? "Esta operación ya estaba registrada" : "Registro guardado"}. Recurso ${result.resourceCode} · Operación ${result.operationId}.`, ...result };
 } catch (error) {
  if (error instanceof InventoryInputError) return { ok: false, message: error.message };
  const code = error && typeof error==="object" && "code" in error ? error.code : "";
  return { ok: false, message: code==="P2002" ? "El código o una de las series ya está registrado. Revisa los datos antes de guardar." : "No se pudo completar el registro. No se guardaron cambios parciales; revisa los datos e intenta de nuevo." };
 }
}
export async function createResourceAction(_state: InventoryWriteState, formData: FormData) { return save("create",formData); }
export async function receiveStockAction(_state: InventoryWriteState, formData: FormData) { return save("entry",formData); }
