import type {ReactNode} from "react";
import {Brand} from "@/components/brand";
import styles from "./recovery-layout.module.css";
export function RecoveryLayout({title,description,children}:{title:string;description:string;children:ReactNode}){return <main className={styles.page}><div className={styles.card}><Brand/><p className={styles.eyebrow}>ACCESO A SICOPMT WEB</p><h1>{title}</h1><p className={styles.description}>{description}</p>{children}</div></main>;}
