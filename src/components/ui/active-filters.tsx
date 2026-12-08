import Link from "next/link";
import { Icon } from "./icon";
import styles from "./active-filters.module.css";
export type ActiveFilter = { key: string; label: string; value: string; displayValue: string };
export function ActiveFilters({ pathname, filters, pageSize }: { pathname: string; filters: ActiveFilter[]; pageSize: number }) {
 if (!filters.length) return null;
 const href = (removed?: string) => {
  const params = new URLSearchParams({ porPagina: String(pageSize) });
  if (removed) for (const filter of filters) if (filter.key !== removed) params.set(filter.key, filter.value);
  return `${pathname}?${params}`;
 };
 return <section className={styles.bar} aria-label="Filtros activos">
  <div className={styles.heading}><span>Filtros activos ({filters.length})</span><Link prefetch={false} href={href()}>Quitar todos</Link></div>
  <ul className={styles.list}>{filters.map(filter => <li key={filter.key}><Link prefetch={false} className={styles.chip} href={href(filter.key)} aria-label={`Quitar filtro ${filter.label}: ${filter.displayValue}`} title={`Quitar ${filter.label.toLowerCase()}: ${filter.displayValue}`}><span><strong>{filter.label}:</strong> {filter.displayValue}</span><Icon name="close" size={16}/></Link></li>)}</ul>
 </section>;
}
