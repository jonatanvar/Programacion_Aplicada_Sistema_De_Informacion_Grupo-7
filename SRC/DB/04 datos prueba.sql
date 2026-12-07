-- =====================================================================
-- 04_datos_prueba.sql
-- Datos de prueba: equipos, kit, mantenimiento, cliente y reserva.
-- Ejecutar DESPUES de 03_datos_iniciales.sql. Se puede ejecutar varias veces.
-- Anticipo 30 % (RN-04) y depósito 20 % (RN-05).
-- =====================================================================
SET NAMES utf8mb4;
USE alquiler_audiovisual;


-- =====================================================================
-- EQUIPOS, KIT Y MANTENIMIENTO
-- =====================================================================

-- Reactivar el equipo que se dio de baja en las pruebas
UPDATE equipo
SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Disponible')
WHERE codigo = 'SON-001';

INSERT IGNORE INTO equipo
 (codigo, numero_serie, nombre, id_categoria, id_estado_equipo, costo_adquisicion, tarifa_dia, fecha_adquisicion)
VALUES
 ('SON-001','SN-12345','Parlante activo 15 pulgadas',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 4500.00, 350.00, '2026-01-15'),
 ('SON-002','SN-12346','Mezcladora digital 16 canales',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 9800.00, 700.00, '2026-02-10'),
 ('SON-003','SN-12347','Microfono inalambrico',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 2200.00, 150.00, '2026-03-05'),
 ('ILU-001','SN-22001','Reflector LED 200W',
   (SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 3100.00, 220.00, '2026-01-20'),
 ('ILU-002','SN-22002','Cabeza movil 300W',
   (SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Mantenimiento'), 7500.00, 520.00, '2025-11-12'),
 ('CAM-001','SN-33001','Camara de video 4K',
   (SELECT id_categoria FROM categoria WHERE nombre='Camaras'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 21000.00, 1200.00, '2026-04-02'),
 ('PAN-001','SN-44001','Pantalla LED 55 pulgadas',
   (SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 12500.00, 800.00, '2026-02-25'),
 ('MOB-001','SN-55001','Tarima modular 2x1 m',
   (SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 1800.00, 120.00, '2026-03-18'),
 ('MOB-002','SN-55002','Mesa plegable 1.8 m',
   (SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Baja'), 900.00, 60.00, '2024-05-10');

-- Un kit para probar A3 (equipo dentro de un kit)
INSERT IGNORE INTO kit (codigo, nombre, tarifa_dia, activo)
VALUES ('KIT-001', 'Kit de sonido basico', 950.00, 1);

INSERT IGNORE INTO detalle_kit (id_kit, id_equipo)
SELECT k.id_kit, e.id_equipo
FROM kit k JOIN equipo e ON e.codigo IN ('SON-001', 'SON-003')
WHERE k.codigo = 'KIT-001';

-- RN-07: ILU-002 está en Mantenimiento con un mantenimiento correctivo "En proceso".
-- No puede volver a Disponible hasta que ese mantenimiento termine.
INSERT INTO mantenimiento (id_equipo, tipo, fecha_inicio, falla, costo, estado)
SELECT e.id_equipo, 'Correctivo', '2026-11-20', 'Falla en el motor de la cabeza movil', 0.00, 'En proceso'
FROM equipo e
WHERE e.codigo = 'ILU-002'
  AND NOT EXISTS (SELECT 1 FROM mantenimiento m
                  WHERE m.id_equipo = e.id_equipo AND m.estado = 'En proceso');

-- =====================================================================
-- CLIENTE Y RESERVA CONFIRMADA
-- =====================================================================

-- 1. Cliente de prueba
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Eventos Del Valle S.A.', 'Empresa', 'RTN-0801-9999', '9999-0000',
       'contacto@eventosvalle.test', 'Tegucigalpa'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'RTN-0801-9999');

-- 2. Reserva CONFIRMADA (del 10 al 12 de diciembre de 2026)
--    Total 660.00; anticipo 30 % = 198.00; depósito 20 % = 132.00
INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin,
                     total, anticipo, deposito_garantia)
SELECT c.id_cliente,
       (SELECT id_usuario FROM usuario WHERE correo = 'admin@alquiler.local'),
       (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada'),
       '2026-12-10', '2026-12-12', 660.00, 198.00, 132.00
FROM cliente c
WHERE c.identificacion = 'RTN-0801-9999'
  AND NOT EXISTS (SELECT 1 FROM reserva r
                  WHERE r.id_cliente = c.id_cliente AND r.fecha_inicio = '2026-12-10');

-- Alinea con RN-04 y RN-05 la reserva de prueba si ya existía con otros valores
UPDATE reserva r
JOIN cliente c ON c.id_cliente = r.id_cliente
SET r.anticipo = 198.00, r.deposito_garantia = 132.00
WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2026-12-10';

-- 3. El equipo reservado: ILU-001 (3 días x 220 = 660)
INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT r.id_reserva, e.id_equipo, 220.00, 3, 660.00
FROM reserva r
JOIN cliente c ON c.id_cliente = r.id_cliente
JOIN equipo e ON e.codigo = 'ILU-001'
WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM detalle_reserva d
                  WHERE d.id_reserva = r.id_reserva AND d.id_equipo = e.id_equipo);

-- Verificación
SELECT r.id_reserva, er.nombre AS estado, e.codigo, r.fecha_inicio, r.fecha_fin,
       r.total, r.anticipo, r.deposito_garantia
FROM reserva r
JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
JOIN detalle_reserva d ON d.id_reserva = r.id_reserva
JOIN equipo e ON e.id_equipo = d.id_equipo;

-- =====================================================================
-- CLIENTE CON SALDO (CU-04, A2) Y KIT RESERVADO (CU-03)
-- =====================================================================

-- Cliente tipo Persona con saldo pendiente de L 150.00
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion, saldo)
SELECT 'Cliente Prueba Saldo', 'Persona', 'PRUEBA-SALDO-01', '8888-0000',
       'saldo@cliente.test', 'Tegucigalpa', 150.00
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'PRUEBA-SALDO-01');

-- Kit reservado (700 + 800 = 1500 por día)
INSERT IGNORE INTO kit (codigo, nombre, tarifa_dia, activo)
VALUES ('KIT-RES', 'Kit de conferencia', 1500.00, 1);

INSERT IGNORE INTO detalle_kit (id_kit, id_equipo)
SELECT k.id_kit, e.id_equipo
FROM kit k JOIN equipo e ON e.codigo IN ('SON-002', 'PAN-001')
WHERE k.codigo = 'KIT-RES';

-- Reserva Confirmada del 20 al 22 de diciembre de 2026
-- Total 4500.00; anticipo 30 % = 1350.00; depósito 20 % = 900.00
INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin,
                     total, anticipo, deposito_garantia)
SELECT c.id_cliente,
       (SELECT id_usuario FROM usuario WHERE correo = 'admin@alquiler.local'),
       (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada'),
       '2026-12-20', '2026-12-22', 4500.00, 1350.00, 900.00
FROM cliente c
WHERE c.identificacion = 'PRUEBA-SALDO-01'
  AND NOT EXISTS (SELECT 1 FROM reserva r
                  WHERE r.id_cliente = c.id_cliente AND r.fecha_inicio = '2026-12-20');

INSERT INTO detalle_reserva (id_reserva, id_equipo, id_kit, tarifa_dia, dias, subtotal)
SELECT r.id_reserva, e.id_equipo, k.id_kit, e.tarifa_dia, 3, e.tarifa_dia * 3
FROM reserva r
JOIN cliente c ON c.id_cliente = r.id_cliente
JOIN kit k ON k.codigo = 'KIT-RES'
JOIN detalle_kit dk ON dk.id_kit = k.id_kit
JOIN equipo e ON e.id_equipo = dk.id_equipo
WHERE c.identificacion = 'PRUEBA-SALDO-01' AND r.fecha_inicio = '2026-12-20'
  AND NOT EXISTS (SELECT 1 FROM detalle_reserva d
                  WHERE d.id_reserva = r.id_reserva AND d.id_equipo = e.id_equipo);

-- =====================================================================
-- PERSONAL TECNICO: EVENTOS Y ASIGNACIONES (CU-18, CU-19, CU-20)
-- =====================================================================

INSERT INTO evento (id_reserva, nombre, tipo, lugar, fecha_inicio, fecha_fin)
SELECT r.id_reserva, 'Evento de prueba', 'Conferencia', 'Tegucigalpa', r.fecha_inicio, r.fecha_fin
FROM reserva r
JOIN cliente c ON c.id_cliente = r.id_cliente
WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM evento e WHERE e.id_reserva = r.id_reserva);

INSERT INTO asignacion_tecnico (id_evento, id_tecnico, fecha_inicio, fecha_fin, estado, pago_calculado)
SELECT e.id_evento, t.id_tecnico, e.fecha_inicio, e.fecha_fin, 'Pendiente',
       t.tarifa_dia * (DATEDIFF(e.fecha_fin, e.fecha_inicio) + 1)
FROM evento e
JOIN tecnico t ON t.nombre = 'Luis Paz'
WHERE e.nombre = 'Evento de prueba'
  AND NOT EXISTS (SELECT 1 FROM asignacion_tecnico a
                  WHERE a.id_evento = e.id_evento AND a.id_tecnico = t.id_tecnico);

SELECT a.id_asignacion, t.id_tecnico, t.nombre, e.nombre AS evento,
       a.fecha_inicio, a.fecha_fin, a.estado, a.pago_calculado
FROM asignacion_tecnico a
JOIN tecnico t ON t.id_tecnico = a.id_tecnico
JOIN evento e ON e.id_evento = a.id_evento;

INSERT INTO evento (id_reserva, nombre, tipo, lugar, fecha_inicio, fecha_fin)
SELECT e.id_reserva, 'Evento cruzado', 'Boda', 'Tegucigalpa', '2026-12-11', '2026-12-13'
FROM evento e
WHERE e.nombre = 'Evento de prueba'
  AND NOT EXISTS (SELECT 1 FROM evento x WHERE x.nombre = 'Evento cruzado');

INSERT INTO evento (id_reserva, nombre, tipo, lugar, fecha_inicio, fecha_fin)
SELECT e.id_reserva, 'Evento libre', 'Concierto', 'Tegucigalpa', '2026-12-20', '2026-12-21'
FROM evento e
WHERE e.nombre = 'Evento de prueba'
  AND NOT EXISTS (SELECT 1 FROM evento x WHERE x.nombre = 'Evento libre');

SELECT id_evento, nombre, fecha_inicio, fecha_fin FROM evento ORDER BY id_evento;

-- =====================================================================
-- RESERVAS Y CONTRATOS (CU-09, CU-10, CU-11, CU-12)
-- =====================================================================

SET @modo_seguro := @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Estado de reserva 'Pendiente' (tambien se crea en 02_procedimientos)
INSERT INTO estado_reserva (nombre)
SELECT 'Pendiente' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM estado_reserva WHERE nombre = 'Pendiente');

-- ---------- 1) POLITICA INICIAL ----------
UPDATE politica_cancelacion SET activa = 0;

-- Tramo 1: 16 dias o mas -> 0 %
UPDATE politica_cancelacion SET activa = 1
WHERE dias_min = 16 AND dias_max IS NULL AND porcentaje_penalizacion = 0
ORDER BY id_politica LIMIT 1;
INSERT INTO politica_cancelacion (dias_min, dias_max, porcentaje_penalizacion, activa)
SELECT 16, NULL, 0.00, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM politica_cancelacion
                  WHERE dias_min = 16 AND dias_max IS NULL
                    AND porcentaje_penalizacion = 0 AND activa = 1);

