-- =====================================================================
-- 03_datos_iniciales.sql
-- Datos base del sistema: catálogos, usuarios de los 4 perfiles del
-- Catálogo de usuarios y personal técnico de prueba.
--
-- Ejecutar DESPUÉS de 01_tablas.sql y 02_procedimientos.sql.
-- Se puede ejecutar varias veces sin duplicar datos (también sirve para
-- restaurar los datos base si se borran las filas de las tablas).
--
--   Perfil          Correo                    Clave           ¿Fila en tecnico?
--   Administrador   admin@alquiler.local      Admin2026       no
--   Ventas          ventas@alquiler.local     Ventas2026      no
--   Bodega          bodega@alquiler.local     Bodega2026      no
--   Tecnico         tecnico1@alquiler.local   Tecnico1-2026   si (Sonido)
--   Tecnico         tecnico2@alquiler.local   Tecnico2-2026   si (Iluminacion)
--
-- Solo para pruebas del curso. No usar estas claves en ningún otro lugar.
-- =====================================================================
USE alquiler_audiovisual;

-- ---------------------------------------------------------------------
-- 1. Catálogos
-- ---------------------------------------------------------------------
INSERT INTO rol (nombre)
SELECT n FROM (SELECT 'Administrador' AS n UNION SELECT 'Ventas'
               UNION SELECT 'Bodega' UNION SELECT 'Tecnico') t
WHERE NOT EXISTS (SELECT 1 FROM rol r WHERE r.nombre = t.n);

INSERT INTO estado_equipo (nombre)
SELECT n FROM (SELECT 'Disponible' AS n UNION SELECT 'Alquilado'
               UNION SELECT 'Mantenimiento' UNION SELECT 'Baja') t
WHERE NOT EXISTS (SELECT 1 FROM estado_equipo e WHERE e.nombre = t.n);

INSERT INTO estado_reserva (nombre)
SELECT n FROM (SELECT 'Confirmada' AS n UNION SELECT 'En curso'
               UNION SELECT 'Finalizada' UNION SELECT 'Cancelada') t
WHERE NOT EXISTS (SELECT 1 FROM estado_reserva e WHERE e.nombre = t.n);

INSERT INTO categoria (nombre)
SELECT n FROM (SELECT 'Sonido' AS n UNION SELECT 'Iluminacion'
               UNION SELECT 'Camaras' UNION SELECT 'Pantallas'
               UNION SELECT 'Mobiliario') t
WHERE NOT EXISTS (SELECT 1 FROM categoria c WHERE c.nombre = t.n);

INSERT INTO especialidad (nombre)
SELECT n FROM (SELECT 'Sonido' AS n UNION SELECT 'Iluminacion'
               UNION SELECT 'Video y camaras' UNION SELECT 'Montaje general') t
WHERE NOT EXISTS (SELECT 1 FROM especialidad e WHERE e.nombre = t.n);

-- Política de cancelación inicial (RN-12, configurable)
INSERT INTO politica_cancelacion (dias_min, dias_max, porcentaje_penalizacion)
SELECT d, h, p FROM (SELECT 16 AS d, NULL AS h, 0.00 AS p
                     UNION ALL SELECT 7, 15, 25.00
                     UNION ALL SELECT 0, 6, 50.00) t
WHERE NOT EXISTS (SELECT 1 FROM politica_cancelacion pc WHERE pc.dias_min = t.d);

-- ---------------------------------------------------------------------
-- 2. Usuarios (un usuario por perfil del catálogo)
-- ---------------------------------------------------------------------
INSERT INTO usuario (id_rol, nombre, correo, contrasena_hash, activo)
SELECT (SELECT id_rol FROM rol WHERE nombre = 'Administrador'),
       'Administrador', 'admin@alquiler.local',
       '$2y$10$mgSh5J7RaOSjvD1VzIoRwOqBBa6MCKTpcxBdxEvZy2d.lMxnxxC3q', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE correo = 'admin@alquiler.local');

