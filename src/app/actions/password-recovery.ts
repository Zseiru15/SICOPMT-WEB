"use server";
import { requestPasswordRecovery,completePasswordRecovery } from "@/lib/security/password-recovery";
import { recoveryMailConfigured,sendPasswordRecovery } from "@/lib/security/recovery-mail";
import { passwordMeetsPolicy } from "@/lib/security/password";
export type RecoveryState={ok:boolean;message:string};
const value=(data:FormData,key:string)=>typeof data.get(key)==='string'?data.get(key) as string:'';
export async function requestRecoveryAction(_state:RecoveryState,data:FormData):Promise<RecoveryState>{
 if(!recoveryMailConfigured())return {ok:false,message:'El envío de recuperación todavía no está configurado. Contacta al administrador para solicitar recuperación asistida.'};
 try{await requestPasswordRecovery({documentCountry:value(data,'documentCountry').trim().toUpperCase(),documentType:value(data,'documentType').trim().toUpperCase(),documentNumber:value(data,'documentNumber').trim(),email:value(data,'email')},sendPasswordRecovery);return {ok:true,message:'Si los datos coinciden con una cuenta habilitada, recibirás un enlace temporal. Si no aparece, revisa el correo no deseado o contacta al administrador.'};}
 catch{return {ok:false,message:'No pudimos procesar la solicitud en este momento. Inténtalo más tarde.'};}
}
export async function resetPasswordAction(_state:RecoveryState,data:FormData):Promise<RecoveryState>{
 const password=value(data,'password');
 if(password!==value(data,'confirmation'))return {ok:false,message:'Las contraseñas no coinciden.'};
 if(!passwordMeetsPolicy(password))return {ok:false,message:'Usa entre 8 y 128 caracteres, con mayúsculas, minúsculas, números y símbolos.'};
 try{const ok=await completePasswordRecovery(value(data,'token'),password);return {ok,message:ok?'Tu contraseña fue restablecida. Se cerraron las sesiones anteriores; inicia sesión con tu nueva contraseña.':'El enlace no es válido, ya se utilizó o venció. Solicita uno nuevo.'};}
 catch{return {ok:false,message:'No pudimos restablecer la contraseña. Inténtalo más tarde.'};}
}
