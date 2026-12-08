import "server-only";
import { getDatabase } from "@/lib/database/client";
import type { DocumentOptions } from "./document-options";

/** Datos públicos de selección; no expone modelos ni credenciales al cliente. */
export async function getDocumentOptions(): Promise<DocumentOptions> {
  const db = getDatabase();
  const [countries, types] = await db.$transaction([
    db.country.findMany({ where: { active: true }, select: { code: true, name: true }, orderBy: { name: "asc" } }),
    db.documentType.findMany({ where: { active: true }, select: { code: true, name: true, shortName: true }, orderBy: { name: "asc" } }),
  ]);
  return {
    countries: countries.sort((a, b) => a.name.localeCompare(b.name, "es")),
    types,
  };
}
