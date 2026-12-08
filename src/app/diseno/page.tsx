import type { Metadata } from "next";
import { Brand } from "@/components/brand";
import { ComponentDemo } from "@/components/design/component-demo";

import { Icon, type IconName } from "@/components/ui/icon";
import styles from "./page.module.css";

export const metadata: Metadata = {
  title: "Guía de diseño | SICOPMT WEB",
  description: "Identidad visual, paleta y componentes compartidos de SICOPMT WEB.",
};

const navigation: { href: string; label: string; icon: IconName }[] = [
  { href: "#vision", label: "Visión general", icon: "layers" },
  { href: "#paleta", label: "Colores", icon: "palette" },
  { href: "#componentes", label: "Componentes", icon: "grid" },
  { href: "#criterios", label: "Criterios de diseño", icon: "shield" },
];

const palette = [
  { label: "Azul carbón", token: "--background", hex: "#0B111B" },
  { label: "Superficie", token: "--surface", hex: "#131D2B" },
  { label: "Azul claro", token: "--primary", hex: "#99BDFF" },
  { label: "Dorado suave", token: "--accent", hex: "#E7C46A" },
  { label: "Blanco suave", token: "--foreground", hex: "#E8EDF5" },
];

const principles: { icon: IconName; title: string; description: string }[] = [
  { icon: "moon", title: "Oscuro, sin perder claridad", description: "Fondos azul carbón y superficies diferenciadas. Texto suave y legible, sin depender de contrastes extremos de blanco y negro." },
  { icon: "layers", title: "Una base, muchas pantallas", description: "Los colores, medidas y componentes se comparten. Una mejora en la base se refleja en todos los módulos que la utilizan." },
  { icon: "shield", title: "Accesible desde el comienzo", description: "Etiquetas visibles, navegación por teclado y estados descritos con texto. El color complementa la información." },
];

export default function DesignGuide() {
  return (
    <div className={styles.shell}>
      <a className={styles.skipLink} href="#contenido">Saltar al contenido</a>
      <aside className={styles.sidebar}>
        <Brand href="#vision" />
        <p className={styles.navCaption}>Sistema de diseño</p>
        <nav className={styles.nav} aria-label="Secciones de la guía visual">
          {navigation.map(({ href, icon, label }) => (
            <a key={href} href={href}><Icon name={icon} size={18} />{label}</a>
          ))}
        </nav>
        <div className={styles.sidebarFooter}>
          <strong>UNISANGIL · Yopal</strong>
          <span>Laboratorios de la Facultad de Ciencias Naturales e Ingeniería</span>
        </div>
      </aside>
      <main id="contenido" tabIndex={-1} className={styles.main}>
        <header className={styles.topbar}>
          <span>Diseño del sistema <span aria-hidden="true">/</span> Base visual</span>

        </header>
        <section id="vision" className={styles.hero} aria-labelledby="titulo-principal">
          <div>
            <div className={styles.eyebrow}>Sencillo de usar. Fácil de mantener.</div>
            <h1 id="titulo-principal">Una identidad.<br />Todo el sistema.</h1>
            <p>Una base visual moderna, elegante y legible para SICOPMT WEB. Los mismos criterios acompañarán el inventario, los préstamos y el mantenimiento.</p>
          </div>
          <div className={styles.heroArt} aria-hidden="true">
            <div className={styles.orbit} /><div className={styles.orbitInner} />
            <div className={styles.artCenter}><Icon name="layers" size={46} /></div>
            <div className={styles.artAccent} />
          </div>
        </section>
        <section id="paleta" className={styles.section} aria-labelledby="paleta-titulo">
          <div className={styles.sectionHeading}>
            <h2 id="paleta-titulo">Una paleta con propósito</h2>
            <p>Propuesta inicial · Colores ajustables desde una única base</p>
          </div>
          <div className={styles.palette}>
            {palette.map(({ label, token, hex }) => (
              <div className={styles.swatch} key={token}>
                <div className={styles.swatchColor} style={{ backgroundColor: `var(${token})` }} />
                <div className={styles.swatchLabel}><span>{label}</span><code>{hex}</code></div>
              </div>
            ))}
          </div>
        </section>
        <section id="componentes" className={styles.section} aria-labelledby="componentes-titulo">
          <div className={styles.sectionHeading}>
            <h2 id="componentes-titulo">Consistencia en cada interacción</h2>
            <p>Componentes compartidos · Ejemplos interactivos</p>
          </div>
          <ComponentDemo />
        </section>
        <section id="criterios" className={styles.section} aria-labelledby="criterios-titulo">
          <div className={styles.sectionHeading}><h2 id="criterios-titulo">Los criterios que nos guían</h2></div>
          <div className={styles.principles}>
            {principles.map(({ icon, title, description }) => (
              <div key={title}>
                <div className={styles.principleIcon}><Icon name={icon} size={23} /></div>
                <h3>{title}</h3><p>{description}</p>
              </div>
            ))}
          </div>
        </section>
        <footer className={styles.footer}>
          <span>SICOPMT WEB · UNISANGIL Yopal</span>
          <span>Guía visual inicial. Los módulos operativos se desarrollarán después.</span>
        </footer>
      </main>
    </div>
  );
}
