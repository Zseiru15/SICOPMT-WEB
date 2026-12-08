"use client";
import Link from "next/link";
import { useActionState, useEffect, useState } from "react";
import type { LoginRoleLookup, LoginState } from "@/lib/security/login-types";
import { loginAction, lookupLoginRoles } from "@/app/actions/auth";
import { Button } from "@/components/ui/button";
import { Icon } from "@/components/ui/icon";
import { Notice } from "@/components/ui/notice";
import { SelectField } from "@/components/ui/select-field";
import type { DocumentOptions } from "@/lib/identity/document-options";
import { TextField } from "@/components/ui/text-field";
import styles from "./login-form.module.css";

export function LoginForm({ countries: documentCountries, types: documentTypes }: DocumentOptions) {
  const [passwordVisible, setPasswordVisible] = useState(false);
  const [documentCountry, setDocumentCountry] = useState(() => documentCountries.find(({ code }) => code === "CO")?.code ?? documentCountries[0]?.code ?? "");
  const [documentType, setDocumentType] = useState(() => documentTypes.find(({ code }) => code === "CC")?.code ?? documentTypes[0]?.code ?? "");
  const [documentNumber, setDocumentNumber] = useState("");
  const [selectedRole, setSelectedRole] = useState("");
  const [lookupRetry, setLookupRetry] = useState(0);
  const [lookup, setLookup] = useState<{ key: string; result: LoginRoleLookup | null }>({ key: "", result: null });
  const [state, formAction, pending] = useActionState<LoginState, FormData>(loginAction, { message: "" });
  const identityKey = JSON.stringify([documentCountry, documentType, documentNumber.trim()]);
  const hasDocument = Boolean(documentNumber.trim());
  const current = lookup.key === identityKey ? lookup.result : null;
  const roles = current?.roles ?? [];
  const checking = hasDocument && !current;
  const selected = roles.some(role => String(role.id) === selectedRole) ? selectedRole : "";

  useEffect(() => {
    if (!documentNumber.trim()) return;
    let cancelled = false;
    const timer = setTimeout(() => {
      setLookup({ key: identityKey, result: null });
      lookupLoginRoles(documentCountry, documentType, documentNumber.trim()).then(result => {
        if (!cancelled) setLookup({ key: identityKey, result });
      }).catch(() => { if (!cancelled) setLookup({ key: identityKey, result: { status: "error", roles: [] } }); });
    }, 450);
    return () => { cancelled = true; clearTimeout(timer); };
  }, [documentCountry, documentType, documentNumber, identityKey, lookupRetry]);

  // Refresh assignments after a rejected submit in case an administrator changed them.
  useEffect(() => {
    if (!state.message) return;
    const timer = setTimeout(() => {
      setLookup({ key: "", result: null });
      setLookupRetry(value => value + 1);
    }, 0);
    return () => clearTimeout(timer);
  }, [state]);

  return <form action={formAction} className={styles.form} aria-busy={pending}>
      <fieldset className={styles.identity}>
        <legend className={styles.legend}>Tu identificación</legend>
        <div className={styles.documentSelectors}>
          <SelectField
            id="login-document-country"
            name="documentCountry"
            label="País del documento"
            value={documentCountry}
            onChange={(event) => {
              const country = event.target.value;
              setDocumentCountry(country);
              setSelectedRole("");
              const preferredType = country === "CO" ? "CC" : "PAS";
              setDocumentType(documentTypes.some(({ code }) => code === preferredType) ? preferredType : documentTypes[0]?.code ?? "");
            }}
            aria-describedby="login-country-help"
            required
          >
            {documentCountries.map(({ code, name }) => <option key={code} value={code}>{name}</option>)}
          </SelectField>
          <SelectField
            id="login-document-type"
            name="documentType"
            label="Tipo de documento"
            value={documentType}
            onChange={(event) => { setDocumentType(event.target.value); setSelectedRole(""); }}
            required
          >
            {documentTypes.map(({ code, name, shortName }) => <option key={code} value={code} title={name}>{shortName}</option>)}
          </SelectField>
        </div>
        <p id="login-country-help" className={styles.countryHelp}>El país que expidió tu documento.</p>
        <TextField
          id="login-identifier"
          name="documentNumber"
          value={documentNumber}
          onChange={(event) => { setDocumentNumber(event.target.value); setSelectedRole(""); }}
          label="Número de documento"
          placeholder={documentType === "CC" ? "Escribe tu cédula" : "Escribe tu número de documento"}
          hint="Escríbelo como aparece en tu documento, incluidas las letras y los ceros iniciales."
          autoComplete="username"
          autoCapitalize="characters"
          inputMode="text"
          maxLength={30}
          spellCheck={false}
          required
        />
      </fieldset>
      <TextField
        id="login-password"
        name="password"
        label="Contraseña"
        placeholder="Escribe tu contraseña"
        type={passwordVisible ? "text" : "password"}
        autoComplete="current-password"
        required
        endAdornment={
          <Button
            variant="ghost"
            className={styles.visibilityButton}
            aria-label={passwordVisible ? "Ocultar contraseña" : "Mostrar contraseña"}
            aria-controls="login-password"
            aria-pressed={passwordVisible}
            onClick={() => setPasswordVisible((visible) => !visible)}
          >
            <Icon name={passwordVisible ? "eyeOff" : "eye"} size={19} />
          </Button>
        }
      />
      <Link className={styles.recoveryLink} href="/recuperar-contrasena">¿Olvidaste tu contraseña?</Link>
      <div aria-live="polite" aria-atomic="true">
        {checking && <p className={styles.countryHelp}>Consultando la cuenta y sus roles…</p>}
        {current?.status === "missing" && <Notice tone="warning">No encontramos una cuenta con ese documento, tipo y país.</Notice>}
        {current?.status === "unavailable" && <Notice tone="warning">Esta cuenta no está habilitada o no tiene roles disponibles para ingresar.</Notice>}
        {current?.status === "found" && <p className={styles.countryHelp}>{roles.length === 1 ? `Cuenta encontrada. Ingresarás como ${roles[0].name}.` : "Cuenta encontrada. Selecciona tu rol de acceso."}</p>}
        {current?.status === "error" && <Notice tone="warning">No pudimos consultar la cuenta. <Button type="button" variant="ghost" onClick={() => { setLookup({ key: identityKey, result: null }); setLookupRetry(value => value + 1); }}>Consultar de nuevo</Button></Notice>}
      </div>
      {roles.length > 1 && <SelectField id="login-role" name="assignmentId" label="Rol de acceso" hint="Elige el rol y el alcance con los que trabajarás." value={selected} onChange={event => setSelectedRole(event.target.value)} required>
        <option value="" disabled>Selecciona tu rol</option>
        {roles.map(role => <option key={role.id} value={role.id}>{role.name} · {role.scope}</option>)}
      </SelectField>}
      <Button type="submit" disabled={pending || checking} className={styles.submit}>{pending ? "Verificando acceso…" : "Iniciar sesión"}</Button>
      <div aria-live="polite" aria-atomic="true">{state.message && <Notice tone="warning">{state.message}</Notice>}</div>
      <noscript><p className={styles.help}>Activa JavaScript para consultar y seleccionar los roles de tu cuenta.</p></noscript>
    </form>;
}
