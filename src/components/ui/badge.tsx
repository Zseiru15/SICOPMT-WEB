import type { ComponentProps } from "react";
import styles from "./ui.module.css";

export type BadgeTone = "neutral" | "info" | "success" | "warning" | "error";

type BadgeProps = ComponentProps<"span"> & {
  tone?: BadgeTone;
};

export function Badge({ tone = "neutral", className = "", ...props }: BadgeProps) {
  return (
    <span {...props} className={`${styles.badge} ${styles[tone]} ${className}`} />
  );
}