-- Tramo 2: 7 a 15 dias -> 25 %
UPDATE politica_cancelacion SET activa = 1
WHERE dias_min = 7 AND dias_max = 15 AND porcentaje_penalizacion = 25
ORDER BY id_politica LIMIT 1;
INSERT INTO politica_cancelacion (dias_min, dias_max, porcentaje_penalizacion, activa)
SELECT 7, 15, 25.00, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM politica_cancelacion
                  WHERE dias_min = 7 AND dias_max = 15
                    AND porcentaje_penalizacion = 25 AND activa = 1);

-- Tramo 3: 0 a 6 dias -> 50 %
UPDATE politica_cancelacion SET activa = 1
WHERE dias_min = 0 AND dias_max = 6 AND porcentaje_penalizacion = 50
ORDER BY id_politica LIMIT 1;
INSERT INTO politica_cancelacion (dias_min, dias_max, porcentaje_penalizacion, activa)
SELECT 0, 6, 50.00, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM politica_cancelacion
                  WHERE dias_min = 0 AND dias_max = 6
                    AND porcentaje_penalizacion = 50 AND activa = 1);

-- ---------- 2) RESERVAS PENDIENTES (CU-09) Y CONTRATOS 1 Y 2 ----------
-- Asegura que las Reservas 1 y 2 (con anticipo > 0) tengan su contrato para poder cambiarles fechas
INSERT INTO contrato (id_reserva, numero, version)
SELECT r.id_reserva, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(r.id_reserva, 5, '0')), 1
FROM reserva r
WHERE r.id_reserva IN (1, 2)
  AND r.anticipo > 0
  AND NOT EXISTS (SELECT 1 FROM contrato c WHERE c.id_reserva = r.id_reserva);

