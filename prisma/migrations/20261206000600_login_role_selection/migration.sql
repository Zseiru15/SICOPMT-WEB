BEGIN;
CREATE TABLE accesos_pendientes(
 id SERIAL PRIMARY KEY,
 token_hash varchar(64) NOT NULL UNIQUE,
 usuario_pais varchar(2) NOT NULL,
 usuario_tipo_documento varchar(20) NOT NULL,
 usuario_documento varchar(30) NOT NULL,
 creado_en timestamptz(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
 expira_en timestamptz(3) NOT NULL,
 usado_en timestamptz(3),
 cancelado_en timestamptz(3),
 version_contrasena timestamptz(3),
 CONSTRAINT accesos_pendientes_usuario_fkey FOREIGN KEY(usuario_pais,usuario_tipo_documento,usuario_documento) REFERENCES usuarios(pais_documento,tipo_documento,numero_documento) MATCH FULL ON DELETE RESTRICT ON UPDATE CASCADE,
 CONSTRAINT acceso_pendiente_fechas CHECK(expira_en>creado_en AND (usado_en IS NULL OR usado_en>=creado_en) AND (cancelado_en IS NULL OR cancelado_en>=creado_en) AND num_nonnulls(usado_en,cancelado_en)<=1)
);
CREATE INDEX accesos_pendientes_expira_en_idx ON accesos_pendientes(expira_en);
COMMIT;
