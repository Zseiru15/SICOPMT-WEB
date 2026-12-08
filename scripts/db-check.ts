import "dotenv/config";
import { getDatabase } from "../src/lib/database/client";

async function main() {
  const db = getDatabase();
  try {
    await db.$queryRaw`SELECT 1`;
    const [sites, laboratories, roles, users] = await Promise.all([
      db.site.count(),
      db.laboratory.count(),
      db.role.count(),
      db.user.count(),
    ]);
    console.log("Conexión PostgreSQL y consultas Prisma correctas.");
    console.log({ sedes: sites, laboratorios: laboratories, roles, usuarios: users });
  } finally {
    await db.$disconnect();
  }
}

main().catch(() => {
  console.error("No se pudo verificar la base. Revisa DATABASE_URL, PostgreSQL y las migraciones. No se muestran datos de conexión.");
  process.exitCode = 1;
});