-- Reserva A (caso feliz - PENDIENTE, sin bloquear fechas)
INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin,
                     total, anticipo, deposito_garantia)
SELECT c.id_cliente,
       (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local'),
       (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Pendiente'),
       '2027-01-15', '2027-01-17', 1050.00, 0, 0
FROM cliente c
WHERE c.identificacion = 'RTN-0801-9999'
  AND NOT EXISTS (SELECT 1 FROM reserva r
                  WHERE r.id_cliente = c.id_cliente AND r.fecha_inicio = '2027-01-15');

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT r.id_reserva, e.id_equipo, 350.00, 3, 1050.00
FROM reserva r
JOIN cliente c ON c.id_cliente = r.id_cliente
JOIN equipo e ON e.codigo = 'SON-001'
WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2027-01-15'
  AND NOT EXISTS (SELECT 1 FROM detalle_reserva d
                  WHERE d.id_reserva = r.id_reserva AND d.id_equipo = e.id_equipo);

SET @ra := (SELECT r.id_reserva FROM reserva r
            JOIN cliente c ON c.id_cliente = r.id_cliente
            WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2027-01-15'
            LIMIT 1);
DELETE FROM cargo WHERE id_reserva = @ra;
DELETE FROM contrato WHERE id_reserva = @ra;
DELETE FROM pago WHERE id_reserva = @ra AND tipo = 'Anticipo';
UPDATE reserva
SET anticipo = 0, deposito_garantia = 0,
    id_estado_reserva = (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Pendiente')
WHERE id_reserva = @ra;

-- Reserva B (sin disponibilidad: ILU-001 ya esta tomado del 10 al 12 por la reserva 1 de este archivo - PENDIENTE)
INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin,
                     total, anticipo, deposito_garantia)
SELECT c.id_cliente,
       (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local'),
       (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Pendiente'),
       '2026-12-11', '2026-12-13', 660.00, 0, 0
FROM cliente c
WHERE c.identificacion = 'RTN-0801-9999'
  AND NOT EXISTS (SELECT 1 FROM reserva r
                  WHERE r.id_cliente = c.id_cliente AND r.fecha_inicio = '2026-12-11');

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT r.id_reserva, e.id_equipo, 220.00, 3, 660.00
FROM reserva r
JOIN cliente c ON c.id_cliente = r.id_cliente
JOIN equipo e ON e.codigo = 'ILU-001'
WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2026-12-11'
  AND NOT EXISTS (SELECT 1 FROM detalle_reserva d
                  WHERE d.id_reserva = r.id_reserva AND d.id_equipo = e.id_equipo);

SET @rb := (SELECT r.id_reserva FROM reserva r
            JOIN cliente c ON c.id_cliente = r.id_cliente
            WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2026-12-11'
            LIMIT 1);
DELETE FROM contrato WHERE id_reserva = @rb;
DELETE FROM pago WHERE id_reserva = @rb AND tipo = 'Anticipo';
UPDATE reserva
SET anticipo = 0, deposito_garantia = 0,
    id_estado_reserva = (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Pendiente')
WHERE id_reserva = @rb;

-- Reserva D (Cancelada)
INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin,
                     total, anticipo, deposito_garantia)
SELECT c.id_cliente,
       (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local'),
       (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Cancelada'),
       '2027-02-01', '2027-02-02', 300.00, 0, 0
FROM cliente c
WHERE c.identificacion = 'RTN-0801-9999'
  AND NOT EXISTS (SELECT 1 FROM reserva r
                  WHERE r.id_cliente = c.id_cliente AND r.fecha_inicio = '2027-02-01');

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT r.id_reserva, e.id_equipo, 150.00, 2, 300.00
FROM reserva r
JOIN cliente c ON c.id_cliente = r.id_cliente
JOIN equipo e ON e.codigo = 'SON-003'
WHERE c.identificacion = 'RTN-0801-9999' AND r.fecha_inicio = '2027-02-01'
  AND NOT EXISTS (SELECT 1 FROM detalle_reserva d
                  WHERE d.id_reserva = r.id_reserva AND d.id_equipo = e.id_equipo);

-- ---------- 3) RESERVAS CU-10 Y CU-11 ----------
-- CU11-E · ILU-001 · empieza en 40 dias · 3 dias · Confirmada (cambio de fechas, 0 %)
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Prueba CU11 cambio de fechas', 'Persona', 'CU11-E', '8888-0000', 'prueba@cu11.test', 'Tegucigalpa' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'CU11-E');

SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'CU11-E' LIMIT 1);
SET @eq  := (SELECT id_equipo FROM equipo WHERE codigo = 'ILU-001');
SET @tar := (SELECT tarifa_dia FROM equipo WHERE codigo = 'ILU-001');
SET @ven := (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local');
SET @est := (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada');
SET @ini := DATE_ADD(CURDATE(), INTERVAL 40 DAY);
SET @fin := DATE_ADD(@ini, INTERVAL 2 DAY);
SET @tot := ROUND(@tar * 3, 2);
SET @ant := ROUND(@tot * 0.30, 2);
SET @dep := ROUND(@tot * 0.20, 2);

INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT @cli, @ven, @est, @ini, @fin, @tot, @ant, @dep FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM reserva WHERE id_cliente = @cli);

SET @res := (SELECT id_reserva FROM reserva WHERE id_cliente = @cli ORDER BY id_reserva LIMIT 1);

UPDATE reserva
SET id_estado_reserva = @est, fecha_inicio = @ini, fecha_fin = @fin,
    total = @tot, anticipo = @ant, deposito_garantia = @dep
WHERE id_reserva = @res;

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT @res, @eq, @tar, 3, @tot FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva WHERE id_reserva = @res);

UPDATE detalle_reserva SET id_equipo = @eq, tarifa_dia = @tar, dias = 3, subtotal = @tot
WHERE id_reserva = @res;

DELETE FROM cargo WHERE id_reserva = @res;
DELETE FROM contrato WHERE id_reserva = @res;
DELETE FROM pago WHERE id_reserva = @res;
INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
VALUES (@res, @ven, 'Anticipo', @ant, 'Efectivo');
INSERT INTO contrato (id_reserva, numero, version)
VALUES (@res, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(@res, 5, '0')), 1);

-- CU11-F · SON-003 · empieza en 5 dias · 3 dias · Confirmada (cambio de fechas con cargo, 50 %)
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Prueba CU11 cambio con cargo', 'Persona', 'CU11-F', '8888-0000', 'prueba@cu11.test', 'Tegucigalpa' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'CU11-F');

SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'CU11-F' LIMIT 1);
SET @eq  := (SELECT id_equipo FROM equipo WHERE codigo = 'SON-003');
SET @tar := (SELECT tarifa_dia FROM equipo WHERE codigo = 'SON-003');
SET @ven := (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local');
SET @est := (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada');
SET @ini := DATE_ADD(CURDATE(), INTERVAL 5 DAY);
SET @fin := DATE_ADD(@ini, INTERVAL 2 DAY);
SET @tot := ROUND(@tar * 3, 2);
SET @ant := ROUND(@tot * 0.30, 2);
SET @dep := ROUND(@tot * 0.20, 2);

INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT @cli, @ven, @est, @ini, @fin, @tot, @ant, @dep FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM reserva WHERE id_cliente = @cli);

SET @res := (SELECT id_reserva FROM reserva WHERE id_cliente = @cli ORDER BY id_reserva LIMIT 1);

UPDATE reserva
SET id_estado_reserva = @est, fecha_inicio = @ini, fecha_fin = @fin,
    total = @tot, anticipo = @ant, deposito_garantia = @dep
WHERE id_reserva = @res;

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT @res, @eq, @tar, 3, @tot FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva WHERE id_reserva = @res);

UPDATE detalle_reserva SET id_equipo = @eq, tarifa_dia = @tar, dias = 3, subtotal = @tot
WHERE id_reserva = @res;

DELETE FROM cargo WHERE id_reserva = @res;
DELETE FROM contrato WHERE id_reserva = @res;
DELETE FROM pago WHERE id_reserva = @res;
INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
VALUES (@res, @ven, 'Anticipo', @ant, 'Efectivo');
INSERT INTO contrato (id_reserva, numero, version)
VALUES (@res, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(@res, 5, '0')), 1);

-- CU11-C0 · CAM-001 · empieza en 30 dias · 3 dias · Confirmada (cancelar, 0 %)
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Prueba CU11 cancelar 0 por ciento', 'Persona', 'CU11-C0', '8888-0000', 'prueba@cu11.test', 'Tegucigalpa' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'CU11-C0');

SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'CU11-C0' LIMIT 1);
SET @eq  := (SELECT id_equipo FROM equipo WHERE codigo = 'CAM-001');
SET @tar := (SELECT tarifa_dia FROM equipo WHERE codigo = 'CAM-001');
SET @ven := (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local');
SET @est := (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada');
SET @ini := DATE_ADD(CURDATE(), INTERVAL 30 DAY);
SET @fin := DATE_ADD(@ini, INTERVAL 2 DAY);
SET @tot := ROUND(@tar * 3, 2);
SET @ant := ROUND(@tot * 0.30, 2);
SET @dep := ROUND(@tot * 0.20, 2);

INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT @cli, @ven, @est, @ini, @fin, @tot, @ant, @dep FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM reserva WHERE id_cliente = @cli);

SET @res := (SELECT id_reserva FROM reserva WHERE id_cliente = @cli ORDER BY id_reserva LIMIT 1);

UPDATE reserva
SET id_estado_reserva = @est, fecha_inicio = @ini, fecha_fin = @fin,
    total = @tot, anticipo = @ant, deposito_garantia = @dep
WHERE id_reserva = @res;

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT @res, @eq, @tar, 3, @tot FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva WHERE id_reserva = @res);

