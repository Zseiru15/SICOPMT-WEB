import { Suspense } from "react";
import { InventoryOperationPage } from "@/components/inventory/inventory-operation-page";
import type { InventorySearch } from "@/components/inventory/inventory-view";
export const metadata={title:"Gestionar recurso | SICOPMT WEB"};
export default function Page(props:{searchParams:Promise<InventorySearch>}){return <Suspense fallback={<p>Cargando la operación del inventario…</p>}><InventoryOperationPage {...props}/></Suspense>;}
