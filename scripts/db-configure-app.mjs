import { config } from "dotenv";
import { Client } from "pg";
import { readFile, writeFile } from "node:fs/promises";
import path from "node:path";

const envPath = path.resolve(".env");
config({ path: envPath, quiet: true });

async function main() {
  const host = process.env.POSTGRES_HOST || "127.0.0.1";
  const port = Number(process.env.POSTGRES_PORT || "5432");
  const user = process.env.POSTGRES_USER || "postgres";
  const database = process.env.POSTGRES_DATABASE || "sicopmt_web";
  const password = process.env.POSTGRES_PASSWORD;
  if (!password) throw new Error("Completa POSTGRES_PASSWORD en el archivo .env con la contraseña del usuario configurado.");
  if (!["127.0.0.1", "localhost"].includes(host)) {
    throw new Error("Este configurador corresponde al PostgreSQL local. Para otro servidor configura DATABASE_URL directamente.");
  }
  const client = new Client({ host, port, user, database, password, connectionTimeoutMillis: 5000 });
  try {
    await client.connect();
    await client.query("SELECT 1");
    const url = new URL(`postgresql://${host}:${port}/`);
    url.pathname = database;
    url.username = user;
    url.password = password;
    url.searchParams.set("schema", "public");

    const source = await readFile(envPath, "utf8");
    const line = `DATABASE_URL=${JSON.stringify(url.toString())}`;
    const next = /^DATABASE_URL=.*$/m.test(source)
      ? source.replace(/^DATABASE_URL=.*$/m, () => line)
      : `${source}\n${line}\n`;
    await writeFile(envPath, next, { encoding: "utf8", mode: 0o600 });
    console.log("Conexión validada y DATABASE_URL guardada localmente. No se muestran credenciales.");
  } finally { await client.end(); }
}

main().catch((error) => {
  if (["Completa POSTGRES_PASSWORD", "Este configurador"].some((prefix) => error.message?.startsWith(prefix))) {
    console.error(error.message);
  } else if (error.code === "28P01") {
    console.error("PostgreSQL rechazó la contraseña. Revisa POSTGRES_USER y POSTGRES_PASSWORD en el archivo .env.");
  } else {
    console.error("No se pudo validar la conexión. Revisa el servicio, la base y las variables locales. No se muestran secretos.");
  }
  process.exitCode = 1;
});
