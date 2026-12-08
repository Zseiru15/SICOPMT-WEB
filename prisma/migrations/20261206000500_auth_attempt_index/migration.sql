BEGIN;
CREATE INDEX auditoria_intentos_acceso_idx ON auditoria(entidad_id,fecha) WHERE accion='AUTH_LOGIN_FAILED';
COMMIT;
