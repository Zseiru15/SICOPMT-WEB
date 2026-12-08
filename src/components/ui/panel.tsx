import type { ComponentProps, ReactNode } from "react";
import styles from "./ui.module.css";

type PanelProps = Omit<ComponentProps<"section">, "title"> & {
  title: string;
  description?: string;
  headingId: string;
  action?: ReactNode;
};

export function Panel({
  title,
  description,
  headingId,
  action,
  children,
  className = "",
  ...props
}: PanelProps) {
  return (
    <section
      {...props}
      aria-labelledby={headingId}
      className={`${styles.panel} ${className}`}
    >
      <div className={styles.panelHeader}>
        <div>
          <h3 id={headingId} className={styles.panelTitle}>{title}</h3>
          {description && <p className={styles.panelDescription}>{description}</p>}
        </div>
        {action}
      </div>
      {children}
    </section>
  );
}
