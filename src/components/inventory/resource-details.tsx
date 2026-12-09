"use client";
import { useEffect,useId,useState } from "react";
import Image from "next/image";
import { InventoryIndicators } from "./inventory-indicators";
import type { DetailSection,ResourceDetailResponse } from "@/lib/inventory/detail-types";
import { Notice } from "@/components/ui/notice";
import { Button } from "@/components/ui/button";
import styles from "./resource-details.module.css";
type LoadResult={data?:ResourceDetailResponse;error?:string};
const labels:Record<DetailSection,string>={general:"Información general",imagenes:"Imágenes",existencias:"Existencias",movimientos:"Historial de movimientos"};
const formatDate=(value:string)=>new Intl.DateTimeFormat("es-CO",{dateStyle:"medium",timeStyle:"short",timeZone:"America/Bogota"}).format(new Date(value));
export function ResourceDetails({code,stockRead,historyRead}:{code:string;stockRead:boolean;historyRead:boolean}){
 const id=useId(),[tab,setTab]=useState<DetailSection>("general");
 const [cursors,setCursors]=useState<Record<DetailSection,(number|null)[]>>({general:[null],imagenes:[null],existencias:[null],movimientos:[null]});
 const [pages,setPages]=useState<Record<string,LoadResult>>({});
 const cursor=cursors[tab].at(-1)??null,key=`${tab}:${cursor??"first"}`;
 const current=pages[key],data=current?.data;
 const tabs:DetailSection[]=["general","imagenes",...(stockRead?["existencias" as const]:[]),...(historyRead?["movimientos" as const]:[])];
 useEffect(()=>{
  if(pages[key])return;
  const controller=new AbortController();
  const params=new URLSearchParams({seccion:tab});if(cursor)params.set("cursor",String(cursor));
  const remember=(result:LoadResult)=>{if(!controller.signal.aborted)setPages(previous=>({...Object.fromEntries(Object.entries(previous).slice(-7)),[key]:result}));};
  fetch(`/api/inventario/recursos/${encodeURIComponent(code)}?${params}`,{cache:"no-store",credentials:"same-origin",signal:controller.signal}).then(async response=>{
   const result=await response.json().catch(()=>null) as (ResourceDetailResponse&{message?:string})|null;
   if(!response.ok||result?.section!==tab){remember({error:result?.message??"No se pudo cargar la sección. Comprueba tu sesión e inténtalo de nuevo."});return;}
   remember({data:result});
  }).catch(()=>{if(!controller.signal.aborted)remember({error:"No se pudo cargar la sección. Revisa tu conexión y vuelve a intentarlo."});});
  return ()=>controller.abort();
 },[code,cursor,key,pages,tab]);
 return <div className={styles.details}>
  <div className={styles.tabs} role="tablist" aria-label="Detalle del recurso">{tabs.map((section,index)=><button key={section} id={`${id}-${section}`} type="button" role="tab" aria-selected={tab===section} aria-controls={`${id}-panel`} tabIndex={tab===section?0:-1} onClick={()=>setTab(section)} onKeyDown={event=>{let next:number|undefined;if(event.key==="ArrowRight")next=(index+1)%tabs.length;if(event.key==="ArrowLeft")next=(index+tabs.length-1)%tabs.length;if(event.key==="Home")next=0;if(event.key==="End")next=tabs.length-1;if(next!==undefined){event.preventDefault();setTab(tabs[next]);event.currentTarget.parentElement?.querySelectorAll<HTMLButtonElement>('[role="tab"]')[next]?.focus();}}}>{labels[section]}</button>)}</div>
  <section className={styles.panel} id={`${id}-panel`} role="tabpanel" aria-labelledby={`${id}-${tab}`} aria-busy={!current} tabIndex={0}>
   {!current&&<Notice>Cargando {labels[tab].toLowerCase()}…</Notice>}
   {current?.error&&<><Notice tone="warning">{current.error}</Notice><Button variant="secondary" type="button" onClick={()=>setPages(previous=>{const next={...previous};delete next[key];return next;})}>Reintentar</Button></>}
   {data?.general&&<dl className={styles.general}>{Object.entries(data.general).map(([label,value])=><div key={label}><dt>{label}</dt><dd>{value}</dd></div>)}</dl>}
   {data?.stocks&&<><p className={styles.intro}>Existencias de los laboratorios incluidos en tu alcance. Hasta 20 registros por página.</p>{!data.stocks.length?<p className={styles.empty}>No hay existencias registradas en tu alcance.</p>:<div className={styles.cards}>{data.stocks.map(stock=><article className={styles.card} key={stock.id}><h3>{stock.location}</h3><p className={styles.meta}>Lote: {stock.lot} · Unidad física: {stock.unitCode}</p><InventoryIndicators items={stock.attention}/><dl className={styles.balances}>{[["Disponible",stock.available],["Prestado",stock.onLoan],["Mantenimiento",stock.maintenance],["En tránsito",stock.transit],["Baja",stock.retired],["Consumido",stock.consumed]].map(([label,value])=><div key={label}><dt>{label}</dt><dd>{value} <small>{stock.unit}</small></dd></div>)}</dl></article>)}</div>}</>}
   {data?.movements&&<><p className={styles.intro}>Movimientos más recientes primero, limitados a tus laboratorios. Hasta 20 por página.</p>{!data.movements.length?<p className={styles.empty}>Este recurso aún no tiene movimientos en tu alcance.</p>:<ol className={styles.timeline}>{data.movements.map(movement=><li key={movement.id}><article className={styles.card}><div className={styles.eventHeading}><h3>{movement.type}</h3><time dateTime={movement.createdAt}>{formatDate(movement.createdAt)}</time></div><strong>{movement.quantity} {movement.unit}</strong><p>{movement.reason}</p><dl className={styles.general}><div><dt>Registrado por</dt><dd>{movement.actor} · {movement.role}</dd></div><div><dt>Laboratorio</dt><dd>{movement.location}</dd></div><div><dt>Lote / unidad</dt><dd>{movement.lot} / {movement.unitCode}</dd></div><div><dt>Referencia</dt><dd>Movimiento #{movement.id} · Operación #{movement.operationId}<br/>{movement.reference}</dd></div></dl></article></li>)}</ol>}</>}
   {data?.images&&<><p className={styles.intro}>Imágenes vinculadas al recurso y, según tus permisos, a sus lotes y unidades. Se muestran completas, sin recortarlas.</p>{!data.images.length?<p className={styles.empty}>No hay imágenes compatibles asociadas a este recurso en tu alcance.</p>:<div className={styles.gallery}>{data.images.map(image=><figure key={image.id}><a href={image.url} target="_blank" rel="noopener noreferrer" aria-label={`Abrir imagen original: ${image.name}`}><div className={styles.imageFrame}><Image src={image.url} alt={image.name} fill unoptimized loading="lazy" sizes="(max-width:600px) 90vw, 400px"/></div></a><figcaption>{image.name}</figcaption></figure>)}</div>}</>}
   {data&&tab!=="general"&&(cursors[tab].length>1||data.nextCursor!==null)&&<nav className={styles.pagination} aria-label={`Paginación de ${labels[tab].toLowerCase()}`}><Button type="button" variant="secondary" disabled={cursors[tab].length===1} onClick={()=>setCursors(previous=>({...previous,[tab]:previous[tab].slice(0,-1)}))}>Anterior</Button><span>Página {cursors[tab].length}</span><Button type="button" variant="secondary" disabled={data.nextCursor===null} onClick={()=>{const next=data.nextCursor;if(next!==null)setCursors(previous=>({...previous,[tab]:[...previous[tab],next]}));}}>Siguiente</Button></nav>}
  </section>
 </div>;
}
