-- =====================================================================
-- Proyecto: Eventos Premier SAS — Sistema de Reservas de Salones
-- Script: 02_functions.sql
-- Descripción: Funciones para automatizar cálculos y validaciones
-- =====================================================================

USE eventos_premier;

DELIMITER $$

-- ---------------------------------------------------------------------
-- calcular_total_reserva
-- Recibe el precio por hora de un salón y la cantidad de horas
-- reservadas, y retorna el valor total incluyendo IVA (19%).
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS calcular_total_reserva$$

CREATE FUNCTION calcular_total_reserva(p_precio_hora DECIMAL(10,2), p_horas DECIMAL(6,2))
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    RETURN ROUND(p_precio_hora * p_horas * 1.19, 2);
END$$

-- ---------------------------------------------------------------------
-- verificar_disponibilidad
-- Recibe un salón y un rango de fecha/hora, y retorna 1 si el salón
-- está disponible en ese rango, o 0 si existe una reserva que se
-- traslapa con el rango solicitado.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS verificar_disponibilidad$$

CREATE FUNCTION verificar_disponibilidad(p_id_salon INT, p_fecha_inicio DATETIME, p_fecha_fin DATETIME)
RETURNS TINYINT(1)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_conflictos INT;

    SELECT COUNT(*)
    INTO v_conflictos
    FROM reservas
    WHERE id_salon = p_id_salon
      AND fecha_inicio < p_fecha_fin
      AND fecha_fin > p_fecha_inicio;

    IF v_conflictos > 0 THEN
        RETURN 0;
    ELSE
        RETURN 1;
    END IF;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Ejemplos de uso
-- ---------------------------------------------------------------------
-- SELECT calcular_total_reserva(120000.00, 4);
-- SELECT verificar_disponibilidad(1, '2026-09-10 14:00:00', '2026-09-10 18:00:00');