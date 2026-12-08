BEGIN;
CREATE TYPE "UserProfileStatus" AS ENUM ('PENDING', 'COMPLETE');
ALTER TABLE usuarios
 ADD COLUMN estado_perfil "UserProfileStatus" NOT NULL DEFAULT 'PENDING',
 ALTER COLUMN correo DROP NOT NULL,
 ALTER COLUMN activo SET DEFAULT false,
 ALTER COLUMN cedula DROP NOT NULL;

-- No se inventan identificaciones, correos, contraseñas ni consentimientos.
UPDATE usuarios SET estado_perfil='COMPLETE'
 WHERE cedula IS NOT NULL AND correo IS NOT NULL;
UPDATE usuarios SET activo=false WHERE estado_perfil='PENDING';
ALTER TABLE usuarios
 ADD CONSTRAINT usuario_perfil_completo CHECK (estado_perfil<>'COMPLETE' OR (cedula IS NOT NULL AND correo IS NOT NULL)),
 ADD CONSTRAINT usuario_acceso_completo CHECK (NOT activo OR (estado_perfil='COMPLETE' AND contrasena_hash IS NOT NULL));
CREATE INDEX usuarios_perfiles_pendientes ON usuarios(estado_perfil) WHERE estado_perfil='PENDING';
COMMIT;
