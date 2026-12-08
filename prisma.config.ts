import "dotenv/config";
import { defineConfig } from "prisma/config";

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
    seed: "tsx prisma/seed.ts",
  },
  // Generar el cliente no necesita una conexión; migrar sí la requiere.
  datasource: { url: process.env.DATABASE_URL ?? "" },
});
