"use client";
import { useActionState, useRef, useState } from "react";
import type { ComponentProps } from "react";
import type { InventoryOperation } from "@/lib/inventory/operations";
import { operationTitles } from "@/lib/inventory/operation-labels";
import { inventoryOperationAction } from "@/app/actions/inventory-operations";
import Link from "next/link";
import { TextField } from "@/components/ui/text-field";
import { SelectField } from "@/components/ui/select-field";
import { Button } from "@/components/ui/button";
import { Notice } from "@/components/ui/notice";
import styles from "./inventory-write.module.css";
export type OperationFormOptions={action:InventoryOperation;requestId:string;processId:string;resource:{code:string;name:string;version:string;unit:string;category:string;individual:boolean;draft:Record<string,string>};stocks:{id:number;label:string;available:string;individual:boolean;site:string;laboratory:string}[];laboratories:{site:string;code:string;name:string}[];subcategories:{code:string;name:string}[];processes:{id:number;label:string;description:string}[]};

export function InventoryOperationForm(options:OperationFormOptions){
 const {resource,action}=options;
 const [state,save,pending]=useActionState(inventoryOperationAction,{ok:false,message:""});
 const form=useRef<HTMLFormElement>(null);
 const [values,setValues]=useState<Record<string,string>>({...resource.draft,stockId:String(options.stocks[0]?.id??""),quantity:"1",maintenanceType:"CORRECTIVE",processId:options.processId||String(options.processes[0]?.id??""),destinationSite:options.laboratories[0]?.site??"",destinationCode:options.laboratories[0]?.code??"",confirm:""});
 const set=(key:string,value:string)=>setValues(previous=>({...previous,[key]:value}));
 const field=(key:string,label:string,props:Partial<ComponentProps<typeof TextField>>={})=><TextField {...props} id={`operation-${key}`} name={key} label={label} value={values[key]??""} onChange={event=>set(key,event.target.value)}/>;
 const stock=options.stocks.find(item=>String(item.id)===values.stockId);
 const selectedProcess=options.processes.find(item=>String(item.id)===values.processId);
 const stockAction=["maintenance","retire","transfer"].includes(action),processAction=["finish","receive","reject"].includes(action);
 const blocked=(stockAction&&!options.stocks.length)||(processAction&&!options.processes.length)||(action==="transfer"&&!options.laboratories.length);
 if(state.ok)return <div className={styles.form}><Notice tone="success">{state.message}</Notice><p>{operationTitles[action]} · {resource.code} — {resource.name}</p><Link href="/areas/inventario">Volver al inventario</Link></div>;
 return <form ref={form} action={save} className={styles.form} onReset={event=>{event.preventDefault();requestAnimationFrame(()=>form.current?.querySelectorAll("select").forEach(select=>{select.value=values[select.name]??"";}));}}>
  <input type="hidden" name="action" value={action}/><input type="hidden" name="requestId" value={options.requestId}/><input type="hidden" name="code" value={resource.code}/><input type="hidden" name="version" value={resource.version}/>
  <p className={styles.intro}>{resource.code} — {resource.name} · {resource.category} · {resource.individual?"Seguimiento individual":"Seguimiento por cantidad"}</p>
  {blocked&&<Notice tone="warning">No hay existencias o procesos disponibles para esta acción en tu alcance.</Notice>}
  <fieldset disabled={pending||blocked} className={styles.fieldset}><div className={styles.grid}>
   {action==="edit"&&<>
    {field("name","Nombre",{required:true,maxLength:180})}{field("brand","Marca (opcional)",{maxLength:100})}{field("model","Modelo (opcional)",{maxLength:100})}
    <SelectField id="operation-subcategory" name="subcategory" label="Subcategoría" value={values.subcategory??""} onChange={event=>set("subcategory",event.target.value)}><option value="">Sin subcategoría</option>{options.subcategories.map(item=><option key={item.code} value={item.code}>{item.name}</option>)}</SelectField>
    {field("minimumStock","Existencia mínima (opcional)",{type:"number",min:"0",step:"0.001"})}{field("expiresAt","Vencimiento del recurso (opcional)",{type:"date"})}{field("maintenanceDueAt","Próximo mantenimiento (opcional)",{type:"date"})}
    <label className={styles.wide}>Descripción<textarea name="description" rows={3} maxLength={4000} value={values.description??""} onChange={event=>set("description",event.target.value)}/></label>
    <p className={styles.selection}>Se conservan el código, la categoría, el seguimiento y la unidad de medida del recurso.</p>
   </>}
   {stockAction&&<>
    <SelectField id="operation-stock" name="stockId" label="Existencia de origen" value={values.stockId} required onChange={event=>set("stockId",event.target.value)}>{options.stocks.map(item=><option key={item.id} value={item.id}>{item.label} · Disponible: {item.available} {resource.unit}</option>)}</SelectField>
    {field("quantity",stock?.individual?"Unidad completa":"Cantidad",{required:true,type:"number",min:stock?.individual?"1":"0.001",max:stock?.available,step:stock?.individual?"1":"0.001",hint:stock?.individual?"La unidad seleccionada se gestiona completa.":`Disponible al abrir la vista: ${stock?.available??"0"} ${resource.unit}. Se comprobará nuevamente al guardar.`})}
   </>}
   {action==="maintenance"&&<><SelectField id="operation-maintenance-type" name="maintenanceType" label="Tipo de mantenimiento" value={values.maintenanceType} onChange={event=>set("maintenanceType",event.target.value)}><option value="CORRECTIVE">Correctivo</option><option value="PREVENTIVE">Preventivo</option></SelectField>{field("technician","Técnico o responsable (opcional)",{maxLength:200})}<p className={styles.selection}>La cantidad seleccionada dejará de estar disponible hasta finalizar su mantenimiento.</p></>}
   {action==="transfer"&&<>
    <SelectField id="operation-destination-site" name="destinationSite" label="Sede de destino" value={values.destinationSite} onChange={event=>{const site=event.target.value;setValues(previous=>({...previous,destinationSite:site,destinationCode:options.laboratories.find(item=>item.site===site)?.code??""}));}}>{[...new Set(options.laboratories.map(item=>item.site))].map(site=><option key={site} value={site}>{site}</option>)}</SelectField>
    <SelectField id="operation-destination-code" name="destinationCode" label="Laboratorio de destino" value={values.destinationCode} onChange={event=>set("destinationCode",event.target.value)}>{options.laboratories.filter(item=>item.site===values.destinationSite).map(item=><option key={item.code} value={item.code}>{item.name}</option>)}</SelectField>
    <p className={styles.selection}>El destino debe ser diferente al origen. Las unidades permanecerán en tránsito hasta que otro responsable las reciba.</p>
   </>}
   {processAction&&<><SelectField id="operation-process" name="processId" label={action==="finish"?"Detalle de mantenimiento":"Traslado pendiente"} value={values.processId} required onChange={event=>set("processId",event.target.value)}>{options.processes.map(item=><option key={item.id} value={item.id}>{item.label}</option>)}</SelectField><p className={styles.selection}>{selectedProcess?.description}</p></>}
   {action==="retire"&&<p className={styles.selection}>La baja retira físicamente la cantidad seleccionada y conserva su historial. Solo se utilizan existencias disponibles; si están en mantenimiento, finaliza primero su revisión.</p>}
   {action==="deactivate"&&<p className={styles.selection}>El recurso quedará inactivo en el catálogo. No se eliminarán registros ni se modificarán sus cantidades. No puede tener procesos pendientes.</p>}
   {action==="activate"&&<p className={styles.selection}>El recurso volverá a estar activo. Las unidades dadas de baja no recuperarán disponibilidad.</p>}
   {action==="finish"&&<p className={styles.selection}>Se devolverá a disponibilidad toda la cantidad pendiente del detalle seleccionado, conservando los demás mantenimientos abiertos.</p>}
   {action==="reject"&&<p className={styles.selection}>Las unidades volverán a disponibilidad en el laboratorio de origen. Describe el motivo del rechazo.</p>}
   <label className={styles.wide}>{action==="edit"?"Motivo del cambio":"Motivo y observaciones"}<textarea name="reason" required rows={3} maxLength={2000} value={values.reason??""} onChange={event=>set("reason",event.target.value)}/></label>
   {["deactivate","activate","retire","receive","reject"].includes(action)&&<label className={`${styles.wide} ${styles.confirm}`}><input type="checkbox" name="confirm" value="yes" required checked={values.confirm==="yes"} onChange={event=>set("confirm",event.target.checked?"yes":"")}/><span>{action==="receive"?"Revisé las unidades y las observaciones; confirmo la recepción completa.":"Revisé los datos y confirmo esta operación."}</span></label>}
  </div></fieldset>
  {state.message&&<Notice tone="warning">{state.message}</Notice>}
  <footer className={styles.footer}><Link href="/areas/inventario">Cancelar</Link><Button type="submit" disabled={pending||blocked} variant={action==="retire"||action==="deactivate"?"danger":"primary"}>{pending?"Guardando…":operationTitles[action]}</Button></footer>
 </form>;
}
