# Eventos Premier SAS — Sistema de Reservas de Salones

## 1. Descripción del proyecto

Eventos Premier SAS es una empresa dedicada al alquiler de salones para reuniones, fiestas y conferencias. Este proyecto digitaliza el manejo de reservas mediante una base de datos relacional en MySQL (`eventos_premier`), que garantiza la disponibilidad de los salones, la correcta gestión de clientes y pagos, y la generación de informes de uso e ingresos.

El sistema automatiza:

- El cálculo del valor total de cada reserva (incluyendo IVA del 19%).
- La verificación de disponibilidad de un salón en un rango de fecha/hora.
- El cambio de estado del salón (Disponible / Ocupado / En mantenimiento) al crear o eliminar una reserva.
- La auditoría de cambios en el precio por hora de cada salón.

## 2. Modelo entidad–relación

<img width="1912" height="993" alt="image" src="https://github.com/user-attachments/assets/f27356f2-075d-49c4-883d-b8a04505e14c" />



    **Relaciones:**

- `clientes` (1) — (N) `reservas`
- `salones` (1) — (N) `reservas`
- `reservas` (1) — (N) `pagos`
- `salones` (1) — (N) `auditoria_precios`

## 3. Estructura del repositorio

```text
eventos_premier/
├── README.md
└── scripts/
    ├── 01_database.sql          -- Base de datos, tablas, relaciones, datos base
    ├── 02_functions.sql         -- Funciones personalizadas
    ├── 03_triggers.sql          -- Triggers de control y auditoría
    └── 04_views_and_queries.sql -- Vista, consultas y datos de prueba de reservas



 4. Ejemplos de funciones

-- Total de una reserva de 4 horas en un salón de $120.000/hora
SELECT calcular_total_reserva(120000.00, 4);
-- Resultado esperado: 571200.00   (120000 * 4 * 1.19)

-- Verificar si el Salón Diamante (id 2) está libre el 5 de agosto entre 9am y 1pm
SELECT verificar_disponibilidad(2, '2026-08-05 09:00:00', '2026-08-05 13:00:00');
-- Resultado esperado: 0 (ocupado, ya existe una reserva en ese rango)

SELECT verificar_disponibilidad(2, '2026-08-06 09:00:00', '2026-08-06 13:00:00');
-- Resultado esperado: 1 (disponible)


5. Ejemplos triggers

-- Al insertar una reserva, el salón pasa a 'Ocupado' automáticamente
INSERT INTO reservas (id_cliente, id_salon, fecha_inicio, fecha_fin)
VALUES (2, 3, '2026-10-01 10:00:00', '2026-10-01 14:00:00');

SELECT estado
FROM salones
WHERE id_salon = 3;
-- 'Ocupado'

-- Al eliminar la reserva, el salón vuelve a 'Disponible'
DELETE FROM reservas
WHERE id_cliente = 2
AND id_salon = 3;

SELECT estado
FROM salones
WHERE id_salon = 3;
-- 'Disponible'

-- Al cambiar el precio por hora, se audita el cambio
UPDATE salones
SET precio_hora = 135000.00
WHERE id_salon = 1;

SELECT *
FROM auditoria_precios
WHERE id_salon = 1;

-- Muestra: usuario, precio_anterior = 120000.00,
-- precio_nuevo = 135000.00, fecha_cambio


6. Ejemplos consultas

-- Reservas de agosto de 2026
SELECT *
FROM reservas
WHERE fecha_inicio BETWEEN
    '2026-08-01 00:00:00'
    AND '2026-08-31 23:59:59';

-- Salones con capacidad > 60 y disponibles
SELECT *
FROM salones
WHERE capacidad > 60
AND estado = 'Disponible';

-- Clientes corporativos con más de 3 reservas
SELECT
    c.nombre_completo,
    COUNT(r.id_reserva) AS total_reservas
FROM clientes c
JOIN reservas r
    ON c.id_cliente = r.id_cliente
WHERE c.tipo_cliente = 'Corporativo'
GROUP BY
    c.id_cliente,
    c.nombre_completo
HAVING COUNT(r.id_reserva) > 3;

-- Vista de resumen de reservas
SELECT *
FROM vista_resumen_reservas
ORDER BY fecha_inicio;
