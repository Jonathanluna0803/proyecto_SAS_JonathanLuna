-- =====================================================================
-- Proyecto: Eventos Premier SAS — Sistema de Reservas de Salones
-- Script: 03_triggers.sql
-- Descripción: Triggers de control de disponibilidad y auditoría
-- =====================================================================

USE eventos_premier;

DELIMITER $$

-- ---------------------------------------------------------------------
-- calcular_totales_reserva_trigger
-- Trigger de apoyo (no listado explícitamente en el enunciado, pero
-- necesario para cumplir "total de horas y valor total calculado
-- automáticamente"). Se ejecuta antes de insertar una reserva y usa
-- la función calcular_total_reserva para completar total_horas y
-- valor_total sin intervención manual.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS calcular_totales_reserva_trigger$$

CREATE TRIGGER calcular_totales_reserva_trigger
BEFORE INSERT ON reservas
FOR EACH ROW
BEGIN
    DECLARE v_precio_hora DECIMAL(10,2);
    DECLARE v_horas DECIMAL(6,2);

    SELECT precio_hora INTO v_precio_hora
    FROM salones
    WHERE id_salon = NEW.id_salon;

    SET v_horas = TIMESTAMPDIFF(MINUTE, NEW.fecha_inicio, NEW.fecha_fin) / 60.0;

    SET NEW.total_horas = v_horas;
    SET NEW.valor_total  = calcular_total_reserva(v_precio_hora, v_horas);
END$$

-- ---------------------------------------------------------------------
-- actualizar_estado_salon_trigger
-- Al registrar una nueva reserva, el estado del salón cambia a
-- 'Ocupado'.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS actualizar_estado_salon_trigger$$

CREATE TRIGGER actualizar_estado_salon_trigger
AFTER INSERT ON reservas
FOR EACH ROW
BEGIN
    UPDATE salones
    SET estado = 'Ocupado'
    WHERE id_salon = NEW.id_salon;
END$$

-- ---------------------------------------------------------------------
-- liberar_salon_trigger
-- Al eliminar una reserva, el salón vuelve a 'Disponible'.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS liberar_salon_trigger$$

CREATE TRIGGER liberar_salon_trigger
AFTER DELETE ON reservas
FOR EACH ROW
BEGIN
    UPDATE salones
    SET estado = 'Disponible'
    WHERE id_salon = OLD.id_salon;
END$$

-- ---------------------------------------------------------------------
-- auditoria_precios_trigger
-- Cuando se actualiza el precio por hora de un salón, registra el
-- cambio en auditoria_precios con usuario, fecha, y valor
-- anterior/nuevo.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS auditoria_precios_trigger$$

CREATE TRIGGER auditoria_precios_trigger
BEFORE UPDATE ON salones
FOR EACH ROW
BEGIN
    IF NEW.precio_hora <> OLD.precio_hora THEN
        INSERT INTO auditoria_precios (id_salon, usuario, precio_anterior, precio_nuevo, fecha_cambio)
        VALUES (OLD.id_salon, CURRENT_USER(), OLD.precio_hora, NEW.precio_hora, NOW());
    END IF;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Ejemplos de prueba
-- ---------------------------------------------------------------------
-- INSERT INTO reservas (id_cliente, id_salon, fecha_inicio, fecha_fin)
-- VALUES (1, 1, '2026-09-10 14:00:00', '2026-09-10 18:00:00');
-- SELECT estado FROM salones WHERE id_salon = 1;  -- Ocupado

-- DELETE FROM reservas WHERE id_reserva = 1;
-- SELECT estado FROM salones WHERE id_salon = 1;  -- Disponible

-- UPDATE salones SET precio_hora = 135000.00 WHERE id_salon = 1;
-- SELECT * FROM auditoria_precios;