UPDATE detalle_reserva SET id_equipo = @eq, tarifa_dia = @tar, dias = 3, subtotal = @tot
WHERE id_reserva = @res;

DELETE FROM cargo WHERE id_reserva = @res;
DELETE FROM contrato WHERE id_reserva = @res;
DELETE FROM pago WHERE id_reserva = @res;
INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
VALUES (@res, @ven, 'Anticipo', @ant, 'Efectivo');
INSERT INTO contrato (id_reserva, numero, version)
VALUES (@res, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(@res, 5, '0')), 1);

-- CU11-C25 · PAN-001 · empieza en 10 dias · 3 dias · Confirmada (cancelar, 25 %)
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Prueba CU11 cancelar 25 por ciento', 'Persona', 'CU11-C25', '8888-0000', 'prueba@cu11.test', 'Tegucigalpa' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'CU11-C25');

SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'CU11-C25' LIMIT 1);
SET @eq  := (SELECT id_equipo FROM equipo WHERE codigo = 'PAN-001');
SET @tar := (SELECT tarifa_dia FROM equipo WHERE codigo = 'PAN-001');
SET @ven := (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local');
SET @est := (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada');
SET @ini := DATE_ADD(CURDATE(), INTERVAL 10 DAY);
SET @fin := DATE_ADD(@ini, INTERVAL 2 DAY);
SET @tot := ROUND(@tar * 3, 2);
SET @ant := ROUND(@tot * 0.30, 2);
SET @dep := ROUND(@tot * 0.20, 2);

INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT @cli, @ven, @est, @ini, @fin, @tot, @ant, @dep FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM reserva WHERE id_cliente = @cli);

SET @res := (SELECT id_reserva FROM reserva WHERE id_cliente = @cli ORDER BY id_reserva LIMIT 1);

UPDATE reserva
SET id_estado_reserva = @est, fecha_inicio = @ini, fecha_fin = @fin,
    total = @tot, anticipo = @ant, deposito_garantia = @dep
WHERE id_reserva = @res;

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT @res, @eq, @tar, 3, @tot FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva WHERE id_reserva = @res);

