import { config } from "dotenv";
import { Client } from "pg";
import { randomBytes } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import path from "node:path";

const envPath = path.resolve(".env");
config({ path: envPath, quiet: true });
const databaseName = "sicopmt_web";
const applicationRole = "sicopmt_web_app";

async function saveVariable(name, value) {
  const source = await readFile(envPath, "utf8");
  const line = `${name}=${JSON.stringify(value)}`;
  const pattern = new RegExp(`^${name}=.*$`, "m");
  await writeFile(envPath, pattern.test(source) ? source.replace(pattern, () => line) : `${source}\n${line}\n`, { encoding: "utf8", mode: 0o600 });
  process.env[name] = value;
}

function existingApplicationUrl() {
  const raw = process.env.DATABASE_URL;
  if (!raw) return null;
  const url = new URL(raw);
  if (url.pathname !== `/${databaseName}` || decodeURIComponent(url.username) !== applicationRole) {
    throw new Error("DATABASE_URL ya apunta a otra base o usuario. Se conserva sin cambios.");
  }
  return url;
}

async function main() {
  const host = process.env.POSTGRES_ADMIN_HOST || "127.0.0.1";
  const port = Number(process.env.POSTGRES_ADMIN_PORT || "5432");
  if (host !== "127.0.0.1" && host !== "localhost") {
    throw new Error("Este preparador está limitado al PostgreSQL local.");
  }
  let applicationUrl = existingApplicationUrl();
  const adminPassword = process.env.POSTGRES_ADMIN_PASSWORD;
  if (!adminPassword) {
    if (applicationUrl) {
      const app = new Client({ connectionString: applicationUrl.toString(), connectionTimeoutMillis: 5000 });
      try {
        await app.connect();
        await app.query("SELECT 1");
        console.log("La base sicopmt_web ya está preparada y accesible.");
        return;
      } finally { await app.end(); }
    }
    throw new Error("Completa POSTGRES_ADMIN_PASSWORD en el archivo .env local y vuelve a ejecutar npm run db:setup.");
  }

  const admin = new Client({ host, port, database: "postgres", user: process.env.POSTGRES_ADMIN_USER || "postgres", password: adminPassword, connectionTimeoutMillis: 5000 });
  try {
    await admin.connect();
    const existingDatabase = await admin.query("SELECT pg_get_userbyid(datdba) AS owner FROM pg_database WHERE datname = $1", [databaseName]);
    if (existingDatabase.rowCount && existingDatabase.rows[0].owner !== applicationRole) {
      throw new Error("sicopmt_web ya existe con otro propietario. No se modificó esa base.");
    }
    const existingRole = await admin.query("SELECT rolname FROM pg_roles WHERE rolname = $1", [applicationRole]);
    if (existingRole.rowCount && !applicationUrl) {
      throw new Error("El usuario sicopmt_web_app ya existe. Configura su DATABASE_URL; no se cambiará su contraseña.");
    }

    if (!applicationUrl) {
      applicationUrl = new URL(`postgresql://${host}:${port}/${databaseName}`);
      applicationUrl.username = applicationRole;
      applicationUrl.password = randomBytes(32).toString("base64url");
      applicationUrl.searchParams.set("schema", "public");
    }
    if (!existingRole.rowCount) {
      const password = decodeURIComponent(applicationUrl.password).replaceAll("'", "''");
      await admin.query(`CREATE ROLE "sicopmt_web_app" LOGIN PASSWORD '${password}' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION`);
    }
    // Conservar la clave generada antes de crear la base permite reintentar sin rotarla.
    await saveVariable("DATABASE_URL", applicationUrl.toString());
    if (!existingDatabase.rowCount) {
      await admin.query('CREATE DATABASE "sicopmt_web" OWNER "sicopmt_web_app" ENCODING \'UTF8\'');
      console.log("Base sicopmt_web creada con un usuario exclusivo de la aplicación.");
    }
    await saveVariable("POSTGRES_ADMIN_PASSWORD", "");
    console.log("DATABASE_URL guardada localmente. La contraseña administrativa temporal se retiró del .env.");
  } finally { await admin.end(); }
}

main().catch((error) => {
  const known = ["Completa POSTGRES", "Este preparador", "sicopmt_web ya", "El usuario sicopmt", "DATABASE_URL ya"];
  if (known.some((prefix) => error.message?.startsWith(prefix))) {
    console.error(error.message);
  } else if (error.code === "28P01") {
    console.error("PostgreSQL rechazó la contraseña administrativa. Revisa el archivo .env local.");
  } else {
    console.error("No se pudo preparar PostgreSQL. Revisa el servicio, el puerto y las credenciales locales. No se muestran secretos.");
  }
  process.exitCode = 1;
});
