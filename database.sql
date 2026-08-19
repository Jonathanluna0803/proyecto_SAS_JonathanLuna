-- =====================================================================
-- Proyecto: Eventos Premier SAS — Sistema de Reservas de Salones
-- Script: 01_database.sql
-- Descripción: Creación de la base de datos, tablas y relaciones
-- =====================================================================

DROP DATABASE IF EXISTS eventos_premier;
CREATE DATABASE eventos_premier;
USE eventos_premier;

-- ---------------------------------------------------------------------
-- Tabla: salones
-- ---------------------------------------------------------------------
CREATE TABLE salones (
    id_salon        INT AUTO_INCREMENT PRIMARY KEY,
    nombre_salon    VARCHAR(100) NOT NULL,
    capacidad       INT NOT NULL,
    precio_hora     DECIMAL(10,2) NOT NULL,
    estado          ENUM('Disponible', 'Ocupado', 'En mantenimiento') NOT NULL DEFAULT 'Disponible',
    encargado       VARCHAR(100)
);

-- ---------------------------------------------------------------------
-- Tabla: clientes
-- ---------------------------------------------------------------------
CREATE TABLE clientes (
    id_cliente          INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo     VARCHAR(150) NOT NULL,
    identificacion      VARCHAR(20)  NOT NULL UNIQUE,
    telefono            VARCHAR(20),
    correo_electronico  VARCHAR(100),
    tipo_cliente        ENUM('Individual', 'Corporativo') NOT NULL DEFAULT 'Individual'
);

-- ---------------------------------------------------------------------
-- Tabla: reservas (relación N-1 con clientes y salones)
-- total_horas y valor_total se calculan automáticamente mediante
-- el trigger calcular_totales_reserva_trigger (ver 03_triggers.sql)
-- ---------------------------------------------------------------------
CREATE TABLE reservas (
    id_reserva      INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente      INT NOT NULL,
    id_salon        INT NOT NULL,
    fecha_inicio    DATETIME NOT NULL,
    fecha_fin       DATETIME NOT NULL,
    total_horas     DECIMAL(6,2) NOT NULL DEFAULT 0,
    valor_total     DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_reservas_cliente FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    CONSTRAINT fk_reservas_salon   FOREIGN KEY (id_salon)   REFERENCES salones(id_salon),
    CONSTRAINT chk_fechas_reserva  CHECK (fecha_fin > fecha_inicio)
);

-- ---------------------------------------------------------------------
-- Tabla: pagos
-- ---------------------------------------------------------------------
CREATE TABLE pagos (
    id_pago         INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva      INT NOT NULL,
    fecha_pago      DATE NOT NULL,
    monto_pagado    DECIMAL(12,2) NOT NULL,
    metodo_pago     ENUM('Efectivo', 'Tarjeta', 'Transferencia') NOT NULL,
    CONSTRAINT fk_pagos_reserva FOREIGN KEY (id_reserva) REFERENCES reservas(id_reserva)
);

-- ---------------------------------------------------------------------
-- Tabla: auditoria_precios
-- ---------------------------------------------------------------------
CREATE TABLE auditoria_precios (
    id_auditoria    INT AUTO_INCREMENT PRIMARY KEY,
    id_salon        INT NOT NULL,
    usuario         VARCHAR(100) NOT NULL,
    precio_anterior DECIMAL(10,2) NOT NULL,
    precio_nuevo    DECIMAL(10,2) NOT NULL,
    fecha_cambio    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_auditoria_salon FOREIGN KEY (id_salon) REFERENCES salones(id_salon)
);

-- =====================================================================
-- Datos de ejemplo
-- =====================================================================

INSERT INTO salones (nombre_salon, capacidad, precio_hora, estado, encargado) VALUES
('Salón Esmeralda',   80,  120000.00, 'Disponible', 'Laura Jiménez'),
('Salón Diamante',    200, 250000.00, 'Disponible', 'Andrés Molina'),
('Salón Zafiro',      50,  90000.00,  'En mantenimiento', 'Sofía Herrera'),
('Salón Rubí',        120, 160000.00, 'Disponible', 'Camilo Reyes');

INSERT INTO clientes (nombre_completo, identificacion, telefono, correo_electronico, tipo_cliente) VALUES
('Constructora Andina S.A.S.',   '900123456', '6017001234', 'contacto@andina.com',      'Corporativo'),
('María Fernanda López',         '1023456789','3159876543', 'mflopez@example.com',      'Individual'),
('Tech Solutions Ltda.',         '900234567', '6017002345', 'eventos@techsolutions.com','Corporativo'),
('Julián David Castro',          '1034567890','3167654321', 'julian.castro@example.com','Individual');

-- ---------------------------------------------------------------------
-- Nota: las reservas se insertan en 02 ejemplos separados para no chocar
-- con el orden de carga de funciones/triggers. Ver 04_views_and_queries.sql
-- para inserciones de prueba una vez cargados functions y triggers.
-- ---------------------------------------------------------------------