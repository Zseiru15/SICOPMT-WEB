import type { ComponentProps } from "react";
import type { BadgeTone } from "./badge";
import styles from "./ui.module.css";

type NoticeProps = ComponentProps<"div"> & {
  tone?: BadgeTone;
};

export function Notice({
  tone = "info",
  role = "status",
  className = "",
  ...props
}: NoticeProps) {
  return (
    <div
      {...props}
      role={role}
      className={`${styles.notice} ${styles[tone]} ${className}`}
    />
  );
}
