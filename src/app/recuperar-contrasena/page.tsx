import {connection} from "next/server";
import {Suspense} from "react";
import {RecoveryLayout} from "@/components/auth/recovery-layout";
import {RequestRecoveryForm} from "@/components/auth/recovery-forms";
import {getDocumentOptions} from "@/lib/identity/document-catalog";
import {recoveryMailConfigured} from "@/lib/security/recovery-mail";
import styles from "@/components/auth/recovery-layout.module.css";
export const metadata={title:'Recuperar contraseña | SICOPMT WEB'};
async function Content(){await connection();const options=await getDocumentOptions();return <RequestRecoveryForm {...options} configured={recoveryMailConfigured()} testMode={process.env.SMTP_TEST_MODE==='true'}/>;}
export default function RecoveryPage(){return <RecoveryLayout title="Recupera tu acceso" description="Ingresa tu identificación y el correo registrado. El enlace temporal tendrá una vigencia de 30 minutos."><Suspense fallback={<p>Cargando formulario…</p>}><Content/></Suspense><section className={styles.assistance}><h2>¿No tienes acceso a ese correo?</h2><p>Contacta al administrador o al encargado de tu laboratorio para solicitar recuperación asistida y verificar tu identidad.</p></section></RecoveryLayout>;}
