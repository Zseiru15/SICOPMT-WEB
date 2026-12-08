import { config } from 'dotenv';
import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
config({quiet:true});
try {
 const url=new URL(process.env.DATABASE_URL);
 if(!['127.0.0.1','localhost'].includes(url.hostname)||url.pathname!='/sicopmt_web')throw new Error('Unexpected database');
 const dir=path.resolve('.local-import/backups');await mkdir(dir,{recursive:true});
 const file=path.join(dir,`before-legacy-${new Date().toISOString().replaceAll(':','-')}.dump`);
 const result=spawnSync('C:\\Program Files\\PostgreSQL\\17\\bin\\pg_dump.exe',['--format=custom','--file',file],{windowsHide:true,encoding:'utf8',timeout:30000,env:{...process.env,PGHOST:url.hostname,PGPORT:url.port||'5432',PGUSER:decodeURIComponent(url.username),PGPASSWORD:decodeURIComponent(url.password),PGDATABASE:'sicopmt_web'}});
 if(result.status!==0)throw new Error('Backup failed');
 console.log('Respaldo local creado antes de modificar la base. Sin credenciales en la salida.');
}catch{console.error('No se pudo crear el respaldo. No continuar con la importación.');process.exitCode=1;}
