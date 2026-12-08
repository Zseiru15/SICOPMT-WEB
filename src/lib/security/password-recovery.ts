import { createHmac, randomBytes } from "node:crypto";
import { getDatabase } from "@/lib/database/client";
import { digestToken } from "./login-service";
import { hashPassword, passwordMeetsPolicy } from "./password";
export type RecoveryIdentity = { documentCountry: string; documentType: string; documentNumber: string; email: string };
export type RecoveryDelivery = (email: string, token: string) => Promise<void>;
export async function requestPasswordRecovery(input: RecoveryIdentity, deliver: RecoveryDelivery): Promise<void> {
 const secret=process.env.AUTH_SECRET;if(!secret) throw new Error("Recovery is not configured");
 const {documentCountry,documentType,documentNumber}=input;
 const email=input.email.trim().toLowerCase();
 if(!/^[A-Z]{2}$/.test(documentCountry)||!/^[A-Z][A-Z0-9_-]{0,19}$/.test(documentType)||!/^[A-Za-z0-9][A-Za-z0-9 ./-]{0,29}$/.test(documentNumber)||email.length>254||!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return;
 const key=createHmac("sha256",secret).update(JSON.stringify([documentCountry,documentType,documentNumber])).digest("hex");
 const db=getDatabase();
 const issued=await db.$transaction(async tx=>{
  await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${key}))`;
  const attempts=await tx.auditEntry.count({where:{action:"PASSWORD_RECOVERY_ATTEMPT",entityId:key,createdAt:{gt:new Date(Date.now()-900000)}}});
  if(attempts>=3) return null;
  await tx.auditEntry.create({data:{action:"PASSWORD_RECOVERY_ATTEMPT",entity:"recuperacion",entityId:key}});
  await tx.$queryRaw`SELECT numero_documento FROM usuarios WHERE pais_documento=${documentCountry} AND tipo_documento=${documentType} AND numero_documento=${documentNumber} FOR UPDATE`;
  const user=await tx.user.findUnique({where:{documentCountry_documentType_documentNumber:{documentCountry,documentType,documentNumber}},include:{country:true,documentTypeCatalog:true}});
  if(!user?.active||!user.passwordHash||!user.country.active||!user.documentTypeCatalog.active||user.email?.toLowerCase()!==email) return null;
  const token=randomBytes(32).toString("base64url");
  const row=await tx.passwordRecovery.create({data:{method:"EMAIL",tokenHash:digestToken(token),userCountry:documentCountry,userDocumentType:documentType,userDocumentNumber:documentNumber,identityVerification:`email:${email}`,expiresAt:new Date(Date.now()+1800000)}});
  return {token,row,email};
 });
 if(!issued) return;
 const identity={userCountry:documentCountry,userDocumentType:documentType,userDocumentNumber:documentNumber};
 try {
  await deliver(issued.email,issued.token);
 } catch {
  await db.$transaction(async tx=>{
   await tx.passwordRecovery.update({where:{id:issued.row.id},data:{revokedAt:new Date()}});
   await tx.auditEntry.create({data:{...identity,action:"PASSWORD_RECOVERY_DELIVERY_FAILED",entity:"recuperaciones_contrasena",entityId:String(issued.row.id),result:"FAILURE",detail:{method:"EMAIL"}}});
  });
  return; // Misma respuesta pública: no revela si existe la cuenta.
 }
 await db.$transaction(async tx=>{
  await tx.passwordRecovery.updateMany({where:{...identity,id:{lt:issued.row.id},method:"EMAIL",consumedAt:null,revokedAt:null},data:{revokedAt:new Date()}});
  await tx.auditEntry.create({data:{...identity,action:"PASSWORD_RECOVERY_REQUESTED",entity:"recuperaciones_contrasena",entityId:String(issued.row.id),detail:{method:"EMAIL"}}});
 });
}
export async function completePasswordRecovery(token: string,password: string): Promise<boolean> {
 if(!/^[A-Za-z0-9_-]{43}$/.test(token)||!passwordMeetsPolicy(password)) return false;
 const db=getDatabase();const tokenHash=digestToken(token);
 const candidate=await db.passwordRecovery.findUnique({where:{tokenHash}});
 if(!candidate||candidate.method!=="EMAIL"||candidate.consumedAt||candidate.revokedAt||candidate.expiresAt<=new Date()) return false;
 const passwordHash=await hashPassword(password);
 return db.$transaction(async tx=>{
  const {userCountry,userDocumentType,userDocumentNumber}=candidate;
  await tx.$queryRaw`SELECT numero_documento FROM usuarios WHERE pais_documento=${userCountry} AND tipo_documento=${userDocumentType} AND numero_documento=${userDocumentNumber} FOR UPDATE`;
  await tx.$queryRaw`SELECT id FROM recuperaciones_contrasena WHERE id=${candidate.id} FOR UPDATE`;
  const row=await tx.passwordRecovery.findUniqueOrThrow({where:{id:candidate.id}});
  const user=await tx.user.findUniqueOrThrow({where:{documentCountry_documentType_documentNumber:{documentCountry:userCountry,documentType:userDocumentType,documentNumber:userDocumentNumber}},include:{country:true,documentTypeCatalog:true}});
  const now=new Date();
  if(row.consumedAt||row.revokedAt||row.expiresAt<=now||!user.active||!user.country.active||!user.documentTypeCatalog.active||row.identityVerification!==`email:${user.email?.toLowerCase()}`||(user.passwordChangedAt&&row.createdAt<user.passwordChangedAt)) return false;
  const identity={userCountry,userDocumentType,userDocumentNumber};
  await tx.passwordRecovery.update({where:{id:row.id},data:{consumedAt:now}});
  await tx.user.update({where:{documentCountry_documentType_documentNumber:{documentCountry:userCountry,documentType:userDocumentType,documentNumber:userDocumentNumber}},data:{passwordHash,passwordChangedAt:now,emailVerifiedAt:now}});
  const closed=await tx.session.updateMany({where:{...identity,endedAt:null},data:{endedAt:now,revokedAt:now}});
  await tx.loginChallenge.updateMany({where:{...identity,consumedAt:null,cancelledAt:null},data:{cancelledAt:now}});
  await tx.passwordRecovery.updateMany({where:{...identity,id:{not:row.id},consumedAt:null,revokedAt:null},data:{revokedAt:now}});
  await tx.auditEntry.create({data:{...identity,action:"PASSWORD_RESET_EMAIL",entity:"usuarios",entityId:`${userCountry}:${userDocumentType}:${userDocumentNumber}`,referenceLabel:"Contraseña restablecida por enlace de correo",detail:{method:"EMAIL",recoveryId:row.id,sessionsRevoked:closed.count}}});
  await tx.securityEvent.create({data:{...identity,type:"PASSWORD_RESET",method:"EMAIL",result:"SUCCESS",recoveryId:row.id,detail:{sessionsRevoked:closed.count}}});
  return true;
 });
}
