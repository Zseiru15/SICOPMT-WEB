import { auth } from "@/auth";
import Link from "next/link";
import { connection } from "next/server";
import { LoginForm } from "./login-form";
import { Notice } from "@/components/ui/notice";
import { getDocumentOptions } from "@/lib/identity/document-catalog";

export async function LoginAccess() {
  await connection();
  const session = await auth().catch(() => null);
  if (session?.dbSessionId) return <Notice><p>Este navegador ya tiene una sesión activa.</p><Link href={session.landingPath} style={{color:"var(--primary)"}}>Continuar con la sesión actual</Link><p><Link href="/recuperar-contrasena" style={{color:"var(--primary)"}}>¿Olvidaste tu contraseña?</Link></p><p>Si necesitas entrar con otra cuenta o el acceso falla, usa la opción de restablecer el acceso que aparece debajo.</p></Notice>;
  const options = await getDocumentOptions().catch(() => null);
  if (!options) {
    return <Notice tone="warning">No pudimos cargar las opciones de identificación. Actualiza la página para volver a intentarlo.</Notice>;
  }
  if (!options.countries.length || !options.types.length) {
    return <Notice tone="warning">No hay opciones de identificación disponibles. Contacta al administrador.</Notice>;
  }
  return <LoginForm countries={options.countries} types={options.types} />;
}
