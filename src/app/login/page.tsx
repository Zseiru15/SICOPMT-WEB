import { LoginSupport } from "@/components/auth/login-support";
import type { Metadata } from "next";
import { Brand } from "@/components/brand";
import { Suspense } from "react";
import { LoginAccess } from "@/components/auth/login-access";
import { Notice } from "@/components/ui/notice";
import { Icon, type IconName } from "@/components/ui/icon";
import styles from "./page.module.css";

export const metadata: Metadata = {
  title: "Iniciar sesión | SICOPMT WEB",
  description: "Acceso a SICOPMT WEB, gestión de recursos de laboratorio de UNISANGIL Yopal.",
};

const features: { icon: IconName; label: string }[] = [
  { icon: "box", label: "Inventario" },
  { icon: "layers", label: "Préstamos" },
  { icon: "shield", label: "Mantenimiento" },
];

export default function LoginPage() {
  return (
    <main className={styles.page}>
      <a href="#formulario-login" className={styles.skipLink}>Saltar al inicio de sesión</a>
      <aside className={styles.presentation} aria-labelledby="presentacion-titulo">
        <header className={styles.brandRow}>
          <Brand />
          <span className={styles.institution}>UNISANGIL <span>Yopal</span></span>
        </header>
        <div className={styles.presentationBody}>
          <p className={styles.eyebrow}>Gestión de laboratorios</p>
          <h2 id="presentacion-titulo">Tus laboratorios,<br />en un solo lugar.</h2>
          <p className={styles.description}>Cada equipo, cada préstamo y cada intervención. Una misma historia, siempre a la mano.</p>
          <div className={styles.illustration} aria-hidden="true">
            <div className={styles.gridPattern} />
            <div className={styles.orbit} />
            <div className={styles.backCard} />
            <div className={styles.middleCard} />
            <div className={styles.frontCard}>
              <span className={styles.cardIcon}><Icon name="box" size={32} /></span>
              <div className={styles.cardLines}><span /><span /></div>
              <span className={styles.cardCheck}><Icon name="check" size={19} /></span>
            </div>
            <div className={styles.floatingMark}><Icon name="shield" size={25} /></div>
          </div>
          <ul className={styles.features} aria-label="Áreas del sistema">
            {features.map(({ icon, label }) => (
              <li key={label}><Icon name={icon} size={17} />{label}</li>
            ))}
          </ul>
        </div>
        <footer className={styles.presentationFooter}>
          Facultad de Ciencias Naturales e Ingeniería
          <span>UNISANGIL · Sede Yopal</span>
        </footer>
      </aside>
      <section id="formulario-login" className={styles.access} aria-labelledby="login-titulo">

        <div className={styles.accessBody}>
          <div className={styles.mobileBrand}><Brand /></div>
          <header className={styles.formHeader}>
            <p className={styles.accessEyebrow}>Acceso a SICOPMT WEB</p>
            <h1 id="login-titulo">Bienvenido de nuevo.</h1>
            <p>Ingresa con tu documento de identidad y contraseña.</p>
          </header>
          <p className={styles.previewNote}>Selecciona el país y el tipo de documento registrados en tu cuenta.</p>
          <Suspense fallback={<Notice>Cargando opciones de identificación…</Notice>}>
            <LoginAccess />
          </Suspense>
          <LoginSupport />
        </div>
        <footer className={styles.accessFooter}>SICOPMT WEB · Gestión de recursos académicos</footer>
      </section>
    </main>
  );
}
