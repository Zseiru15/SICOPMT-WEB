import { config } from 'dotenv';
import { Client } from 'pg';
import { writeFile } from 'node:fs/promises';
import { spawnSync } from 'node:child_process';
config({quiet:true});
try{
 const url=new URL(process.env.DATABASE_URL??'');
 if(!['localhost','127.0.0.1'].includes(url.hostname)||url.pathname!='/sicopmt_web')throw new Error('Unexpected database');
 const result=spawnSync('C:\\Program Files\\PostgreSQL\\17\\bin\\pg_dump.exe',['--schema-only','--no-owner','--no-privileges'],{encoding:'utf8',windowsHide:true,timeout:30000,env:{...process.env,PGHOST:url.hostname,PGPORT:url.port||'5432',PGUSER:decodeURIComponent(url.username),PGPASSWORD:decodeURIComponent(url.password),PGDATABASE:'sicopmt_web'}});
 if(result.status!==0)throw new Error('Schema export failed');
 const schema=result.stdout.split('\n').filter(line=>!line.startsWith('\\')).join('\n').replace('CREATE SCHEMA public;','CREATE SCHEMA IF NOT EXISTS public;');
 const client=new Client({connectionString:process.env.DATABASE_URL});await client.connect();
 let migrations,countries,documentTypes;try{migrations=(await client.query('SELECT migration_name,checksum FROM _prisma_migrations WHERE finished_at IS NOT NULL AND rolled_back_at IS NULL ORDER BY migration_name')).rows;countries=(await client.query('SELECT codigo,nombre,activo FROM paises ORDER BY codigo')).rows;documentTypes=(await client.query('SELECT codigo,nombre,nombre_corto,activo FROM tipos_documento ORDER BY codigo')).rows;}finally{await client.end();}
 await writeFile('prisma/estructura-actual.sql','-- SICOPMT WEB: esquema actual de referencia, sin datos personales ni credenciales.\n-- Claves naturales y compuestas; PK primero; unidades e imagenes bytea.\n'+schema,'utf8');
 let install="-- SICOPMT WEB: instalación vacía; no cargar en una base que ya tenga tablas.\nBEGIN;\nDO $$ BEGIN IF current_database()<>'sicopmt_web' THEN RAISE EXCEPTION 'Seleccione sicopmt_web'; END IF; IF EXISTS(SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE') THEN RAISE EXCEPTION 'La base debe estar vacia'; END IF; END $$;\n"+schema+'\nSET search_path TO public;\n';
 for(const [i,m] of migrations.entries()){
  if(!/^[0-9a-f]{64}$/.test(m.checksum)||!/^[0-9a-z_]+$/.test(m.migration_name))throw new Error('Unexpected metadata');
  install+=`INSERT INTO public._prisma_migrations(id,checksum,migration_name,finished_at,started_at,applied_steps_count) VALUES('${i+1}','${m.checksum}','${m.migration_name}',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,1);\n`;
 }
 const sqlValue=value=>typeof value==='boolean'?(value?'TRUE':'FALSE'):"'"+String(value).replaceAll("'","''")+"'";
 for(const [table,columns,rows] of [['paises',['codigo','nombre','activo'],countries],['tipos_documento',['codigo','nombre','nombre_corto','activo'],documentTypes]]){
  if(rows.length)install+=`INSERT INTO public.${table}(${columns.join(',')}) VALUES\n`+rows.map(row=>'('+columns.map(col=>sqlValue(row[col])).join(',')+')').join(',\n')+';\n';
 }
 install+='COMMIT;\n';await writeFile('prisma/estructura-vacia.sql',install,'utf8');
 console.log('Esquema legible exportado sin datos personales; instalación vacía actualizada.');
}catch{console.error('No se completó la exportación de estructura.');process.exitCode=1;}
