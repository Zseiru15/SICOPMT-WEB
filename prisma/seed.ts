import "dotenv/config";
import { getDatabase } from "../src/lib/database/client";

const roles = [
  { key: "ADMIN_INSTITUCIONAL", name: "Administrador institucional" },
  { key: "ADMIN_SEDE", name: "Administrador de sede" },
  { key: "LABORATORISTA", name: "Laboratorista" },
  { key: "DOCENTE", name: "Docente" },
  { key: "ESTUDIANTE", name: "Estudiante" },
];

async function main() {
  const db = getDatabase();
  try {
    await db.$transaction(async (tx) => {
      for (const role of roles) {
        await tx.role.upsert({ where: { key: role.key }, update: { name: role.name }, create: role });
      }
      await tx.site.upsert({
        where: { code: "YOPAL" },
        update: {},
        create: { code: "YOPAL", name: "UNISANGIL Yopal", city: "Yopal" },
      });
    });
    console.log("Catálogo de roles y sede Yopal preparados. No se crearon usuarios ni contraseñas predeterminadas.");
  } finally {
    await db.$disconnect();
  }
}

main().catch(() => {
  console.error("No se pudo cargar el catálogo inicial. Verifica la conexión y las migraciones.");
  process.exitCode = 1;
});
