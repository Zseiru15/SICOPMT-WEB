"use client";
import Link from "next/link";
import { useActionState,useSyncExternalStore } from "react";
import { requestRecoveryAction,resetPasswordAction } from "@/app/actions/password-recovery";
import { TextField } from "@/components/ui/text-field";
import { SelectField } from "@/components/ui/select-field";
import { Button } from "@/components/ui/button";
import { Notice } from "@/components/ui/notice";
import type { DocumentOptions } from "@/lib/identity/document-options";
import styles from "./login-form.module.css";
const initial={ok:false,message:''};
export function RequestRecoveryForm({countries,types,configured,testMode}:{configured:boolean;testMode:boolean}&DocumentOptions){
 const [state,action,pending]=useActionState(requestRecoveryAction,initial);
 return <form action={action} className={styles.form}>{!configured&&<Notice tone="warning">El correo de recuperación aún está pendiente de configuración. Puedes solicitar asistencia al administrador.</Notice>}{testMode&&<Notice>Modo de pruebas: los mensajes se capturan en el buzón de pruebas y no se entregan a los correos institucionales.</Notice>}<div className={styles.documentSelectors}><SelectField id="recovery-country" name="documentCountry" label="País del documento" defaultValue="CO" required>{countries.map(item=><option key={item.code} value={item.code}>{item.name}</option>)}</SelectField><SelectField id="recovery-type" name="documentType" label="Tipo de documento" defaultValue="CC" required>{types.map(item=><option key={item.code} value={item.code}>{item.shortName}</option>)}</SelectField></div><TextField id="recovery-number" name="documentNumber" label="Número de documento" maxLength={30} autoComplete="username" required/><TextField id="recovery-email" name="email" label="Correo registrado" type="email" maxLength={254} autoComplete="email" required/><Button type="submit" disabled={pending||!configured}>{pending?'Procesando solicitud…':'Solicitar enlace de recuperación'}</Button>{state.message&&<Notice tone={state.ok?'info':'warning'}>{state.message}</Notice>}<Link href="/login" style={{color:'var(--primary)',fontSize:'.8rem'}}>Volver al inicio de sesión</Link></form>;
}
const subscribeHash=(callback:()=>void)=>{window.addEventListener('hashchange',callback);return()=>window.removeEventListener('hashchange',callback);};
export function ResetPasswordForm(){
 const fragment=useSyncExternalStore(subscribeHash,()=>window.location.hash,()=> '');
 const token=new URLSearchParams(fragment.slice(1)).get('token')??'';
 const [state,action,pending]=useActionState(resetPasswordAction,initial);
 if(state.ok)return <div className={styles.form}><Notice>{state.message}</Notice><Link href="/login" style={{color:'var(--primary)'}}>Iniciar sesión</Link></div>;
 return <form action={action} className={styles.form}>{!/^[A-Za-z0-9_-]{43}$/.test(token)?<Notice tone="warning">Abre el enlace completo recibido por correo para continuar.</Notice>:<><input type="hidden" name="token" value={token}/><TextField id="reset-password" name="password" label="Nueva contraseña" type="password" minLength={8} maxLength={128} autoComplete="new-password" hint="Entre 8 y 128 caracteres, con mayúsculas, minúsculas, números y símbolos." required/><TextField id="reset-confirmation" name="confirmation" label="Confirmar nueva contraseña" type="password" minLength={8} maxLength={128} autoComplete="new-password" required/><Button type="submit" disabled={pending}>{pending?'Restableciendo…':'Guardar nueva contraseña'}</Button></>}{state.message&&<Notice tone="warning">{state.message}</Notice>}<Link href="/recuperar-contrasena" style={{color:'var(--primary)',fontSize:'.8rem'}}>Solicitar un nuevo enlace</Link><Link href="/login" style={{color:'var(--primary)',fontSize:'.8rem'}}>Volver al inicio de sesión</Link></form>;
}
