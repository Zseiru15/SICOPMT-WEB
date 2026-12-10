import {Prisma,type PrismaClient} from "@/generated/prisma/client";
import {EXPIRY_WARNING_DAYS,MAINTENANCE_WARNING_DAYS} from "./indicators";
type Options={site?:string;laboratory?:string;global:boolean;stockRead:boolean;lotRead:boolean;q:string;kind:string;status:string;availability:string;page:number;pageSize:number;now:Date};
/** Rank in PostgreSQL before LIMIT: only the selected page's codes leave the database. */
export async function inventoryPriorityPage(db:Pick<PrismaClient,"$queryRaw">,o:Options){
 const scope=Prisma.sql`(${o.site??null}::text IS NULL OR e.laboratorio_sede_codigo=${o.site??null}) AND (${o.laboratory??null}::text IS NULL OR e.laboratorio_codigo=${o.laboratory??null})`;
 const operational=Prisma.sql`(e.disponible>0 OR e.prestado>0 OR e.mantenimiento>0 OR e.en_transito>0)`;
 const conditions:Prisma.Sql[]=[Prisma.sql`true`];
 if(!o.global||o.site||o.laboratory)conditions.push(Prisma.sql`EXISTS(SELECT 1 FROM existencias e WHERE e.recurso_codigo=r.codigo AND ${scope})`);
 if(o.q){const search=`%${o.q}%`;conditions.push(Prisma.sql`(r.codigo ILIKE ${search} OR r.nombre ILIKE ${search} OR r.marca ILIKE ${search} OR r.modelo ILIKE ${search} OR r.numero_serie ILIKE ${search})`);}
 if(o.kind)conditions.push(Prisma.sql`c.tipo::text=${o.kind}`);
 if(o.status)conditions.push(Prisma.sql`r.activo=${o.status==="activo"}`);
 if(o.stockRead&&o.availability){const state=o.availability==="disponible"?Prisma.sql`e.disponible>0`:o.availability==="prestado"?Prisma.sql`e.prestado>0`:Prisma.sql`e.mantenimiento>0`;conditions.push(Prisma.sql`EXISTS(SELECT 1 FROM existencias e WHERE e.recurso_codigo=r.codigo AND ${scope} AND ${state})`);}
 const rows=await db.$queryRaw<{code:string}[]>(Prisma.sql`
 WITH candidates AS (
 SELECT r.*, s.available, LEAST(r.vencimiento,s.expiry) expiry, LEAST(r.proximo_mantenimiento,s.maintenance) maintenance
 FROM recursos r JOIN categorias_recursos c ON c.codigo=r.categoria_codigo
 LEFT JOIN LATERAL (
 SELECT COALESCE(sum(e.disponible),0) available,
 min(CASE WHEN ${operational} THEN LEAST(CASE WHEN u.activo THEN u.vencimiento END,CASE WHEN ${o.lotRead} THEN l.vencimiento END) END) expiry,
 min(CASE WHEN ${operational} AND u.activo THEN u.proximo_mantenimiento END) maintenance
 FROM existencias e
 LEFT JOIN unidades_recursos u ON u.codigo=e.unidad_codigo AND u.recurso_codigo=e.recurso_codigo
 LEFT JOIN lotes_recursos l ON l.codigo_lote=e.lote_codigo AND l.recurso_codigo=e.recurso_codigo
 WHERE ${o.stockRead} AND r.activo AND e.recurso_codigo=r.codigo AND ${scope}
 ) s ON true WHERE ${Prisma.join(conditions," AND ")}
 ), ranked AS (
 SELECT *, CASE WHEN activo THEN
 (CASE WHEN (${o.stockRead} AND available<=0) OR expiry<(${o.now}::timestamptz AT TIME ZONE 'America/Bogota')::date OR maintenance<=${o.now} THEN 2
 WHEN (${o.stockRead} AND available>0 AND existencia_minima>0 AND available<=existencia_minima)
 OR expiry<=(${o.now}::timestamptz AT TIME ZONE 'America/Bogota')::date+${EXPIRY_WARNING_DAYS}::int
 OR maintenance<=${o.now}::timestamptz+${MAINTENANCE_WARNING_DAYS}::int*interval '1 day' THEN 1 ELSE 0 END) ELSE 0 END priority
 FROM candidates
 ) SELECT codigo AS code FROM ranked ORDER BY priority DESC,nombre ASC,codigo ASC
 LIMIT ${o.pageSize} OFFSET ${(o.page-1)*o.pageSize}`);
 return rows.map(row=>row.code);
}
