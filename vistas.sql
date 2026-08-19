-- =====================================================================
-- Proyecto: Eventos Premier SAS — Sistema de Reservas de Salones
-- Script: 04_views_and_queries.sql
-- Descripción: Vistas, consultas analíticas y datos de prueba
-- =====================================================================

USE eventos_premier;

-- =====================================================================
-- Datos de prueba de reservas y pagos
-- (total_horas y valor_total se completan automáticamente por trigger,
--  y el estado del salón cambia a 'Ocupado' automáticamente)
-- =====================================================================

INSERT INTO reservas (id_cliente, id_salon, fecha_inicio, fecha_fin) VALUES
(1, 2, '2026-08-05 09:00:00', '2026-08-05 13:00:00'),
(2, 1, '2026-08-10 15:00:00', '2026-08-10 19:00:00'),
(1, 4, '2026-08-15 08:00:00', '2026-08-15 12:00:00'),
(3, 2, '2026-09-01 10:00:00', '2026-09-01 16:00:00'),
(1, 1, '2026-09-05 14:00:00', '2026-09-05 17:00:00'),
(3, 4, '2026-09-12 09:00:00', '2026-09-12 13:00:00'),
(1, 2, '2026-09-20 18:00:00', '2026-09-20 23:00:00');

-- Liberar los salones para que otras consultas de disponibilidad
-- reflejen escenarios variados (simula reservas ya finalizadas)
UPDATE salones SET estado = 'Disponible' WHERE id_salon IN (1, 4);

INSERT INTO pagos (id_reserva, fecha_pago, monto_pagado, metodo_pago) VALUES
(1, '2026-08-01', 1190000.00, 'Transferencia'),
(2, '2026-08-08', 571200.00,  'Tarjeta'),
(3, '2026-08-12', 761600.00,  'Efectivo'),
(4, '2026-08-28', 1785000.00, 'Transferencia'),
(5, '2026-09-02', 428400.00,  'Tarjeta');


-- =====================================================================
-- VISTA
-- =====================================================================

-- ---------------------------------------------------------------------
-- vista_resumen_reservas
-- Nombre del cliente, nombre del salón, fecha de inicio, fecha fin,
-- total y estado (del salón).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vista_resumen_reservas AS
SELECT
    r.id_reserva,
    c.nombre_completo AS cliente,
    s.nombre_salon    AS salon,
    r.fecha_inicio,
    r.fecha_fin,
    r.valor_total      AS total,
    s.estado
FROM reservas r
JOIN clientes c ON r.id_cliente = c.id_cliente
JOIN salones  s ON r.id_salon   = s.id_salon;


-- =====================================================================
-- CONSULTAS REQUERIDAS
-- =====================================================================

-- 1. Reservas realizadas en un rango de fechas (BETWEEN)
SELECT id_reserva, id_cliente, id_salon, fecha_inicio, fecha_fin, valor_total
FROM reservas
WHERE fecha_inicio BETWEEN '2026-08-01 00:00:00' AND '2026-08-31 23:59:59';

-- 2. Salones con capacidad mayor a X personas y estado = 'Disponible'
--    (ejemplo con X = 60)
SELECT id_salon, nombre_salon, capacidad, precio_hora, estado
FROM salones
WHERE capacidad > 60
  AND estado = 'Disponible';

-- 3. Clientes corporativos que hayan hecho más de 3 reservas
SELECT
    c.id_cliente,
    c.nombre_completo,
    COUNT(r.id_reserva) AS total_reservas
FROM clientes c
JOIN reservas r ON c.id_cliente = r.id_cliente
WHERE c.tipo_cliente = 'Corporativo'
GROUP BY c.id_cliente, c.nombre_completo
HAVING COUNT(r.id_reserva) > 3;

-- Consulta de la vista de resumen
SELECT * FROM vista_resumen_reservas
ORDER BY fecha_inicio;