INSERT INTO usuario (id_rol, nombre, correo, contrasena_hash, activo)
SELECT (SELECT id_rol FROM rol WHERE nombre = 'Ventas'),
       'Usuario Ventas', 'ventas@alquiler.local',
       '$2y$10$UNLlYAbPQ1bGvELq26.x/uXUXVtTal.PGO7rpQzSEOhhSR.h5fvte', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE correo = 'ventas@alquiler.local');

INSERT INTO usuario (id_rol, nombre, correo, contrasena_hash, activo)
SELECT (SELECT id_rol FROM rol WHERE nombre = 'Bodega'),
       'Usuario Bodega', 'bodega@alquiler.local',
       '$2y$10$7LDN7I1.exLJRWbil.gjP.rH77zpGW6g0mDfBDkZ.vYaz.X0dfYZG', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE correo = 'bodega@alquiler.local');

INSERT INTO usuario (id_rol, nombre, correo, contrasena_hash, activo)
SELECT (SELECT id_rol FROM rol WHERE nombre = 'Tecnico'),
       'Carlos Mendoza', 'tecnico1@alquiler.local',
       '$2y$10$Fi5bkXUdSKCjR6sEYHXUtuTjIUA1DdADCT674FL5fGVkao.oXqv0u', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE correo = 'tecnico1@alquiler.local');

INSERT INTO usuario (id_rol, nombre, correo, contrasena_hash, activo)
SELECT (SELECT id_rol FROM rol WHERE nombre = 'Tecnico'),
       'Ana Rivera', 'tecnico2@alquiler.local',
       '$2y$10$8buUoYiDVcJyRsjrkdfkEegv6yaPnfLOPBxC/yh3AJTfxGmS2qM.K', 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE correo = 'tecnico2@alquiler.local');

-- ---------------------------------------------------------------------
-- 3. Personal técnico (tabla tecnico)
--    id_usuario enlaza al técnico con su cuenta y es lo que permite el
--    "solo lo propio" del rol Técnico (CU-20).
-- ---------------------------------------------------------------------
INSERT INTO tecnico (id_usuario, id_especialidad, nombre, telefono, tarifa_dia, activo)
SELECT u.id_usuario,
       (SELECT id_especialidad FROM especialidad WHERE nombre = 'Sonido'),
       'Carlos Mendoza', '9999-1001', 600.00, 1
FROM usuario u
WHERE u.correo = 'tecnico1@alquiler.local'
  AND NOT EXISTS (SELECT 1 FROM tecnico t WHERE t.id_usuario = u.id_usuario);

INSERT INTO tecnico (id_usuario, id_especialidad, nombre, telefono, tarifa_dia, activo)
SELECT u.id_usuario,
       (SELECT id_especialidad FROM especialidad WHERE nombre = 'Iluminacion'),
       'Ana Rivera', '9999-1002', 650.00, 1
FROM usuario u
WHERE u.correo = 'tecnico2@alquiler.local'
  AND NOT EXISTS (SELECT 1 FROM tecnico t WHERE t.id_usuario = u.id_usuario);

-- Un técnico SIN cuenta de acceso (id_usuario es opcional): sirve para probar
-- la asignación a eventos (CU-19) con personal que no inicia sesión.
INSERT INTO tecnico (id_usuario, id_especialidad, nombre, telefono, tarifa_dia, activo)
SELECT NULL,
       (SELECT id_especialidad FROM especialidad WHERE nombre = 'Montaje general'),
       'Luis Paz', '9999-1003', 450.00, 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM tecnico WHERE nombre = 'Luis Paz');

-- ---------------------------------------------------------------------
-- Verificación
-- ---------------------------------------------------------------------
SELECT u.id_usuario, r.nombre AS rol, u.correo, u.activo, t.id_tecnico, e.nombre AS especialidad
FROM usuario u
JOIN rol r ON r.id_rol = u.id_rol
LEFT JOIN tecnico t ON t.id_usuario = u.id_usuario
LEFT JOIN especialidad e ON e.id_especialidad = t.id_especialidad
ORDER BY u.id_usuario;