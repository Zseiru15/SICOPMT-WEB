import "server-only";
import Link from "next/link";
import { getDatabase } from "@/lib/db";
import { requireSession } from "@/lib/security/admin-session";
import { inventoryScope } from "@/lib/inventory/scope";
import styles from "./inventory-write.module.css";
export async function InventoryTransferInbox(){
 const {assignment,permissions}=await requireSession();const scope=inventoryScope(assignment);
 if(!scope||!["traslados.leer","traslados.actualizar.recibir","recursos.leer","existencias.leer"].every(permission=>permissions.has(permission)))return null;
 const transfers=await getDatabase().transfer.findMany({where:{status:"IN_TRANSIT",...(!scope.global?{destinationSiteCode:scope.site!,...(scope.laboratory?{destinationCode:scope.laboratory}:{})}:{})},include:{fromTransferItemTransferId:{include:{stockIdRef:{include:{recursos:{select:{name:true}}}}}}},orderBy:{id:"asc"},take:50});
 if(!transfers.length)return null;
 return <section className={styles.inbox} aria-label="Traslados pendientes de recepción"><details><summary>Traslados por recibir ({transfers.length}{transfers.length===50?"+":""})</summary><p>Revisa las unidades y las observaciones del emisor antes de aceptar o rechazar. Se muestran hasta 50 pendientes.</p>{transfers.map(transfer=><article key={transfer.id}><strong>Traslado #{transfer.id} · {transfer.originSiteCode}/{transfer.originCode} → {transfer.destinationSiteCode}/{transfer.destinationCode}</strong>{transfer.fromTransferItemTransferId.map(item=><p key={item.id}>{item.stockIdRef.recursos.name} · {item.quantity.toString()} · {item.stockIdRef.unitCode??item.stockIdRef.lotCode??"Por cantidad"}</p>)}{transfer.fromTransferItemTransferId.length===1?<div><Link prefetch={false} href={`/areas/inventario/gestionar?accion=receive&recurso=${encodeURIComponent(transfer.fromTransferItemTransferId[0].stockIdRef.resourceCode)}&proceso=${transfer.id}`}>Revisar y recibir</Link><Link prefetch={false} href={`/areas/inventario/gestionar?accion=reject&recurso=${encodeURIComponent(transfer.fromTransferItemTransferId[0].stockIdRef.resourceCode)}&proceso=${transfer.id}`}>Rechazar</Link></div>:<p>Este traslado agrupado requiere revisión administrativa.</p>}</article>)}</details></section>;
}
