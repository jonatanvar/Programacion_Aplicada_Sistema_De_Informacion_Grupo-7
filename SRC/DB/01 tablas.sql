-- =====================================================================
-- Sistema de gestión de alquiler de equipo audiovisual y producción de eventos
-- Script de creación de la base de datos (MySQL /  - XAMPP)
-- 29 tablas, 7 módulos
-- =====================================================================

DROP DATABASE IF EXISTS alquiler_audiovisual;
CREATE DATABASE alquiler_audiovisual CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE alquiler_audiovisual;

-- =====================================================================
-- 1. SEGURIDAD
-- =====================================================================
CREATE TABLE rol (
    id_rol INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE usuario (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    id_rol INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(100) NOT NULL UNIQUE,
    contrasena_hash VARCHAR(255) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    intentos_fallidos INT NOT NULL DEFAULT 0,
    ultimo_acceso DATETIME NULL,
    FOREIGN KEY (id_rol) REFERENCES rol(id_rol)
) ENGINE=InnoDB;

CREATE TABLE bitacora (
    id_bitacora INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NULL,
    accion VARCHAR(100) NOT NULL,
    modulo VARCHAR(50) NULL,
    detalle TEXT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

-- =====================================================================
-- 2. CATÁLOGO Y KITS
-- =====================================================================
CREATE TABLE categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE estado_equipo (
    id_estado_equipo INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(20) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE equipo (
    id_equipo INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    numero_serie VARCHAR(50) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    id_categoria INT NOT NULL,
    id_estado_equipo INT NOT NULL,
    costo_adquisicion DECIMAL(10,2) NOT NULL,
    tarifa_dia DECIMAL(10,2) NOT NULL,
    fecha_adquisicion DATE NULL,
    dias_uso_acumulados INT NOT NULL DEFAULT 0,
    FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria),
    FOREIGN KEY (id_estado_equipo) REFERENCES estado_equipo(id_estado_equipo)
) ENGINE=InnoDB;

CREATE TABLE kit (
    id_kit INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    tarifa_dia DECIMAL(10,2) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE detalle_kit (
    id_kit INT NOT NULL,
    id_equipo INT NOT NULL,
    PRIMARY KEY (id_kit, id_equipo),
    FOREIGN KEY (id_kit) REFERENCES kit(id_kit),
    FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo)
) ENGINE=InnoDB;

-- =====================================================================
-- 3. CLIENTES
-- =====================================================================
CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(15) NOT NULL,
    identificacion VARCHAR(30) NULL,
    telefono VARCHAR(20) NULL,
    correo VARCHAR(100) NULL,
    direccion VARCHAR(200) NULL,
    calificacion TINYINT NOT NULL DEFAULT 5,
    saldo DECIMAL(10,2) NOT NULL DEFAULT 0,
    CHECK (tipo IN ('Persona','Empresa')),
    CHECK (calificacion BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- =====================================================================
-- 4. COTIZACIONES, RESERVAS Y CONTRATOS
-- =====================================================================
CREATE TABLE cotizacion (
    id_cotizacion INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_usuario INT NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'Vigente',
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_vigencia DATE NOT NULL,
    CHECK (estado IN ('Vigente','Convertida','Vencida')),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

CREATE TABLE version_cotizacion (
    id_version INT AUTO_INCREMENT PRIMARY KEY,
    id_cotizacion INT NOT NULL,
    numero_version INT NOT NULL DEFAULT 1,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    descuento_pct DECIMAL(5,2) NOT NULL DEFAULT 0,
    costo_transporte DECIMAL(10,2) NOT NULL DEFAULT 0,
    costo_personal DECIMAL(10,2) NOT NULL DEFAULT 0,
    total DECIMAL(10,2) NOT NULL DEFAULT 0,
    UNIQUE (id_cotizacion, numero_version),
    CHECK (fecha_inicio <= fecha_fin),
    FOREIGN KEY (id_cotizacion) REFERENCES cotizacion(id_cotizacion)
) ENGINE=InnoDB;

CREATE TABLE detalle_cotizacion (
    id_detalle_cot INT AUTO_INCREMENT PRIMARY KEY,
    id_version INT NOT NULL,
    id_equipo INT NULL,
    id_kit INT NULL,
    dias INT NOT NULL,
    tarifa_aplicada DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    CHECK ((id_equipo IS NOT NULL AND id_kit IS NULL) OR (id_equipo IS NULL AND id_kit IS NOT NULL)),
    FOREIGN KEY (id_version) REFERENCES version_cotizacion(id_version),
    FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo),
    FOREIGN KEY (id_kit) REFERENCES kit(id_kit)
) ENGINE=InnoDB;

CREATE TABLE estado_reserva (
    id_estado_reserva INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(20) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE reserva (
    id_reserva INT AUTO_INCREMENT PRIMARY KEY,
    id_cotizacion INT NULL,
    id_cliente INT NOT NULL,
    id_usuario INT NOT NULL,
    id_estado_reserva INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    total DECIMAL(10,2) NOT NULL DEFAULT 0,
    anticipo DECIMAL(10,2) NOT NULL DEFAULT 0,
    deposito_garantia DECIMAL(10,2) NOT NULL DEFAULT 0,
    CHECK (fecha_inicio <= fecha_fin),
    FOREIGN KEY (id_cotizacion) REFERENCES cotizacion(id_cotizacion),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
    FOREIGN KEY (id_estado_reserva) REFERENCES estado_reserva(id_estado_reserva)
) ENGINE=InnoDB;

CREATE TABLE detalle_reserva (
    id_detalle_reserva INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    id_equipo INT NOT NULL,
    id_kit INT NULL,
    tarifa_dia DECIMAL(10,2) NOT NULL,
    dias INT NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva),
    FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo),
    FOREIGN KEY (id_kit) REFERENCES kit(id_kit)
) ENGINE=InnoDB;

CREATE TABLE evento (
    id_evento INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    lugar VARCHAR(150) NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    CHECK (fecha_inicio <= fecha_fin),
    FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva)
) ENGINE=InnoDB;

CREATE TABLE contrato (
    id_contrato INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    numero VARCHAR(20) NOT NULL UNIQUE,
    version INT NOT NULL DEFAULT 1,
    fecha_emision DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva)
) ENGINE=InnoDB;

