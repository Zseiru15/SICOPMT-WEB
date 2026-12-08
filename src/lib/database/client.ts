import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "@/generated/prisma/client";

const databaseGlobal = globalThis as unknown as {
  sicopmtDatabase?: PrismaClient;
};

export function getDatabase(): PrismaClient {
  if (databaseGlobal.sicopmtDatabase) return databaseGlobal.sicopmtDatabase;

  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) {
    throw new Error("DATABASE_URL no está configurada. Completa el archivo .env local.");
  }

  const adapter = new PrismaPg({
    connectionString,
    // El adaptador Prisma serializa fechas en UTC; PostgreSQL debe usar la misma zona.
    options: "-c timezone=UTC",
    max: 5,
    connectionTimeoutMillis: 5000,
    idleTimeoutMillis: 30000,
  });

  const client = new PrismaClient({ adapter });
  databaseGlobal.sicopmtDatabase = client;
  return client;
}

