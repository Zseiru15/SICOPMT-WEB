import { Icon } from "@/components/ui/icon";
import styles from "./session-card.module.css";
type SessionCardProps = { name: string; role: string; scope: string; startedAt: Date; sessionId: number; contextId: number };
export function SessionCard({ name, role, scope, startedAt, sessionId, contextId }: SessionCardProps) {
  const date = new Intl.DateTimeFormat("es-CO", { dateStyle: "medium", timeStyle: "short", timeZone: "America/Bogota" }).format(startedAt);
  return <section id="mi-sesion" className={styles.panel} aria-labelledby="session-title"><div className={styles.panelHeading}><div><p className={styles.eyebrow}>TU ACCESO</p><h2 id="session-title">Sesión activa</h2></div><Icon name="shield" /></div><dl className={styles.sessionDetails}><div><dt>Usuario</dt><dd>{name}</dd></div><div><dt>Rol actual</dt><dd>{role}</dd></div><div><dt>Alcance</dt><dd>{scope}</dd></div><div><dt>Inicio</dt><dd>{date}</dd></div><div><dt>Registro</dt><dd>Sesión #{sessionId}</dd></div></dl><details className={styles.auditDetails}><summary>Detalle de auditoría</summary><p>Contexto de acceso #{contextId}: identifica el rol y alcance activos dentro de esta sesión. Es un consecutivo interno para relacionar tus acciones con este acceso.</p></details><p className={styles.sessionNote}><Icon name="check" size={16} />Tu acceso y cierre de sesión quedan registrados.</p></section>;
}
