import type { ComponentProps } from "react";
import styles from "./ui.module.css";

type SelectFieldProps = Omit<ComponentProps<"select">, "id"> & {
  id: string;
  label: string;
  hint?: string;
};

export function SelectField({ id, label, hint, children, className = "", "aria-describedby": describedBy, ...props }: SelectFieldProps) {
  const descriptionIds = [describedBy, hint ? `${id}-hint` : undefined].filter(Boolean).join(" ");
  return (
    <div className={styles.field}>
      <label htmlFor={id} className={styles.label}>
        {label}{props.required && <span aria-hidden="true"> *</span>}
      </label>
      <select {...props} id={id} aria-describedby={descriptionIds || undefined} className={`${styles.input} ${styles.select} ${className}`}>
        {children}
      </select>
      {hint && <p id={`${id}-hint`} className={styles.hint}>{hint}</p>}
    </div>
  );
}