UPDATE detalle_reserva SET id_equipo = @eq, tarifa_dia = @tar, dias = 3, subtotal = @tot
WHERE id_reserva = @res;

DELETE FROM cargo WHERE id_reserva = @res;
DELETE FROM contrato WHERE id_reserva = @res;
DELETE FROM pago WHERE id_reserva = @res;
INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
VALUES (@res, @ven, 'Anticipo', @ant, 'Efectivo');
INSERT INTO contrato (id_reserva, numero, version)
VALUES (@res, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(@res, 5, '0')), 1);

-- CU11-C50 · MOB-001 · empieza en 3 dias · 3 dias · Confirmada (cancelar, 50 %)
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Prueba CU11 cancelar 50 por ciento', 'Persona', 'CU11-C50', '8888-0000', 'prueba@cu11.test', 'Tegucigalpa' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'CU11-C50');

SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'CU11-C50' LIMIT 1);
SET @eq  := (SELECT id_equipo FROM equipo WHERE codigo = 'MOB-001');
SET @tar := (SELECT tarifa_dia FROM equipo WHERE codigo = 'MOB-001');
SET @ven := (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local');
SET @est := (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada');
SET @ini := DATE_ADD(CURDATE(), INTERVAL 3 DAY);
SET @fin := DATE_ADD(@ini, INTERVAL 2 DAY);
SET @tot := ROUND(@tar * 3, 2);
SET @ant := ROUND(@tot * 0.30, 2);
SET @dep := ROUND(@tot * 0.20, 2);

INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT @cli, @ven, @est, @ini, @fin, @tot, @ant, @dep FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM reserva WHERE id_cliente = @cli);

SET @res := (SELECT id_reserva FROM reserva WHERE id_cliente = @cli ORDER BY id_reserva LIMIT 1);

UPDATE reserva
SET id_estado_reserva = @est, fecha_inicio = @ini, fecha_fin = @fin,
    total = @tot, anticipo = @ant, deposito_garantia = @dep
WHERE id_reserva = @res;

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT @res, @eq, @tar, 3, @tot FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva WHERE id_reserva = @res);

UPDATE detalle_reserva SET id_equipo = @eq, tarifa_dia = @tar, dias = 3, subtotal = @tot
WHERE id_reserva = @res;

DELETE FROM cargo WHERE id_reserva = @res;
DELETE FROM contrato WHERE id_reserva = @res;
DELETE FROM pago WHERE id_reserva = @res;
INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
VALUES (@res, @ven, 'Anticipo', @ant, 'Efectivo');
INSERT INTO contrato (id_reserva, numero, version)
VALUES (@res, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(@res, 5, '0')), 1);

-- CU11-X · SON-001 (Disponible, ya NO usa MOB-002 que esta de Baja) · empieza en 4 dias · 3 dias · Confirmada
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Prueba CU11 excepcion Admin', 'Persona', 'CU11-X', '8888-0000', 'prueba@cu11.test', 'Tegucigalpa' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'CU11-X');

SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'CU11-X' LIMIT 1);
SET @eq  := (SELECT id_equipo FROM equipo WHERE codigo = 'SON-001');
SET @tar := (SELECT tarifa_dia FROM equipo WHERE codigo = 'SON-001');
SET @ven := (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local');
SET @est := (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Confirmada');
SET @ini := DATE_ADD(CURDATE(), INTERVAL 4 DAY);
SET @fin := DATE_ADD(@ini, INTERVAL 2 DAY);
SET @tot := ROUND(@tar * 3, 2);
SET @ant := ROUND(@tot * 0.30, 2);
SET @dep := ROUND(@tot * 0.20, 2);

INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT @cli, @ven, @est, @ini, @fin, @tot, @ant, @dep FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM reserva WHERE id_cliente = @cli);

SET @res := (SELECT id_reserva FROM reserva WHERE id_cliente = @cli ORDER BY id_reserva LIMIT 1);

UPDATE reserva
SET id_estado_reserva = @est, fecha_inicio = @ini, fecha_fin = @fin,
    total = @tot, anticipo = @ant, deposito_garantia = @dep
WHERE id_reserva = @res;

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT @res, @eq, @tar, 3, @tot FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva WHERE id_reserva = @res);