CREATE TABLE politica_cancelacion (
    id_politica INT AUTO_INCREMENT PRIMARY KEY,
    dias_min INT NOT NULL,
    dias_max INT NULL,
    porcentaje_penalizacion DECIMAL(5,2) NOT NULL,
    activa TINYINT(1) NOT NULL DEFAULT 1,
    CHECK (porcentaje_penalizacion BETWEEN 0 AND 100)
) ENGINE=InnoDB;

-- =====================================================================
-- 5. SALIDA, DEVOLUCIÓN Y COBROS
-- =====================================================================
CREATE TABLE lista_verificacion (
    id_lista INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    id_equipo INT NOT NULL,
    id_usuario INT NOT NULL,
    tipo VARCHAR(10) NOT NULL,
    condicion VARCHAR(20) NOT NULL,
    accesorios TEXT NULL,
    observaciones TEXT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (tipo IN ('Salida','Devolucion')),
    FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva),
    FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

CREATE TABLE foto (
    id_foto INT AUTO_INCREMENT PRIMARY KEY,
    id_lista INT NOT NULL,
    ruta VARCHAR(255) NOT NULL,
    FOREIGN KEY (id_lista) REFERENCES lista_verificacion(id_lista)
) ENGINE=InnoDB;

CREATE TABLE incidente (
    id_incidente INT AUTO_INCREMENT PRIMARY KEY,
    id_lista INT NOT NULL,
    id_equipo INT NOT NULL,
    tipo VARCHAR(15) NOT NULL,
    descripcion TEXT NULL,
    dias_retraso INT NOT NULL DEFAULT 0,
    CHECK (tipo IN ('Dano','Faltante','Retraso')),
    FOREIGN KEY (id_lista) REFERENCES lista_verificacion(id_lista),
    FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo)
) ENGINE=InnoDB;

CREATE TABLE cargo (
    id_cargo INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    id_incidente INT NULL,
    concepto VARCHAR(100) NOT NULL,
    monto DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva),
    FOREIGN KEY (id_incidente) REFERENCES incidente(id_incidente)
) ENGINE=InnoDB;

