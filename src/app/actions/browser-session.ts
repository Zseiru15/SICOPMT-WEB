"use server";
import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { signOut } from "@/auth";
import { cancelLoginChallenge } from "@/lib/security/login-service";
export type BrowserResetState={ok:boolean;message:string};
export async function resetBrowserSessionAction():Promise<BrowserResetState>{
 const jar=await cookies();const pending=jar.get('sicopmt.login')?.value;
 let serverClosed=true;
 try{if(pending)await cancelLoginChallenge(pending);}catch{serverClosed=false;}
 try{await signOut({redirect:false});}catch{serverClosed=false;}
 for(const {name} of jar.getAll())if(name==='sicopmt.login'||/^(?:__Secure-|__Host-)?(?:authjs|next-auth)\.(?:session-token|csrf-token|callback-url|pkce\.code_verifier|state|nonce)(?:\.\d+)?$/.test(name)){
  jar.set(name,'',{path:'/',httpOnly:true,sameSite:'lax',secure:name.startsWith('__Secure-')||name.startsWith('__Host-'),expires:new Date(0),maxAge:0});
 }
 revalidatePath('/login');
 return {ok:true,message:serverClosed?'Acceso de este navegador restablecido. Puedes iniciar sesión nuevamente.':'Se limpió el acceso local. No se pudo confirmar el cierre en el servidor; la sesión seguirá su vencimiento normal.'};
}