UPDATE detalle_reserva SET id_equipo = @eq, tarifa_dia = @tar, dias = 3, subtotal = @tot
WHERE id_reserva = @res;

DELETE FROM cargo WHERE id_reserva = @res;
DELETE FROM contrato WHERE id_reserva = @res;
DELETE FROM pago WHERE id_reserva = @res;
INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
VALUES (@res, @ven, 'Anticipo', @ant, 'Efectivo');
INSERT INTO contrato (id_reserva, numero, version)
VALUES (@res, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(@res, 5, '0')), 1);

-- CU11-EC · SON-002 · empieza en -1 dias · 3 dias · En curso (con salida registrada para poder devolverlo)
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Prueba CU11 reserva En curso', 'Persona', 'CU11-EC', '8888-0000', 'prueba@cu11.test', 'Tegucigalpa' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'CU11-EC');

SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'CU11-EC' LIMIT 1);
SET @eq  := (SELECT id_equipo FROM equipo WHERE codigo = 'SON-002');
SET @tar := (SELECT tarifa_dia FROM equipo WHERE codigo = 'SON-002');
SET @ven := (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local');
SET @est := (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'En curso');
SET @ini := DATE_ADD(CURDATE(), INTERVAL -1 DAY);
SET @fin := DATE_ADD(@ini, INTERVAL 2 DAY);
SET @tot := ROUND(@tar * 3, 2);
SET @ant := ROUND(@tot * 0.30, 2);
SET @dep := ROUND(@tot * 0.20, 2);

INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT @cli, @ven, @est, @ini, @fin, @tot, @ant, @dep FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM reserva WHERE id_cliente = @cli);

SET @res := (SELECT id_reserva FROM reserva WHERE id_cliente = @cli ORDER BY id_reserva LIMIT 1);

UPDATE reserva
SET id_estado_reserva = @est, fecha_inicio = @ini, fecha_fin = @fin,
    total = @tot, anticipo = @ant, deposito_garantia = @dep
WHERE id_reserva = @res;

INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT @res, @eq, @tar, 3, @tot FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva WHERE id_reserva = @res);

UPDATE detalle_reserva SET id_equipo = @eq, tarifa_dia = @tar, dias = 3, subtotal = @tot
WHERE id_reserva = @res;

DELETE FROM cargo WHERE id_reserva = @res;
DELETE FROM lista_verificacion WHERE id_reserva = @res;
DELETE FROM contrato WHERE id_reserva = @res;
DELETE FROM pago WHERE id_reserva = @res;

INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
VALUES (@res, @ven, 'Anticipo', @ant, 'Efectivo');

INSERT INTO contrato (id_reserva, numero, version)
VALUES (@res, CONCAT('CT-', YEAR(CURDATE()), '-', LPAD(@res, 5, '0')), 1);

-- Registra la salida fisica del equipo y marca SON-002 como Alquilado para que la devolucion funcione
INSERT INTO lista_verificacion (id_reserva, id_equipo, id_usuario, tipo, condicion, accesorios, observaciones, fecha_hora)
VALUES (@res, @eq, @ven, 'Salida', 'Bueno', 'Cable de poder y estuche', 'Entrega inicial de prueba CU11-EC', DATE_SUB(NOW(), INTERVAL 1 DAY));

UPDATE equipo
SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Alquilado')
WHERE id_equipo = @eq;

SET SQL_SAFE_UPDATES = @modo_seguro;

-- =====================================================================
-- OPERACION Y MANTENIMIENTO (CU-13 a CU-17): DATOS DE PRUEBA
-- =====================================================================

-- Este bloque deja SIEMPRE su propio estado inicial al ejecutarse (borra salidas,
-- devoluciones, cargos, pagos, liquidaciones y mantenimientos del cliente
-- 'RTN-OP-0001' y de los equipos 'OPE-%'). No toca datos de otros ciclos.

SET @modo_seguro_op := @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- ---------------------------------------------------------------------
-- 0. RESTAURAR (deja todo como al principio)
-- ---------------------------------------------------------------------
SET @cli := (SELECT id_cliente FROM cliente WHERE identificacion = 'RTN-OP-0001');

DELETE FROM foto
WHERE id_lista IN (SELECT id_lista FROM lista_verificacion
                   WHERE id_reserva IN (SELECT id_reserva FROM reserva WHERE id_cliente = @cli));

DELETE FROM cargo
WHERE id_reserva IN (SELECT id_reserva FROM reserva WHERE id_cliente = @cli);

DELETE FROM incidente
WHERE id_lista IN (SELECT id_lista FROM lista_verificacion
                   WHERE id_reserva IN (SELECT id_reserva FROM reserva WHERE id_cliente = @cli));

DELETE FROM lista_verificacion
WHERE id_reserva IN (SELECT id_reserva FROM reserva WHERE id_cliente = @cli);

DELETE FROM pago
WHERE id_reserva IN (SELECT id_reserva FROM reserva WHERE id_cliente = @cli);

DELETE FROM liquidacion
WHERE id_reserva IN (SELECT id_reserva FROM reserva WHERE id_cliente = @cli);

DELETE FROM mantenimiento
WHERE id_equipo IN (SELECT id_equipo FROM equipo WHERE codigo LIKE 'OPE-%');

-- Proveedores creados al probar (los de prueba usan el correo @prueba.test)
DELETE FROM proveedor WHERE correo LIKE '%@prueba.test';

-- Autorizaciones de salida incompleta (RN-06) de las reservas de prueba
DELETE FROM bitacora
WHERE accion = 'Autorizacion salida incompleta'
  AND SUBSTRING_INDEX(detalle, ';', 1) IN
      (SELECT CONCAT('Reserva ', id_reserva) FROM reserva WHERE id_cliente = @cli);

UPDATE reserva
SET id_estado_reserva = (SELECT id_estado_reserva FROM estado_reserva
                         WHERE nombre = IF(fecha_inicio = '2027-02-01', 'Cancelada', 'Confirmada'))