CREATE TABLE pago (
    id_pago INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    id_usuario INT NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    monto DECIMAL(10,2) NOT NULL,
    forma_pago VARCHAR(30) NOT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (tipo IN ('Anticipo','Cargo','Liquidacion')),
    FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

CREATE TABLE liquidacion (
    id_liquidacion INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL UNIQUE,
    id_usuario INT NOT NULL,
    total_cargos DECIMAL(10,2) NOT NULL DEFAULT 0,
    deposito DECIMAL(10,2) NOT NULL DEFAULT 0,
    saldo DECIMAL(10,2) NOT NULL DEFAULT 0,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

-- =====================================================================
-- 6. MANTENIMIENTO
-- =====================================================================
CREATE TABLE proveedor (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NULL,
    correo VARCHAR(100) NULL
) ENGINE=InnoDB;

CREATE TABLE mantenimiento (
    id_mantenimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_equipo INT NOT NULL,
    id_proveedor INT NULL,
    tipo VARCHAR(12) NOT NULL,
    criterio VARCHAR(10) NULL,
    dias_uso_limite INT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    falla TEXT NULL,
    costo DECIMAL(10,2) NOT NULL DEFAULT 0,
    estado VARCHAR(15) NOT NULL DEFAULT 'Programado',
    CHECK (tipo IN ('Preventivo','Correctivo')),
    CHECK (criterio IS NULL OR criterio IN ('Fecha','Uso')),
    CHECK (estado IN ('Programado','En proceso','Finalizado','Cancelado')),
    FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo),
    FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor)
) ENGINE=InnoDB;

-- =====================================================================
-- 7. PERSONAL TÉCNICO
-- =====================================================================
CREATE TABLE especialidad (
    id_especialidad INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE tecnico (
    id_tecnico INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NULL UNIQUE,
    id_especialidad INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NULL,
    tarifa_dia DECIMAL(10,2) NOT NULL,
    activo TINYINT(1) NOT NULL DEFAULT 1,
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
    FOREIGN KEY (id_especialidad) REFERENCES especialidad(id_especialidad)
) ENGINE=InnoDB;

CREATE TABLE asignacion_tecnico (
    id_asignacion INT AUTO_INCREMENT PRIMARY KEY,
    id_evento INT NOT NULL,
    id_tecnico INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'Pendiente',
    pago_calculado DECIMAL(10,2) NOT NULL DEFAULT 0,
    CHECK (estado IN ('Pendiente','Confirmada','Rechazada')),
    CHECK (fecha_inicio <= fecha_fin),
    FOREIGN KEY (id_evento) REFERENCES evento(id_evento),
    FOREIGN KEY (id_tecnico) REFERENCES tecnico(id_tecnico)
) ENGINE=InnoDB;

-- =====================================================================
-- ÍNDICES PARA LA CONSULTA DE DISPONIBILIDAD
-- =====================================================================
CREATE INDEX idx_reserva_fechas ON reserva (fecha_inicio, fecha_fin);
CREATE INDEX idx_mant_equipo_fechas ON mantenimiento (id_equipo, fecha_inicio, fecha_fin);
CREATE INDEX idx_detres_equipo ON detalle_reserva (id_equipo);
CREATE INDEX idx_asig_tecnico_fechas ON asignacion_tecnico (id_tecnico, fecha_inicio, fecha_fin);

-- =====================================================================
-- DATOS INICIALES (catálogos)
-- =====================================================================
INSERT INTO rol (nombre) VALUES ('Administrador'), ('Ventas'), ('Bodega'), ('Tecnico');

INSERT INTO estado_equipo (nombre) VALUES ('Disponible'), ('Alquilado'), ('Mantenimiento'), ('Baja');

INSERT INTO estado_reserva (nombre) VALUES ('Confirmada'), ('En curso'), ('Finalizada'), ('Cancelada');

INSERT INTO categoria (nombre) VALUES
    ('Sonido'), ('Iluminacion'), ('Camaras'), ('Pantallas'), ('Mobiliario');

INSERT INTO especialidad (nombre) VALUES
    ('Sonido'), ('Iluminacion'), ('Video y camaras'), ('Montaje general');

-- Política de cancelación inicial (RN-12, configurable)
INSERT INTO politica_cancelacion (dias_min, dias_max, porcentaje_penalizacion) VALUES
    (16, NULL, 0.00),
    (7, 15, 25.00),
    (0, 6, 50.00);