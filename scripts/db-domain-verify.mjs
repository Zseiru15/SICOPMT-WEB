import 'dotenv/config';
import {Client} from 'pg';
import {randomBytes} from 'node:crypto';
import {mkdtemp,readFile,writeFile,rm,readdir} from 'node:fs/promises';
import {spawnSync} from 'node:child_process';
import path from 'node:path';import os from 'node:os';import assert from 'node:assert/strict';
const bin='C:\\Program Files\\PostgreSQL\\17\\bin',port=55438;
const dir=await mkdtemp(path.join(os.tmpdir(),'sicopmt-domain-')),data=path.join(dir,'data'),password=randomBytes(24).toString('hex');
const env={...process.env,PGHOST:'127.0.0.1',PGPORT:String(port),PGUSER:'domain_test',PGPASSWORD:password};let started=false;const clients=[];
function run(exe,args,e=env){const r=spawnSync(path.join(bin,exe+'.exe'),args,{env:e,encoding:'utf8',windowsHide:true,timeout:60000});if(r.status!==0)throw Error(exe+': '+r.stderr);return r;}
function cli(args,database='sicopmt_domain_test'){const r=spawnSync(process.execPath,['node_modules/prisma/build/index.js',...args],{env:{...env,DATABASE_URL:`postgresql://domain_test:${password}@127.0.0.1:${port}/${database}`},encoding:'utf8',windowsHide:true,timeout:60000});if(r.status!==0)throw Error('Prisma: '+r.stderr);return r.stdout;}
async function conn(db){const c=new Client({host:'127.0.0.1',port,user:'domain_test',password,database:db});await c.connect();clients.push(c);return c;}
async function snapshot(c){const m={};for(const [k,s]of Object.entries({columns:`SELECT c.relname table_name,a.attname column_name,format_type(a.atttypid,a.atttypmod) type,a.attnotnull not_null,pg_get_expr(d.adbin,d.adrelid) default_value,a.attgenerated generated,a.attnum position FROM pg_attribute a JOIN pg_class c ON c.oid=a.attrelid LEFT JOIN pg_attrdef d ON d.adrelid=a.attrelid AND d.adnum=a.attnum WHERE c.relnamespace='public'::regnamespace AND c.relkind='r' AND a.attnum>0 AND NOT a.attisdropped ORDER BY c.relname,a.attnum`,constraints:`SELECT conrelid::regclass::text table_name,conname name,contype type,pg_get_constraintdef(oid) definition FROM pg_constraint WHERE connamespace='public'::regnamespace`,indexes:`SELECT tablename table_name,indexname name,indexdef definition FROM pg_indexes WHERE schemaname='public' AND indexname NOT IN(SELECT conname FROM pg_constraint WHERE connamespace='public'::regnamespace)`,views:`SELECT viewname name,definition FROM pg_views WHERE schemaname='public'`,triggers:`SELECT tgrelid::regclass::text table_name,tgname name,pg_get_triggerdef(oid) definition FROM pg_trigger WHERE NOT tgisinternal AND tgrelid IN(SELECT oid FROM pg_class WHERE relnamespace='public'::regnamespace)`,sequences:`SELECT t.relname table_name,a.attname column_name,s.relname name FROM pg_class s JOIN pg_depend d ON d.objid=s.oid AND d.deptype='a' JOIN pg_class t ON t.oid=d.refobjid JOIN pg_attribute a ON a.attrelid=t.oid AND a.attnum=d.refobjsubid WHERE s.relkind='S' AND s.relnamespace='public'::regnamespace`}))m[k]=(await c.query(s)).rows;return m;}
try{
 const source=new URL(process.env.DATABASE_URL);assert.ok(['localhost','127.0.0.1'].includes(source.hostname));assert.equal(source.pathname,'/sicopmt_web');
 const dump=path.join(dir,'source.dump');run('pg_dump',['--format=custom','--file',dump],{...process.env,PGHOST:source.hostname,PGPORT:source.port||'5432',PGUSER:decodeURIComponent(source.username),PGPASSWORD:decodeURIComponent(source.password),PGDATABASE:'sicopmt_web'});
 const pw=path.join(dir,'pw');await writeFile(pw,password);run('initdb',['-D',data,'-U','domain_test','-A','scram-sha-256','--pwfile',pw,'--encoding=UTF8','--locale=C']);await rm(pw);
 run('pg_ctl',['-D',data,'-l',path.join(dir,'log'),'-o',`-p ${port} -h 127.0.0.1`,'-w','start']);started=true;
 const admin=await conn('postgres');await admin.query('CREATE DATABASE sicopmt_domain_test');run('pg_restore',['--no-owner','--no-privileges','--dbname','sicopmt_domain_test',dump]);
 const c=await conn('sicopmt_domain_test');
 const before=(await c.query('SELECT nombre,correo,telefono,contrasena_hash,activo,acceso_total FROM usuarios ORDER BY nombre')).rows;
 const oldMigrations=(await c.query('SELECT migration_name FROM _prisma_migrations WHERE finished_at IS NOT NULL AND rolled_back_at IS NULL')).rows.map(r=>r.migration_name);
 for(const name of (await readdir('prisma/migrations')).filter(n=>/^\d/.test(n)).sort())if(!oldMigrations.includes(name)){
  let fingerprints;
  if(name.includes('primary_keys_first')){fingerprints={};for(const t of(await snapshot(c)).columns.map(x=>x.table_name).filter((x,i,a)=>a.indexOf(x)===i&&x!=='auditoria'))fingerprints[t]=(await c.query(`SELECT md5(to_jsonb(t)::text) h FROM "${t}" t ORDER BY 1`)).rows;}
  try{await c.query(await readFile(`prisma/migrations/${name}/migration.sql`,'utf8'));}catch(e){await c.query('ROLLBACK');throw Error(`Migration ${name}: ${e.message} ${e.where??''}`);}
  if(fingerprints)for(const[t,rows]of Object.entries(fingerprints))assert.deepEqual((await c.query(`SELECT md5(to_jsonb(t)::text) h FROM "${t}" t ORDER BY 1`)).rows,rows,`Reordenamiento conserva ${t}`);
 }
 assert.deepEqual((await c.query('SELECT nombre,correo,telefono,contrasena_hash,activo,acceso_total FROM usuarios ORDER BY nombre')).rows,before);
 await writeFile('.local-import/after-domain-metadata.json',JSON.stringify(await snapshot(c),null,2));
 if(process.argv.includes('--introspect'))await writeFile('.local-import/domain-schema.prisma',cli(['db','pull','--print']));
 if(process.argv.includes('--functional')){const{verifyDomain}=await import('./verify-domain-cases.mjs');await verifyDomain(c,()=>conn('sicopmt_domain_test'));
  const r=spawnSync(process.execPath,['node_modules/tsx/dist/cli.mjs','scripts/db-domain-prisma-verify.ts'],{env:{...env,DATABASE_URL:`postgresql://domain_test:${password}@127.0.0.1:${port}/sicopmt_domain_test`},encoding:'utf8',windowsHide:true,timeout:60000});assert.equal(r.status,0,r.stderr);console.log(r.stdout.trim());
 }
 console.log('Copia migrada correctamente; perfiles, contactos, contraseñas y acceso total conservados.');
 if(process.argv.includes('--schema-export-only')){
  await admin.query('CREATE DATABASE sicopmt_web');const exported=await conn('sicopmt_web');await exported.query(await readFile('prisma/estructura-vacia.sql','utf8'));
  assert.equal((await exported.query("SELECT count(*)::int n FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE' AND table_name<>'_prisma_migrations'")).rows[0].n,59);
  assert.equal((await exported.query('SELECT count(*)::int n FROM usuarios')).rows[0].n,0);
  for(const table of ['paises','tipos_documento'])assert.equal(Number((await exported.query(`SELECT count(*) n FROM ${table}`)).rows[0].n),Number((await c.query(`SELECT count(*) n FROM ${table}`)).rows[0].n));
  cli(['migrate','status'],'sicopmt_web');console.log('SQL vacío: 59 tablas, sin usuarios y con historial Prisma válido.');
 }
 if(process.argv.includes('--fresh')){
  await admin.query('CREATE DATABASE sicopmt_web');cli(['migrate','deploy'],'sicopmt_web');
  const scriptEnv={...env,DATABASE_URL:`postgresql://domain_test:${password}@127.0.0.1:${port}/sicopmt_web`};
  for(let i=0;i<2;i++)for(const file of ['scripts/legacy/import-base.ts','scripts/legacy/bootstrap-administrator.ts','scripts/db-verify.ts']){
   const r=spawnSync(process.execPath,['node_modules/tsx/dist/cli.mjs',file,'--apply'],{env:scriptEnv,encoding:'utf8',windowsHide:true,timeout:60000});assert.equal(r.status,0,`Script aislado ${file}: ${r.stderr}`);
  }
  console.log('Instalación desde cero, importación repetida sin duplicados y lectura/escritura Prisma: correctas.');
 }
}finally{
 for(const c of clients)await c.end().catch(()=>{});
 if(started)run('pg_ctl',['-D',data,'-m','fast','-w','stop']);
 if(path.dirname(path.resolve(dir))!==path.resolve(os.tmpdir())||!path.basename(dir).startsWith('sicopmt-domain-'))throw Error('Unsafe cleanup');
 await rm(dir,{recursive:true,force:true});
}
