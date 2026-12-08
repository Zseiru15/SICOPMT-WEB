import "dotenv/config";
import { readFile } from "node:fs/promises";
import { getDatabase } from "../../src/lib/database/client";
import type { Prisma } from "../../src/generated/prisma/client";

type LegacyUser = {
  id: number; codigo_institucional: string; nombre_depurado: string;
  correo_depurado: string | null; telefono: string | null; rol: string;
  programa_academico: string | null; activo: boolean; fecha_registro: string | null;
  pendientes: string[];
};
type Payload = { sourceName: string; sourceSha256: string; users: LegacyUser[] };
type Catalog = {
  institution: string; source: string; reviewedOn: string;
  sites: { code: string; name: string; city: string }[];
  programs: [string, string, string][];
  laboratories: { siteCode: string; code: string; name: string }[];
};
async function main() {
  const payload: Payload = JSON.parse(await readFile(".local-import/legacy/payload.json", "utf8"));
  const catalog: Catalog = JSON.parse(await readFile("scripts/legacy/catalog.json", "utf8"));
  const users = payload.users.filter(user => !(user.codigo_institucional.trim().toUpperCase() === "ADMIN" && user.rol === "ADMIN"));
  const excludedGenericUsers = payload.users.length - users.length;
  const codes = new Set<string>();
  const emails = new Set<string>();
  for (const user of users) {
    const code = user.codigo_institucional.trim().toUpperCase();
    if (!/^\d{5,30}$/.test(code) || codes.has(code) || !user.nombre_depurado || user.nombre_depurado.length > 150) throw new Error("Invalid user review");
    codes.add(code);
    if (user.correo_depurado) {
      if (user.correo_depurado.length > 254 || emails.has(user.correo_depurado)) throw new Error("Invalid email review");
      emails.add(user.correo_depurado);
    }
  }
  console.log(JSON.stringify({ mode: process.argv.includes("--apply") ? "apply" : "review", sites: catalog.sites.length, programs: catalog.programs.length, pendingUsers: users.length, excludedGenericUsers, laboratories: catalog.laboratories.length, inventory: "pendiente de decisiones; no se importa", historicalSessions: "no se importan" }));
  if (!process.argv.includes("--apply")) return;
  const database = new URL(process.env.DATABASE_URL ?? "");
  if (!["127.0.0.1", "localhost"].includes(database.hostname) || database.pathname !== "/sicopmt_web") throw new Error("Unexpected database");
  const db = getDatabase();
  try {
    const result = await db.$transaction(async (tx) => {
      // Repeating this operation preserves subsequent administrator edits.
      for (const site of catalog.sites) {
        await tx.site.upsert({ where: { code: site.code }, update: {}, create: { ...site } });
      }
      for (const [siteCode, snies, name] of catalog.programs) {
        const site = await tx.site.findUniqueOrThrow({ where: { code: siteCode } });
        const code = `${siteCode}-${snies}`;
        const existing = await tx.academicProgram.findUnique({ where: { code } });
        if (existing && existing.siteCode !== site.code) throw new Error("Program site conflict");
        await tx.academicProgram.upsert({ where: { code }, update: {}, create: { code, name, siteCode: site.code } });
      }
      for (const lab of catalog.laboratories) {
        const site = await tx.site.findUniqueOrThrow({ where: { code: lab.siteCode } });
        await tx.laboratory.upsert({ where: { siteCode_code: { siteCode: site.code, code: lab.code } }, update: {}, create: { siteCode: site.code, code: lab.code, name: lab.name } });
      }
      const roles = [
        ["ADMIN_INSTITUCIONAL", "Administrador institucional"], ["ADMIN_SEDE", "Administrador de sede"],
        ["LABORATORISTA", "Laboratorista"], ["ADMINISTRATIVO", "Administrativo"],
        ["DOCENTE", "Docente"], ["ESTUDIANTE", "Estudiante"],
      ];
      for (const [key, name] of roles) await tx.role.upsert({ where: { key }, update: {}, create: { key, name } });
      for (const [code, name] of [["EQUIPO", "Equipos"], ["CONSUMIBLE", "Consumibles"], ["EXTRA", "Extras"]] as const) {
        await tx.resourceCategory.upsert({ where: { kind: code }, update: {}, create: { kind: code, name } });
      }
      let created = 0, preserved = 0;
      let operationId: number | undefined;
      for (const user of users) {
        const id = user.codigo_institucional.trim();
        if (await tx.user.findUnique({ where: { documentCountry_documentType_documentNumber: { documentCountry: "CO", documentType: "CC", documentNumber: id } } })) { preserved++; continue; }
        await tx.user.create({ data: {
          name: user.nombre_depurado,
          email: user.correo_depurado, phone: user.telefono?.trim() || null,
          documentNumber: id, passwordHash: null, active: false, profileStatus: "PENDING",
          // Consent, verification and personal identifiers cannot be fabricated.
        } });
        operationId ??= (await tx.systemOperation.create({ data: { description: "Importación de usuarios del sistema anterior" } })).id;
        const legacyRecord = {
          code: user.codigo_institucional, name: user.nombre_depurado, email: user.correo_depurado,
          phone: user.telefono, role: user.rol, program: user.programa_academico,
          active: user.activo, registeredAt: user.fecha_registro,
        };
        await tx.auditEntry.create({ data: {
          action: "LEGACY_USER_IMPORT", entity: "usuarios", entityId: `CO:CC:${id}`, referenceLabel: user.nombre_depurado, operationId,
          detail: { systemProcess: "legacy-import-v1", source: payload.sourceName, sourceSha256: payload.sourceSha256, sourceTable: "usuarios", sourceId: user.id, pendingFields: user.pendientes.filter(field => field !== "cedula" && field !== "confirmar_sede"), legacyRecord } as Prisma.InputJsonValue,
        } });
        // Confirmed scope: the legacy records belong to Yopal. Pending users remain disabled.
        if (!["DOCENTE", "ESTUDIANTE"].includes(user.rol)) throw new Error("Legacy user role not reviewed");
        const site = await tx.site.findUniqueOrThrow({ where: { code: "YOPAL" } });
        const role = await tx.role.findUniqueOrThrow({ where: { key: user.rol } });
        await tx.userRole.create({ data: { userDocumentNumber: id, roleCode: role.code, siteCode: site.code } });
        await tx.affiliation.create({ data: { userDocumentNumber: id, siteCode: site.code, type: user.rol } });
        if (user.programa_academico) {
          const normalized = user.programa_academico.normalize("NFD").replace(/[\u0300-\u036f]/g, "").trim().toLowerCase();
          if (normalized !== "ingenieria electronica") throw new Error("Legacy user program not reviewed");
          const program = await tx.academicProgram.findUniqueOrThrow({ where: { code: "YOPAL-53605" } });
          await tx.userProgram.create({ data: { userDocumentNumber: id, programCode: program.code } });
          await tx.userProgramPeriod.create({ data: { userCountry: "CO", userDocumentType: "CC", userDocumentNumber: id, programCode: program.code, notes: "Vinculación importada; fecha académica no confirmada" } });
        }
        created++;
      }
      if (created) await tx.auditEntry.create({ data: {
        action: "INITIAL_CATALOG_IMPORT", entity: "configuracion_inicial", operationId,
        detail: { institution: catalog.institution, academicSource: catalog.source, reviewedOn: catalog.reviewedOn, sites: catalog.sites.length, programs: catalog.programs.length, noPermissionGrants: true, genericAdministratorExcluded: true },
      } });
      return { createdPendingUsers: created, existingUsersPreserved: preserved };
    }, { timeout: 30000, isolationLevel: "Serializable" });
    const counts = { sites: await db.site.count(), programs: await db.academicProgram.count(), users: await db.user.count(), enabledUsers: await db.user.count({ where: { active: true } }), rolesAssigned: await db.userRole.count(), laboratories: await db.laboratory.count(), userPrograms: await db.userProgram.count(), resources: await db.resource.count(), sessions: await db.session.count() };
    console.log(JSON.stringify({ ...result, ...counts }));
  } finally { await db.$disconnect(); }
}
main().catch(() => { console.error("No se completó la importación. La transacción se revierte; revisar conflictos localmente sin exponer datos personales ni credenciales."); process.exitCode = 1; });