WHERE id_cliente = @cli;

UPDATE cliente SET saldo = 0 WHERE id_cliente = @cli;

-- ---------------------------------------------------------------------
-- 1. Cliente de prueba
-- ---------------------------------------------------------------------
INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion)
SELECT 'Operaciones de Prueba S.A.', 'Empresa', 'RTN-OP-0001', '9999-4000',
       'operaciones@prueba.test', 'San Pedro Sula'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cliente WHERE identificacion = 'RTN-OP-0001');

-- ---------------------------------------------------------------------
-- 2. Equipos de prueba
-- ---------------------------------------------------------------------
INSERT IGNORE INTO equipo
 (codigo, numero_serie, nombre, id_categoria, id_estado_equipo, costo_adquisicion, tarifa_dia, fecha_adquisicion)
VALUES
 ('OPE-001','SN-OP-001','Microfono inalambrico (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 2200.00, 150.00, '2026-02-01'),
 ('OPE-002','SN-OP-002','Parlante activo 12 pulgadas (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 4500.00, 350.00, '2026-02-01'),
 ('OPE-003','SN-OP-003','Reflector LED 100W (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 3100.00, 220.00, '2026-02-01'),
 ('OPE-004','SN-OP-004','Cabeza movil 250W (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Mantenimiento'), 7500.00, 520.00, '2026-02-01'),
 ('OPE-005','SN-OP-005','Mezcladora digital 8 canales (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 9800.00, 700.00, '2026-02-01'),
 ('OPE-006','SN-OP-006','Camara de video HD (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Camaras'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 21000.00, 1200.00, '2026-02-01'),
 ('OPE-007','SN-OP-007','Pantalla LED 65 pulgadas (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 12500.00, 800.00, '2026-02-01'),
 ('OPE-008','SN-OP-008','Tarima modular 2x2 m (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'), 1800.00, 120.00, '2026-02-01'),
 ('OPE-009','SN-OP-009','Consola de audio pequena (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Mantenimiento'), 500.00, 50.00, '2026-02-01'),
 ('OPE-010','SN-OP-010','Proyector 5000 lumenes (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Mantenimiento'), 6000.00, 400.00, '2026-02-01'),
 ('OPE-011','SN-OP-011','Subwoofer 18 pulgadas (prueba operacion)',
   (SELECT id_categoria FROM categoria WHERE nombre='Sonido'),
   (SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Mantenimiento'), 8000.00, 600.00, '2026-02-01');

-- Estado inicial de los equipos (también al repetir el script)
UPDATE equipo
SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo
        WHERE nombre = IF(codigo IN ('OPE-004','OPE-009','OPE-010','OPE-011'), 'Mantenimiento', 'Disponible')),
    dias_uso_acumulados = 0
WHERE codigo LIKE 'OPE-%';

-- ---------------------------------------------------------------------
-- 3. Reservas de prueba
--    Anticipo = 30 % del total (RN-04); depósito = 20 % (RN-05).
-- ---------------------------------------------------------------------
INSERT INTO reserva (id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total, anticipo, deposito_garantia)
SELECT c.id_cliente, (SELECT id_usuario FROM usuario WHERE correo = 'admin@alquiler.local'),
       (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = t.estado),
       t.ini, t.fin, t.total, ROUND(t.total * 0.30, 2), ROUND(t.total * 0.20, 2)
FROM cliente c
JOIN (SELECT '2026-12-15' AS ini, '2026-12-17' AS fin, 1500.00 AS total, 'Confirmada' AS estado
      UNION ALL SELECT '2026-12-18', '2026-12-20', 2220.00, 'Confirmada'
      UNION ALL SELECT '2026-12-22', '2026-12-23', 1400.00, 'Confirmada'
      UNION ALL SELECT '2026-11-24', '2026-11-26', 6000.00, 'Confirmada'
      UNION ALL SELECT '2027-01-10', '2027-01-12', 1800.00, 'Confirmada'
      UNION ALL SELECT '2027-02-01', '2027-02-02',  240.00, 'Cancelada') t
WHERE c.identificacion = 'RTN-OP-0001'
  AND NOT EXISTS (SELECT 1 FROM reserva r WHERE r.id_cliente = c.id_cliente AND r.fecha_inicio = t.ini);

-- Detalle de cada reserva
INSERT INTO detalle_reserva (id_reserva, id_equipo, tarifa_dia, dias, subtotal)
SELECT r.id_reserva, e.id_equipo, e.tarifa_dia, t.dias, e.tarifa_dia * t.dias
FROM (SELECT '2026-12-15' AS ini, 'OPE-001' AS cod, 3 AS dias
      UNION ALL SELECT '2026-12-15', 'OPE-002', 3
      UNION ALL SELECT '2026-12-18', 'OPE-003', 3
      UNION ALL SELECT '2026-12-18', 'OPE-004', 3
      UNION ALL SELECT '2026-12-22', 'OPE-005', 2
      UNION ALL SELECT '2026-11-24', 'OPE-006', 3
      UNION ALL SELECT '2026-11-24', 'OPE-007', 3
      UNION ALL SELECT '2027-01-10', 'OPE-011', 3
      UNION ALL SELECT '2027-02-01', 'OPE-008', 2) t
JOIN reserva r ON r.fecha_inicio = t.ini
JOIN cliente c ON c.id_cliente = r.id_cliente AND c.identificacion = 'RTN-OP-0001'
JOIN equipo e ON e.codigo = t.cod
WHERE NOT EXISTS (SELECT 1 FROM detalle_reserva d
                  WHERE d.id_reserva = r.id_reserva AND d.id_equipo = e.id_equipo);

-- ---------------------------------------------------------------------
-- 4. Proveedores y mantenimientos correctivos abiertos
--    (los crearía la devolución con daño; aquí ya existen para probar el CU-17)
-- ---------------------------------------------------------------------
INSERT INTO proveedor (nombre, telefono, correo)
SELECT 'Taller Audio Pro', '2222-1001', 'contacto@audiopro.test' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM proveedor WHERE nombre = 'Taller Audio Pro');

INSERT INTO proveedor (nombre, telefono, correo)
SELECT 'Servicio Tecnico Luminex', '2222-1002', 'soporte@luminex.test' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM proveedor WHERE nombre = 'Servicio Tecnico Luminex');

