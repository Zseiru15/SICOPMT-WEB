import Link from "next/link";
import { Icon } from "@/components/ui/icon";
import styles from "./brand.module.css";

export function Brand({ href = "/login" }: { href?: string }) {
  return (
    <Link href={href} className={styles.brand} aria-label="SICOPMT WEB, inicio">
      <span className={styles.mark}><Icon name="layers" size={24} /></span>
      <span className={styles.name}>SICOPMT <span>WEB</span></span>
    </Link>
  );
}
