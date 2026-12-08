"use client";
import {useActionState,useEffect,useRef} from "react";
import {resetBrowserSessionAction} from "@/app/actions/browser-session";
import {Button} from "@/components/ui/button";
import {Icon} from "@/components/ui/icon";
import {Notice} from "@/components/ui/notice";
import styles from "./login-support.module.css";
export function LoginSupport(){
 const dialog=useRef<HTMLDialogElement>(null);
 const [state,action,pending]=useActionState(resetBrowserSessionAction,{ok:false,message:''});
 useEffect(()=>{if(!state.ok)return;try{localStorage.setItem('sicopmt.session.changed',`${Date.now()}-${Math.random()}`);}catch{}},[state]);
 return <div className={styles.support}>
  <Button className={styles.helpButton} type="button" variant="secondary" aria-haspopup="dialog" onClick={()=>dialog.current?.showModal()}><Icon name="refresh" size={18}/>¿Problemas para ingresar?<Icon name="arrow" size={17}/></Button>
  <dialog ref={dialog} onClick={(event)=>{
    if(event.target!==event.currentTarget)return;
    const bounds=event.currentTarget.getBoundingClientRect();
    if(event.clientX<bounds.left||event.clientX>bounds.right||event.clientY<bounds.top||event.clientY>bounds.bottom)event.currentTarget.close();
   }} className={styles.dialog} aria-labelledby="browser-access-title" aria-describedby="browser-access-description">
   <header className={styles.cardHeading}><span className={styles.icon}><Icon name="refresh" size={22}/></span><h2 id="browser-access-title">Restablecer acceso</h2><Button variant="ghost" aria-label="Cerrar ayuda de acceso" onClick={()=>dialog.current?.close()}><Icon name="close" size={20}/></Button></header>
   <p id="browser-access-description">Si quedó una sesión abierta o el acceso se bloqueó, restablécelo desde aquí y vuelve a iniciar sesión.</p>
   <p className={styles.scope}>Solo afecta a este navegador y sus pestañas. No cierra sesiones de otros dispositivos.</p>
   <form action={action}><Button className={styles.resetButton} type="submit" disabled={pending}>{pending?'Restableciendo acceso…':'Restablecer acceso de este navegador'}</Button></form>
   {state.message&&<Notice tone={state.ok?'info':'warning'}>{state.message}</Notice>}
   <Button className={styles.closeButton} type="button" variant="ghost" onClick={()=>dialog.current?.close()}>Volver al login</Button>
  </dialog>
 </div>;
}
