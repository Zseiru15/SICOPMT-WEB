import type { ComponentProps, ReactNode } from "react";
import styles from "./ui.module.css";

type TextFieldProps = Omit<ComponentProps<"input">, "id"> & {
  id: string;
  label: string;
  hint?: string;
  error?: string;
  endAdornment?: ReactNode;
};

export function TextField({
  id,
  label,
  hint,
  error,
  endAdornment,
  className = "",
  "aria-describedby": describedBy,
  "aria-invalid": invalid,
  ...props
}: TextFieldProps) {
  const descriptionIds = [
    describedBy,
    hint ? `${id}-hint` : undefined,
    error ? `${id}-error` : undefined,
  ].filter(Boolean).join(" ");

  return (
    <div className={styles.field}>
      <label htmlFor={id} className={styles.label}>
        {label}{props.required && <span aria-hidden="true"> *</span>}
      </label>
      <div className={styles.inputContainer}>
        <input
          {...props}
          id={id}
          aria-invalid={error ? true : invalid}
          aria-describedby={descriptionIds || undefined}
          className={`${styles.input} ${endAdornment ? styles.inputWithAdornment : ""} ${className}`}
        />
        {endAdornment && <div className={styles.adornment}>{endAdornment}</div>}
      </div>
      {hint && <p id={`${id}-hint`} className={styles.hint}>{hint}</p>}
      {error && <p id={`${id}-error`} className={styles.fieldError}>{error}</p>}
    </div>
  );
}
