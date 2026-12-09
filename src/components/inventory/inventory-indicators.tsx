import type { InventoryIndicator } from "@/lib/inventory/indicators";
import { Icon } from "@/components/ui/icon";
import styles from "./inventory-indicators.module.css";
export function InventoryIndicators({items}:{items:InventoryIndicator[]}){
 if(!items.length)return null;
 return <ul className={styles.indicators} aria-label="Indicadores de atención">{items.map(item=><li key={item.kind}><span className={`${styles.badge} ${styles[item.tone]}`} title={item.description}><Icon name={item.kind==="maintenance"?"wrench":item.kind==="expiry"?"calendar":"alert"} size={15}/><span>{item.label}</span><span className={styles.srOnly}>. {item.description}</span></span></li>)}</ul>;
}
