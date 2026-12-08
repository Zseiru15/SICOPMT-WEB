import 'dotenv/config';
import nodemailer from 'nodemailer';
import {readFile,writeFile,mkdir} from 'node:fs/promises';
if(process.env.SMTP_HOST&&process.env.SMTP_USER&&process.env.SMTP_PASSWORD){console.log('Ya hay una cuenta SMTP configurada; no se modificó.');process.exit(0);}
try{
 const account=await nodemailer.createTestAccount();
 let content=await readFile('.env','utf8');
 const fields={SMTP_HOST:account.smtp.host,SMTP_PORT:String(account.smtp.port),SMTP_USER:account.user,SMTP_PASSWORD:account.pass,SMTP_FROM:`SICOPMT WEB pruebas <${account.user}>`,SMTP_TEST_MODE:'true',RECOVERY_BASE_URL:'http://127.0.0.1:3000'};
 for(const [key,value] of Object.entries(fields)){const line=key+'='+JSON.stringify(value);const pattern=new RegExp('^'+key+'=.*$','m');content=pattern.test(content)?content.replace(pattern,line):content+'\n'+line;}
 await mkdir('.local-import',{recursive:true});
 await writeFile('.local-import/mail-test-account.json',JSON.stringify({service:'Ethereal',web:account.web,user:account.user,password:account.pass,onlyTestMessages:true},null,2));
 await writeFile('.env',content+'\n');
 console.log('Cuenta de correo de pruebas creada. Credenciales guardadas localmente, sin mostrarlas.');
 const transport=nodemailer.createTransport({host:account.smtp.host,port:account.smtp.port,secure:account.smtp.secure,requireTLS:!account.smtp.secure,auth:{user:account.user,pass:account.pass},connectionTimeout:10000,greetingTimeout:10000,socketTimeout:10000});
 await transport.verify();
 console.log('Conexión SMTP validada. No se envió ningún correo.');
}catch{console.error('No se pudo completar la configuración o validación SMTP. No se muestran credenciales.');process.exitCode=1;}
