import { Badge } from "@/components/ui/badge";
import styles from "./page-heading.module.css";
export function PageHeading({ eyebrow, title, description, role, scope }: { eyebrow: string; title: string; description: string; role: string; scope?: string }) {
 return <section className={styles.heading}><div><p className={styles.eyebrow}>{eyebrow}</p><h1>{title}</h1><p className={styles.description}>{description}</p></div><div className={styles.context}><Badge>{role}</Badge>{scope && <span>{scope}</span>}</div></section>;
}