INSERT INTO mantenimiento (id_equipo, tipo, fecha_inicio, falla, costo, estado)
SELECT e.id_equipo, 'Correctivo', '2026-11-20', t.falla, 0.00, 'En proceso'
FROM (SELECT 'OPE-004' AS cod, '[PRUEBA-OP] Motor de la cabeza movil trabado' AS falla
      UNION ALL SELECT 'OPE-009', '[PRUEBA-OP] Canal 3 sin senal'
      UNION ALL SELECT 'OPE-010', '[PRUEBA-OP] Lampara quemada y lente rayado'
      UNION ALL SELECT 'OPE-011', '[PRUEBA-OP] Cono danado') t
JOIN equipo e ON e.codigo = t.cod
WHERE NOT EXISTS (SELECT 1 FROM mantenimiento m
                  WHERE m.id_equipo = e.id_equipo AND m.estado = 'En proceso');

-- ---------------------------------------------------------------------
-- ESCENARIOS (cada reserva sirve para una prueba distinta)
--
--  Reserva (inicio)   Equipos                 Para probar
--  ----------------   ----------------------  -----------------------------------------
--  2026-12-15         OPE-001, OPE-002        CU-13 salida normal, fotos, firma, código
--                                             inexistente; CU-14 devolución parcial (A4)
--  2026-12-18         OPE-003, OPE-004(Mant.) CU-13 A1 (equipo en mantenimiento) y RN-06
--                                             (salida incompleta + autorización Admin).
--                                             CU-15 con RN-06: la autorización se registra
--                                             ANTES de la primera salida; solo OPE-003 sale y se
--                                             devuelve, y la reserva se liquida igual
--                                             (sp_liquidacion_liquidar, saldo = depósito)
--  2026-12-22         OPE-005                 Flujo completo SIN incidentes: salida,
--                                             devolución y liquidación (depósito completo, A1)
--  2026-11-24 (fin    OPE-006, OPE-007        Fecha de fin ya pasada = devolución TARDÍA
--   26-nov-2026)                              (retraso), daño, faltante, cargos, A2 (cargos
--                                             mayores al depósito), A3 (ajuste), pago y CU-17
--  2027-01-10         OPE-011(Mant.)          CU-17 A1: no se da de baja con reserva pendiente
--  2027-02-01         OPE-008                 Reserva Cancelada: no puede tener salida
--
--  Equipos sin reserva para mantenimiento: OPE-008 (preventivo CU-16),
--  OPE-009 (costo 500: correctivo con "costo mayor al límite") y OPE-010 (baja).
-- ---------------------------------------------------------------------

-- Verificación
SELECT r.id_reserva, r.fecha_inicio, r.fecha_fin, er.nombre AS estado_reserva,
       r.deposito_garantia, GROUP_CONCAT(e.codigo ORDER BY e.codigo) AS equipos
FROM reserva r
JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
JOIN cliente c ON c.id_cliente = r.id_cliente AND c.identificacion = 'RTN-OP-0001'
JOIN detalle_reserva d ON d.id_reserva = r.id_reserva
JOIN equipo e ON e.id_equipo = d.id_equipo
GROUP BY r.id_reserva, r.fecha_inicio, r.fecha_fin, er.nombre, r.deposito_garantia
ORDER BY r.fecha_inicio;

SET SQL_SAFE_UPDATES = @modo_seguro_op;

-- =====================================================================
-- COTIZACIONES (CU-06, CU-07, CU-08): DATOS DE PRUEBA
-- =====================================================================

-- Una cotizacion de ejemplo (version 1, una linea). Se puede ejecutar varias veces.

SET @modo_seguro_cot := @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Cabecera (solo si aún no hay ninguna cotización)
INSERT INTO cotizacion (id_cliente, id_usuario, estado, fecha_vigencia)
SELECT (SELECT MIN(id_cliente) FROM cliente),
       (SELECT id_usuario FROM usuario WHERE correo = 'ventas@alquiler.local'),
       'Vigente',
       DATE_ADD(CURDATE(), INTERVAL 15 DAY)
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM cotizacion)
  AND EXISTS (SELECT 1 FROM cliente)
  AND EXISTS (SELECT 1 FROM usuario WHERE correo = 'ventas@alquiler.local');

-- Versión 1 (la llave única id_cotizacion + numero_version evita duplicados)
INSERT IGNORE INTO version_cotizacion
    (id_cotizacion, numero_version, fecha_inicio, fecha_fin, descuento_pct, costo_transporte, total)
SELECT MIN(id_cotizacion), 1, '2026-12-20', '2026-12-21', 0, 0, 0
FROM cotizacion
HAVING MIN(id_cotizacion) IS NOT NULL;

-- Línea de detalle (solo si todavía no hay líneas)
INSERT INTO detalle_cotizacion (id_version, id_equipo, id_kit, dias, tarifa_aplicada, subtotal)
SELECT v.id_version, e.id_equipo, NULL, 2, e.tarifa_dia, e.tarifa_dia * 2
FROM version_cotizacion v
JOIN equipo e ON e.id_equipo = (SELECT MIN(id_equipo) FROM equipo)
WHERE v.numero_version = 1
  AND NOT EXISTS (SELECT 1 FROM detalle_cotizacion);

UPDATE version_cotizacion v
SET v.total = (SELECT IFNULL(SUM(d.subtotal), 0)
               FROM detalle_cotizacion d
               WHERE d.id_version = v.id_version)
WHERE v.numero_version = 1 AND v.total = 0;

SET SQL_SAFE_UPDATES = @modo_seguro_cot;