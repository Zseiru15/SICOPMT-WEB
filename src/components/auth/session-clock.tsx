"use client";
import { useCallback, useEffect, useRef, useState } from "react";
import { extendSessionAction } from "@/app/actions/session";
import { logoutAction } from "@/app/actions/auth";
import { SESSION_SECONDS, SESSION_WARNING_SECONDS, formatSessionTime, sessionUrgency } from "@/lib/security/session-policy";
import styles from "./session-clock.module.css";
export type SessionClockData = { sessionId: number; expiresAt: string; serverNow: string };
const EVENT_KEY = "sicopmt.session.changed";
export function SessionClock({ initial }: { initial: SessionClockData }) {
 const initialSeconds = Math.max(0,Math.ceil((Date.parse(initial.expiresAt)-Date.parse(initial.serverNow))/1000));
 const [clock,setClock] = useState({ remaining: initialSeconds, deadline: Date.parse(initial.expiresAt) });
 const remaining = clock.remaining;
 const [busy,setBusy] = useState(false); const [error,setError] = useState("");
 const [notice,setNotice] = useState("");
 const dialog = useRef<HTMLDialogElement>(null);
 const anchor = useRef({ deadline: Date.parse(initial.expiresAt), server: Date.parse(initial.serverNow), monotonic: 0 });
 const requestEpoch = useRef(0); const renewing = useRef(false);
 const lastExpiryCheck = useRef(-Infinity);
 const warned = useRef<number | null>(null); const inFlight = useRef(false); const leaving = useRef(false);
 const channel = useRef<BroadcastChannel | null>(null);
 const apply = useCallback((expiresAt: string, serverNow: string) => {
  const deadline = Date.parse(expiresAt); const server = Date.parse(serverNow);
  if (!Number.isFinite(deadline) || !Number.isFinite(server)) throw new Error("Invalid clock");
  if (server < anchor.current.server) return;
  if (dialog.current?.open && deadline > anchor.current.deadline && deadline-server > SESSION_WARNING_SECONDS*1000) dialog.current.close();
  anchor.current = { deadline, server, monotonic: performance.now() };
  setClock({ remaining: Math.max(0,Math.ceil((deadline-server)/1000)), deadline });
 },[]);
 const sync = useCallback(async () => {
  if (inFlight.current || leaving.current || renewing.current) return;
  inFlight.current = true; const epoch = requestEpoch.current;
  try {
   const response = await fetch("/api/auth/session",{ cache: "no-store", credentials: "same-origin" });
   if (!response.ok) throw new Error("Unavailable");
   const data = await response.json();
   if (epoch !== requestEpoch.current) return;
   if (!data?.dbSessionId || !data.dbExpiresAt) { leaving.current = true; window.location.replace("/login"); return; }
   if (data.dbSessionId !== initial.sessionId) { leaving.current = true; window.location.reload(); return; }
   apply(data.dbExpiresAt,data.serverNow); setError("");
  } catch { setError("No se pudo comprobar la sesión. Revisa tu conexión e inténtalo de nuevo."); }
  finally { inFlight.current = false; }
 },[apply,initial.sessionId]);
 useEffect(() => {
  const server = Date.parse(initial.serverNow);
  if (server >= anchor.current.server) anchor.current = { deadline: Date.parse(initial.expiresAt), server, monotonic: performance.now() };
  const tick = window.setInterval(() => {
   const current = anchor.current;
   const seconds = Math.max(0,Math.ceil((current.deadline-current.server-(performance.now()-current.monotonic))/1000));
   setClock(previous => previous.remaining === seconds && previous.deadline === current.deadline ? previous : { remaining: seconds, deadline: current.deadline });
   if (seconds === 0 && performance.now()-lastExpiryCheck.current > 10000) { lastExpiryCheck.current = performance.now(); void sync(); }
  },1000);
  const poll = window.setInterval(() => { if(document.visibilityState === "visible") void sync(); },60000);
  const focus = () => { if(document.visibilityState === "visible") void sync(); };
  const storage = (event: StorageEvent) => { if(event.key === EVENT_KEY) void sync(); };
  if (typeof BroadcastChannel !== "undefined") { channel.current = new BroadcastChannel(EVENT_KEY); channel.current.onmessage = () => void sync(); }
  window.addEventListener("focus",focus); document.addEventListener("visibilitychange",focus); window.addEventListener("storage",storage);
  return () => { window.clearInterval(tick); window.clearInterval(poll); window.removeEventListener("focus",focus); document.removeEventListener("visibilitychange",focus); window.removeEventListener("storage",storage); channel.current?.close(); channel.current = null; };
 },[apply,sync,initial.expiresAt,initial.serverNow]);
 useEffect(() => {
  if (remaining <= SESSION_WARNING_SECONDS && warned.current !== clock.deadline) {
   warned.current = clock.deadline;
   if (!dialog.current?.open) dialog.current?.showModal();
  }
 },[remaining,clock.deadline]);
 const signal = () => {
  channel.current?.postMessage("refresh");
  try { localStorage.setItem(EVENT_KEY,`${Date.now()}-${Math.random()}`); } catch { /* La comprobación periódica sigue disponible. */ }
 };
 const extend = async () => {
  if (busy || remaining <= 0 || remaining > SESSION_WARNING_SECONDS) return;
  renewing.current = true; requestEpoch.current += 1;
  setBusy(true); setError("");
  try {
   const result = await extendSessionAction();
   if (result.status !== "ok") { leaving.current = true; window.location.replace("/login"); return; }
   if (result.sessionId !== initial.sessionId) { window.location.reload(); return; }
   apply(result.expiresAt,result.serverNow); signal(); dialog.current?.close(); setNotice("Sesión extendida. Puedes continuar trabajando.");
  } catch { setError("No se pudo extender la sesión. Inténtalo de nuevo antes del vencimiento."); }
  finally { renewing.current = false; setBusy(false); }
 };
 const color = sessionUrgency(remaining); const time = formatSessionTime(remaining);
 const progress = Math.max(0,Math.min(100,remaining/SESSION_SECONDS*100));
 return <><button type="button" className={`${styles.clock} ${styles[color]}`} onClick={() => dialog.current?.showModal()} aria-label={`La sesión vence en ${time}. Ver opciones de sesión.`} title={error || `Tiempo restante de sesión: ${time}`}><svg viewBox="0 0 40 40" aria-hidden="true"><circle className={styles.track} cx="20" cy="20" r="16" /><circle className={styles.progress} cx="20" cy="20" r="16" pathLength="100" strokeDasharray="100" strokeDashoffset={100-progress} /><path d="M20 11v9l6 3" /></svg><span><small>Sesión</small><time aria-live="off">{time}</time></span></button><span className={styles.srOnly} role="status">{notice}</span>
 <dialog ref={dialog} className={styles.dialog} aria-labelledby="session-warning-title" aria-describedby="session-warning-description"><div className={`${styles.modalClock} ${styles[color]}`} aria-hidden="true">{time}</div><h2 id="session-warning-title">{remaining === 0 ? "Tu sesión está por cerrarse" : remaining <= SESSION_WARNING_SECONDS ? "Tu sesión está por finalizar" : "Tiempo de tu sesión"}</h2><p id="session-warning-description">{remaining <= SESSION_WARNING_SECONDS ? "¿Deseas continuar trabajando? Puedes extender tu sesión otras 8 horas antes de que venza." : "Tu sesión tiene una duración de 8 horas. Podrás extenderla durante los últimos 5 minutos."}</p><p className={styles.remaining}>Tiempo restante: <strong>{time}</strong></p>{error && <p role="alert" className={styles.error}>{error}</p>}<div className={styles.actions}><form action={async () => { signal(); await logoutAction(); }}><button type="submit" disabled={busy} className={styles.secondary}>Cerrar sesión</button></form>{remaining <= SESSION_WARNING_SECONDS ? <button type="button" className={styles.primary} autoFocus onClick={extend} disabled={busy || remaining === 0}>{busy ? "Extendiendo…" : "Extender sesión"}</button> : <button type="button" className={styles.primary} autoFocus onClick={() => dialog.current?.close()}>Continuar trabajando</button>}</div>{error && <button type="button" className={styles.retry} onClick={() => void sync()}>Comprobar sesión</button>}<p className={styles.footnote}>Cerrar este aviso no renueva la sesión.</p></dialog></>;
}


