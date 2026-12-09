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


-- =====================================================================
-- AMPLIACION DE INVENTARIO A 300 EQUIPOS TOTALES (280 ADICIONALES)
-- =====================================================================
INSERT IGNORE INTO equipo
 (codigo, numero_serie, nombre, id_categoria, id_estado_equipo, costo_adquisicion, tarifa_dia, fecha_adquisicion)
VALUES
 ('SON-004','SN-12500','Parlante activo 15 pulgadas #004',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4500.00,350.00,'2025-06-15'),
 ('SON-005','SN-12501','Parlante activo 12 pulgadas #005',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3800.00,280.00,'2025-07-20'),
 ('SON-006','SN-12502','Subwoofer activo 18 pulgadas #006',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8200.00,620.00,'2025-08-10'),
 ('SON-007','SN-12503','Mezcladora digital 16 canales #007',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9800.00,700.00,'2025-09-05'),
 ('SON-008','SN-12504','Mezcladora digital 32 canales #008',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16500.00,1150.00,'2025-10-18'),
 ('SON-009','SN-12505','Microfono inalambrico de mano #009',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2200.00,150.00,'2025-11-22'),
 ('SON-010','SN-12506','Microfono inalambrico de solapa #010',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2400.00,165.00,'2026-01-12'),
 ('SON-011','SN-12507','Sistema Line Array compacto #011',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18500.00,1300.00,'2026-02-14'),
 ('SON-012','SN-12508','Amplificador de potencia 2400W #012',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6900.00,480.00,'2026-03-08'),
 ('SON-013','SN-12509','Monitor de piso activo 12 pulgadas #013',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3400.00,250.00,'2026-04-19'),
 ('SON-014','SN-12510','Procesador digital de audio DSP #014',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5200.00,380.00,'2026-05-25'),
 ('SON-015','SN-12511','Caja directa activa DI-Box #015',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),950.00,75.00,'2026-06-30'),
 ('SON-016','SN-12512','Parlante activo 15 pulgadas #016',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4600.00,360.00,'2025-06-15'),
 ('SON-017','SN-12513','Parlante activo 12 pulgadas #017',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3900.00,290.00,'2025-07-20'),
 ('SON-018','SN-12514','Subwoofer activo 18 pulgadas #018',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8300.00,630.00,'2025-08-10'),
 ('SON-019','SN-12515','Mezcladora digital 16 canales #019',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9900.00,710.00,'2025-09-05'),
 ('SON-020','SN-12516','Mezcladora digital 32 canales #020',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16600.00,1160.00,'2025-10-18'),
 ('SON-021','SN-12517','Microfono inalambrico de mano #021',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2300.00,160.00,'2025-11-22'),
 ('SON-022','SN-12518','Microfono inalambrico de solapa #022',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2500.00,175.00,'2026-01-12'),
 ('SON-023','SN-12519','Sistema Line Array compacto #023',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18600.00,1310.00,'2026-02-14'),
 ('SON-024','SN-12520','Amplificador de potencia 2400W #024',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7000.00,490.00,'2026-03-08'),
 ('SON-025','SN-12521','Monitor de piso activo 12 pulgadas #025',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3500.00,260.00,'2026-04-19'),
 ('SON-026','SN-12522','Procesador digital de audio DSP #026',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5300.00,390.00,'2026-05-25'),
 ('SON-027','SN-12523','Caja directa activa DI-Box #027',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1050.00,85.00,'2026-06-30'),
 ('SON-028','SN-12524','Parlante activo 15 pulgadas #028',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4700.00,370.00,'2025-06-15'),
 ('SON-029','SN-12525','Parlante activo 12 pulgadas #029',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4000.00,300.00,'2025-07-20'),
 ('SON-030','SN-12526','Subwoofer activo 18 pulgadas #030',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8400.00,640.00,'2025-08-10'),
 ('SON-031','SN-12527','Mezcladora digital 16 canales #031',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),10000.00,720.00,'2025-09-05'),
 ('SON-032','SN-12528','Mezcladora digital 32 canales #032',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16700.00,1170.00,'2025-10-18'),
 ('SON-033','SN-12529','Microfono inalambrico de mano #033',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2400.00,170.00,'2025-11-22'),
 ('SON-034','SN-12530','Microfono inalambrico de solapa #034',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2600.00,185.00,'2026-01-12'),
 ('SON-035','SN-12531','Sistema Line Array compacto #035',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18700.00,1320.00,'2026-02-14'),
 ('SON-036','SN-12532','Amplificador de potencia 2400W #036',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7100.00,500.00,'2026-03-08'),
 ('SON-037','SN-12533','Monitor de piso activo 12 pulgadas #037',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3600.00,270.00,'2026-04-19'),
 ('SON-038','SN-12534','Procesador digital de audio DSP #038',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5400.00,400.00,'2026-05-25'),
 ('SON-039','SN-12535','Caja directa activa DI-Box #039',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1150.00,95.00,'2026-06-30'),
 ('SON-040','SN-12536','Parlante activo 15 pulgadas #040',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4800.00,380.00,'2025-06-15'),
 ('SON-041','SN-12537','Parlante activo 12 pulgadas #041',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4100.00,310.00,'2025-07-20'),
 ('SON-042','SN-12538','Subwoofer activo 18 pulgadas #042',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8500.00,650.00,'2025-08-10'),
 ('SON-043','SN-12539','Mezcladora digital 16 canales #043',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),10100.00,730.00,'2025-09-05'),
 ('SON-044','SN-12540','Mezcladora digital 32 canales #044',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16800.00,1180.00,'2025-10-18'),
 ('SON-045','SN-12541','Microfono inalambrico de mano #045',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2500.00,180.00,'2025-11-22'),
 ('SON-046','SN-12542','Microfono inalambrico de solapa #046',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2700.00,195.00,'2026-01-12'),
 ('SON-047','SN-12543','Sistema Line Array compacto #047',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18800.00,1330.00,'2026-02-14'),
 ('SON-048','SN-12544','Amplificador de potencia 2400W #048',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7200.00,510.00,'2026-03-08'),
 ('SON-049','SN-12545','Monitor de piso activo 12 pulgadas #049',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3700.00,280.00,'2026-04-19'),
 ('SON-050','SN-12546','Procesador digital de audio DSP #050',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5500.00,410.00,'2026-05-25'),
 ('SON-051','SN-12547','Caja directa activa DI-Box #051',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1250.00,105.00,'2026-06-30'),
 ('SON-052','SN-12548','Parlante activo 15 pulgadas #052',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4900.00,390.00,'2025-06-15'),
 ('SON-053','SN-12549','Parlante activo 12 pulgadas #053',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4200.00,320.00,'2025-07-20'),
 ('SON-054','SN-12550','Subwoofer activo 18 pulgadas #054',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8600.00,660.00,'2025-08-10'),
 ('SON-055','SN-12551','Mezcladora digital 16 canales #055',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),10200.00,740.00,'2025-09-05'),
 ('SON-056','SN-12552','Mezcladora digital 32 canales #056',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16900.00,1190.00,'2025-10-18'),
 ('SON-057','SN-12553','Microfono inalambrico de mano #057',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2600.00,190.00,'2025-11-22'),
 ('SON-058','SN-12554','Microfono inalambrico de solapa #058',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2800.00,205.00,'2026-01-12'),
 ('SON-059','SN-12555','Sistema Line Array compacto #059',(SELECT id_categoria FROM categoria WHERE nombre='Sonido'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18900.00,1340.00,'2026-02-14'),
 ('ILU-003','SN-22100','Reflector LED 200W RGBW #003',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3100.00,220.00,'2025-06-15'),
 ('ILU-004','SN-22101','Cabeza movil Beam 300W #004',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7500.00,520.00,'2025-07-20'),
 ('ILU-005','SN-22102','Cabeza movil Wash LED 19x15W #005',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6800.00,470.00,'2025-08-10'),
 ('ILU-006','SN-22103','Barra LED pixel 1 metro #006',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2600.00,190.00,'2025-09-05'),
 ('ILU-007','SN-22104','Consola DMX 512 canales #007',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5400.00,390.00,'2025-10-18'),
 ('ILU-008','SN-22105','Maquina de humo 1500W DMX #008',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2100.00,160.00,'2025-11-22'),
 ('ILU-009','SN-22106','Seguidor LED 350W con tripode #009',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8900.00,620.00,'2026-01-12'),
 ('ILU-010','SN-22107','Foco Par LED plano 18x12W #010',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1850.00,140.00,'2026-02-14'),
 ('ILU-011','SN-22108','Luz estroboscopica LED 1000W #011',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3300.00,240.00,'2026-03-08'),
 ('ILU-012','SN-22109','Splitter DMX optico 8 salidas #012',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1900.00,145.00,'2026-04-19'),
 ('ILU-013','SN-22110','Reflector LED 200W RGBW #013',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3200.00,230.00,'2026-05-25'),
 ('ILU-014','SN-22111','Cabeza movil Beam 300W #014',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7600.00,530.00,'2026-06-30'),
 ('ILU-015','SN-22112','Cabeza movil Wash LED 19x15W #015',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6900.00,480.00,'2025-06-15'),
 ('ILU-016','SN-22113','Barra LED pixel 1 metro #016',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2700.00,200.00,'2025-07-20'),
 ('ILU-017','SN-22114','Consola DMX 512 canales #017',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5500.00,400.00,'2025-08-10'),
 ('ILU-018','SN-22115','Maquina de humo 1500W DMX #018',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2200.00,170.00,'2025-09-05'),
 ('ILU-019','SN-22116','Seguidor LED 350W con tripode #019',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9000.00,630.00,'2025-10-18'),
 ('ILU-020','SN-22117','Foco Par LED plano 18x12W #020',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1950.00,150.00,'2025-11-22'),
 ('ILU-021','SN-22118','Luz estroboscopica LED 1000W #021',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3400.00,250.00,'2026-01-12'),
 ('ILU-022','SN-22119','Splitter DMX optico 8 salidas #022',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2000.00,155.00,'2026-02-14'),
 ('ILU-023','SN-22120','Reflector LED 200W RGBW #023',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3300.00,240.00,'2026-03-08'),
 ('ILU-024','SN-22121','Cabeza movil Beam 300W #024',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7700.00,540.00,'2026-04-19'),
 ('ILU-025','SN-22122','Cabeza movil Wash LED 19x15W #025',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7000.00,490.00,'2026-05-25'),
 ('ILU-026','SN-22123','Barra LED pixel 1 metro #026',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2800.00,210.00,'2026-06-30'),
 ('ILU-027','SN-22124','Consola DMX 512 canales #027',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5600.00,410.00,'2025-06-15'),
 ('ILU-028','SN-22125','Maquina de humo 1500W DMX #028',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2300.00,180.00,'2025-07-20'),
 ('ILU-029','SN-22126','Seguidor LED 350W con tripode #029',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9100.00,640.00,'2025-08-10'),
 ('ILU-030','SN-22127','Foco Par LED plano 18x12W #030',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2050.00,160.00,'2025-09-05'),
 ('ILU-031','SN-22128','Luz estroboscopica LED 1000W #031',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3500.00,260.00,'2025-10-18'),
 ('ILU-032','SN-22129','Splitter DMX optico 8 salidas #032',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2100.00,165.00,'2025-11-22'),
 ('ILU-033','SN-22130','Reflector LED 200W RGBW #033',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3400.00,250.00,'2026-01-12'),
 ('ILU-034','SN-22131','Cabeza movil Beam 300W #034',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7800.00,550.00,'2026-02-14'),
 ('ILU-035','SN-22132','Cabeza movil Wash LED 19x15W #035',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7100.00,500.00,'2026-03-08'),
 ('ILU-036','SN-22133','Barra LED pixel 1 metro #036',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2900.00,220.00,'2026-04-19'),
 ('ILU-037','SN-22134','Consola DMX 512 canales #037',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5700.00,420.00,'2026-05-25'),
 ('ILU-038','SN-22135','Maquina de humo 1500W DMX #038',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2400.00,190.00,'2026-06-30'),
 ('ILU-039','SN-22136','Seguidor LED 350W con tripode #039',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9200.00,650.00,'2025-06-15'),
 ('ILU-040','SN-22137','Foco Par LED plano 18x12W #040',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2150.00,170.00,'2025-07-20'),
 ('ILU-041','SN-22138','Luz estroboscopica LED 1000W #041',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3600.00,270.00,'2025-08-10'),
 ('ILU-042','SN-22139','Splitter DMX optico 8 salidas #042',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2200.00,175.00,'2025-09-05'),
 ('ILU-043','SN-22140','Reflector LED 200W RGBW #043',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3500.00,260.00,'2025-10-18'),
 ('ILU-044','SN-22141','Cabeza movil Beam 300W #044',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7900.00,560.00,'2025-11-22'),
 ('ILU-045','SN-22142','Cabeza movil Wash LED 19x15W #045',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7200.00,510.00,'2026-01-12'),
 ('ILU-046','SN-22143','Barra LED pixel 1 metro #046',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3000.00,230.00,'2026-02-14'),
 ('ILU-047','SN-22144','Consola DMX 512 canales #047',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5800.00,430.00,'2026-03-08'),
 ('ILU-048','SN-22145','Maquina de humo 1500W DMX #048',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2500.00,200.00,'2026-04-19'),
 ('ILU-049','SN-22146','Seguidor LED 350W con tripode #049',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9300.00,660.00,'2026-05-25'),
 ('ILU-050','SN-22147','Foco Par LED plano 18x12W #050',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2250.00,180.00,'2026-06-30'),
 ('ILU-051','SN-22148','Luz estroboscopica LED 1000W #051',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3700.00,280.00,'2025-06-15'),
 ('ILU-052','SN-22149','Splitter DMX optico 8 salidas #052',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2300.00,185.00,'2025-07-20'),
 ('ILU-053','SN-22150','Reflector LED 200W RGBW #053',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3600.00,270.00,'2025-08-10'),
 ('ILU-054','SN-22151','Cabeza movil Beam 300W #054',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8000.00,570.00,'2025-09-05'),
 ('ILU-055','SN-22152','Cabeza movil Wash LED 19x15W #055',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7300.00,520.00,'2025-10-18'),
 ('ILU-056','SN-22153','Barra LED pixel 1 metro #056',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3100.00,240.00,'2025-11-22'),
 ('ILU-057','SN-22154','Consola DMX 512 canales #057',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5900.00,440.00,'2026-01-12'),
 ('ILU-058','SN-22155','Maquina de humo 1500W DMX #058',(SELECT id_categoria FROM categoria WHERE nombre='Iluminacion'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2600.00,210.00,'2026-02-14'),
 ('CAM-002','SN-33100','Camara de video 4K profesional #002',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21000.00,1200.00,'2025-06-15'),
 ('CAM-003','SN-33101','Camara PTZ robotizada Full HD #003',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14500.00,880.00,'2025-07-20'),
 ('CAM-004','SN-33102','Switcher de video HDMI 4 canales #004',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9200.00,620.00,'2025-08-10'),
 ('CAM-005','SN-33103','Tripode profesional de video cabezal fluido #005',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3200.00,210.00,'2025-09-05'),
 ('CAM-006','SN-33104','Monitor de campo 7 pulgadas 4K #006',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4100.00,270.00,'2025-10-18'),
 ('CAM-007','SN-33105','Sistema de transmision inalambrica de video #007',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7800.00,510.00,'2025-11-22'),
 ('CAM-008','SN-33106','Grabadora externa SSD 4K #008',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6500.00,430.00,'2026-01-12'),
 ('CAM-009','SN-33107','Camara mirrorless 4K lente 24-70mm #009',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18500.00,1050.00,'2026-02-14'),
 ('CAM-010','SN-33108','Grua jib telescopica 3 metros #010',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11000.00,720.00,'2026-03-08'),
 ('CAM-011','SN-33109','Camara de video 4K profesional #011',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21100.00,1210.00,'2026-04-19'),
 ('CAM-012','SN-33110','Camara PTZ robotizada Full HD #012',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14600.00,890.00,'2026-05-25'),
 ('CAM-013','SN-33111','Switcher de video HDMI 4 canales #013',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9300.00,630.00,'2026-06-30'),
 ('CAM-014','SN-33112','Tripode profesional de video cabezal fluido #014',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3300.00,220.00,'2025-06-15'),
 ('CAM-015','SN-33113','Monitor de campo 7 pulgadas 4K #015',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4200.00,280.00,'2025-07-20'),
 ('CAM-016','SN-33114','Sistema de transmision inalambrica de video #016',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7900.00,520.00,'2025-08-10'),
 ('CAM-017','SN-33115','Grabadora externa SSD 4K #017',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6600.00,440.00,'2025-09-05'),
 ('CAM-018','SN-33116','Camara mirrorless 4K lente 24-70mm #018',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18600.00,1060.00,'2025-10-18'),
 ('CAM-019','SN-33117','Grua jib telescopica 3 metros #019',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11100.00,730.00,'2025-11-22'),
 ('CAM-020','SN-33118','Camara de video 4K profesional #020',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21200.00,1220.00,'2026-01-12'),
 ('CAM-021','SN-33119','Camara PTZ robotizada Full HD #021',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14700.00,900.00,'2026-02-14'),
 ('CAM-022','SN-33120','Switcher de video HDMI 4 canales #022',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9400.00,640.00,'2026-03-08'),
 ('CAM-023','SN-33121','Tripode profesional de video cabezal fluido #023',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3400.00,230.00,'2026-04-19'),
 ('CAM-024','SN-33122','Monitor de campo 7 pulgadas 4K #024',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4300.00,290.00,'2026-05-25'),
 ('CAM-025','SN-33123','Sistema de transmision inalambrica de video #025',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8000.00,530.00,'2026-06-30'),
 ('CAM-026','SN-33124','Grabadora externa SSD 4K #026',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6700.00,450.00,'2025-06-15'),
 ('CAM-027','SN-33125','Camara mirrorless 4K lente 24-70mm #027',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18700.00,1070.00,'2025-07-20'),
 ('CAM-028','SN-33126','Grua jib telescopica 3 metros #028',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11200.00,740.00,'2025-08-10'),
 ('CAM-029','SN-33127','Camara de video 4K profesional #029',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21300.00,1230.00,'2025-09-05'),
 ('CAM-030','SN-33128','Camara PTZ robotizada Full HD #030',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14800.00,910.00,'2025-10-18'),
 ('CAM-031','SN-33129','Switcher de video HDMI 4 canales #031',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9500.00,650.00,'2025-11-22'),
 ('CAM-032','SN-33130','Tripode profesional de video cabezal fluido #032',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3500.00,240.00,'2026-01-12'),
 ('CAM-033','SN-33131','Monitor de campo 7 pulgadas 4K #033',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4400.00,300.00,'2026-02-14'),
 ('CAM-034','SN-33132','Sistema de transmision inalambrica de video #034',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8100.00,540.00,'2026-03-08'),
 ('CAM-035','SN-33133','Grabadora externa SSD 4K #035',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6800.00,460.00,'2026-04-19'),
 ('CAM-036','SN-33134','Camara mirrorless 4K lente 24-70mm #036',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18800.00,1080.00,'2026-05-25'),
 ('CAM-037','SN-33135','Grua jib telescopica 3 metros #037',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11300.00,750.00,'2026-06-30'),
 ('CAM-038','SN-33136','Camara de video 4K profesional #038',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21400.00,1240.00,'2025-06-15'),
 ('CAM-039','SN-33137','Camara PTZ robotizada Full HD #039',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14900.00,920.00,'2025-07-20'),
 ('CAM-040','SN-33138','Switcher de video HDMI 4 canales #040',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9600.00,660.00,'2025-08-10'),
 ('CAM-041','SN-33139','Tripode profesional de video cabezal fluido #041',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3600.00,250.00,'2025-09-05'),
 ('CAM-042','SN-33140','Monitor de campo 7 pulgadas 4K #042',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4500.00,310.00,'2025-10-18'),
 ('CAM-043','SN-33141','Sistema de transmision inalambrica de video #043',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8200.00,550.00,'2025-11-22'),
 ('CAM-044','SN-33142','Grabadora externa SSD 4K #044',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),6900.00,470.00,'2026-01-12'),
 ('CAM-045','SN-33143','Camara mirrorless 4K lente 24-70mm #045',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),18900.00,1090.00,'2026-02-14'),
 ('CAM-046','SN-33144','Grua jib telescopica 3 metros #046',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11400.00,760.00,'2026-03-08'),
 ('CAM-047','SN-33145','Camara de video 4K profesional #047',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21500.00,1250.00,'2026-04-19'),
 ('CAM-048','SN-33146','Camara PTZ robotizada Full HD #048',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),15000.00,930.00,'2026-05-25'),
 ('CAM-049','SN-33147','Switcher de video HDMI 4 canales #049',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9700.00,670.00,'2026-06-30'),
 ('CAM-050','SN-33148','Tripode profesional de video cabezal fluido #050',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3700.00,260.00,'2025-06-15'),
 ('CAM-051','SN-33149','Monitor de campo 7 pulgadas 4K #051',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4600.00,320.00,'2025-07-20'),
 ('CAM-052','SN-33150','Sistema de transmision inalambrica de video #052',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),8300.00,560.00,'2025-08-10'),
 ('CAM-053','SN-33151','Grabadora externa SSD 4K #053',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),7000.00,480.00,'2025-09-05'),
 ('CAM-054','SN-33152','Camara mirrorless 4K lente 24-70mm #054',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),19000.00,1100.00,'2025-10-18'),
 ('CAM-055','SN-33153','Grua jib telescopica 3 metros #055',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11500.00,770.00,'2025-11-22'),
 ('CAM-056','SN-33154','Camara de video 4K profesional #056',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21600.00,1260.00,'2026-01-12'),
 ('CAM-057','SN-33155','Camara PTZ robotizada Full HD #057',(SELECT id_categoria FROM categoria WHERE nombre='Camaras'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),15100.00,940.00,'2026-02-14'),
 ('PAN-002','SN-44100','Pantalla LED 55 pulgadas 4K #002',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),12500.00,800.00,'2025-06-15'),
 ('PAN-003','SN-44101','Pantalla LED 65 pulgadas 4K #003',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),15800.00,980.00,'2025-07-20'),
 ('PAN-004','SN-44102','Pantalla LED 75 pulgadas 4K #004',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21500.00,1300.00,'2025-08-10'),
 ('PAN-005','SN-44103','Pantalla LED 85 pulgadas 4K #005',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),28000.00,1650.00,'2025-09-05'),
 ('PAN-006','SN-44104','Modulo pantalla LED pitch P3.9 50x50cm #006',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9500.00,620.00,'2025-10-18'),
 ('PAN-007','SN-44105','Proyector laser 6000 lumenes WUXGA #007',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14200.00,900.00,'2025-11-22'),
 ('PAN-008','SN-44106','Pantalla de proyeccion tripode 120 pulgadas #008',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2400.00,180.00,'2026-01-12'),
 ('PAN-009','SN-44107','Pantalla de proyeccion marco fijo 150 pulgadas #009',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4600.00,320.00,'2026-02-14'),
 ('PAN-010','SN-44108','Procesador scaler para videowall LED #010',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11200.00,740.00,'2026-03-08'),
 ('PAN-011','SN-44109','Soporte pedestal movil para pantalla grande #011',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2900.00,190.00,'2026-04-19'),
 ('PAN-012','SN-44110','Pantalla LED 55 pulgadas 4K #012',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),12600.00,810.00,'2026-05-25'),
 ('PAN-013','SN-44111','Pantalla LED 65 pulgadas 4K #013',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),15900.00,990.00,'2026-06-30'),
 ('PAN-014','SN-44112','Pantalla LED 75 pulgadas 4K #014',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21600.00,1310.00,'2025-06-15'),
 ('PAN-015','SN-44113','Pantalla LED 85 pulgadas 4K #015',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),28100.00,1660.00,'2025-07-20'),
 ('PAN-016','SN-44114','Modulo pantalla LED pitch P3.9 50x50cm #016',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9600.00,630.00,'2025-08-10'),
 ('PAN-017','SN-44115','Proyector laser 6000 lumenes WUXGA #017',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14300.00,910.00,'2025-09-05'),
 ('PAN-018','SN-44116','Pantalla de proyeccion tripode 120 pulgadas #018',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2500.00,190.00,'2025-10-18'),
 ('PAN-019','SN-44117','Pantalla de proyeccion marco fijo 150 pulgadas #019',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4700.00,330.00,'2025-11-22'),
 ('PAN-020','SN-44118','Procesador scaler para videowall LED #020',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11300.00,750.00,'2026-01-12'),
 ('PAN-021','SN-44119','Soporte pedestal movil para pantalla grande #021',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3000.00,200.00,'2026-02-14'),
 ('PAN-022','SN-44120','Pantalla LED 55 pulgadas 4K #022',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),12700.00,820.00,'2026-03-08'),
 ('PAN-023','SN-44121','Pantalla LED 65 pulgadas 4K #023',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16000.00,1000.00,'2026-04-19'),
 ('PAN-024','SN-44122','Pantalla LED 75 pulgadas 4K #024',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21700.00,1320.00,'2026-05-25'),
 ('PAN-025','SN-44123','Pantalla LED 85 pulgadas 4K #025',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),28200.00,1670.00,'2026-06-30'),
 ('PAN-026','SN-44124','Modulo pantalla LED pitch P3.9 50x50cm #026',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9700.00,640.00,'2025-06-15'),
 ('PAN-027','SN-44125','Proyector laser 6000 lumenes WUXGA #027',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14400.00,920.00,'2025-07-20'),
 ('PAN-028','SN-44126','Pantalla de proyeccion tripode 120 pulgadas #028',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2600.00,200.00,'2025-08-10'),
 ('PAN-029','SN-44127','Pantalla de proyeccion marco fijo 150 pulgadas #029',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4800.00,340.00,'2025-09-05'),
 ('PAN-030','SN-44128','Procesador scaler para videowall LED #030',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11400.00,760.00,'2025-10-18'),
 ('PAN-031','SN-44129','Soporte pedestal movil para pantalla grande #031',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3100.00,210.00,'2025-11-22'),
 ('PAN-032','SN-44130','Pantalla LED 55 pulgadas 4K #032',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),12800.00,830.00,'2026-01-12'),
 ('PAN-033','SN-44131','Pantalla LED 65 pulgadas 4K #033',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16100.00,1010.00,'2026-02-14'),
 ('PAN-034','SN-44132','Pantalla LED 75 pulgadas 4K #034',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21800.00,1330.00,'2026-03-08'),
 ('PAN-035','SN-44133','Pantalla LED 85 pulgadas 4K #035',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),28300.00,1680.00,'2026-04-19'),
 ('PAN-036','SN-44134','Modulo pantalla LED pitch P3.9 50x50cm #036',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9800.00,650.00,'2026-05-25'),
 ('PAN-037','SN-44135','Proyector laser 6000 lumenes WUXGA #037',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14500.00,930.00,'2026-06-30'),
 ('PAN-038','SN-44136','Pantalla de proyeccion tripode 120 pulgadas #038',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2700.00,210.00,'2025-06-15'),
 ('PAN-039','SN-44137','Pantalla de proyeccion marco fijo 150 pulgadas #039',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4900.00,350.00,'2025-07-20'),
 ('PAN-040','SN-44138','Procesador scaler para videowall LED #040',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11500.00,770.00,'2025-08-10'),
 ('PAN-041','SN-44139','Soporte pedestal movil para pantalla grande #041',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3200.00,220.00,'2025-09-05'),
 ('PAN-042','SN-44140','Pantalla LED 55 pulgadas 4K #042',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),12900.00,840.00,'2025-10-18'),
 ('PAN-043','SN-44141','Pantalla LED 65 pulgadas 4K #043',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16200.00,1020.00,'2025-11-22'),
 ('PAN-044','SN-44142','Pantalla LED 75 pulgadas 4K #044',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),21900.00,1340.00,'2026-01-12'),
 ('PAN-045','SN-44143','Pantalla LED 85 pulgadas 4K #045',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),28400.00,1690.00,'2026-02-14'),
 ('PAN-046','SN-44144','Modulo pantalla LED pitch P3.9 50x50cm #046',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),9900.00,660.00,'2026-03-08'),
 ('PAN-047','SN-44145','Proyector laser 6000 lumenes WUXGA #047',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14600.00,940.00,'2026-04-19'),
 ('PAN-048','SN-44146','Pantalla de proyeccion tripode 120 pulgadas #048',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2800.00,220.00,'2026-05-25'),
 ('PAN-049','SN-44147','Pantalla de proyeccion marco fijo 150 pulgadas #049',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),5000.00,360.00,'2026-06-30'),
 ('PAN-050','SN-44148','Procesador scaler para videowall LED #050',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),11600.00,780.00,'2025-06-15'),
 ('PAN-051','SN-44149','Soporte pedestal movil para pantalla grande #051',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3300.00,230.00,'2025-07-20'),
 ('PAN-052','SN-44150','Pantalla LED 55 pulgadas 4K #052',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),13000.00,850.00,'2025-08-10'),
 ('PAN-053','SN-44151','Pantalla LED 65 pulgadas 4K #053',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),16300.00,1030.00,'2025-09-05'),
 ('PAN-054','SN-44152','Pantalla LED 75 pulgadas 4K #054',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),22000.00,1350.00,'2025-10-18'),
 ('PAN-055','SN-44153','Pantalla LED 85 pulgadas 4K #055',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),28500.00,1700.00,'2025-11-22'),
 ('PAN-056','SN-44154','Modulo pantalla LED pitch P3.9 50x50cm #056',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),10000.00,670.00,'2026-01-12'),
 ('PAN-057','SN-44155','Proyector laser 6000 lumenes WUXGA #057',(SELECT id_categoria FROM categoria WHERE nombre='Pantallas'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),14700.00,950.00,'2026-02-14'),
 ('MOB-003','SN-55100','Tarima modular 2x1 m aluminio #003',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1800.00,120.00,'2025-06-15'),
 ('MOB-004','SN-55101','Tarima modular 2x2 m reforzada #004',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3200.00,210.00,'2025-07-20'),
 ('MOB-005','SN-55102','Mesa plegable 1.8 m HDPE #005',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),900.00,60.00,'2025-08-10'),
 ('MOB-006','SN-55103','Mesa coctelera alta acero #006',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1350.00,90.00,'2025-09-05'),
 ('MOB-007','SN-55104','Silla plegable acolchada evento #007',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),420.00,30.00,'2025-10-18'),
 ('MOB-008','SN-55105','Podio acrilico transparente para conferencias #008',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3800.00,260.00,'2025-11-22'),
 ('MOB-009','SN-55106','Truss cuadrado aluminio 3 metros #009',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4100.00,280.00,'2026-01-12'),
 ('MOB-010','SN-55107','Base de acero para estructura truss #010',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1600.00,110.00,'2026-02-14'),
 ('MOB-011','SN-55108','Valla metalica de contencion 2 metros #011',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1450.00,95.00,'2026-03-08'),
 ('MOB-012','SN-55109','Carpas toldo plegable 3x3 m impermeable #012',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3500.00,240.00,'2026-04-19'),
 ('MOB-013','SN-55110','Tarima modular 2x1 m aluminio #013',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1900.00,130.00,'2026-05-25'),
 ('MOB-014','SN-55111','Tarima modular 2x2 m reforzada #014',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3300.00,220.00,'2026-06-30'),
 ('MOB-015','SN-55112','Mesa plegable 1.8 m HDPE #015',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1000.00,70.00,'2025-06-15'),
 ('MOB-016','SN-55113','Mesa coctelera alta acero #016',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1450.00,100.00,'2025-07-20'),
 ('MOB-017','SN-55114','Silla plegable acolchada evento #017',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),520.00,40.00,'2025-08-10'),
 ('MOB-018','SN-55115','Podio acrilico transparente para conferencias #018',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3900.00,270.00,'2025-09-05'),
 ('MOB-019','SN-55116','Truss cuadrado aluminio 3 metros #019',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4200.00,290.00,'2025-10-18'),
 ('MOB-020','SN-55117','Base de acero para estructura truss #020',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1700.00,120.00,'2025-11-22'),
 ('MOB-021','SN-55118','Valla metalica de contencion 2 metros #021',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1550.00,105.00,'2026-01-12'),
 ('MOB-022','SN-55119','Carpas toldo plegable 3x3 m impermeable #022',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3600.00,250.00,'2026-02-14'),
 ('MOB-023','SN-55120','Tarima modular 2x1 m aluminio #023',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2000.00,140.00,'2026-03-08'),
 ('MOB-024','SN-55121','Tarima modular 2x2 m reforzada #024',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3400.00,230.00,'2026-04-19'),
 ('MOB-025','SN-55122','Mesa plegable 1.8 m HDPE #025',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1100.00,80.00,'2026-05-25'),
 ('MOB-026','SN-55123','Mesa coctelera alta acero #026',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1550.00,110.00,'2026-06-30'),
 ('MOB-027','SN-55124','Silla plegable acolchada evento #027',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),620.00,50.00,'2025-06-15'),
 ('MOB-028','SN-55125','Podio acrilico transparente para conferencias #028',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4000.00,280.00,'2025-07-20'),
 ('MOB-029','SN-55126','Truss cuadrado aluminio 3 metros #029',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4300.00,300.00,'2025-08-10'),
 ('MOB-030','SN-55127','Base de acero para estructura truss #030',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1800.00,130.00,'2025-09-05'),
 ('MOB-031','SN-55128','Valla metalica de contencion 2 metros #031',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1650.00,115.00,'2025-10-18'),
 ('MOB-032','SN-55129','Carpas toldo plegable 3x3 m impermeable #032',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3700.00,260.00,'2025-11-22'),
 ('MOB-033','SN-55130','Tarima modular 2x1 m aluminio #033',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2100.00,150.00,'2026-01-12'),
 ('MOB-034','SN-55131','Tarima modular 2x2 m reforzada #034',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3500.00,240.00,'2026-02-14'),
 ('MOB-035','SN-55132','Mesa plegable 1.8 m HDPE #035',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1200.00,90.00,'2026-03-08'),
 ('MOB-036','SN-55133','Mesa coctelera alta acero #036',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1650.00,120.00,'2026-04-19'),
 ('MOB-037','SN-55134','Silla plegable acolchada evento #037',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),720.00,60.00,'2026-05-25'),
 ('MOB-038','SN-55135','Podio acrilico transparente para conferencias #038',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4100.00,290.00,'2026-06-30'),
 ('MOB-039','SN-55136','Truss cuadrado aluminio 3 metros #039',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4400.00,310.00,'2025-06-15'),
 ('MOB-040','SN-55137','Base de acero para estructura truss #040',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1900.00,140.00,'2025-07-20'),
 ('MOB-041','SN-55138','Valla metalica de contencion 2 metros #041',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1750.00,125.00,'2025-08-10'),
 ('MOB-042','SN-55139','Carpas toldo plegable 3x3 m impermeable #042',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3800.00,270.00,'2025-09-05'),
 ('MOB-043','SN-55140','Tarima modular 2x1 m aluminio #043',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2200.00,160.00,'2025-10-18'),
 ('MOB-044','SN-55141','Tarima modular 2x2 m reforzada #044',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3600.00,250.00,'2025-11-22'),
 ('MOB-045','SN-55142','Mesa plegable 1.8 m HDPE #045',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1300.00,100.00,'2026-01-12'),
 ('MOB-046','SN-55143','Mesa coctelera alta acero #046',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1750.00,130.00,'2026-02-14'),
 ('MOB-047','SN-55144','Silla plegable acolchada evento #047',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),820.00,70.00,'2026-03-08'),
 ('MOB-048','SN-55145','Podio acrilico transparente para conferencias #048',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4200.00,300.00,'2026-04-19'),
 ('MOB-049','SN-55146','Truss cuadrado aluminio 3 metros #049',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4500.00,320.00,'2026-05-25'),
 ('MOB-050','SN-55147','Base de acero para estructura truss #050',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2000.00,150.00,'2026-06-30'),
 ('MOB-051','SN-55148','Valla metalica de contencion 2 metros #051',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1850.00,135.00,'2025-06-15'),
 ('MOB-052','SN-55149','Carpas toldo plegable 3x3 m impermeable #052',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3900.00,280.00,'2025-07-20'),
 ('MOB-053','SN-55150','Tarima modular 2x1 m aluminio #053',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),2300.00,170.00,'2025-08-10'),
 ('MOB-054','SN-55151','Tarima modular 2x2 m reforzada #054',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),3700.00,260.00,'2025-09-05'),
 ('MOB-055','SN-55152','Mesa plegable 1.8 m HDPE #055',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1400.00,110.00,'2025-10-18'),
 ('MOB-056','SN-55153','Mesa coctelera alta acero #056',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),1850.00,140.00,'2025-11-22'),
 ('MOB-057','SN-55154','Silla plegable acolchada evento #057',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),920.00,80.00,'2026-01-12'),
 ('MOB-058','SN-55155','Podio acrilico transparente para conferencias #058',(SELECT id_categoria FROM categoria WHERE nombre='Mobiliario'),(SELECT id_estado_equipo FROM estado_equipo WHERE nombre='Disponible'),4300.00,310.00,'2026-02-14');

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
