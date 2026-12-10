"use client";
import {useRef,useState} from "react";
import {Button} from "@/components/ui/button";
import styles from "./inventory-export.module.css";
export function InventoryExport({filters,count}:{filters:Record<string,string>;count:number}){
 const busy=useRef(false);const [pending,setPending]=useState(false),[message,setMessage]=useState("");
 async function download(){if(busy.current)return;busy.current=true;setPending(true);setMessage("");
 try{const response=await fetch(`/api/inventario/exportar?${new URLSearchParams(filters)}`,{cache:"no-store"});
 if(!response.ok){const error=await response.json().catch(()=>null);throw new Error(error?.message??"No se pudo descargar el archivo.");}
 if(!response.headers.get("content-type")?.startsWith("text/csv"))throw new Error("Tu sesión terminó. Vuelve a iniciar sesión.");
 const url=URL.createObjectURL(await response.blob()),link=document.createElement("a");link.href=url;link.download=response.headers.get("content-disposition")?.match(/filename="([^"]+)"/)?.[1]??"inventario.csv";document.body.append(link);link.click();link.remove();setTimeout(()=>URL.revokeObjectURL(url),1000);setMessage("Archivo CSV descargado.");
 }catch(error){setMessage(error instanceof Error?error.message:"No se pudo descargar el archivo.");}finally{busy.current=false;setPending(false);}}
 return <div className={styles.export}><Button variant="secondary" disabled={pending||count===0} onClick={download} aria-describedby="inventory-export-info">{pending?"Exportando…":"Exportar CSV"}</Button><small id="inventory-export-info">Todos los resultados filtrados, hasta 5.000 recursos. Compatible con Excel.</small>{message&&<p role="status">{message}</p>}</div>;
}
