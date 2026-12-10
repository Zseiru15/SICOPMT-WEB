"use client";
import {InventoryImport} from "./inventory-import";
import { useActionState, useEffect, useRef, useState } from "react";
import type { ComponentProps } from "react";
import { createResourceAction, receiveStockAction } from "@/app/actions/inventory";
import { Button } from "@/components/ui/button";
import { Icon } from "@/components/ui/icon";
import { TextField } from "@/components/ui/text-field";
import { SelectField } from "@/components/ui/select-field";
import { Notice } from "@/components/ui/notice";
import styles from "./inventory-write.module.css";
type Options = {
 canCreate: boolean; canCreateLot: boolean; canReadLot: boolean;
 categories: { code: string; name: string; kind: string }[];
 subcategories: { code: string; name: string; categoryCode: string }[];
 laboratories: { site: string; code: string; name: string; siteName: string }[];
 resources: { code: string; name: string; tracking: string }[];
 createRequest: string; entryRequest: string;
};
export function InventoryWriteControls(props: Options) {
 return <div className={styles.toolbar}>
  {props.canCreate && <WriteDialog {...props} mode="create" requestId={props.createRequest}/>}
  <WriteDialog {...props} mode="entry" requestId={props.entryRequest}/>
  {props.canCreate&&<InventoryImport categories={props.categories} subcategories={props.subcategories} laboratories={props.laboratories}/>}
 </div>;
}
function WriteDialog({ mode, requestId, ...options }: Options & { mode: "create" | "entry"; requestId: string }) {
 const dialog = useRef<HTMLDialogElement>(null);
 const [instance,setInstance] = useState(requestId);
 const [opened,setOpened] = useState(false);
 const title = mode==="create" ? "Registrar recurso" : "Ingresar existencias";
 return <>
  <Button type="button" variant={mode==="create" ? "primary" : "secondary"} onClick={()=>{setInstance(crypto.randomUUID());setOpened(true);dialog.current?.showModal();}} disabled={!options.laboratories.length} aria-haspopup="dialog"><Icon name={mode==="create" ? "plus" : "box"} size={18}/>{title}</Button>
  <dialog ref={dialog} className={styles.dialog} aria-labelledby={`inventory-${mode}-title`} onClose={()=>setOpened(false)} onClick={event=>{if(event.target!==event.currentTarget)return;const bounds=event.currentTarget.getBoundingClientRect();if(event.clientX<bounds.left||event.clientX>bounds.right||event.clientY<bounds.top||event.clientY>bounds.bottom)dialog.current?.close();}}>
   <header className={styles.header}><div><p>INVENTARIO</p><h2 id={`inventory-${mode}-title`}>{title}</h2></div><Button type="button" variant="ghost" aria-label={`Cerrar ${title.toLowerCase()}`} onClick={()=>dialog.current?.close()}><Icon name="close"/></Button></header>
   {opened && <WriteForm key={instance} {...options} mode={mode} requestId={instance} onClose={()=>dialog.current?.close()}/>}
  </dialog>
 </>;
}
function WriteForm({ mode, requestId, onClose, ...options }: Omit<Options,"createRequest"|"entryRequest"> & { mode:"create"|"entry"; requestId:string; onClose:()=>void }) {
 const [state,action,pending] = useActionState(mode==="create" ? createResourceAction : receiveStockAction,{ ok:false,message:"" });
 const firstLab = options.laboratories[0];
 const [values,setValues] = useState<Record<string,string>>({ tracking:"QUANTITY",returnable:"yes",unit:"unidad",quantity:"1",lotMode:"none",site:firstLab?.site??"",laboratory:firstLab?.code??"" });
 const form = useRef<HTMLFormElement>(null);
 // React resets native selects after an action; keep their visible state aligned
 // with the controlled draft, including when server validation rejects a field.
 useEffect(()=>{
  if(!state.message)return;
  const frame = requestAnimationFrame(()=>form.current?.querySelectorAll("select").forEach(select=>{select.value=values[select.name]??"";}));
  return ()=>cancelAnimationFrame(frame);
 },[state,values]);
 const set = (key:string,value:string) => setValues(previous=>({...previous,[key]:value}));
 const category = options.categories.find(item=>item.code===values.category);
 const resource = options.resources.find(item=>item.code===values.code);
 const individual = (mode==="create" ? values.tracking : resource?.tracking)==="INDIVIDUAL";
 const input = (key:string,label:string,props:Partial<ComponentProps<typeof TextField>>={}) => <TextField {...props} id={`${mode}-${key}`} name={key} label={label} value={values[key]??""} onChange={event=>set(key,event.target.value)}/>;
 const sites = [...new Map(options.laboratories.map(lab=>[lab.site,lab.siteName])).entries()];
 if(state.ok) return <div className={styles.form}>
  <Notice tone="success">{state.message}</Notice>
  <p className={styles.intro}>Cantidad ingresada: {values.quantity}. Destino: {options.laboratories.find(lab=>lab.site===values.site && lab.code===values.laboratory)?.name} · {values.site}.</p>
  <div className={styles.footer}><Button type="button" variant="secondary" onClick={onClose}>Cerrar</Button></div>
 </div>;
 return <form ref={form} action={action} onReset={event=>event.preventDefault()} className={styles.form}>
  <input type="hidden" name="requestId" value={requestId}/>
  <p className={styles.intro}>{mode==="create" ? "Crea el catálogo del recurso y registra su primer ingreso al laboratorio en una sola operación." : "Añade unidades o cantidades a un recurso existente. Cada ingreso conserva su fecha, responsable y observaciones."}</p>
  <fieldset disabled={pending || state.ok} className={styles.fieldset}>
   <legend>{mode==="create" ? "Información del recurso" : "Recurso que ingresa"}</legend>
   <div className={styles.grid}>
    {input("code","Código del recurso",{required:true,maxLength:60,pattern:"[A-Za-z0-9][A-Za-z0-9._\\-]*",list:mode==="entry" ? "inventory-entry-resources" : undefined,hint:mode==="entry" ? "Busca o escribe el código exacto del recurso." : "Código único que se conservará aunque cambie de laboratorio."})}
    {mode==="entry" && <datalist id="inventory-entry-resources">{options.resources.map(item=><option key={item.code} value={item.code}>{item.name}</option>)}</datalist>}
    {mode==="entry" && <p className={styles.selection}>{resource ? `${resource.name} · ${individual ? "Seguimiento individual" : "Por cantidad"}` : "Selecciona un recurso de la lista o escribe su código. El servidor validará su disponibilidad y seguimiento."}</p>}
    {mode==="create" && <>
     {input("name","Nombre",{required:true,maxLength:180})}
     <SelectField id="create-category" name="category" label="Categoría" value={values.category??""} required onChange={event=>{const code=event.target.value;const consumable=options.categories.find(item=>item.code===code)?.kind==="CONSUMIBLE";setValues(previous=>({...previous,category:code,subcategory:"",...(consumable ? {tracking:"QUANTITY",returnable:"no",serials:""} : {})}));}}><option value="">Selecciona una categoría</option>{options.categories.map(item=><option key={item.code} value={item.code}>{item.name}</option>)}</SelectField>
     <SelectField id="create-subcategory" name="subcategory" label="Subcategoría (opcional)" value={values.subcategory??""} onChange={event=>set("subcategory",event.target.value)}><option value="">Sin subcategoría</option>{options.subcategories.filter(item=>item.categoryCode===values.category).map(item=><option key={item.code} value={item.code}>{item.name}</option>)}</SelectField>
     <SelectField id="create-tracking" name="tracking" label="Seguimiento" value={values.tracking} onChange={event=>{set("tracking",event.target.value);set("serials","");}}><option value="QUANTITY">Por cantidad</option>{category?.kind!=="CONSUMIBLE" && <option value="INDIVIDUAL">Cada unidad por separado</option>}</SelectField>
     <SelectField id="create-returnable" name="returnable" label="¿Requiere devolución?" value={values.returnable} onChange={event=>set("returnable",event.target.value)}><option value="no">No, se consume al entregarlo</option>{category?.kind!=="CONSUMIBLE" && <option value="yes">Sí, es retornable</option>}</SelectField>
     {input("unit","Unidad de medida",{required:true,maxLength:30,placeholder:"unidad, metro, litro…"})}
     {input("minimumStock","Existencia mínima (opcional)",{type:"number",min:"0",step:"0.001"})}
     {input("brand","Marca (opcional)",{maxLength:100})}
     {input("model","Modelo (opcional)",{maxLength:100})}
     <label className={styles.wide}>Descripción (opcional)<textarea name="description" maxLength={4000} rows={3} value={values.description??""} onChange={event=>set("description",event.target.value)}/></label>
    </>}
   </div>
  </fieldset>
  <fieldset disabled={pending || state.ok} className={styles.fieldset}>
   <legend>{mode==="create" ? "Primer ingreso" : "Datos del ingreso"}</legend>
   <div className={styles.grid}>
    <SelectField id={`${mode}-site`} name="site" label="Sede de destino" value={values.site} required onChange={event=>{const site=event.target.value;setValues(previous=>({...previous,site,laboratory:options.laboratories.find(lab=>lab.site===site)?.code??""}));}}>{sites.map(([code,name])=><option key={code} value={code}>{name}</option>)}</SelectField>
    <SelectField id={`${mode}-laboratory`} name="laboratory" label="Laboratorio de destino" value={values.laboratory} required onChange={event=>set("laboratory",event.target.value)}>{options.laboratories.filter(lab=>lab.site===values.site).map(lab=><option key={lab.code} value={lab.code}>{lab.name}</option>)}</SelectField>
    {input("quantity",individual ? "Cantidad de unidades" : "Cantidad recibida",{required:true,type:"number",min:individual ? "1" : "0.001",max:individual ? "100" : "99999999999.999",step:individual ? "1" : "0.001",hint:individual ? "Se generará un código único por unidad. Máximo 100 por ingreso." : "Admite hasta tres decimales."})}
    {input("acquiredAt","Fecha de adquisición (opcional)",{type:"date"})}
    {(individual || (mode==="entry" && !resource)) && <label className={styles.wide}>Series individuales (opcional)<textarea name="serials" rows={3} maxLength={12500} placeholder="Una serie por línea" value={values.serials??""} onChange={event=>set("serials",event.target.value)}/><small>Una serie por cada unidad, o todas vacías. Solo aplica al seguimiento individual.</small></label>}
    <SelectField id={`${mode}-lot-mode`} name="lotMode" label="Lote" value={values.lotMode} onChange={event=>set("lotMode",event.target.value)}><option value="none">Sin lote</option>{options.canCreateLot && <option value="new">Crear nuevo lote</option>}{options.canReadLot && mode==="entry" && <option value="existing">Usar lote existente</option>}</SelectField>
    {values.lotMode==="existing" && input("lotCode","Código del lote existente",{required:true,maxLength:100,hint:"Debe pertenecer al mismo recurso."})}
    {values.lotMode==="new" && <>
     {input("manufacturerCode","Lote del fabricante (opcional)",{maxLength:120})}
     {input("manufacturedAt","Fecha de fabricación (opcional)",{type:"date"})}
     {input("expiresAt","Fecha de vencimiento (opcional)",{type:"date",min:values.manufacturedAt||undefined})}
     <p className={styles.selection}>El sistema asignará un código interno al lote. Su código no cambia con los traslados.</p>
    </>}
    <label className={styles.wide}>Motivo y observaciones del ingreso<textarea name="reason" required maxLength={2000} rows={3} placeholder="Compra, donación, ingreso inicial…" value={values.reason??""} onChange={event=>set("reason",event.target.value)}/></label>
   </div>
  </fieldset>
  {state.message && <Notice tone={state.ok ? "success" : "warning"}>{state.message}</Notice>}
  <footer className={styles.footer}><Button type="button" variant="ghost" onClick={onClose}>{state.ok ? "Cerrar" : "Cancelar"}</Button>{!state.ok && <Button type="submit" disabled={pending}>{pending ? "Guardando…" : mode==="create" ? "Registrar recurso e ingreso" : "Guardar ingreso"}</Button>}</footer>
 </form>;
}
