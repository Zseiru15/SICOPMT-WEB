import 'dotenv/config';import assert from'node:assert/strict';import{Client}from'pg';import{randomBytes}from'node:crypto';import{spawn,spawnSync}from'node:child_process';import{mkdtemp,writeFile,rm,open,readFile,stat}from'node:fs/promises';import path from'node:path';import os from'node:os';
const bin='C:\\Program Files\\PostgreSQL\\17\\bin',port=55439,webPort=3100;
const dir=await mkdtemp(path.join(os.tmpdir(),'sicopmt-auth-')),data=path.join(dir,'data'),password=randomBytes(24).toString('hex');let started=false,web;
const devCache=path.resolve('.next/dev');
const env={...process.env,SICOPMT_TEST_SERVER:'1',PGHOST:'127.0.0.1',PGPORT:String(port),PGUSER:'auth_test',PGPASSWORD:password,DATABASE_URL:`postgresql://auth_test:${password}@127.0.0.1:${port}/sicopmt_auth_test`,AUTH_SECRET:randomBytes(32).toString('base64url'),AUTH_URL:`http://127.0.0.1:${webPort}`,AUTH_TRUST_HOST:'true'};
const run=(exe,args,e=env)=>{const r=spawnSync(exe,args,{env:e,encoding:'utf8',windowsHide:true,timeout:args.includes('scripts/inventory-bulk-integration.ts')?330000:60000});assert.equal(r.status,0,`Comando de verificación: ${path.basename(exe)}: ${r.stderr}`);return r;};
const pg=(name,args)=>run(path.join(bin,name+'.exe'),args);
const base=`http://127.0.0.1:${webPort}`;const jar=new Map();
function cookies(){return[...jar].map(([k,v])=>`${k}=${v}`).join('; ');}
async function request(p,options={}){const r=await fetch(base+p,{redirect:'manual',...options,headers:{cookie:cookies(),...options.headers}});for(const h of r.headers.getSetCookie()){const pair=h.split(';',1)[0],i=pair.indexOf('=');if(/max-age=0/i.test(h))jar.delete(pair.slice(0,i));else jar.set(pair.slice(0,i),pair.slice(i+1));}return r;}
async function csrf(){return(await(await request('/api/auth/csrf')).json()).csrfToken;}
try{
 const pw=path.join(dir,'pw');await writeFile(pw,password);pg('initdb',['-D',data,'-U','auth_test','-A','scram-sha-256','--pwfile',pw,'--encoding=UTF8','--locale=C','--no-sync']);await rm(pw);
 pg('pg_ctl',['-D',data,'-l',path.join(dir,'postgres.log'),'-o',`-p ${port} -h 127.0.0.1`,'-w','start']);started=true;
 const admin=new Client({host:'127.0.0.1',port,user:'auth_test',password,database:'postgres'});await admin.connect();await admin.query('CREATE DATABASE sicopmt_auth_test');await admin.end();
 run(process.execPath,['node_modules/prisma/build/index.js','migrate','deploy']);
 if(!process.argv.includes('--inventory-write-only')){const core=run(process.execPath,['--conditions=react-server','--import','tsx','scripts/auth-integration.ts']);console.log(core.stdout.trim());}
 if(process.argv.includes('--inventory-write')) console.log(run(process.execPath,['--import','tsx','scripts/inventory-write-integration.ts']).stdout.trim());
 if(process.argv.includes('--inventory-operations')) console.log(run(process.execPath,['--import','tsx','scripts/inventory-operations-integration.ts']).stdout.trim());
 if(process.argv.includes('--inventory-details')) console.log(run(process.execPath,['--import','tsx','scripts/inventory-details-integration.ts']).stdout.trim());
 if(process.argv.includes('--inventory-export')) console.log(run(process.execPath,['--import','tsx','scripts/inventory-export-integration.ts']).stdout.trim());
 if(process.argv.includes('--inventory-bulk')) console.log(run(process.execPath,['--import','tsx','scripts/inventory-bulk-integration.ts']).stdout.trim());
 if(process.argv.includes('--inventory')) console.log(run(process.execPath,['--import','tsx','scripts/inventory-fixture.ts']).stdout.trim());
 const runningDev=await stat(path.join(devCache,'lock')).then(()=>true,()=>false);
 assert.equal(runningDev,false,'Detén el servidor habitual de Next.js antes de ejecutar las pruebas.');
 await writeFile('tsconfig.auth-test.json',JSON.stringify({extends:'./tsconfig.json',include:['next-env.d.ts','src/**/*.ts','src/**/*.tsx','scripts/**/*.ts','.next-auth-test/types/**/*.ts','.next-auth-test/dev/types/**/*.ts'],exclude:['node_modules','.next']},null,2)+'\n');
 const log=await open(path.join(dir,'next.log'),'w');web=spawn(process.execPath,['node_modules/next/dist/bin/next','dev','--hostname','127.0.0.1','--port',String(webPort)],{env,windowsHide:true,stdio:['ignore',log.fd,log.fd]});await log.close();
 let ready=false;
 for(let i=0;i<60;i++){if(web.exitCode!==null)throw Error('El servidor de prueba no inició; comprobar que Next.js esté detenido.');try{const r=await fetch(base+'/api/health');if(r.ok){ready=true;break;}}catch{}await new Promise(r=>setTimeout(r,500));}
 assert.ok(ready,'Servidor de prueba disponible');
 const anonymous=await request('/admin');const anonymousHtml=await anonymous.text();assert.ok(!anonymousHtml.includes('Administrador de prueba'),'Sin sesión no se muestran datos privados');
 const headers={'content-type':'application/x-www-form-urlencoded','X-Auth-Return-Redirect':'1'};
 const loginBody=async(pw)=>new URLSearchParams({csrfToken:await csrf(),documentCountry:'CO',documentType:'CC',documentNumber:'9900000001',password:pw,callbackUrl:'/admin'});
 let r=await request('/api/auth/callback/credentials',{method:'POST',headers,body:await loginBody('Incorrecta1!')});assert.ok((await r.json()).url.includes('error='));assert.equal([...jar.keys()].some(k=>k.includes('session-token')),false);
 r=await request('/api/auth/callback/credentials',{method:'POST',headers,body:await loginBody('Prueba-Local2026!')});assert.equal(new URL((await r.json()).url).pathname,'/admin');
 const session=await(await request('/api/auth/session')).json();assert.ok(session.dbSessionId>0);assert.equal(session.dbToken,undefined);assert.equal(session.user.dbToken,undefined);
 r=await request('/admin');const html=await r.text();assert.equal(r.status,200);assert.ok(html.includes('Sesión activa')&&html.includes('Administrador de prueba')&&html.includes('Recursos registrados'),'Panel privado muestra datos reales de la cuenta de prueba');
 if(process.argv.includes('--inventory')) {
  const inventory = await (await request('/areas/inventario')).text();
  assert.ok(inventory.includes('Listado de recursos') && inventory.includes('PRUEBA-001') && !inventory.includes('PRUEBA-021'));
  assert.ok(inventory.includes('Recursos con disponibilidad'));
  const secondPage = await (await request('/areas/inventario?pagina=2')).text(); assert.ok(secondPage.includes('PRUEBA-021') && !secondPage.includes('PRUEBA-001'));
  const filtered = await (await request('/areas/inventario?estado=inactivo&q=PRUEBA-021')).text(); assert.ok(filtered.includes('PRUEBA-021') && !filtered.includes('PRUEBA-001'));
  const empty = await (await request('/areas/inventario?q=sin-coincidencias')).text(); assert.ok(empty.includes('No hay coincidencias') && !empty.includes('PRUEBA-001'));
  console.log('Inventario HTTP: listado, paginación, búsqueda, estado y resultados vacíos correctos.');
 }
 if(process.argv.includes('--clock')) {
  assert.ok(session.dbExpiresAt && session.serverNow); assert.equal(session.expires,session.dbExpiresAt);
  const again=await(await request('/api/auth/session')).json();assert.equal(again.dbExpiresAt,session.dbExpiresAt,'Consultar el reloj no renueva PostgreSQL');
  const clockDb=new Client({connectionString:env.DATABASE_URL});await clockDb.connect();
  try {
   await clockDb.query("UPDATE sesiones SET expira_en=now()+interval '4 minutes' WHERE id=$1",[session.dbSessionId]);
   const clockToken=await csrf();
   const renewed=await(await request('/api/auth/session',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({csrfToken:clockToken,data:{extendSession:true,dbSessionId:999999,dbExpiresAt:'2099-01-01T00:00:00Z'}})})).json();
   assert.equal(renewed.dbSessionId,session.dbSessionId,'Ignora identificador manipulado por el cliente');
   assert.ok(Date.parse(renewed.dbExpiresAt)>Date.now()+28790000);assert.ok(Date.parse(renewed.dbExpiresAt)<Date.now()+28810000);
   assert.equal(renewed.dbToken,undefined);
   const cookieSession=await(await request('/api/auth/session')).json();assert.equal(cookieSession.dbExpiresAt,renewed.dbExpiresAt,'Cookie y base conservan la sesión renovada');
  } finally {await clockDb.end();}
  console.log('HTTP reloj: consulta sin renovación, extensión autenticada, cookie renovada y datos manipulados rechazados.');
 }
 if(process.argv.includes('--recovery')){
  const accessHtml=await(await request('/login')).text();assert.ok(accessHtml.includes('Este navegador ya tiene una sesión activa')&&accessHtml.includes('Restablecer acceso de este navegador'),'El login permite resolver una sesión activa sin bucle de redirección');
  const recoveryHtml=await(await request('/recuperar-contrasena')).text();assert.ok(recoveryHtml.includes('Correo registrado')&&recoveryHtml.includes('Solicitar enlace de recuperación'));
  const resetHtml=await(await request('/restablecer-contrasena')).text();assert.ok(resetHtml.includes('Abre el enlace completo'));
  console.log('HTTP recuperación: opción accesible en login activo, solicitud de enlace y vista de nueva contraseña correctas.');
 }
 const replayCookie=cookies();
 r=await request('/api/auth/signout',{method:'POST',headers,body:new URLSearchParams({csrfToken:await csrf(),callbackUrl:'/login'})});assert.equal(new URL((await r.json()).url).pathname,'/login');
 const replay=await(await fetch(base+'/api/auth/session',{headers:{cookie:replayCookie}})).json();assert.ok(!replay?.dbSessionId,'Cookie anterior revocada en PostgreSQL');
 assert.ok(!(await(await request('/admin')).text()).includes('Administrador de prueba'));
 console.log('HTTP Auth.js: acceso anónimo bloqueado, contraseña inválida rechazada, panel autenticado y logout con revocación correctos.');
 if(process.argv.includes('--visual')){
  console.log('Servidor visual de prueba disponible en http://127.0.0.1:3100/login; esperando verificación visual.');
  await writeFile('.local-import/auth-visual-ready','ready');
  const visualClock=process.argv.includes('--clock')?new Client({connectionString:env.DATABASE_URL}):null;
  if(visualClock) await visualClock.connect();let clockPrepared=false;
  try { for(let i=0;i<((process.argv.includes("--inventory-operations")||process.argv.includes("--inventory-details"))?600:240);i++){
   if(visualClock && !clockPrepared) { const changed=await visualClock.query("UPDATE sesiones SET expira_en=now()+interval '4 minutes' WHERE fin IS NULL AND revocada_en IS NULL AND usuario_documento='9900000001' RETURNING id");if(changed.rowCount) {clockPrepared=true;console.log('Sesión visual ficticia situada en los últimos 4 minutos.');} }
   if(visualClock) {
    let command=null;try {command=JSON.parse(await readFile('.local-import/auth-clock-command','utf8'));}catch{}
    if(command && [5,30,240].includes(command.seconds)) {
     await visualClock.query("UPDATE sesiones SET expira_en=clock_timestamp()+$1*interval '1 second' WHERE fin IS NULL AND revocada_en IS NULL AND usuario_documento='9900000001'",[command.seconds]);
     await rm('.local-import/auth-clock-command'); console.log(`Reloj de prueba ajustado a ${command.seconds} segundos.`);
    }
   }
   try{await readFile('.local-import/auth-visual-done');break;}catch{}await new Promise(r=>setTimeout(r,1000));
  }} finally {await visualClock?.end();}
 }
}finally{
 try{await writeFile('.local-import/auth-test-last.log',await readFile(path.join(dir,'next.log'),'utf8'));}catch{}
 if(web?.pid&&web.exitCode===null)spawnSync('taskkill.exe',['/PID',String(web.pid),'/T','/F'],{windowsHide:true,encoding:'utf8',timeout:15000});
 if(started)pg('pg_ctl',['-D',data,'-m','fast','-w','stop']);
 console.log('Servidor de prueba aislado en .next-auth-test; caché habitual sin modificar.');
 const resolved=path.resolve(dir);if(path.dirname(resolved)!==path.resolve(os.tmpdir())||!path.basename(resolved).startsWith('sicopmt-auth-'))throw Error('Unsafe cleanup');await rm(resolved,{recursive:true,force:true});
}
