"use client";

import { useState, type FormEvent } from "react";
import { Button } from "@/components/ui/button";
import { Icon } from "@/components/ui/icon";
import { Notice } from "@/components/ui/notice";
import { Panel } from "@/components/ui/panel";
import { TextField } from "@/components/ui/text-field";
import { Badge } from "@/components/ui/badge";

export function ComponentDemo() {
  const [message, setMessage] = useState("");
  const [saved, setSaved] = useState(false);

  function previewSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSaved(true);
  }

  return (
    <div className="grid items-start gap-5 lg:grid-cols-2">
      <div className="grid gap-5">
        <Panel title="Acciones con jerarquía" description="Una acción principal por contexto. El resto acompaña." headingId="acciones-titulo">
          <div className="flex flex-wrap gap-3">
            <Button onClick={() => setMessage("Así se verá la confirmación de una acción. Esta muestra no modifica datos.")}>
              <Icon name="plus" size={18} /> Acción principal
            </Button>
            <Button variant="secondary" onClick={() => setMessage("Ejemplo de una acción secundaria. Comparte el mismo componente de botón.")}>Secundaria</Button>
            <Button disabled>No disponible</Button>
          </div>
          <div aria-live="polite" aria-atomic="true" className="mt-5">
            {message ? <Notice>{message}</Notice> : <p className="text-sm text-muted">Prueba los botones para ver su respuesta.</p>}
          </div>
        </Panel>
        <Panel title="Estados que se entienden" description="El texto expresa el estado; el color ayuda a reconocerlo." headingId="estados-titulo">
          <div className="flex flex-wrap gap-2.5">
            <Badge tone="success"><Icon name="check" size={15} /> Disponible</Badge>
            <Badge tone="info">Prestado</Badge>
            <Badge tone="warning">En mantenimiento</Badge>
            <Badge tone="error">Dado de baja</Badge>
          </div>
        </Panel>
      </div>
      <Panel title="Formularios claros" description="Etiquetas visibles, ayudas breves y campos cómodos de usar." headingId="formulario-titulo" action={<Badge>Muestra</Badge>}>
        <form onSubmit={previewSubmit} onReset={() => setSaved(false)} onChange={() => setSaved(false)} className="grid gap-5">
          <TextField id="demo-equipo" name="equipo" label="Nombre del equipo" placeholder="Ej. Osciloscopio digital" required maxLength={120} autoComplete="off" />
          <TextField id="demo-codigo" name="codigo" label="Código interno" placeholder="Ej. LAB-001" hint="Usa el identificador asignado por el laboratorio." maxLength={60} autoComplete="off" />
          <TextField id="demo-error" label="Ejemplo de un campo con error" value="" readOnly error="El mensaje explica qué debes corregir." />
          <div className="flex flex-wrap gap-3 border-t border-border pt-5">
            <Button type="submit"><Icon name="check" size={18} /> Probar formulario</Button>
            <Button variant="secondary" type="reset">Limpiar</Button>
          </div>
          <div aria-live="polite" aria-atomic="true">
            {saved ? <Notice tone="success">Formulario de ejemplo validado. No se guardaron registros.</Notice> : <p className="text-sm text-muted">Esta muestra utiliza la validación nativa del navegador y no está conectada a una base de datos.</p>}
          </div>
        </form>
      </Panel>
    </div>
  );
}
