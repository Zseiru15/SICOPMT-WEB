import "server-only";
import nodemailer from "nodemailer";
import { writeFile, mkdir } from "node:fs/promises";
export function recoveryMailConfigured(): boolean {
 return Boolean(process.env.SMTP_HOST&&process.env.SMTP_USER&&process.env.SMTP_PASSWORD&&process.env.SMTP_FROM&&process.env.RECOVERY_BASE_URL);
}
export async function sendPasswordRecovery(email: string,token: string): Promise<void> {
 if(!recoveryMailConfigured()) throw new Error("Mail is not configured");
 const base=new URL(process.env.RECOVERY_BASE_URL!);
 if(base.username||base.password||!['http:','https:'].includes(base.protocol)||(process.env.NODE_ENV==='production'&&base.protocol!=='https:'))throw new Error("Invalid recovery origin");
 const url=new URL('/restablecer-contrasena',base);url.hash=`token=${token}`;
 const port=Number(process.env.SMTP_PORT||587);if(!Number.isInteger(port)||port<1||port>65535)throw new Error("Invalid SMTP port");
 const transport=nodemailer.createTransport({host:process.env.SMTP_HOST!,port,secure:port===465,requireTLS:port!==465,auth:{user:process.env.SMTP_USER!,pass:process.env.SMTP_PASSWORD!},connectionTimeout:10000,greetingTimeout:10000,socketTimeout:15000,logger:false,debug:false,disableFileAccess:true,disableUrlAccess:true});
 const result=await transport.sendMail({from:process.env.SMTP_FROM!,to:email,subject:'Restablece tu contraseña de SICOPMT WEB',text:`Solicitaste restablecer tu contraseña de SICOPMT WEB.\n\nAbre este enlace antes de 30 minutos:\n${url.href}\n\nEl enlace solo puede utilizarse una vez. Si no lo solicitaste, ignora este mensaje. Tu contraseña no ha cambiado.`});
 if(process.env.SMTP_TEST_MODE==='true'){
  const preview=nodemailer.getTestMessageUrl(result);
  if(preview){try{await mkdir('.local-import',{recursive:true});await writeFile('.local-import/mail-test-preview.txt',String(preview),'utf8');}catch{/* La copia de diagnóstico no invalida un mensaje ya aceptado por SMTP. */}}
 }
}
