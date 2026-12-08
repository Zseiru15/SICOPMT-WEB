import "server-only";

// Las páginas y servicios del servidor deben importar desde este módulo.
// Los scripts locales usan directamente lib/database/client.
export { getDatabase } from "./database/client";
