import { connection } from "next/server";
import { getDatabase } from "@/lib/db";



export async function GET() {
  await connection();
  const headers = { "Cache-Control": "no-store" };
  try {
    await getDatabase().$queryRaw`SELECT 1`;
    return Response.json({ status: "ok" }, { headers });
  } catch {
    // No revelar host, usuario, conexión ni mensajes internos de PostgreSQL.
    return Response.json({ status: "unavailable" }, { status: 503, headers });
  }
}
