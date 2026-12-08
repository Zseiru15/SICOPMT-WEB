BEGIN;
ALTER TABLE detalle_devoluciones ADD COLUMN sin_uso boolean NOT NULL DEFAULT false;
ALTER TABLE detalle_devoluciones ADD CONSTRAINT devolucion_sin_uso_buen_estado CHECK (NOT sin_uso OR condicion='GOOD');

CREATE OR REPLACE FUNCTION validar_detalle_devolucion() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE d detalle_entregas%ROWTYPE; solicitud detalle_prestamos%ROWTYPE; devolucion devoluciones%ROWTYPE;
BEGIN
 SELECT * INTO d FROM detalle_entregas WHERE id=NEW.detalle_entrega_id FOR UPDATE;
 SELECT * INTO solicitud FROM detalle_prestamos WHERE id=d.detalle_prestamo_id;
 SELECT * INTO devolucion FROM devoluciones WHERE id=NEW.devolucion_id;
 IF (NOT solicitud.requiere_devolucion AND NOT NEW.sin_uso) OR solicitud.prestamo_id<>devolucion.prestamo_id OR devolucion.devuelto_en<(SELECT entregado_en FROM entregas WHERE id=d.entrega_id) THEN
  RAISE EXCEPTION 'La devolucion debe corresponder a su entrega; consumibles solo sin usar' USING ERRCODE='23514';
 END IF;
 IF COALESCE((SELECT sum(cantidad) FROM detalle_devoluciones WHERE detalle_entrega_id=d.id),0)+NEW.cantidad>d.cantidad THEN
  RAISE EXCEPTION 'La cantidad devuelta supera la entregada' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;

-- Sustituye únicamente la regla de RETURN. Las demás reglas se conservan.
CREATE OR REPLACE FUNCTION aplicar_movimiento_inventario() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE q numeric:=NEW.cantidad; a numeric:=NEW.delta_disponible; p numeric:=NEW.delta_prestado;
 m numeric:=NEW.delta_mantenimiento; t numeric:=NEW.delta_transito; b numeric:=NEW.delta_baja; c numeric:=NEW.delta_consumido;
 es_retornable boolean; valido boolean:=false; recurso uuid;
BEGIN
 SELECT e.recurso_id,r.retornable INTO recurso,es_retornable FROM existencias e JOIN recursos r ON r.id=e.recurso_id WHERE e.id=NEW.existencia_id;
 PERFORM 1 FROM recursos WHERE id=recurso FOR UPDATE;
 CASE NEW.tipo
 WHEN 'ENTRY' THEN valido:=a=q AND p=0 AND m=0 AND t=0 AND b=0 AND c=0;
 WHEN 'DELIVERY' THEN valido:=es_retornable AND a=-q AND p=q AND m=0 AND t=0 AND b=0 AND c=0 AND NEW.detalle_entrega_id IS NOT NULL;
 WHEN 'CONSUMPTION' THEN valido:=NOT es_retornable AND a=-q AND c=q AND p=0 AND m=0 AND t=0 AND b=0 AND NEW.detalle_entrega_id IS NOT NULL;
 WHEN 'RETURN' THEN
  valido:=NEW.detalle_devolucion_id IS NOT NULL AND (
   (es_retornable AND p=-q AND a>=0 AND m>=0 AND a+m=q AND t=0 AND b=0 AND c=0) OR
   (NOT es_retornable AND a=q AND c=-q AND p=0 AND m=0 AND t=0 AND b=0 AND EXISTS(SELECT 1 FROM detalle_devoluciones WHERE id=NEW.detalle_devolucion_id AND sin_uso AND condicion='GOOD')));
 WHEN 'MAINTENANCE_OUT' THEN valido:=a=-q AND m=q AND p=0 AND t=0 AND b=0 AND c=0 AND NEW.detalle_mantenimiento_id IS NOT NULL;
 WHEN 'MAINTENANCE_IN' THEN valido:=a=q AND m=-q AND p=0 AND t=0 AND b=0 AND c=0 AND NEW.detalle_mantenimiento_id IS NOT NULL;
 WHEN 'RETIREMENT' THEN valido:=a<=0 AND m<=0 AND a+m=-q AND b=q AND p=0 AND t=0 AND c=0 AND NEW.detalle_baja_id IS NOT NULL;
 WHEN 'TRANSFER_OUT' THEN valido:=a=-q AND t=q AND p=0 AND m=0 AND b=0 AND c=0 AND NEW.detalle_traslado_id IS NOT NULL;
 WHEN 'TRANSFER_IN' THEN valido:=((t=-q AND a=0) OR (a=q AND t=0)) AND p=0 AND m=0 AND b=0 AND c=0 AND NEW.detalle_traslado_id IS NOT NULL;
 WHEN 'ADJUSTMENT' THEN valido:=abs(a)=q AND p=0 AND m=0 AND t=0 AND b=0 AND c=0;
 END CASE;
 IF NOT valido THEN RAISE EXCEPTION 'Los cambios de saldo no corresponden al tipo de movimiento' USING ERRCODE='23514'; END IF;
 UPDATE existencias SET disponible=disponible+a,prestado=prestado+p,mantenimiento=mantenimiento+m,en_transito=en_transito+t,baja=baja+b,consumido=consumido+c,actualizado_en=CURRENT_TIMESTAMP WHERE id=NEW.existencia_id;
 RETURN NEW;
END $$;
COMMIT;
