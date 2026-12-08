import Link from "next/link";
import { Button } from "./button";
import styles from "./pagination.module.css";

type Props = { pathname: string; filters: Record<string,string>; page: number; pages: number; pageSize: number; total: number };
export function Pagination({ pathname, filters, page, pages, pageSize, total }: Props) {
 const href = (target: number) => {
  const params = new URLSearchParams(filters);
  params.set("porPagina",String(pageSize));
  params.set("pagina",String(target));
  return `${pathname}?${params}`;
 };
 const visible = [...new Set([1, ...Array.from({length:5},(_,index)=>page+index-2),pages])].filter(value=>value>=1 && value<=pages).sort((a,b)=>a-b);
 const start = total ? (page-1)*pageSize+1 : 0;
 return <nav className={styles.pagination} aria-label="Paginación del listado">
  <p className={styles.count}>Mostrando {start}–{Math.min(page*pageSize,total)} de {total} · Página {page} de {pages}</p>
  <div className={styles.links}>
   {page>1 ? <Link prefetch={false} href={href(page-1)} aria-label="Página anterior">Anterior</Link> : <span aria-disabled="true">Anterior</span>}
   {visible.map((target,index)=><span className={styles.pageItem} key={target}>{index>0 && target-visible[index-1]>1 && <span className={styles.ellipsis} aria-hidden="true">…</span>}<Link prefetch={false} href={href(target)} aria-label={`Página ${target}`} aria-current={target===page ? "page" : undefined}>{target}</Link></span>)}
   {page<pages ? <Link prefetch={false} href={href(page+1)} aria-label="Página siguiente">Siguiente</Link> : <span aria-disabled="true">Siguiente</span>}
  </div>
  <form action={pathname} className={styles.controls}>
   {Object.entries(filters).map(([name,value])=><input key={name} type="hidden" name={name} value={value}/>)}
   <label>Por página<select name="porPagina" defaultValue={pageSize}>{[20,50,100].map(size=><option key={size} value={size}>{size}</option>)}</select></label>
   <label>Ir a página<input key={page} name="pagina" type="number" inputMode="numeric" min={1} max={pages} step={1} defaultValue={page} required /></label>
   <Button type="submit" variant="secondary">Aplicar</Button>
  </form>
 </nav>;
}
