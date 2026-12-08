"use client";
import { SessionClock, type SessionClockData } from "@/components/auth/session-clock";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useRef, useState, useTransition, type ReactNode } from "react";
import { Brand } from "@/components/brand";
import { Icon } from "@/components/ui/icon";
import { logoutAction } from "@/app/actions/auth";
import type { NavigationItem } from "@/lib/navigation";
import styles from "./app-shell.module.css";
type Props = { sessionClock: SessionClockData; children: ReactNode; name: string; role: string; scope: string; home: string; navigation: NavigationItem[] };
export function AppShell({ sessionClock, children, name, role, scope, home, navigation }: Props) {
 const pathname = usePathname(); const router = useRouter();
 const [collapsed, setCollapsed] = useState(false); const [open, setOpen] = useState(false);
 const [refreshing, startTransition] = useTransition();
 const drawer = useRef<HTMLElement>(null); const toggle = useRef<HTMLButtonElement>(null);
 const title = navigation.find(item => item.href === pathname || (item.href?.startsWith("/areas/") && pathname.startsWith(`${item.href}/`)))?.label ?? "SICOPMT WEB";
 const groups = [...new Set(navigation.map(item => item.group))];
 useEffect(() => {
  if (!open) return;
  const previous = document.activeElement as HTMLElement | null;
  const bodyOverflow = document.body.style.overflow; document.body.style.overflow = "hidden";
  const focusable = () => Array.from(drawer.current?.querySelectorAll<HTMLElement>('a[href], button:not([disabled])') ?? []);
  focusable()[0]?.focus();
  const key = (event: KeyboardEvent) => {
   if (event.key === "Escape") setOpen(false);
   if (event.key !== "Tab") return;
   const list = focusable(); const first = list[0]; const last = list.at(-1);
   if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last?.focus(); }
   else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
  };
  const media = window.matchMedia("(min-width: 901px)"); const resize = () => { if (media.matches) setOpen(false); };
  document.addEventListener("keydown", key); media.addEventListener("change", resize);
  return () => { document.body.style.overflow = bodyOverflow; document.removeEventListener("keydown", key); media.removeEventListener("change", resize); previous?.focus(); };
 }, [open]);
 return <div className={`${styles.shell} ${collapsed ? styles.collapsed : ""}`}>
  <a className={styles.skip} href="#contenido">Saltar al contenido</a>
  {open && <button className={styles.overlay} aria-label="Cerrar menú" onClick={() => setOpen(false)} />}
  <aside ref={drawer} id="system-navigation" className={`${styles.sidebar} ${open ? styles.open : ""}`} aria-label="Menú del sistema" role={open ? "dialog" : undefined} aria-modal={open || undefined}>
   <div className={styles.brand}><Brand href={home} /><button className={styles.mobileClose} aria-label="Cerrar menú" onClick={() => setOpen(false)}><Icon name="close" /></button></div>
   <div className={styles.institution}><span>UNISANGIL</span><strong title={scope}>{scope}</strong></div>
   <nav aria-label="Navegación principal" className={styles.navigation}>{groups.map(group => <div key={group} className={styles.group}><p>{group}</p>{navigation.filter(item => item.group === group).map(item => item.href ? <Link key={item.id} href={item.href} title={item.label} aria-current={pathname === item.href ? "page" : undefined} onClick={() => setOpen(false)}><Icon name={item.icon} /><span>{item.label}</span></Link> : <span className={styles.pending} key={item.id} title={`${item.label}: próximamente`} aria-disabled="true"><Icon name={item.icon} /><span>{item.label}</span><small>Pronto</small></span>)}</div>)}</nav>
   <div className={styles.account}><Link href="/mi-sesion" onClick={() => setOpen(false)} title={name}><span className={styles.avatar}>{name.split(" ").filter(Boolean).slice(0,2).map(part => part[0]).join("")}</span><span className={styles.accountText}><strong>{name}</strong><span>{role}</span></span></Link><form action={logoutAction}><button type="submit" title="Cerrar sesión"><Icon name="logout" /><span>Cerrar sesión</span></button></form></div>
  </aside>
  <div className={styles.workspace} inert={open || undefined}>
   <header className={styles.topbar}><div className={styles.heading}><button ref={toggle} className={styles.menuButton} aria-label={open ? "Cerrar menú" : "Abrir menú"} aria-expanded={open} aria-controls="system-navigation" onClick={() => setOpen(true)}><Icon name="menu" /></button><button className={styles.collapseButton} aria-label={collapsed ? "Expandir menú" : "Contraer menú"} aria-expanded={!collapsed} aria-controls="system-navigation" onClick={() => setCollapsed(!collapsed)}><Icon name="menu" /></button><div><span>Espacio de trabajo</span><strong>{title}</strong></div></div><div className={styles.tools}><SessionClock initial={sessionClock} /><span className={styles.role}>{role}</span><button title="Actualizar datos" aria-label="Actualizar datos" disabled={refreshing} onClick={() => startTransition(() => router.refresh())}><Icon name="refresh" className={refreshing ? styles.spinning : undefined} /></button></div></header>
   <main id="contenido" tabIndex={-1} className={styles.content}>{children}</main>
   <footer className={styles.footer}><span>SICOPMT WEB</span><span>Gestión y trazabilidad · UNISANGIL</span></footer>
  </div>
 </div>;
}
