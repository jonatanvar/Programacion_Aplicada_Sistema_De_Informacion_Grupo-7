-- =====================================================================
-- 02_procedimientos.sql
-- Todos los procedimientos almacenados del sistema.
-- Ejecutar DESPUES de 01_tablas.sql. Se puede ejecutar varias veces.
-- =====================================================================
SET NAMES utf8mb4;
USE alquiler_audiovisual;

-- DISPONIBILIDAD, SALIDA, DEVOLUCION Y LIQUIDACION
DROP PROCEDURE IF EXISTS sp_verificar_disponibilidad;
DROP PROCEDURE IF EXISTS sp_equipos_disponibles;
DROP PROCEDURE IF EXISTS sp_registrar_salida;
DROP PROCEDURE IF EXISTS sp_registrar_devolucion;
DROP PROCEDURE IF EXISTS sp_liquidar_reserva;

-- SEGURIDAD Y USUARIOS
DROP PROCEDURE IF EXISTS sp_usuario_obtener_login;
DROP PROCEDURE IF EXISTS sp_usuario_consultar_correo;
DROP PROCEDURE IF EXISTS sp_usuario_registrar;
DROP PROCEDURE IF EXISTS sp_usuario_listar;
DROP PROCEDURE IF EXISTS sp_usuario_obtener_por_id;
DROP PROCEDURE IF EXISTS sp_usuario_actualizar_clave;
DROP PROCEDURE IF EXISTS sp_usuario_actualizar;
DROP PROCEDURE IF EXISTS sp_usuario_desactivar;
DROP PROCEDURE IF EXISTS sp_usuario_intento_fallido;
DROP PROCEDURE IF EXISTS sp_usuario_registrar_acceso;

-- EQUIPOS Y KITS (CU-03)
DROP PROCEDURE IF EXISTS sp_equipo_listar;
DROP PROCEDURE IF EXISTS sp_equipo_obtener_por_id;
DROP PROCEDURE IF EXISTS sp_equipo_duplicado;
DROP PROCEDURE IF EXISTS sp_equipo_estado_nombre;
DROP PROCEDURE IF EXISTS sp_equipo_reservas_activas;
DROP PROCEDURE IF EXISTS sp_equipo_kits;
DROP PROCEDURE IF EXISTS sp_equipo_mantenimiento_activo;
DROP PROCEDURE IF EXISTS sp_equipo_registrar;
DROP PROCEDURE IF EXISTS sp_equipo_actualizar;
DROP PROCEDURE IF EXISTS sp_equipo_baja;
DROP PROCEDURE IF EXISTS sp_kit_listar;
DROP PROCEDURE IF EXISTS sp_kit_obtener_por_id;
DROP PROCEDURE IF EXISTS sp_kit_equipos;
DROP PROCEDURE IF EXISTS sp_kit_duplicado;
DROP PROCEDURE IF EXISTS sp_kit_reservas_activas;
DROP PROCEDURE IF EXISTS sp_kit_equipo_en_kit;
DROP PROCEDURE IF EXISTS sp_kit_registrar;
DROP PROCEDURE IF EXISTS sp_kit_actualizar;
DROP PROCEDURE IF EXISTS sp_kit_baja;
DROP PROCEDURE IF EXISTS sp_kit_agregar_equipo;
DROP PROCEDURE IF EXISTS sp_kit_quitar_equipo;

-- CLIENTES (CU-04)
DROP PROCEDURE IF EXISTS sp_cliente_listar;
DROP PROCEDURE IF EXISTS sp_cliente_buscar;
DROP PROCEDURE IF EXISTS sp_cliente_obtener_por_id;
DROP PROCEDURE IF EXISTS sp_cliente_duplicado;
DROP PROCEDURE IF EXISTS sp_cliente_historial;
DROP PROCEDURE IF EXISTS sp_cliente_registrar;
DROP PROCEDURE IF EXISTS sp_cliente_actualizar;

-- CATALOGO POR API (CU-22) E IDENTIFICACION POR CODIGO (CU-23)
DROP PROCEDURE IF EXISTS sp_equipo_obtener_por_codigo;
DROP PROCEDURE IF EXISTS sp_catalogo_equipos;
DROP PROCEDURE IF EXISTS sp_catalogo_equipo;
DROP PROCEDURE IF EXISTS sp_catalogo_kits;
DROP PROCEDURE IF EXISTS sp_catalogo_kit;
DROP PROCEDURE IF EXISTS sp_catalogo_kit_equipos;

-- PERSONAL TECNICO (CU-18, CU-19, CU-20)
DROP PROCEDURE IF EXISTS sp_tecnico_listar;
DROP PROCEDURE IF EXISTS sp_tecnico_obtener_por_id;
DROP PROCEDURE IF EXISTS sp_tecnico_especialidades;
DROP PROCEDURE IF EXISTS sp_tecnico_especialidad_existe;
DROP PROCEDURE IF EXISTS sp_tecnico_usuario_validar;
DROP PROCEDURE IF EXISTS sp_tecnico_asignaciones_futuras;
DROP PROCEDURE IF EXISTS sp_tecnico_registrar;
DROP PROCEDURE IF EXISTS sp_tecnico_actualizar;
DROP PROCEDURE IF EXISTS sp_tecnico_baja;
DROP PROCEDURE IF EXISTS sp_asignacion_eventos;
DROP PROCEDURE IF EXISTS sp_asignacion_evento_obtener;
DROP PROCEDURE IF EXISTS sp_asignacion_disponibles;
DROP PROCEDURE IF EXISTS sp_asignacion_listar;
DROP PROCEDURE IF EXISTS sp_asignacion_guardar;
DROP PROCEDURE IF EXISTS sp_asignacion_mi_tecnico;
DROP PROCEDURE IF EXISTS sp_asignacion_mis_listar;
DROP PROCEDURE IF EXISTS sp_asignacion_responder;

-- RESERVAS Y CONTRATOS (CU-09, CU-10, CU-11, CU-12)
-- Estado de reserva adicional que usa CU-09 para reservas sin anticipo
INSERT INTO estado_reserva (nombre)
SELECT 'Pendiente' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM estado_reserva WHERE nombre = 'Pendiente');

DROP PROCEDURE IF EXISTS sp_politica_listar;
DROP PROCEDURE IF EXISTS sp_politica_desactivar;
DROP PROCEDURE IF EXISTS sp_politica_insertar;
DROP PROCEDURE IF EXISTS sp_politica_bitacora;
DROP PROCEDURE IF EXISTS sp_reserva_listar;
DROP PROCEDURE IF EXISTS sp_reserva_obtener;
DROP PROCEDURE IF EXISTS sp_reserva_detalle;
DROP PROCEDURE IF EXISTS sp_reserva_pagos;
DROP PROCEDURE IF EXISTS sp_reserva_contrato;
DROP PROCEDURE IF EXISTS sp_reserva_confirmar;
DROP PROCEDURE IF EXISTS sp_reserva_cambiar_fechas;
DROP PROCEDURE IF EXISTS sp_reserva_cancelar;
DROP PROCEDURE IF EXISTS sp_contrato_listar;
DROP PROCEDURE IF EXISTS sp_contrato_obtener;
DROP PROCEDURE IF EXISTS sp_contrato_marcar_impresion;

-- OPERACION Y MANTENIMIENTO (CU-13 a CU-17)
DROP PROCEDURE IF EXISTS sp_salida_buscar_equipo;
DROP PROCEDURE IF EXISTS sp_salida_reserva_obtener;
DROP PROCEDURE IF EXISTS sp_salida_reserva_equipos;
DROP PROCEDURE IF EXISTS sp_salida_autorizada;
DROP PROCEDURE IF EXISTS sp_salida_autorizar;
DROP PROCEDURE IF EXISTS sp_salida_registrar_aviso;
DROP PROCEDURE IF EXISTS sp_salida_listar;
DROP PROCEDURE IF EXISTS sp_salida_obtener;
DROP PROCEDURE IF EXISTS sp_salida_fotos;
DROP PROCEDURE IF EXISTS sp_salida_agregar_foto;
DROP PROCEDURE IF EXISTS sp_devolucion_buscar_equipo;
DROP PROCEDURE IF EXISTS sp_devolucion_reserva_obtener;
DROP PROCEDURE IF EXISTS sp_devolucion_reserva_equipos;
DROP PROCEDURE IF EXISTS sp_devolucion_listar;
DROP PROCEDURE IF EXISTS sp_devolucion_obtener;
DROP PROCEDURE IF EXISTS sp_devolucion_fotos;
DROP PROCEDURE IF EXISTS sp_devolucion_agregar_foto;
DROP PROCEDURE IF EXISTS sp_devolucion_incidentes;
DROP PROCEDURE IF EXISTS sp_liquidacion_resumen;
DROP PROCEDURE IF EXISTS sp_liquidacion_liquidar;
DROP PROCEDURE IF EXISTS sp_liquidacion_incidentes;
DROP PROCEDURE IF EXISTS sp_liquidacion_cargos;
DROP PROCEDURE IF EXISTS sp_liquidacion_pagos;
DROP PROCEDURE IF EXISTS sp_liquidacion_listar;
DROP PROCEDURE IF EXISTS sp_liquidacion_obtener_por_id;
DROP PROCEDURE IF EXISTS sp_liquidacion_obtener_por_reserva;
DROP PROCEDURE IF EXISTS sp_liquidacion_cargo_obtener;
DROP PROCEDURE IF EXISTS sp_liquidacion_cargo_registrar;
DROP PROCEDURE IF EXISTS sp_liquidacion_cargo_ajustar;
DROP PROCEDURE IF EXISTS sp_liquidacion_registrar_pago;
DROP PROCEDURE IF EXISTS sp_mantenimiento_listar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_obtener_por_id;
DROP PROCEDURE IF EXISTS sp_mantenimiento_historial_equipo;
DROP PROCEDURE IF EXISTS sp_mantenimiento_equipo_obtener;
DROP PROCEDURE IF EXISTS sp_mantenimiento_proveedor_listar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_proveedor_obtener;
DROP PROCEDURE IF EXISTS sp_mantenimiento_proveedor_duplicado;
DROP PROCEDURE IF EXISTS sp_mantenimiento_proveedor_registrar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_programar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_registrar_correctivo;
DROP PROCEDURE IF EXISTS sp_mantenimiento_actualizar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_iniciar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_finalizar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_cancelar;
DROP PROCEDURE IF EXISTS sp_mantenimiento_dar_baja;

-- COTIZACIONES (CU-06, CU-07, CU-08)
DROP PROCEDURE IF EXISTS sp_cotizacion_vencer;
DROP PROCEDURE IF EXISTS sp_cotizacion_cliente;
DROP PROCEDURE IF EXISTS sp_cotizacion_item;
DROP PROCEDURE IF EXISTS sp_cotizacion_crear;
DROP PROCEDURE IF EXISTS sp_cotizacion_estado;
DROP PROCEDURE IF EXISTS sp_cotizacion_nueva_version;
DROP PROCEDURE IF EXISTS sp_cotizacion_agregar_linea;
DROP PROCEDURE IF EXISTS sp_cotizacion_cerrar_version;
DROP PROCEDURE IF EXISTS sp_cotizacion_listar;
DROP PROCEDURE IF EXISTS sp_cotizacion_obtener;
DROP PROCEDURE IF EXISTS sp_cotizacion_versiones;
DROP PROCEDURE IF EXISTS sp_cotizacion_detalle;
DROP PROCEDURE IF EXISTS sp_cotizacion_version_convertir;
DROP PROCEDURE IF EXISTS sp_cotizacion_lineas_version;
DROP PROCEDURE IF EXISTS sp_cotizacion_crear_reserva;
DROP PROCEDURE IF EXISTS sp_cotizacion_reserva_detalle;
DROP PROCEDURE IF EXISTS sp_cotizacion_marcar_convertida;
DROP PROCEDURE IF EXISTS sp_cotizacion_crear_evento;
DROP PROCEDURE IF EXISTS sp_bitacora_registrar;

-- INDICADORES DE OPERACION
DROP PROCEDURE IF EXISTS sp_indicador_bodega_estado;
DROP PROCEDURE IF EXISTS sp_indicador_equipos;
DROP PROCEDURE IF EXISTS sp_indicador_incidentes;

-- DASHBOARD E INDICADORES (CU-21)
DROP PROCEDURE IF EXISTS sp_dashboard_equipos;
DROP PROCEDURE IF EXISTS sp_dashboard_resumen;
DROP PROCEDURE IF EXISTS sp_dashboard_ingresos_categoria;
DROP PROCEDURE IF EXISTS sp_dashboard_ingresos_mes;
DROP PROCEDURE IF EXISTS sp_dashboard_calendario_equipos;
DROP PROCEDURE IF EXISTS sp_dashboard_calendario_eventos;
DROP PROCEDURE IF EXISTS sp_dashboard_bodega;
DROP PROCEDURE IF EXISTS sp_dashboard_bodega_alertas;

DELIMITER //

-- =====================================================================
-- DISPONIBILIDAD, SALIDA, DEVOLUCION Y LIQUIDACION
-- =====================================================================

-- =====================================================================
-- 1. sp_verificar_disponibilidad  (CU-05, consumido por AJAX / API)
--    p_tipo: 'equipo' o 'kit'
--    p_excluir_reserva: id de una reserva a ignorar (para CU-11, cambio
--    de fechas); enviar NULL en el caso normal.
--    Devuelve la lista de CONFLICTOS. Cero filas = DISPONIBLE.
--    Reglas: RN-01 (mantenimiento/baja), RN-02 (rango cerrado, el día
--    de devolución cuenta), RN-03 (solo Confirmada y En curso bloquean).
--    Los eventos pertenecen a una reserva, por lo que quedan cubiertos
--    por el bloqueo de la reserva.
-- =====================================================================
CREATE PROCEDURE sp_verificar_disponibilidad(
    IN p_tipo VARCHAR(6),
    IN p_id INT,
    IN p_inicio DATE,
    IN p_fin DATE,
    IN p_excluir_reserva INT
)
BEGIN
    IF p_inicio IS NULL OR p_fin IS NULL OR p_inicio > p_fin THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    -- Conflicto 1: el equipo está en Mantenimiento o dado de Baja (RN-01)
    SELECT e.id_equipo, e.codigo, e.nombre,
           'Estado del equipo' AS motivo,
           ee.nombre AS detalle,
           CAST(NULL AS DATE) AS fecha_inicio,
           CAST(NULL AS DATE) AS fecha_fin
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE ((p_tipo = 'equipo' AND e.id_equipo = p_id)
        OR (p_tipo = 'kit' AND e.id_equipo IN
              (SELECT dk.id_equipo FROM detalle_kit dk WHERE dk.id_kit = p_id)))
      AND ee.nombre IN ('Mantenimiento', 'Baja')

    UNION ALL

    -- Conflicto 2: reservas Confirmada o En curso que se cruzan (RN-02, RN-03)
    SELECT e.id_equipo, e.codigo, e.nombre,
           'Reserva' AS motivo,
           CONCAT('Reserva #', r.id_reserva, ' (', er.nombre, ')') AS detalle,
           r.fecha_inicio, r.fecha_fin
    FROM equipo e
    JOIN detalle_reserva dr ON dr.id_equipo = e.id_equipo
    JOIN reserva r ON r.id_reserva = dr.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE ((p_tipo = 'equipo' AND e.id_equipo = p_id)
        OR (p_tipo = 'kit' AND e.id_equipo IN
              (SELECT dk.id_equipo FROM detalle_kit dk WHERE dk.id_kit = p_id)))
      AND er.nombre IN ('Confirmada', 'En curso')
      AND (p_excluir_reserva IS NULL OR r.id_reserva <> p_excluir_reserva)
      AND r.fecha_inicio <= p_fin
      AND r.fecha_fin >= p_inicio

    UNION ALL

    -- Conflicto 3: mantenimientos programados o en proceso que se cruzan
    SELECT e.id_equipo, e.codigo, e.nombre,
           'Mantenimiento' AS motivo,
           CONCAT('Mantenimiento ', m.tipo, ' (', m.estado, ')') AS detalle,
           m.fecha_inicio,
           IFNULL(m.fecha_fin, '9999-12-31') AS fecha_fin
    FROM equipo e
    JOIN mantenimiento m ON m.id_equipo = e.id_equipo
    WHERE ((p_tipo = 'equipo' AND e.id_equipo = p_id)
        OR (p_tipo = 'kit' AND e.id_equipo IN
              (SELECT dk.id_equipo FROM detalle_kit dk WHERE dk.id_kit = p_id)))
      AND m.estado IN ('Programado', 'En proceso')
      AND m.fecha_inicio <= p_fin
      AND IFNULL(m.fecha_fin, '9999-12-31') >= p_inicio;
END //

-- =====================================================================
-- 2. sp_equipos_disponibles  (listado para el cotizador)
--    Devuelve los equipos libres en el rango. p_id_categoria puede ser NULL.
-- =====================================================================
CREATE PROCEDURE sp_equipos_disponibles(
    IN p_inicio DATE,
    IN p_fin DATE,
    IN p_id_categoria INT
)
BEGIN
    IF p_inicio IS NULL OR p_fin IS NULL OR p_inicio > p_fin THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    SELECT e.id_equipo, e.codigo, e.nombre, c.nombre AS categoria, e.tarifa_dia
    FROM equipo e
    JOIN categoria c ON c.id_categoria = e.id_categoria
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE ee.nombre NOT IN ('Mantenimiento', 'Baja')
      AND (p_id_categoria IS NULL OR e.id_categoria = p_id_categoria)
      AND NOT EXISTS (
            SELECT 1
            FROM detalle_reserva dr
            JOIN reserva r ON r.id_reserva = dr.id_reserva
            JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
            WHERE dr.id_equipo = e.id_equipo
              AND er.nombre IN ('Confirmada', 'En curso')
              AND r.fecha_inicio <= p_fin
              AND r.fecha_fin >= p_inicio)
      AND NOT EXISTS (
            SELECT 1
            FROM mantenimiento m
            WHERE m.id_equipo = e.id_equipo
              AND m.estado IN ('Programado', 'En proceso')
              AND m.fecha_inicio <= p_fin
              AND IFNULL(m.fecha_fin, '9999-12-31') >= p_inicio)
    ORDER BY c.nombre, e.nombre;
END //

-- =====================================================================
-- 3. sp_registrar_salida  (CU-13) - PROCEDIMIENTO TRANSACCIONAL
--    Un equipo por llamada. Las fotos se insertan después en la tabla
--    foto usando el id de lista devuelto en p_id_lista.
--    Cambia el equipo a Alquilado, registra al responsable y pasa la
--    reserva a En curso. O se guarda todo, o no se guarda nada.
-- =====================================================================
CREATE PROCEDURE sp_registrar_salida(
    IN p_id_reserva INT,
    IN p_id_equipo INT,
    IN p_id_usuario INT,
    IN p_condicion VARCHAR(20),
    IN p_accesorios TEXT,
    IN p_observaciones TEXT,
    OUT p_id_lista INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado_reserva VARCHAR(20) DEFAULT NULL;
    DECLARE v_estado_equipo VARCHAR(20) DEFAULT NULL;
    DECLARE v_en_reserva INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_lista = NULL;
        SET p_mensaje = 'ERROR: no se registro ningun cambio';
    END;

    SET p_id_lista = NULL;
    START TRANSACTION;

    SELECT er.nombre INTO v_estado_reserva
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_estado_reserva IS NULL OR v_estado_reserva NOT IN ('Confirmada', 'En curso') THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva no existe o no esta Confirmada / En curso';
        LEAVE proc;
    END IF;

    SELECT COUNT(*) INTO v_en_reserva
    FROM detalle_reserva
    WHERE id_reserva = p_id_reserva AND id_equipo = p_id_equipo;

    IF v_en_reserva = 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el equipo no pertenece a esta reserva';
        LEAVE proc;
    END IF;

    SELECT ee.nombre INTO v_estado_equipo
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo = p_id_equipo
    FOR UPDATE;

    IF v_estado_equipo IS NULL OR v_estado_equipo <> 'Disponible' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el equipo no esta Disponible (estado: ',
                               IFNULL(v_estado_equipo, 'inexistente'), ')');
        LEAVE proc;
    END IF;

    INSERT INTO lista_verificacion
        (id_reserva, id_equipo, id_usuario, tipo, condicion, accesorios, observaciones)
    VALUES
        (p_id_reserva, p_id_equipo, p_id_usuario, 'Salida', p_condicion, p_accesorios, p_observaciones);
    SET p_id_lista = LAST_INSERT_ID();

    UPDATE equipo
    SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Alquilado')
    WHERE id_equipo = p_id_equipo;

    UPDATE reserva
    SET id_estado_reserva = (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'En curso')
    WHERE id_reserva = p_id_reserva;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Salida de equipo', 'Salida y devolucion',
            CONCAT('Reserva ', p_id_reserva, ', equipo ', p_id_equipo));

    COMMIT;
    SET p_mensaje = 'OK: salida registrada';
END //

-- =====================================================================
-- 4. sp_registrar_devolucion  (CU-14) - PROCEDIMIENTO TRANSACCIONAL
--    Un equipo por llamada.
--    - Sin daño: el equipo pasa a Disponible.
--    - Con daño: pasa a Mantenimiento y se crea un mantenimiento correctivo.
--    - Retraso: se calcula contra la fecha fin de la reserva y se genera
--      el cargo (RN-08: un día de tarifa por cada día de retraso).
--    El cargo por daño lo registra Bodega/Administrador al liquidar (CU-15).
-- =====================================================================
CREATE PROCEDURE sp_registrar_devolucion(
    IN p_id_reserva INT,
    IN p_id_equipo INT,
    IN p_id_usuario INT,
    IN p_condicion VARCHAR(20),
    IN p_accesorios TEXT,
    IN p_observaciones TEXT,
    IN p_hay_dano TINYINT,
    IN p_hay_faltante TINYINT,
    IN p_descripcion TEXT,
    OUT p_id_lista INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado_reserva VARCHAR(20) DEFAULT NULL;
    DECLARE v_estado_equipo VARCHAR(20) DEFAULT NULL;
    DECLARE v_fecha_ini DATE;
    DECLARE v_fecha_fin DATE;
    DECLARE v_tarifa DECIMAL(10,2) DEFAULT 0;
    DECLARE v_retraso INT DEFAULT 0;
    DECLARE v_dias_uso INT DEFAULT 0;
    DECLARE v_id_inc INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_lista = NULL;
        SET p_mensaje = 'ERROR: no se registro ningun cambio';
    END;

    SET p_id_lista = NULL;
    START TRANSACTION;

    SELECT er.nombre, r.fecha_inicio, r.fecha_fin
      INTO v_estado_reserva, v_fecha_ini, v_fecha_fin
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_estado_reserva IS NULL OR v_estado_reserva <> 'En curso' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva no existe o no esta En curso';
        LEAVE proc;
    END IF;

    SELECT ee.nombre, e.tarifa_dia INTO v_estado_equipo, v_tarifa
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo = p_id_equipo
    FOR UPDATE;

    IF v_estado_equipo IS NULL OR v_estado_equipo <> 'Alquilado' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el equipo no esta Alquilado';
        LEAVE proc;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM lista_verificacion
                   WHERE id_reserva = p_id_reserva AND id_equipo = p_id_equipo AND tipo = 'Salida') THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el equipo no tiene registro de salida en esta reserva';
        LEAVE proc;
    END IF;

    INSERT INTO lista_verificacion
        (id_reserva, id_equipo, id_usuario, tipo, condicion, accesorios, observaciones)
    VALUES
        (p_id_reserva, p_id_equipo, p_id_usuario, 'Devolucion', p_condicion, p_accesorios, p_observaciones);
    SET p_id_lista = LAST_INSERT_ID();

    -- Retraso
    SET v_retraso = GREATEST(DATEDIFF(CURDATE(), v_fecha_fin), 0);
    IF v_retraso > 0 THEN
        INSERT INTO incidente (id_lista, id_equipo, tipo, descripcion, dias_retraso)
        VALUES (p_id_lista, p_id_equipo, 'Retraso',
                CONCAT('Devolucion tardia: ', v_retraso, ' dia(s)'), v_retraso);
        SET v_id_inc = LAST_INSERT_ID();
        INSERT INTO cargo (id_reserva, id_incidente, concepto, monto)
        VALUES (p_id_reserva, v_id_inc,
                CONCAT('Cargo por retraso (', v_retraso, ' dia(s))'), v_tarifa * v_retraso);
    END IF;

    -- Faltante
    IF p_hay_faltante = 1 THEN
        INSERT INTO incidente (id_lista, id_equipo, tipo, descripcion, dias_retraso)
        VALUES (p_id_lista, p_id_equipo, 'Faltante', p_descripcion, 0);
    END IF;

    -- Uso acumulado (para mantenimiento preventivo por días de uso)
    SET v_dias_uso = DATEDIFF(v_fecha_fin, v_fecha_ini) + 1;
    UPDATE equipo SET dias_uso_acumulados = dias_uso_acumulados + v_dias_uso
    WHERE id_equipo = p_id_equipo;

    -- Daño o estado final
    IF p_hay_dano = 1 THEN
        INSERT INTO incidente (id_lista, id_equipo, tipo, descripcion, dias_retraso)
        VALUES (p_id_lista, p_id_equipo, 'Dano', p_descripcion, 0);

        UPDATE equipo
        SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Mantenimiento')
        WHERE id_equipo = p_id_equipo;

        INSERT INTO mantenimiento (id_equipo, tipo, fecha_inicio, falla, estado)
        VALUES (p_id_equipo, 'Correctivo', CURDATE(), p_descripcion, 'En proceso');
    ELSE
        UPDATE equipo
        SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Disponible')
        WHERE id_equipo = p_id_equipo;
    END IF;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Devolucion de equipo', 'Salida y devolucion',
            CONCAT('Reserva ', p_id_reserva, ', equipo ', p_id_equipo));

    COMMIT;
    SET p_mensaje = 'OK: devolucion registrada';
END //

-- =====================================================================
-- 5. sp_liquidar_reserva  (CU-15) - PROCEDIMIENTO TRANSACCIONAL
--    Requiere que TODOS los equipos de la reserva ya estén devueltos.
--    saldo = depósito - cargos
--      saldo >= 0: se devuelve al cliente
--      saldo <  0: el cliente debe pagar la diferencia (queda en su saldo)
--    Los cargos por daño deben estar registrados en la tabla cargo antes
--    de llamar a este procedimiento.
-- =====================================================================
CREATE PROCEDURE sp_liquidar_reserva(
    IN p_id_reserva INT,
    IN p_id_usuario INT,
    OUT p_saldo DECIMAL(10,2),
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado_reserva VARCHAR(20) DEFAULT NULL;
    DECLARE v_id_cliente INT;
    DECLARE v_deposito DECIMAL(10,2) DEFAULT 0;
    DECLARE v_cargos DECIMAL(10,2) DEFAULT 0;
    DECLARE v_pendientes INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_saldo = NULL;
        SET p_mensaje = 'ERROR: no se registro ningun cambio';
    END;

    SET p_saldo = NULL;
    START TRANSACTION;

    SELECT er.nombre, r.id_cliente, r.deposito_garantia
      INTO v_estado_reserva, v_id_cliente, v_deposito
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_estado_reserva IS NULL OR v_estado_reserva <> 'En curso' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva no existe o no esta En curso';
        LEAVE proc;
    END IF;

    IF EXISTS (SELECT 1 FROM liquidacion WHERE id_reserva = p_id_reserva) THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva ya fue liquidada';
        LEAVE proc;
    END IF;

    SELECT COUNT(DISTINCT dr.id_equipo) INTO v_pendientes
    FROM detalle_reserva dr
    WHERE dr.id_reserva = p_id_reserva
      AND NOT EXISTS (SELECT 1 FROM lista_verificacion lv
                      WHERE lv.id_reserva = dr.id_reserva
                        AND lv.id_equipo = dr.id_equipo
                        AND lv.tipo = 'Devolucion');

    IF v_pendientes > 0 THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: faltan ', v_pendientes, ' equipo(s) por devolver');
        LEAVE proc;
    END IF;

    SELECT IFNULL(SUM(monto), 0) INTO v_cargos
    FROM cargo WHERE id_reserva = p_id_reserva;

    SET p_saldo = v_deposito - v_cargos;

    INSERT INTO liquidacion (id_reserva, id_usuario, total_cargos, deposito, saldo)
    VALUES (p_id_reserva, p_id_usuario, v_cargos, v_deposito, p_saldo);

    IF p_saldo < 0 THEN
        UPDATE cliente SET saldo = saldo + ABS(p_saldo) WHERE id_cliente = v_id_cliente;
    END IF;

    UPDATE reserva
    SET id_estado_reserva = (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Finalizada')
    WHERE id_reserva = p_id_reserva;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Liquidacion de reserva', 'Depositos y cargos',
            CONCAT('Reserva ', p_id_reserva, ', saldo ', p_saldo));

    COMMIT;
    SET p_mensaje = 'OK: reserva liquidada y finalizada';
END //

-- =====================================================================
-- SEGURIDAD Y USUARIOS
-- =====================================================================

CREATE PROCEDURE sp_usuario_obtener_login(IN p_correo VARCHAR(100))
BEGIN
    SELECT u.id_usuario, u.id_rol, r.nombre AS rol, u.nombre, u.correo,
           u.contrasena_hash, u.activo, u.intentos_fallidos
    FROM usuario u
    JOIN rol r ON r.id_rol = u.id_rol
    WHERE LOWER(u.correo) = LOWER(p_correo)
    LIMIT 1;
END //

CREATE PROCEDURE sp_usuario_consultar_correo(IN p_correo VARCHAR(100))
BEGIN
    SELECT id_usuario FROM usuario
    WHERE LOWER(correo) = LOWER(p_correo)
    LIMIT 1;
END //

CREATE PROCEDURE sp_usuario_registrar(
    IN p_rol INT, IN p_nombre VARCHAR(100),
    IN p_correo VARCHAR(100), IN p_hash VARCHAR(255))
BEGIN
    INSERT INTO usuario (id_rol, nombre, correo, contrasena_hash, activo)
    VALUES (p_rol, p_nombre, p_correo, p_hash, 1);
END //

CREATE PROCEDURE sp_usuario_listar()
BEGIN
    SELECT u.id_usuario, u.id_rol, r.nombre AS rol, u.nombre, u.correo,
           u.activo, u.ultimo_acceso
    FROM usuario u
    JOIN rol r ON r.id_rol = u.id_rol
    ORDER BY u.id_usuario ASC;
END //

CREATE PROCEDURE sp_usuario_obtener_por_id(IN p_id INT)
BEGIN
    SELECT u.id_usuario, u.id_rol, r.nombre AS rol, u.nombre, u.correo,
           u.activo, u.ultimo_acceso
    FROM usuario u
    JOIN rol r ON r.id_rol = u.id_rol
    WHERE u.id_usuario = p_id
    LIMIT 1;
END //

-- También desbloquea la cuenta (intentos_fallidos = 0): así el Administrador
-- desbloquea a un usuario cambiándole la contraseña (PATCH user/password/{id}).
CREATE PROCEDURE sp_usuario_actualizar_clave(IN p_id INT, IN p_hash VARCHAR(255))
BEGIN
    UPDATE usuario
    SET contrasena_hash = p_hash, intentos_fallidos = 0
    WHERE id_usuario = p_id;
END //

CREATE PROCEDURE sp_usuario_actualizar(
    IN p_id INT, IN p_rol INT, IN p_nombre VARCHAR(100),
    IN p_correo VARCHAR(100), IN p_activo TINYINT)
BEGIN
    UPDATE usuario
    SET id_rol = p_rol, nombre = p_nombre, correo = p_correo, activo = p_activo
    WHERE id_usuario = p_id;
END //

CREATE PROCEDURE sp_usuario_desactivar(IN p_id INT)
BEGIN
    UPDATE usuario SET activo = 0 WHERE id_usuario = p_id;
END //

-- RN-15: suma un intento fallido (la cuenta se bloquea al llegar a 5)
CREATE PROCEDURE sp_usuario_intento_fallido(IN p_id INT)
BEGIN
    UPDATE usuario
    SET intentos_fallidos = intentos_fallidos + 1
    WHERE id_usuario = p_id;
END //

-- Login correcto: reinicia los intentos y guarda el último acceso
CREATE PROCEDURE sp_usuario_registrar_acceso(IN p_id INT)
BEGIN
    UPDATE usuario
    SET intentos_fallidos = 0, ultimo_acceso = NOW()
    WHERE id_usuario = p_id;
END //

-- =====================================================================
-- EQUIPOS Y KITS (CU-03)
-- =====================================================================

CREATE PROCEDURE sp_equipo_listar()
BEGIN
    SELECT e.id_equipo, e.codigo, e.numero_serie, e.nombre,
           e.id_categoria, c.nombre AS categoria,
           e.id_estado_equipo, ee.nombre AS estado,
           e.costo_adquisicion, e.tarifa_dia, e.fecha_adquisicion, e.dias_uso_acumulados
    FROM equipo e
    JOIN categoria c ON c.id_categoria = e.id_categoria
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    ORDER BY e.id_equipo;
END //

CREATE PROCEDURE sp_equipo_obtener_por_id(IN p_id INT)
BEGIN
    SELECT e.id_equipo, e.codigo, e.numero_serie, e.nombre,
           e.id_categoria, c.nombre AS categoria,
           e.id_estado_equipo, ee.nombre AS estado,
           e.costo_adquisicion, e.tarifa_dia, e.fecha_adquisicion, e.dias_uso_acumulados
    FROM equipo e
    JOIN categoria c ON c.id_categoria = e.id_categoria
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo = p_id;
END //

-- A1: código o serie ya usados por OTRO equipo (p_excluir NULL al crear)
CREATE PROCEDURE sp_equipo_duplicado(IN p_codigo VARCHAR(20), IN p_serie VARCHAR(50), IN p_excluir INT)
BEGIN
    SELECT id_equipo, codigo, numero_serie
    FROM equipo
    WHERE (codigo = p_codigo OR numero_serie = p_serie)
      AND (p_excluir IS NULL OR id_equipo <> p_excluir)
    LIMIT 1;
END //

CREATE PROCEDURE sp_equipo_estado_nombre(IN p_id INT)
BEGIN
    SELECT nombre FROM estado_equipo WHERE id_estado_equipo = p_id;
END //

-- A2 y RN-03: reservas Confirmadas o En curso que impiden la baja
CREATE PROCEDURE sp_equipo_reservas_activas(IN p_id INT)
BEGIN
    SELECT COUNT(DISTINCT r.id_reserva) AS total
    FROM detalle_reserva dr
    JOIN reserva r ON r.id_reserva = dr.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE dr.id_equipo = p_id AND er.nombre IN ('Confirmada', 'En curso');
END //

-- A3: kits donde ya está el equipo
CREATE PROCEDURE sp_equipo_kits(IN p_id INT)
BEGIN
    SELECT k.id_kit, k.codigo, k.nombre
    FROM detalle_kit dk
    JOIN kit k ON k.id_kit = dk.id_kit
    WHERE dk.id_equipo = p_id AND k.activo = 1;
END //

-- RN-07: mantenimientos sin terminar (el equipo no vuelve a Disponible hasta finalizarlos)
CREATE PROCEDURE sp_equipo_mantenimiento_activo(IN p_id INT)
BEGIN
    SELECT COUNT(*) AS total
    FROM mantenimiento
    WHERE id_equipo = p_id AND estado = 'En proceso';
END //

CREATE PROCEDURE sp_equipo_registrar(
    IN p_codigo VARCHAR(20), IN p_serie VARCHAR(50), IN p_nombre VARCHAR(100),
    IN p_cat INT, IN p_estado INT, IN p_costo DECIMAL(10,2),
    IN p_tarifa DECIMAL(10,2), IN p_fecha DATE)
BEGIN
    INSERT INTO equipo (codigo, numero_serie, nombre, id_categoria, id_estado_equipo,
                        costo_adquisicion, tarifa_dia, fecha_adquisicion)
    VALUES (p_codigo, p_serie, p_nombre, p_cat, p_estado, p_costo, p_tarifa, p_fecha);
    SELECT LAST_INSERT_ID() AS id_equipo;
END //

CREATE PROCEDURE sp_equipo_actualizar(
    IN p_id INT, IN p_codigo VARCHAR(20), IN p_serie VARCHAR(50), IN p_nombre VARCHAR(100),
    IN p_cat INT, IN p_estado INT, IN p_costo DECIMAL(10,2),
    IN p_tarifa DECIMAL(10,2), IN p_fecha DATE)
BEGIN
    UPDATE equipo
    SET codigo = p_codigo, numero_serie = p_serie, nombre = p_nombre,
        id_categoria = p_cat, id_estado_equipo = p_estado,
        costo_adquisicion = p_costo, tarifa_dia = p_tarifa, fecha_adquisicion = p_fecha
    WHERE id_equipo = p_id;
END //

CREATE PROCEDURE sp_equipo_baja(IN p_id INT)
BEGIN
    UPDATE equipo
    SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Baja')
    WHERE id_equipo = p_id;
END //

CREATE PROCEDURE sp_kit_listar()
BEGIN
    SELECT k.id_kit, k.codigo, k.nombre, k.tarifa_dia, k.activo,
           (SELECT COUNT(*) FROM detalle_kit d WHERE d.id_kit = k.id_kit) AS total_equipos
    FROM kit k
    ORDER BY k.id_kit;
END //

CREATE PROCEDURE sp_kit_obtener_por_id(IN p_id INT)
BEGIN
    SELECT k.id_kit, k.codigo, k.nombre, k.tarifa_dia, k.activo,
           (SELECT COUNT(*) FROM detalle_kit d WHERE d.id_kit = k.id_kit) AS total_equipos
    FROM kit k
    WHERE k.id_kit = p_id;
END //

CREATE PROCEDURE sp_kit_equipos(IN p_id INT)
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, ee.nombre AS estado, e.tarifa_dia
    FROM detalle_kit dk
    JOIN equipo e ON e.id_equipo = dk.id_equipo
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE dk.id_kit = p_id
    ORDER BY e.id_equipo;
END //

-- Código usado por OTRO kit (p_excluir NULL al crear)
CREATE PROCEDURE sp_kit_duplicado(IN p_codigo VARCHAR(20), IN p_excluir INT)
BEGIN
    SELECT id_kit FROM kit
    WHERE codigo = p_codigo AND (p_excluir IS NULL OR id_kit <> p_excluir)
    LIMIT 1;
END //

-- Reservas Confirmadas o En curso que incluyen el kit
CREATE PROCEDURE sp_kit_reservas_activas(IN p_id INT)
BEGIN
    SELECT COUNT(DISTINCT r.id_reserva) AS total
    FROM detalle_reserva dr
    JOIN reserva r ON r.id_reserva = dr.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE dr.id_kit = p_id AND er.nombre IN ('Confirmada', 'En curso');
END //

CREATE PROCEDURE sp_kit_equipo_en_kit(IN p_kit INT, IN p_equipo INT)
BEGIN
    SELECT COUNT(*) AS total FROM detalle_kit
    WHERE id_kit = p_kit AND id_equipo = p_equipo;
END //

CREATE PROCEDURE sp_kit_registrar(
    IN p_codigo VARCHAR(20), IN p_nombre VARCHAR(100), IN p_tarifa DECIMAL(10,2))
BEGIN
    INSERT INTO kit (codigo, nombre, tarifa_dia, activo)
    VALUES (p_codigo, p_nombre, p_tarifa, 1);
    SELECT LAST_INSERT_ID() AS id_kit;
END //

CREATE PROCEDURE sp_kit_actualizar(
    IN p_id INT, IN p_codigo VARCHAR(20), IN p_nombre VARCHAR(100),
    IN p_tarifa DECIMAL(10,2), IN p_activo TINYINT)
BEGIN
    UPDATE kit
    SET codigo = p_codigo, nombre = p_nombre, tarifa_dia = p_tarifa, activo = p_activo
    WHERE id_kit = p_id;
END //

CREATE PROCEDURE sp_kit_baja(IN p_id INT)
BEGIN
    UPDATE kit SET activo = 0 WHERE id_kit = p_id;
END //

CREATE PROCEDURE sp_kit_agregar_equipo(IN p_kit INT, IN p_equipo INT)
BEGIN
    INSERT INTO detalle_kit (id_kit, id_equipo) VALUES (p_kit, p_equipo);
END //

CREATE PROCEDURE sp_kit_quitar_equipo(IN p_kit INT, IN p_equipo INT)
BEGIN
    DELETE FROM detalle_kit WHERE id_kit = p_kit AND id_equipo = p_equipo;
END //

-- =====================================================================
-- CLIENTES (CU-04)
-- =====================================================================

CREATE PROCEDURE sp_cliente_listar()
BEGIN
    SELECT id_cliente, nombre, tipo, identificacion, telefono, correo, direccion, calificacion, saldo
    FROM cliente
    ORDER BY id_cliente;
END //

-- LOCATE trata % y _ como texto normal (no como comodines)
CREATE PROCEDURE sp_cliente_buscar(IN p_texto VARCHAR(100))
BEGIN
    SELECT id_cliente, nombre, tipo, identificacion, telefono, correo, direccion, calificacion, saldo
    FROM cliente
    WHERE LOCATE(p_texto, nombre) > 0 OR LOCATE(p_texto, identificacion) > 0
    ORDER BY nombre;
END //

CREATE PROCEDURE sp_cliente_obtener_por_id(IN p_id INT)
BEGIN
    SELECT id_cliente, nombre, tipo, identificacion, telefono, correo, direccion, calificacion, saldo
    FROM cliente
    WHERE id_cliente = p_id;
END //

-- A1: con identificación se compara esta; sin ella, correo o teléfono
CREATE PROCEDURE sp_cliente_duplicado(
    IN p_identificacion VARCHAR(30), IN p_correo VARCHAR(100),
    IN p_telefono VARCHAR(20), IN p_excluir INT)
BEGIN
    SELECT id_cliente, nombre
    FROM cliente
    WHERE (p_excluir IS NULL OR id_cliente <> p_excluir)
      AND ( (p_identificacion IS NOT NULL AND identificacion = p_identificacion)
         OR (p_identificacion IS NULL AND (correo = p_correo OR telefono = p_telefono)) )
    LIMIT 1;
END //

CREATE PROCEDURE sp_cliente_historial(IN p_id INT)
BEGIN
    SELECT r.id_reserva, er.nombre AS estado, r.fecha_inicio, r.fecha_fin,
           r.total, r.anticipo, r.deposito_garantia
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_cliente = p_id
    ORDER BY r.fecha_inicio DESC;
END //

-- El saldo no se recibe: nace en 0 y lo actualiza la liquidación
CREATE PROCEDURE sp_cliente_registrar(
    IN p_nombre VARCHAR(100), IN p_tipo VARCHAR(15), IN p_identificacion VARCHAR(30),
    IN p_telefono VARCHAR(20), IN p_correo VARCHAR(100), IN p_direccion VARCHAR(200),
    IN p_calificacion TINYINT)
BEGIN
    INSERT INTO cliente (nombre, tipo, identificacion, telefono, correo, direccion, calificacion)
    VALUES (p_nombre, p_tipo, p_identificacion, p_telefono, p_correo, p_direccion, p_calificacion);
    SELECT LAST_INSERT_ID() AS id_cliente;
END //

CREATE PROCEDURE sp_cliente_actualizar(
    IN p_id INT, IN p_nombre VARCHAR(100), IN p_tipo VARCHAR(15), IN p_identificacion VARCHAR(30),
    IN p_telefono VARCHAR(20), IN p_correo VARCHAR(100), IN p_direccion VARCHAR(200),
    IN p_calificacion TINYINT)
BEGIN
    UPDATE cliente
    SET nombre = p_nombre, tipo = p_tipo, identificacion = p_identificacion,
        telefono = p_telefono, correo = p_correo, direccion = p_direccion,
        calificacion = p_calificacion
    WHERE id_cliente = p_id;
END //

-- =====================================================================
-- CATALOGO POR API (CU-22) E IDENTIFICACION POR CODIGO (CU-23)
-- =====================================================================

CREATE PROCEDURE sp_equipo_obtener_por_codigo(IN p_codigo VARCHAR(20))
BEGIN
    SELECT e.id_equipo, e.codigo, e.numero_serie, e.nombre,
           c.nombre AS categoria, ee.nombre AS estado
    FROM equipo e
    JOIN categoria c ON c.id_categoria = e.id_categoria
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.codigo = p_codigo;
END //

-- ---------- CU-22: solo lectura, sin costo ni número de serie ----------
CREATE PROCEDURE sp_catalogo_equipos()
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, c.nombre AS categoria,
           ee.nombre AS estado, e.tarifa_dia
    FROM equipo e
    JOIN categoria c ON c.id_categoria = e.id_categoria
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE ee.nombre <> 'Baja'
    ORDER BY c.nombre, e.nombre;
END //

CREATE PROCEDURE sp_catalogo_equipo(IN p_id INT)
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, c.nombre AS categoria,
           ee.nombre AS estado, e.tarifa_dia
    FROM equipo e
    JOIN categoria c ON c.id_categoria = e.id_categoria
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE ee.nombre <> 'Baja'
      AND e.id_equipo = p_id;
END //

CREATE PROCEDURE sp_catalogo_kits()
BEGIN
    SELECT k.id_kit, k.codigo, k.nombre, k.tarifa_dia
    FROM kit k
    WHERE k.activo = 1
      AND EXISTS (SELECT 1 FROM detalle_kit d WHERE d.id_kit = k.id_kit)
    ORDER BY k.nombre;
END //

CREATE PROCEDURE sp_catalogo_kit(IN p_id INT)
BEGIN
    SELECT k.id_kit, k.codigo, k.nombre, k.tarifa_dia
    FROM kit k
    WHERE k.id_kit = p_id AND k.activo = 1
      AND EXISTS (SELECT 1 FROM detalle_kit d WHERE d.id_kit = k.id_kit);
END //

CREATE PROCEDURE sp_catalogo_kit_equipos(IN p_id INT)
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, ee.nombre AS estado
    FROM detalle_kit d
    JOIN equipo e ON e.id_equipo = d.id_equipo
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE d.id_kit = p_id
    ORDER BY e.id_equipo;
END //
-- =====================================================================
-- PERSONAL TECNICO (CU-18, CU-19, CU-20)
-- =====================================================================

-- p_id_usuario NULL = todos; con valor = solo el tecnico de esa cuenta
CREATE PROCEDURE sp_tecnico_listar(IN p_id_usuario INT)
BEGIN
    SELECT t.id_tecnico, t.id_usuario, t.id_especialidad, e.nombre AS especialidad,
           t.nombre, t.telefono, t.tarifa_dia, t.activo
    FROM tecnico t
    JOIN especialidad e ON e.id_especialidad = t.id_especialidad
    WHERE p_id_usuario IS NULL OR t.id_usuario = p_id_usuario
    ORDER BY t.id_tecnico;
END //

CREATE PROCEDURE sp_tecnico_obtener_por_id(IN p_id INT)
BEGIN
    SELECT t.id_tecnico, t.id_usuario, t.id_especialidad, e.nombre AS especialidad,
           t.nombre, t.telefono, t.tarifa_dia, t.activo
    FROM tecnico t
    JOIN especialidad e ON e.id_especialidad = t.id_especialidad
    WHERE t.id_tecnico = p_id;
END //

CREATE PROCEDURE sp_tecnico_especialidades()
BEGIN
    SELECT id_especialidad, nombre FROM especialidad ORDER BY id_especialidad;
END //

CREATE PROCEDURE sp_tecnico_especialidad_existe(IN p_id INT)
BEGIN
    SELECT COUNT(*) AS total FROM especialidad WHERE id_especialidad = p_id;
END //

-- Datos de la cuenta que se quiere enlazar y si ya la usa OTRO tecnico
CREATE PROCEDURE sp_tecnico_usuario_validar(IN p_id_usuario INT, IN p_excluir INT)
BEGIN
    SELECT r.nombre AS rol, u.activo,
           (SELECT COUNT(*) FROM tecnico t
             WHERE t.id_usuario = u.id_usuario
               AND (p_excluir IS NULL OR t.id_tecnico <> p_excluir)) AS enlazado
    FROM usuario u
    JOIN rol r ON r.id_rol = u.id_rol
    WHERE u.id_usuario = p_id_usuario;
END //

-- A1: asignaciones vigentes o futuras (las rechazadas no cuentan)
CREATE PROCEDURE sp_tecnico_asignaciones_futuras(IN p_id INT)
BEGIN
    SELECT COUNT(*) AS total
    FROM asignacion_tecnico
    WHERE id_tecnico = p_id
      AND estado IN ('Pendiente', 'Confirmada')
      AND fecha_fin >= CURDATE();
END //

CREATE PROCEDURE sp_tecnico_registrar(
    IN p_usuario INT, IN p_especialidad INT, IN p_nombre VARCHAR(100),
    IN p_telefono VARCHAR(20), IN p_tarifa DECIMAL(10,2))
BEGIN
    INSERT INTO tecnico (id_usuario, id_especialidad, nombre, telefono, tarifa_dia)
    VALUES (p_usuario, p_especialidad, p_nombre, p_telefono, p_tarifa);
    SELECT LAST_INSERT_ID() AS id_tecnico;
END //

CREATE PROCEDURE sp_tecnico_actualizar(
    IN p_id INT, IN p_usuario INT, IN p_especialidad INT, IN p_nombre VARCHAR(100),
    IN p_telefono VARCHAR(20), IN p_tarifa DECIMAL(10,2), IN p_activo TINYINT)
BEGIN
    UPDATE tecnico
    SET id_usuario = p_usuario, id_especialidad = p_especialidad, nombre = p_nombre,
        telefono = p_telefono, tarifa_dia = p_tarifa, activo = p_activo
    WHERE id_tecnico = p_id;
END //

CREATE PROCEDURE sp_tecnico_baja(IN p_id INT)
BEGIN
    UPDATE tecnico SET activo = 0 WHERE id_tecnico = p_id;
END //

CREATE PROCEDURE sp_asignacion_eventos()
BEGIN
    SELECT e.id_evento, e.id_reserva, e.nombre, e.tipo, e.lugar,
           e.fecha_inicio, e.fecha_fin, er.nombre AS estado_reserva
    FROM evento e
    JOIN reserva r ON r.id_reserva = e.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    ORDER BY e.id_evento;
END //

CREATE PROCEDURE sp_asignacion_evento_obtener(IN p_id INT)
BEGIN
    SELECT id_evento, nombre, fecha_inicio, fecha_fin FROM evento WHERE id_evento = p_id;
END //

-- RN-14: tecnicos activos sin otra asignacion que se cruce con el evento
CREATE PROCEDURE sp_asignacion_disponibles(IN p_evento INT, IN p_especialidad INT)
BEGIN
    SELECT t.id_tecnico, t.nombre, es.nombre AS especialidad, t.tarifa_dia,
           CASE
               WHEN e.fecha_fin >= e.fecha_inicio
                AND t.tarifa_dia * (DATEDIFF(e.fecha_fin, e.fecha_inicio) + 1) <= 99999999.99
               THEN t.tarifa_dia * (DATEDIFF(e.fecha_fin, e.fecha_inicio) + 1)
               ELSE NULL
           END AS pago_estimado
    FROM evento e
    JOIN tecnico t ON t.activo = 1
    JOIN especialidad es ON es.id_especialidad = t.id_especialidad
    WHERE e.id_evento = p_evento
      AND (p_especialidad IS NULL OR t.id_especialidad = p_especialidad)
      AND NOT EXISTS (SELECT 1 FROM asignacion_tecnico a
                      WHERE a.id_tecnico = t.id_tecnico
                        AND a.estado IN ('Pendiente', 'Confirmada')
                        AND a.fecha_inicio <= e.fecha_fin
                        AND a.fecha_fin >= e.fecha_inicio)
    ORDER BY t.id_tecnico;
END //

-- p_id NULL = todas
CREATE PROCEDURE sp_asignacion_listar(IN p_id INT)
BEGIN
    SELECT a.id_asignacion, a.id_evento, e.nombre AS evento, a.id_tecnico, t.nombre AS tecnico,
           a.fecha_inicio, a.fecha_fin, a.estado, a.pago_calculado
    FROM asignacion_tecnico a
    JOIN evento e ON e.id_evento = a.id_evento
    JOIN tecnico t ON t.id_tecnico = a.id_tecnico
    WHERE p_id IS NULL OR a.id_asignacion = p_id
    ORDER BY a.id_asignacion;
END //

-- Transaccional. p_id NULL = nueva asignacion; con valor = reasignar o revisar fechas (A4).
-- Devuelve una fila: ok, id_asignacion, mensaje.
CREATE PROCEDURE sp_asignacion_guardar(
    IN p_id INT, IN p_evento INT, IN p_tecnico INT, IN p_usuario INT)
proc: BEGIN
    DECLARE v_evento INT DEFAULT p_evento;
    DECLARE v_tec_ant INT DEFAULT NULL;
    DECLARE v_ini_ant DATE DEFAULT NULL;
    DECLARE v_fin_ant DATE DEFAULT NULL;
    DECLARE v_estado VARCHAR(15) DEFAULT 'Pendiente';
    DECLARE v_ini DATE DEFAULT NULL;
    DECLARE v_fin DATE DEFAULT NULL;
    DECLARE v_reserva VARCHAR(20) DEFAULT NULL;
    DECLARE v_activo INT DEFAULT NULL;
    DECLARE v_tarifa DECIMAL(10,2) DEFAULT 0;
    DECLARE v_cruces INT DEFAULT 0;
    DECLARE v_pago DECIMAL(10,2) DEFAULT 0;
    DECLARE v_pago_tmp DECIMAL(20,2) DEFAULT 0;
    DECLARE v_dias INT DEFAULT 0;
    DECLARE v_id INT DEFAULT p_id;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_id IS NOT NULL THEN
        SELECT id_evento, id_tecnico, fecha_inicio, fecha_fin, estado
        INTO v_evento, v_tec_ant, v_ini_ant, v_fin_ant, v_estado
        FROM asignacion_tecnico WHERE id_asignacion = p_id FOR UPDATE;
        IF v_tec_ant IS NULL THEN
            ROLLBACK;
            SELECT 0 AS ok, NULL AS id_asignacion, 'No existe una asignación con ese ID.' AS mensaje;
            LEAVE proc;
        END IF;
    END IF;

    -- Bloquea al tecnico para que dos usuarios no lo asignen a la vez
    SELECT activo, tarifa_dia INTO v_activo, v_tarifa
    FROM tecnico WHERE id_tecnico = p_tecnico FOR UPDATE;

    IF v_activo IS NULL THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion, 'No existe un técnico con ese ID.' AS mensaje;
        LEAVE proc;
    END IF;

    IF v_activo = 0 THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion, 'El técnico está inactivo.' AS mensaje;
        LEAVE proc;
    END IF;

    SELECT e.fecha_inicio, e.fecha_fin, er.nombre INTO v_ini, v_fin, v_reserva
    FROM evento e
    JOIN reserva r ON r.id_reserva = e.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE e.id_evento = v_evento;

    IF v_ini IS NULL OR v_fin IS NULL THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion,
               'No existe un evento válido con ese ID.' AS mensaje;
        LEAVE proc;
    END IF;

    IF v_fin < v_ini THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion,
               'Las fechas del evento no son válidas.' AS mensaje;
        LEAVE proc;
    END IF;

    IF v_reserva IN ('Cancelada', 'Finalizada') OR v_fin < CURDATE() THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion,
               'No se puede asignar: el evento ya terminó o su reserva está cerrada.' AS mensaje;
        LEAVE proc;
    END IF;

    SELECT COUNT(*) INTO v_cruces
    FROM asignacion_tecnico
    WHERE id_tecnico = p_tecnico
      AND estado IN ('Pendiente', 'Confirmada')
      AND (p_id IS NULL OR id_asignacion <> p_id)
      AND fecha_inicio <= v_fin
      AND fecha_fin >= v_ini;

    IF v_cruces > 0 THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion,
               'Conflicto de fechas: el técnico ya tiene una asignación en esas fechas.' AS mensaje;
        LEAVE proc;
    END IF;

    -- RN-13: tarifa por dia de evento
    SET v_dias = DATEDIFF(v_fin, v_ini) + 1;

    IF v_dias <= 0 THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion,
               'No se puede calcular el pago con las fechas del evento.' AS mensaje;
        LEAVE proc;
    END IF;

    -- Calcular primero en una variable de mayor capacidad
    SET v_pago_tmp = v_tarifa * v_dias;

    -- DECIMAL(10,2): máximo permitido 99,999,999.99
    IF v_pago_tmp > 99999999.99 THEN
        ROLLBACK;
        SELECT 0 AS ok, NULL AS id_asignacion,
               'El pago calculado supera el límite monetario permitido.' AS mensaje;
        LEAVE proc;
    END IF;

    SET v_pago = v_pago_tmp;

    IF p_id IS NULL THEN
        INSERT INTO asignacion_tecnico
            (id_evento, id_tecnico, fecha_inicio, fecha_fin, estado, pago_calculado)
        VALUES (v_evento, p_tecnico, v_ini, v_fin, 'Pendiente', v_pago);
        SET v_id = LAST_INSERT_ID();
    ELSE
        -- Si cambia el tecnico o las fechas, debe confirmarse de nuevo
        IF p_tecnico <> v_tec_ant OR v_ini <> v_ini_ant OR v_fin <> v_fin_ant THEN
            SET v_estado = 'Pendiente';
        END IF;
        UPDATE asignacion_tecnico
        SET id_tecnico = p_tecnico, fecha_inicio = v_ini, fecha_fin = v_fin,
            estado = v_estado, pago_calculado = v_pago
        WHERE id_asignacion = p_id;
    END IF;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_usuario, IF(p_id IS NULL, 'Asignacion de tecnico', 'Cambio de asignacion'),
            'Personal tecnico', CONCAT('Asignacion ', v_id, ', tecnico ', p_tecnico));

    COMMIT;
    SELECT 1 AS ok, v_id AS id_asignacion, 'OK' AS mensaje;
END //

CREATE PROCEDURE sp_asignacion_mi_tecnico(IN p_usuario INT)
BEGIN
    SELECT id_tecnico, nombre FROM tecnico WHERE id_usuario = p_usuario;
END //

CREATE PROCEDURE sp_asignacion_mis_listar(IN p_tecnico INT)
BEGIN
    SELECT a.id_asignacion, e.nombre AS evento, e.tipo, e.lugar,
           a.fecha_inicio, a.fecha_fin, a.estado, a.pago_calculado
    FROM asignacion_tecnico a
    JOIN evento e ON e.id_evento = a.id_evento
    WHERE a.id_tecnico = p_tecnico
    ORDER BY a.fecha_inicio, a.id_asignacion;
END //

-- Confirmar o rechazar una asignacion propia. Devuelve: codigo, mensaje.
CREATE PROCEDURE sp_asignacion_responder(
    IN p_id INT, IN p_tecnico INT, IN p_usuario INT, IN p_estado VARCHAR(15))
proc: BEGIN
    DECLARE v_tecnico INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(15) DEFAULT NULL;
    DECLARE v_fin DATE DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_tecnico, estado, fecha_fin INTO v_tecnico, v_estado, v_fin
    FROM asignacion_tecnico WHERE id_asignacion = p_id FOR UPDATE;

    IF v_tecnico IS NULL OR v_tecnico <> p_tecnico THEN
        ROLLBACK;
        SELECT 403 AS codigo, 'Solo puede responder sus propias asignaciones.' AS mensaje;
        LEAVE proc;
    END IF;

    IF v_estado <> 'Pendiente' THEN
        ROLLBACK;
        SELECT 400 AS codigo, CONCAT('La asignación ya fue respondida (', v_estado, ').') AS mensaje;
        LEAVE proc;
    END IF;

    IF v_fin < CURDATE() THEN
        ROLLBACK;
        SELECT 400 AS codigo, 'El evento ya terminó.' AS mensaje;
        LEAVE proc;
    END IF;

    UPDATE asignacion_tecnico SET estado = p_estado WHERE id_asignacion = p_id;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_usuario, CONCAT('Asignacion ', p_estado), 'Personal tecnico',
            CONCAT('Asignacion ', p_id));

    COMMIT;
    SELECT 200 AS codigo, 'OK' AS mensaje;
END //

-- =====================================================================
-- RESERVAS Y CONTRATOS (CU-09, CU-10, CU-11, CU-12)
-- =====================================================================

-- sp_reserva_confirmar, sp_reserva_cambiar_fechas y sp_reserva_cancelar
-- devuelven en p_codigo: OK, PREVIA, NO_EXISTE, ESTADO, EN_CURSO,
-- YA_CONFIRMADA, PENDIENTE, FECHAS, SIN_EQUIPOS, SIN_DISPONIBILIDAD,
-- ANTICIPO, POLITICA o ERROR_BD. El controlador los traduce a HTTP.

-- ======================  MODULO politica (CU-12)  ======================
CREATE PROCEDURE sp_politica_listar()
BEGIN
    SELECT id_politica, dias_min, dias_max, porcentaje_penalizacion
    FROM politica_cancelacion
    WHERE activa = 1
    ORDER BY dias_min DESC;
END //

CREATE PROCEDURE sp_politica_desactivar()
BEGIN
    UPDATE politica_cancelacion SET activa = 0 WHERE activa = 1;
END //

CREATE PROCEDURE sp_politica_insertar(
    IN p_dias_min INT,
    IN p_dias_max INT,
    IN p_porcentaje DECIMAL(5,2)
)
BEGIN
    INSERT INTO politica_cancelacion (dias_min, dias_max, porcentaje_penalizacion, activa)
    VALUES (p_dias_min, p_dias_max, p_porcentaje, 1);
END //

CREATE PROCEDURE sp_politica_bitacora(IN p_id_usuario INT, IN p_detalle TEXT)
BEGIN
    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Actualizar politica de cancelacion', 'Reservas y contratos', p_detalle);
END //

-- ======================  MODULO reserva · CU-09  =======================
CREATE PROCEDURE sp_reserva_listar()
BEGIN
    SELECT r.id_reserva, r.id_cliente, c.nombre AS cliente,
           r.id_estado_reserva, er.nombre AS estado,
           r.fecha_inicio, r.fecha_fin, r.total, r.anticipo, r.deposito_garantia,
           EXISTS (SELECT 1 FROM contrato ct WHERE ct.id_reserva = r.id_reserva) AS tiene_contrato
    FROM reserva r
    JOIN cliente c ON c.id_cliente = r.id_cliente
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    ORDER BY r.id_reserva DESC;
END //

CREATE PROCEDURE sp_reserva_obtener(IN p_id INT)
BEGIN
    SELECT r.id_reserva, r.id_cotizacion, r.id_cliente, c.nombre AS cliente,
           r.id_usuario, r.id_estado_reserva, er.nombre AS estado,
           r.fecha_inicio, r.fecha_fin, r.total, r.anticipo, r.deposito_garantia
    FROM reserva r
    JOIN cliente c ON c.id_cliente = r.id_cliente
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = p_id;
END //

CREATE PROCEDURE sp_reserva_detalle(IN p_id INT)
BEGIN
    SELECT dr.id_detalle_reserva, dr.id_equipo, e.codigo, e.nombre AS equipo,
           dr.id_kit, dr.tarifa_dia, dr.dias, dr.subtotal
    FROM detalle_reserva dr
    JOIN equipo e ON e.id_equipo = dr.id_equipo
    WHERE dr.id_reserva = p_id
    ORDER BY dr.id_detalle_reserva;
END //

CREATE PROCEDURE sp_reserva_pagos(IN p_id INT)
BEGIN
    SELECT id_pago, tipo, monto, forma_pago, fecha_hora
    FROM pago
    WHERE id_reserva = p_id
    ORDER BY id_pago;
END //

CREATE PROCEDURE sp_reserva_contrato(IN p_id INT)
BEGIN
    SELECT id_contrato, numero, version, fecha_emision
    FROM contrato
    WHERE id_reserva = p_id
    ORDER BY version DESC, id_contrato DESC
    LIMIT 1;
END //

DELIMITER ;

DELIMITER //

DROP PROCEDURE IF EXISTS sp_reserva_confirmar //

CREATE PROCEDURE sp_reserva_confirmar(
    IN p_id_reserva INT,
    IN p_id_usuario INT,
    IN p_monto DECIMAL(10,2),
    IN p_forma_pago VARCHAR(30),
    IN p_pct_anticipo DECIMAL(5,4),
    IN p_pct_deposito DECIMAL(5,4),
    OUT p_id_contrato INT,
    OUT p_numero VARCHAR(20),
    OUT p_deposito DECIMAL(10,2),
    OUT p_minimo DECIMAL(10,2),
    OUT p_codigo VARCHAR(20),
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_id_estado INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_total DECIMAL(10,2) DEFAULT 0;
    DECLARE v_anticipo DECIMAL(10,2) DEFAULT 0;
    DECLARE v_ini DATE DEFAULT NULL;
    DECLARE v_fin DATE DEFAULT NULL;
    DECLARE v_lineas INT DEFAULT 0;
    DECLARE v_conflictos INT DEFAULT 0;
    DECLARE v_snapshot LONGTEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_contrato = NULL;
        SET p_numero = NULL;
        SET p_deposito = NULL;
        SET p_minimo = NULL;
        SET p_codigo = 'ERROR_BD';
        SET p_mensaje = 'No se registro ningun cambio';

        BEGIN
            DECLARE CONTINUE HANDLER FOR SQLEXCEPTION BEGIN END;

            INSERT INTO bitacora (
                id_usuario, accion, modulo, detalle
            )
            VALUES (
                p_id_usuario,
                'Error al confirmar reserva',
                'Reservas y contratos',
                CONCAT(
                    'Reserva ', p_id_reserva,
                    ': error de base de datos, no se guardo ningun cambio'
                )
            );
        END;
    END;

    SET p_id_contrato = NULL;
    SET p_numero = NULL;
    SET p_deposito = NULL;
    SET p_minimo = NULL;
    SET p_codigo = NULL;
    SET p_mensaje = NULL;

    START TRANSACTION;

    SELECT
        r.id_estado_reserva,
        r.total,
        r.anticipo,
        r.fecha_inicio,
        r.fecha_fin
    INTO
        v_id_estado,
        v_total,
        v_anticipo,
        v_ini,
        v_fin
    FROM reserva r
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_id_estado IS NULL THEN
        ROLLBACK;
        SET p_codigo = 'NO_EXISTE';
        SET p_mensaje = 'No existe una reserva con ese ID';
        LEAVE proc;
    END IF;

    -- DEF-05: impedir confirmar reservas cuya fecha de inicio ya pasó.
    IF v_ini < CURDATE() THEN
        ROLLBACK;
        SET p_codigo = 'FECHAS';
        SET p_mensaje = 'No se puede confirmar una reserva cuya fecha de inicio ya pasó';
        LEAVE proc;
    END IF;

    SELECT COUNT(*)
    INTO v_lineas
    FROM detalle_reserva dr
    JOIN equipo e ON e.id_equipo = dr.id_equipo
    WHERE dr.id_reserva = p_id_reserva;

    SELECT nombre
    INTO v_estado
    FROM estado_reserva
    WHERE id_estado_reserva = v_id_estado;

    IF v_estado = 'Cancelada' THEN
        ROLLBACK;
        SET p_codigo = 'ESTADO';
        SET p_mensaje = 'La reserva esta Cancelada y no puede confirmarse';
        LEAVE proc;
    END IF;

    IF v_estado IN ('En curso', 'Finalizada') THEN
        ROLLBACK;
        SET p_codigo = 'ESTADO';
        SET p_mensaje = CONCAT(
            'La reserva esta ', v_estado,
            ' y no puede confirmarse'
        );
        LEAVE proc;
    END IF;

    IF v_anticipo > 0
       OR EXISTS (
           SELECT 1
           FROM contrato
           WHERE id_reserva = p_id_reserva
       ) THEN
        ROLLBACK;
        SET p_codigo = 'YA_CONFIRMADA';
        SET p_mensaje = 'La reserva ya fue confirmada con anticipo';
        LEAVE proc;
    END IF;

    IF v_lineas = 0 THEN
        ROLLBACK;
        SET p_codigo = 'SIN_EQUIPOS';
        SET p_mensaje = 'La reserva no tiene equipos';
        LEAVE proc;
    END IF;

    -- RN-01, RN-02, RN-03:
    -- Solo reservas confirmadas con anticipo o contrato, o En curso,
    -- bloquean fechas. Las pendientes no bloquean entre sí.
    SELECT COUNT(DISTINCT dr.id_equipo)
    INTO v_conflictos
    FROM detalle_reserva dr
    JOIN equipo e ON e.id_equipo = dr.id_equipo
    JOIN estado_equipo ee
        ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE dr.id_reserva = p_id_reserva
      AND (
            ee.nombre IN ('Mantenimiento', 'Baja')

         OR EXISTS (
                SELECT 1
                FROM detalle_reserva d2
                JOIN reserva r2
                    ON r2.id_reserva = d2.id_reserva
                JOIN estado_reserva er2
                    ON er2.id_estado_reserva = r2.id_estado_reserva
                WHERE d2.id_equipo = dr.id_equipo
                  AND r2.id_reserva <> p_id_reserva
                  AND (
                        er2.nombre = 'En curso'
                     OR (
                            er2.nombre = 'Confirmada'
                        AND (
                               r2.anticipo > 0
                            OR EXISTS (
                                SELECT 1
                                FROM contrato c2
                                WHERE c2.id_reserva = r2.id_reserva
                            )
                        )
                     )
                  )
                  AND r2.fecha_inicio <= v_fin
                  AND r2.fecha_fin >= v_ini
            )

         OR EXISTS (
                SELECT 1
                FROM mantenimiento m
                WHERE m.id_equipo = dr.id_equipo
                  AND m.estado IN ('Programado', 'En proceso')
                  AND m.fecha_inicio <= v_fin
                  AND IFNULL(m.fecha_fin, '9999-12-31') >= v_ini
            )
      );

    IF v_conflictos > 0 THEN
        ROLLBACK;
        SET p_codigo = 'SIN_DISPONIBILIDAD';
        SET p_mensaje = CONCAT(
            'Ya no hay disponibilidad: ',
            v_conflictos,
            ' equipo(s) con conflicto'
        );
        LEAVE proc;
    END IF;

    SET p_deposito = ROUND(v_total * p_pct_deposito, 2);
    SET p_minimo = ROUND(v_total * p_pct_anticipo, 2);

    IF p_monto < p_minimo THEN
        ROLLBACK;
        SET p_codigo = 'ANTICIPO';
        SET p_mensaje = CONCAT(
            'El anticipo es insuficiente. Minimo requerido: ',
            p_minimo
        );
        LEAVE proc;
    END IF;

    IF p_monto > v_total THEN
        ROLLBACK;
        SET p_codigo = 'ANTICIPO';
        SET p_mensaje = CONCAT(
            'El anticipo no puede ser mayor al total de la reserva (',
            v_total,
            ')'
        );
        LEAVE proc;
    END IF;

    -- CU-12 / DEF-17: capturar la política vigente al confirmar.
    SELECT JSON_OBJECT(
        'tipo', 'SNAPSHOT_POLITICA_RESERVA',
        'id_reserva', p_id_reserva,
        'tramos', COALESCE(
            JSON_ARRAYAGG(
                JSON_OBJECT(
                    'dias_min', dias_min,
                    'dias_max', dias_max,
                    'porcentaje_penalizacion', porcentaje_penalizacion
                )
            ),
            JSON_ARRAY()
        )
    )
    INTO v_snapshot
    FROM politica_cancelacion
    WHERE activa = 1;

    -- No confirmar si no existe una política activa.
    IF JSON_LENGTH(v_snapshot, '$.tramos') = 0 THEN
        ROLLBACK;
        SET p_codigo = 'POLITICA';
        SET p_mensaje = 'No existe una politica de cancelacion activa';
        LEAVE proc;
    END IF;

    INSERT INTO pago (
        id_reserva, id_usuario, tipo, monto, forma_pago
    )
    VALUES (
        p_id_reserva, p_id_usuario, 'Anticipo',
        p_monto, p_forma_pago
    );

    UPDATE reserva
    SET anticipo = p_monto,
        deposito_garantia = p_deposito,
        id_estado_reserva = (
            SELECT id_estado_reserva
            FROM estado_reserva
            WHERE nombre = 'Confirmada'
        )
    WHERE id_reserva = p_id_reserva;

    SET p_numero = CONCAT(
        'CT-', YEAR(CURDATE()), '-',
        LPAD(p_id_reserva, 5, '0')
    );

    INSERT INTO contrato (id_reserva, numero, version)
    VALUES (p_id_reserva, p_numero, 1);

    SET p_id_contrato = LAST_INSERT_ID();

    INSERT INTO bitacora (
        id_usuario, accion, modulo, detalle
    )
    VALUES (
        p_id_usuario,
        'Confirmar reserva',
        'Reservas y contratos',
        CONCAT(
            'Reserva ', p_id_reserva,
            ', anticipo ', p_monto,
            ', contrato ', p_numero
        )
    );

    -- Guardar la política exacta que regirá esta reserva.
    INSERT INTO bitacora (
        id_usuario, accion, modulo, detalle
    )
    VALUES (
        p_id_usuario,
        'Snapshot politica reserva',
        'Reservas y contratos',
        v_snapshot
    );

    COMMIT;

    SET p_codigo = 'OK';
    SET p_mensaje = 'Reserva confirmada';

END //


-- ====================== MODULO reserva · CU-11 =======================
CREATE PROCEDURE sp_reserva_cambiar_fechas(
    IN p_id_reserva INT,
    IN p_id_usuario INT,
    IN p_nueva_ini DATE,
    IN p_nueva_fin DATE,
    IN p_exonerar TINYINT,
    IN p_confirmar TINYINT,
    IN p_pct_deposito DECIMAL(5,4),
    OUT p_codigo VARCHAR(20),
    OUT p_mensaje VARCHAR(200),
    OUT p_dias_antes INT,
    OUT p_pct_politica DECIMAL(5,2),
    OUT p_cargo_politica DECIMAL(10,2),
    OUT p_cargo DECIMAL(10,2),
    OUT p_nuevo_total DECIMAL(10,2),
    OUT p_nuevo_deposito DECIMAL(10,2),
    OUT p_contrato VARCHAR(20),
    OUT p_version INT
)
proc: BEGIN
    DECLARE v_id_estado INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_ini DATE DEFAULT NULL;
    DECLARE v_fin DATE DEFAULT NULL;
    DECLARE v_total DECIMAL(10,2) DEFAULT 0;
    DECLARE v_anticipo DECIMAL(10,2) DEFAULT 0;
    DECLARE v_lineas INT DEFAULT 0;
    DECLARE v_contratos INT DEFAULT 0;
    DECLARE v_conflictos INT DEFAULT 0;
    DECLARE v_pct DECIMAL(5,2) DEFAULT NULL;
    DECLARE v_dias_old INT DEFAULT 1;
    DECLARE v_dias_new INT DEFAULT 1;
    DECLARE v_num_base VARCHAR(20) DEFAULT NULL;
    DECLARE v_fecha_confirmacion DATETIME DEFAULT NULL;
    DECLARE v_hubo_cambio_politica INT DEFAULT 0;
    DECLARE v_total_calc DECIMAL(18,4) DEFAULT 0;
    DECLARE v_deposito_calc DECIMAL(18,4) DEFAULT 0;
    DECLARE v_snapshot LONGTEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_codigo = 'ERROR_BD';
        SET p_mensaje = 'No se registro ningun cambio';
        SET p_contrato = NULL;
        SET p_version = NULL;
        BEGIN
            DECLARE CONTINUE HANDLER FOR SQLEXCEPTION BEGIN END;
            INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
            VALUES (p_id_usuario, 'Error al cambiar fechas de reserva', 'Reservas y contratos',
                    CONCAT('Reserva ', p_id_reserva, ': error de base de datos, no se guardo ningun cambio'));
        END;
    END;

    SET p_codigo = NULL;
    SET p_mensaje = NULL;
    SET p_dias_antes = NULL;
    SET p_pct_politica = NULL;
    SET p_cargo_politica = NULL;
    SET p_cargo = NULL;
    SET p_nuevo_total = NULL;
    SET p_nuevo_deposito = NULL;
    SET p_contrato = NULL;
    SET p_version = NULL;

    START TRANSACTION;

    SELECT r.id_estado_reserva, r.fecha_inicio, r.fecha_fin, r.total, r.anticipo
      INTO v_id_estado, v_ini, v_fin, v_total, v_anticipo
    FROM reserva r
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_id_estado IS NULL THEN
        ROLLBACK;
        SET p_codigo = 'NO_EXISTE';
        SET p_mensaje = 'No existe una reserva con ese ID';
        LEAVE proc;
    END IF;

    SELECT COUNT(*) INTO v_lineas
    FROM detalle_reserva dr
    JOIN equipo e ON e.id_equipo = dr.id_equipo
    WHERE dr.id_reserva = p_id_reserva
    FOR UPDATE;

    SELECT nombre INTO v_estado
    FROM estado_reserva WHERE id_estado_reserva = v_id_estado;

    IF v_estado <> 'Confirmada' THEN
        ROLLBACK;
        SET p_codigo = 'ESTADO';
        SET p_mensaje = CONCAT('La reserva esta ', v_estado, ' y no se pueden cambiar sus fechas');
        LEAVE proc;
    END IF;

    SELECT COUNT(*), MIN(fecha_emision) INTO v_contratos, v_fecha_confirmacion
    FROM contrato WHERE id_reserva = p_id_reserva;

    IF v_contratos = 0 THEN
        ROLLBACK;
        SET p_codigo = 'PENDIENTE';
        SET p_mensaje = 'La reserva aun no esta confirmada con anticipo: confirmela primero';
        LEAVE proc;
    END IF;

    IF p_nueva_ini = v_ini AND p_nueva_fin = v_fin THEN
        ROLLBACK;
        SET p_codigo = 'FECHAS';
        SET p_mensaje = 'Las fechas nuevas son iguales a las actuales';
        LEAVE proc;
    END IF;

    IF p_nueva_ini IS NULL
       OR p_nueva_fin IS NULL
       OR p_nueva_ini < '1900-01-01'
       OR p_nueva_fin > '2100-12-31'
       OR p_nueva_fin < p_nueva_ini THEN
        ROLLBACK;
        SET p_codigo = 'FECHAS';
        SET p_mensaje = 'Las fechas deben estar dentro del rango permitido y ser validas';
        LEAVE proc;
    END IF;

    IF p_pct_deposito IS NULL OR p_pct_deposito < 0 OR p_pct_deposito > 1 THEN
        ROLLBACK;
        SET p_codigo = 'PORCENTAJE';
        SET p_mensaje = 'El porcentaje de deposito debe estar entre 0 y 1';
        LEAVE proc;
    END IF;

    IF v_lineas = 0 THEN
        ROLLBACK;
        SET p_codigo = 'SIN_EQUIPOS';
        SET p_mensaje = 'La reserva no tiene equipos';
        LEAVE proc;
    END IF;

    SELECT COUNT(DISTINCT dr.id_equipo) INTO v_conflictos
    FROM detalle_reserva dr
    JOIN equipo e ON e.id_equipo = dr.id_equipo
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE dr.id_reserva = p_id_reserva
      AND (
            ee.nombre IN ('Mantenimiento', 'Baja')
         OR EXISTS (SELECT 1
                    FROM detalle_reserva d2
                    JOIN reserva r2 ON r2.id_reserva = d2.id_reserva
                    JOIN estado_reserva er2 ON er2.id_estado_reserva = r2.id_estado_reserva
                    WHERE d2.id_equipo = dr.id_equipo
                      AND r2.id_reserva <> p_id_reserva
                      AND (er2.nombre = 'En curso'
                           OR (er2.nombre = 'Confirmada' AND (r2.anticipo > 0 OR EXISTS (SELECT 1 FROM contrato c2 WHERE c2.id_reserva = r2.id_reserva))))
                      AND r2.fecha_inicio <= p_nueva_fin
                      AND r2.fecha_fin >= p_nueva_ini)
         OR EXISTS (SELECT 1
                    FROM mantenimiento m
                    WHERE m.id_equipo = dr.id_equipo
                      AND m.estado IN ('Programado', 'En proceso')
                      AND m.fecha_inicio <= p_nueva_fin
                      AND IFNULL(m.fecha_fin, '9999-12-31') >= p_nueva_ini)
      );

    IF v_conflictos > 0 THEN
        ROLLBACK;
        SET p_codigo = 'SIN_DISPONIBILIDAD';
        SET p_mensaje = CONCAT('No hay disponibilidad en las nuevas fechas: ', v_conflictos, ' equipo(s) con conflicto');
        LEAVE proc;
    END IF;

    -- CU-12 / DEF-17: utilizar la política guardada al confirmar esta reserva.
SET p_dias_antes = GREATEST(DATEDIFF(v_ini, CURDATE()), 0);

SET v_snapshot = NULL;
SET v_pct = NULL;

SELECT b.detalle INTO v_snapshot
FROM bitacora b
WHERE b.accion = 'Snapshot politica reserva'
  AND CASE
        WHEN JSON_VALID(b.detalle) THEN
            CAST(
                JSON_UNQUOTE(JSON_EXTRACT(b.detalle, '$.id_reserva'))
                AS UNSIGNED
            )
        ELSE NULL
      END = p_id_reserva
ORDER BY b.id_bitacora DESC
LIMIT 1;

IF v_snapshot IS NOT NULL THEN

    SELECT jt.porcentaje_penalizacion INTO v_pct
    FROM JSON_TABLE(
        v_snapshot,
        '$.tramos[*]'
        COLUMNS (
            dias_min INT PATH '$.dias_min',
            dias_max INT PATH '$.dias_max',
            porcentaje_penalizacion DECIMAL(5,2)
                PATH '$.porcentaje_penalizacion'
        )
    ) AS jt
    WHERE jt.dias_min <= p_dias_antes
      AND (jt.dias_max IS NULL OR jt.dias_max >= p_dias_antes)
    ORDER BY jt.dias_min DESC
    LIMIT 1;

ELSE

    -- Compatibilidad con reservas antiguas sin instantánea.
    SELECT porcentaje_penalizacion INTO v_pct
    FROM politica_cancelacion
    WHERE activa = 1
      AND dias_min <= p_dias_antes
      AND (dias_max IS NULL OR dias_max >= p_dias_antes)
    ORDER BY dias_min DESC
    LIMIT 1;

END IF;

    IF v_pct IS NULL THEN
        IF v_anticipo = 0 THEN
            SET v_pct = 0;
        ELSE
            ROLLBACK;
            SET p_codigo = 'POLITICA';
            SET p_mensaje = CONCAT('La politica de cancelacion no cubre ', p_dias_antes, ' dias de anticipacion');
            LEAVE proc;
        END IF;
    END IF;

    SET p_pct_politica = v_pct;
    SET p_cargo_politica = ROUND(v_anticipo * v_pct / 100, 2);
    IF p_exonerar = 1 THEN
        SET p_cargo = 0;
    ELSE
        SET p_cargo = p_cargo_politica;
    END IF;

    SET v_dias_old = DATEDIFF(v_fin, v_ini) + 1;
    SET v_dias_new = DATEDIFF(p_nueva_fin, p_nueva_ini) + 1;

    IF v_dias_old <= 0 OR v_dias_new <= 0 THEN
        ROLLBACK;
        SET p_codigo = 'FECHAS';
        SET p_mensaje = 'No se puede calcular el nuevo total con esas fechas';
        LEAVE proc;
    END IF;

    SET v_total_calc = CAST(v_total AS DECIMAL(18,4)) * v_dias_new / v_dias_old;
    IF v_total_calc > 99999999.99 THEN
        ROLLBACK;
        SET p_codigo = 'MONTO_EXCEDIDO';
        SET p_mensaje = 'El nuevo total supera el limite monetario permitido';
        LEAVE proc;
    END IF;

    SET p_nuevo_total = ROUND(v_total_calc, 2);

    SET v_deposito_calc = CAST(p_nuevo_total AS DECIMAL(18,4)) * CAST(p_pct_deposito AS DECIMAL(18,4));
    IF v_deposito_calc > 99999999.99 THEN
        ROLLBACK;
        SET p_codigo = 'MONTO_EXCEDIDO';
        SET p_mensaje = 'El nuevo deposito supera el limite monetario permitido';
        LEAVE proc;
    END IF;

    SET p_nuevo_deposito = ROUND(v_deposito_calc, 2);

    IF EXISTS (
        SELECT 1
        FROM detalle_reserva
        WHERE id_reserva = p_id_reserva
          AND (CAST(tarifa_dia AS DECIMAL(18,4)) * v_dias_new) > 99999999.99
    ) THEN
        ROLLBACK;
        SET p_codigo = 'MONTO_EXCEDIDO';
        SET p_mensaje = 'El subtotal de uno o mas equipos supera el limite permitido';
        LEAVE proc;
    END IF;

    IF p_confirmar = 0 THEN
        ROLLBACK;
        SET p_codigo = 'PREVIA';
        SET p_mensaje = 'Vista previa: no se guardo ningun cambio';
        LEAVE proc;
    END IF;

    UPDATE reserva
    SET fecha_inicio = p_nueva_ini,
        fecha_fin = p_nueva_fin,
        total = p_nuevo_total,
        deposito_garantia = p_nuevo_deposito
    WHERE id_reserva = p_id_reserva;

    UPDATE detalle_reserva
    SET dias = v_dias_new,
        subtotal = ROUND(tarifa_dia * v_dias_new, 2)
    WHERE id_reserva = p_id_reserva;

    -- GUARDA EL CARGO EN LA TABLA cargo para que se cobre en la liquidacion
    IF p_cargo > 0 THEN
        INSERT INTO cargo (id_reserva, id_incidente, concepto, monto)
        VALUES (p_id_reserva, NULL,
                CONCAT('Cargo por cambio de fechas (', p_pct_politica, '% sobre anticipo)'),
                p_cargo);
    END IF;

    SELECT numero INTO v_num_base
    FROM contrato
    WHERE id_reserva = p_id_reserva
    ORDER BY version ASC, id_contrato ASC
    LIMIT 1;

    SELECT MAX(version) + 1 INTO p_version FROM contrato WHERE id_reserva = p_id_reserva;
    SET p_contrato = CONCAT(SUBSTRING_INDEX(v_num_base, '-V', 1), '-V', p_version);

    INSERT INTO contrato (id_reserva, numero, version)
    VALUES (p_id_reserva, p_contrato, p_version);

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Cambiar fechas de reserva', 'Reservas y contratos',
            CONCAT('Reserva ', p_id_reserva, ': ', v_ini, ' a ', v_fin, ' -> ', p_nueva_ini, ' a ', p_nueva_fin,
                   '; cargo aplicado ', p_cargo, '; contrato ', p_contrato));

    IF p_exonerar = 1 THEN
        INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
        VALUES (p_id_usuario, 'Excepcion a politica de cancelacion', 'Reservas y contratos',
                CONCAT('Reserva ', p_id_reserva, ': cambio de fechas, cargo de politica ',
                       p_cargo_politica, ' exonerado por el Administrador'));
    END IF;

    COMMIT;
    SET p_codigo = 'OK';
    SET p_mensaje = 'Fechas actualizadas';
END //

-- =====================================================================
-- sp_reserva_cancelar (CU-11, flujo alterno de cancelacion)
-- =====================================================================
CREATE PROCEDURE sp_reserva_cancelar(
    IN p_id_reserva INT,
    IN p_id_usuario INT,
    IN p_motivo VARCHAR(200),
    IN p_exonerar TINYINT,
    IN p_confirmar TINYINT,
    OUT p_codigo VARCHAR(20),
    OUT p_mensaje VARCHAR(200),
    OUT p_dias_antes INT,
    OUT p_pct_politica DECIMAL(5,2),
    OUT p_anticipo DECIMAL(10,2),
    OUT p_penalizacion_politica DECIMAL(10,2),
    OUT p_penalizacion DECIMAL(10,2),
    OUT p_reembolso DECIMAL(10,2)
   
)
proc: BEGIN
    DECLARE v_id_estado INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_ini DATE DEFAULT NULL;
    DECLARE v_anticipo DECIMAL(10,2) DEFAULT 0;
    DECLARE v_pct DECIMAL(5,2) DEFAULT NULL;
    DECLARE v_fecha_confirmacion DATETIME DEFAULT NULL;
    DECLARE v_hubo_cambio_politica INT DEFAULT 0;
     DECLARE v_snapshot LONGTEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_codigo = 'ERROR_BD';
        SET p_mensaje = 'No se registro ningun cambio';
        BEGIN
            DECLARE CONTINUE HANDLER FOR SQLEXCEPTION BEGIN END;
            INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
            VALUES (p_id_usuario, 'Error al cancelar reserva', 'Reservas y contratos',
                    CONCAT('Reserva ', p_id_reserva, ': error de base de datos, no se guardo ningun cambio'));
        END;
    END;

    SET p_codigo = NULL;
    SET p_mensaje = NULL;
    SET p_dias_antes = NULL;
    SET p_pct_politica = NULL;
    SET p_anticipo = NULL;
    SET p_penalizacion_politica = NULL;
    SET p_penalizacion = NULL;
    SET p_reembolso = NULL;

    START TRANSACTION;

    SELECT r.id_estado_reserva, r.fecha_inicio, r.anticipo
      INTO v_id_estado, v_ini, v_anticipo
    FROM reserva r
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_id_estado IS NULL THEN
        ROLLBACK;
        SET p_codigo = 'NO_EXISTE';
        SET p_mensaje = 'No existe una reserva con ese ID';
        LEAVE proc;
    END IF;

    SELECT nombre INTO v_estado
    FROM estado_reserva WHERE id_estado_reserva = v_id_estado;

    IF v_estado = 'En curso' THEN
        ROLLBACK;
        SET p_codigo = 'EN_CURSO';
        SET p_mensaje = 'La reserva esta En curso y no se puede cancelar: registre la devolucion de los equipos';
        LEAVE proc;
    END IF;

    IF v_estado <> 'Confirmada' THEN
        ROLLBACK;
        SET p_codigo = 'ESTADO';
        SET p_mensaje = CONCAT('La reserva esta ', v_estado, ' y no se puede cancelar');
        LEAVE proc;
    END IF;

    SELECT MIN(fecha_emision) INTO v_fecha_confirmacion
    FROM contrato WHERE id_reserva = p_id_reserva;
        -- CU-12 / DEF-17: utilizar la política guardada al confirmar esta reserva.
SET p_dias_antes = GREATEST(DATEDIFF(v_ini, CURDATE()), 0);

SET v_snapshot = NULL;
SET v_pct = NULL;

SELECT b.detalle INTO v_snapshot
FROM bitacora b
WHERE b.accion = 'Snapshot politica reserva'
  AND CASE
        WHEN JSON_VALID(b.detalle) THEN
            CAST(
                JSON_UNQUOTE(JSON_EXTRACT(b.detalle, '$.id_reserva'))
                AS UNSIGNED
            )
        ELSE NULL
      END = p_id_reserva
ORDER BY b.id_bitacora DESC
LIMIT 1;

IF v_snapshot IS NOT NULL THEN

    -- Reserva nueva: recuperar su política histórica exacta.
    SELECT jt.porcentaje_penalizacion INTO v_pct
    FROM JSON_TABLE(
        v_snapshot,
        '$.tramos[*]'
        COLUMNS (
            dias_min INT PATH '$.dias_min',
            dias_max INT PATH '$.dias_max',
            porcentaje_penalizacion DECIMAL(5,2)
                PATH '$.porcentaje_penalizacion'
        )
    ) AS jt
    WHERE jt.dias_min <= p_dias_antes
      AND (jt.dias_max IS NULL OR jt.dias_max >= p_dias_antes)
    ORDER BY jt.dias_min DESC
    LIMIT 1;

ELSE

    -- Compatibilidad con reservas antiguas que no tienen instantánea.
    SELECT porcentaje_penalizacion INTO v_pct
    FROM politica_cancelacion
    WHERE activa = 1
      AND dias_min <= p_dias_antes
      AND (dias_max IS NULL OR dias_max >= p_dias_antes)
    ORDER BY dias_min DESC
    LIMIT 1;

END IF;

    SET p_pct_politica = v_pct;
    SET p_anticipo = v_anticipo;
    SET p_penalizacion_politica = ROUND(v_anticipo * v_pct / 100, 2);
    IF p_exonerar = 1 THEN
        SET p_penalizacion = 0;
    ELSE
        SET p_penalizacion = p_penalizacion_politica;
    END IF;
    SET p_reembolso = v_anticipo - p_penalizacion;

    IF p_confirmar = 0 THEN
        ROLLBACK;
        SET p_codigo = 'PREVIA';
        SET p_mensaje = 'Vista previa: no se guardo ningun cambio';
        LEAVE proc;
    END IF;

    UPDATE reserva
    SET id_estado_reserva = (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Cancelada')
    WHERE id_reserva = p_id_reserva;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Cancelar reserva', 'Reservas y contratos',
            CONCAT('Reserva ', p_id_reserva, '; motivo: ', p_motivo,
                   '; dias de anticipacion ', p_dias_antes, '; politica ', p_pct_politica,
                   '%; anticipo ', p_anticipo, '; retenido ', p_penalizacion,
                   '; reembolso ', p_reembolso));

    IF p_exonerar = 1 THEN
        INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
        VALUES (p_id_usuario, 'Excepcion a politica de cancelacion', 'Reservas y contratos',
                CONCAT('Reserva ', p_id_reserva, ': cancelacion, penalizacion de politica ',
                       p_penalizacion_politica, ' exonerada por el Administrador'));
    END IF;

    COMMIT;
    SET p_codigo = 'OK';
    SET p_mensaje = 'Reserva cancelada';
END //

-- ======================  MODULO contrato (CU-10)  ======================
CREATE PROCEDURE sp_contrato_listar()
BEGIN
    SELECT ct.id_contrato, ct.id_reserva, ct.numero, ct.version, ct.fecha_emision,
           c.nombre AS cliente,
           (ct.version = (SELECT MAX(c2.version) FROM contrato c2
                          WHERE c2.id_reserva = ct.id_reserva)) AS vigente
    FROM contrato ct
    JOIN reserva r ON r.id_reserva = ct.id_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    ORDER BY ct.id_contrato DESC;
END //

CREATE PROCEDURE sp_contrato_obtener(IN p_id INT)
BEGIN
    SELECT ct.id_contrato, ct.id_reserva, ct.numero, ct.version, ct.fecha_emision,
           (ct.version = (SELECT MAX(c2.version) FROM contrato c2
                          WHERE c2.id_reserva = ct.id_reserva)) AS vigente,
           (SELECT MAX(c3.version) FROM contrato c3
            WHERE c3.id_reserva = ct.id_reserva) AS version_vigente,
           c.id_cliente, c.nombre AS cliente, c.tipo AS tipo_cliente,
           c.identificacion, c.telefono, c.correo, c.direccion,
           er.nombre AS estado_reserva, r.fecha_inicio, r.fecha_fin,
           DATEDIFF(r.fecha_fin, r.fecha_inicio) + 1 AS dias,
           r.total, r.anticipo, r.deposito_garantia
    FROM contrato ct
    JOIN reserva r ON r.id_reserva = ct.id_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE ct.id_contrato = p_id;
END //

CREATE PROCEDURE sp_contrato_marcar_impresion(
    IN p_id_usuario INT,
    IN p_numero VARCHAR(20),
    OUT p_previas INT
)
BEGIN
    DECLARE v_id_contrato INT DEFAULT NULL;

    -- Si ocurre un error, deshacer toda la operación.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_previas = 0;

    START TRANSACTION;

    -- DEF-07: bloquear el contrato para serializar las impresiones.
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_id_contrato = NULL;

        SELECT ct.id_contrato
        INTO v_id_contrato
        FROM contrato ct
        WHERE ct.numero = p_numero
        ORDER BY ct.version DESC
        LIMIT 1
        FOR UPDATE;
    END;

    -- Verificar que el contrato exista.
    IF v_id_contrato IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el contrato indicado';
    END IF;

    -- Consultar las impresiones anteriores.
    SELECT COUNT(*)
    INTO p_previas
    FROM bitacora
    WHERE accion = 'Imprimir contrato'
      AND detalle = CONCAT('Contrato ', p_numero);

    -- Registrar la nueva impresión.
    INSERT INTO bitacora (
        id_usuario,
        accion,
        modulo,
        detalle
    )
    VALUES (
        p_id_usuario,
        'Imprimir contrato',
        'Reservas y contratos',
        CONCAT('Contrato ', p_numero)
    );

    COMMIT;
END //

-- =====================================================================
-- OPERACION Y MANTENIMIENTO (CU-13 a CU-17)
-- =====================================================================

-- CU-13 sp_salida_*  | CU-14 sp_devolucion_*  | CU-15 sp_liquidacion_*
-- CU-16 y CU-17 sp_mantenimiento_*
-- El registro transaccional usa sp_registrar_salida, sp_registrar_devolucion
-- (seccion DISPONIBILIDAD, SALIDA... de este archivo). La liquidacion (CU-15) la hace
-- sp_liquidacion_liquidar (RN-06: solo exige devolver lo que salio).
-- Convencion de los procedimientos con parametro OUT: p_mensaje empieza con
-- 'OK' si todo salio bien o con 'ERROR:' si no. 'ERROR: no se registro ningun
-- cambio | ...' = fallo el SQL y se hizo ROLLBACK.

-- =====================================================================
-- CU-13 · REGISTRAR SALIDA DE EQUIPOS
-- (el registro transaccional lo hace sp_registrar_salida del script 02)
-- =====================================================================

-- CU-23 / A2: buscar un equipo por su código (lector de código de barras)
CREATE PROCEDURE sp_salida_buscar_equipo(IN p_codigo VARCHAR(20))
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, ee.nombre AS estado
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.codigo = p_codigo;
END //

-- Datos de la reserva (el "contrato" que Bodega busca)
CREATE PROCEDURE sp_salida_reserva_obtener(IN p_id INT)
BEGIN
    SELECT r.id_reserva, er.nombre AS estado, r.fecha_inicio, r.fecha_fin,
           r.id_cliente, c.nombre AS cliente, r.total, r.anticipo, r.deposito_garantia
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    WHERE r.id_reserva = p_id;
END //

-- Equipos de la reserva con su estado y si ya salieron
CREATE PROCEDURE sp_salida_reserva_equipos(IN p_id INT)
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, ee.nombre AS estado_equipo,
           (SELECT COUNT(*) FROM lista_verificacion lv
             WHERE lv.id_reserva = p_id AND lv.id_equipo = e.id_equipo
               AND lv.tipo = 'Salida') AS salida_registrada
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo IN (SELECT dr.id_equipo FROM detalle_reserva dr WHERE dr.id_reserva = p_id)
    ORDER BY e.codigo;
END //

-- RN-06: ¿el Administrador ya autorizó la salida incompleta de esta reserva?
CREATE PROCEDURE sp_salida_autorizada(IN p_id_reserva INT)
BEGIN
    SELECT COUNT(*) AS autorizaciones
    FROM bitacora
    WHERE accion = 'Autorizacion salida incompleta'
      AND detalle LIKE CONCAT('Reserva ', p_id_reserva, ';%');
END //

-- RN-06: el Administrador autoriza que el contrato salga con equipos no disponibles
CREATE PROCEDURE sp_salida_autorizar(
    IN p_id_reserva INT,
    IN p_id_usuario INT,
    IN p_motivo VARCHAR(200),
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_faltantes INT DEFAULT 0;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    START TRANSACTION;

    SELECT er.nombre INTO v_estado
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_estado IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva no existe';
        LEAVE proc;
    END IF;

    IF v_estado <> 'Confirmada' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: solo se autoriza la salida de una reserva Confirmada (estado: ', v_estado, ')');
        LEAVE proc;
    END IF;

    SELECT COUNT(*) INTO v_faltantes
    FROM detalle_reserva dr
    JOIN equipo e ON e.id_equipo = dr.id_equipo
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE dr.id_reserva = p_id_reserva AND ee.nombre <> 'Disponible';

    IF v_faltantes = 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: todos los equipos de la reserva estan Disponibles; no se necesita autorizacion';
        LEAVE proc;
    END IF;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Autorizacion salida incompleta', 'Salida y devolucion',
            CONCAT('Reserva ', p_id_reserva, '; equipos no disponibles: ', v_faltantes,
                   '; motivo: ', p_motivo));

    COMMIT;
    SET p_mensaje = 'OK: salida incompleta autorizada';
END //

-- A1: deja constancia del aviso a Ventas (equipo en mantenimiento o dañado)
CREATE PROCEDURE sp_salida_registrar_aviso(
    IN p_id_reserva INT,
    IN p_id_equipo INT,
    IN p_id_usuario INT,
    IN p_motivo VARCHAR(200)
)
BEGIN
    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Aviso a Ventas: equipo no disponible', 'Salida y devolucion',
            CONCAT('Reserva ', p_id_reserva, ', equipo ', p_id_equipo, ': ', p_motivo));
END //

CREATE PROCEDURE sp_salida_listar()
BEGIN
    SELECT lv.id_lista, lv.id_reserva, lv.id_equipo, e.codigo, e.nombre AS equipo,
           lv.id_usuario, u.nombre AS responsable, lv.condicion, lv.fecha_hora,
           (SELECT COUNT(*) FROM foto f WHERE f.id_lista = lv.id_lista) AS total_fotos
    FROM lista_verificacion lv
    JOIN equipo e ON e.id_equipo = lv.id_equipo
    JOIN usuario u ON u.id_usuario = lv.id_usuario
    WHERE lv.tipo = 'Salida'
    ORDER BY lv.id_lista DESC;
END //

CREATE PROCEDURE sp_salida_obtener(IN p_id_lista INT)
BEGIN
    SELECT lv.id_lista, lv.id_reserva, lv.id_equipo, e.codigo, e.nombre AS equipo,
           lv.id_usuario, u.nombre AS responsable, lv.tipo, lv.condicion,
           lv.accesorios, lv.observaciones, lv.fecha_hora
    FROM lista_verificacion lv
    JOIN equipo e ON e.id_equipo = lv.id_equipo
    JOIN usuario u ON u.id_usuario = lv.id_usuario
    WHERE lv.id_lista = p_id_lista AND lv.tipo = 'Salida';
END //

CREATE PROCEDURE sp_salida_fotos(IN p_id_lista INT)
BEGIN
    SELECT id_foto, id_lista, ruta FROM foto WHERE id_lista = p_id_lista ORDER BY id_foto;
END //

-- Las fotos se guardan después de la salida, con el id_lista que devolvió sp_registrar_salida
CREATE PROCEDURE sp_salida_agregar_foto(
    IN p_id_lista INT,
    IN p_ruta VARCHAR(255),
    IN p_id_usuario INT,
    OUT p_id_foto INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_id_foto = NULL;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    SET p_id_foto = NULL;
    START TRANSACTION;

    SELECT COUNT(*) INTO v_existe
    FROM lista_verificacion WHERE id_lista = p_id_lista AND tipo = 'Salida';

    IF v_existe = 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe una lista de salida con ese ID';
        LEAVE proc;
    END IF;

    INSERT INTO foto (id_lista, ruta) VALUES (p_id_lista, p_ruta);
    SET p_id_foto = LAST_INSERT_ID();

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Foto de salida agregada', 'Salida y devolucion',
            CONCAT('Lista ', p_id_lista, ', foto ', p_id_foto));

    COMMIT;
    SET p_mensaje = 'OK: foto registrada';
END //

-- =====================================================================
-- CU-14 · REGISTRAR DEVOLUCIÓN DE EQUIPOS
-- (el registro transaccional lo hace sp_registrar_devolucion del script 02)
-- =====================================================================
CREATE PROCEDURE sp_devolucion_buscar_equipo(IN p_codigo VARCHAR(20))
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, ee.nombre AS estado
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.codigo = p_codigo;
END //

CREATE PROCEDURE sp_devolucion_reserva_obtener(IN p_id INT)
BEGIN
    SELECT r.id_reserva, er.nombre AS estado, r.fecha_inicio, r.fecha_fin,
           r.id_cliente, c.nombre AS cliente, r.total, r.anticipo, r.deposito_garantia,
           GREATEST(DATEDIFF(CURDATE(), r.fecha_fin), 0) AS dias_retraso_hoy
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    WHERE r.id_reserva = p_id;
END //

-- Equipos de la reserva con su lista de salida (para compararla al devolver)
CREATE PROCEDURE sp_devolucion_reserva_equipos(IN p_id INT)
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, ee.nombre AS estado_equipo,
           (SELECT COUNT(*) FROM lista_verificacion lv
             WHERE lv.id_reserva = p_id AND lv.id_equipo = e.id_equipo
               AND lv.tipo = 'Salida') AS salida_registrada,
           (SELECT COUNT(*) FROM lista_verificacion lv
             WHERE lv.id_reserva = p_id AND lv.id_equipo = e.id_equipo
               AND lv.tipo = 'Devolucion') AS devolucion_registrada,
           (SELECT lv.condicion FROM lista_verificacion lv
             WHERE lv.id_reserva = p_id AND lv.id_equipo = e.id_equipo AND lv.tipo = 'Salida'
             ORDER BY lv.id_lista DESC LIMIT 1) AS condicion_salida,
           (SELECT lv.accesorios FROM lista_verificacion lv
             WHERE lv.id_reserva = p_id AND lv.id_equipo = e.id_equipo AND lv.tipo = 'Salida'
             ORDER BY lv.id_lista DESC LIMIT 1) AS accesorios_salida
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo IN (SELECT dr.id_equipo FROM detalle_reserva dr WHERE dr.id_reserva = p_id)
    ORDER BY e.codigo;
END //

CREATE PROCEDURE sp_devolucion_listar()
BEGIN
    SELECT lv.id_lista, lv.id_reserva, lv.id_equipo, e.codigo, e.nombre AS equipo,
           lv.id_usuario, u.nombre AS responsable, lv.condicion, lv.fecha_hora,
           (SELECT COUNT(*) FROM foto f WHERE f.id_lista = lv.id_lista) AS total_fotos,
           (SELECT COUNT(*) FROM incidente i WHERE i.id_lista = lv.id_lista) AS total_incidentes
    FROM lista_verificacion lv
    JOIN equipo e ON e.id_equipo = lv.id_equipo
    JOIN usuario u ON u.id_usuario = lv.id_usuario
    WHERE lv.tipo = 'Devolucion'
    ORDER BY lv.id_lista DESC;
END //

CREATE PROCEDURE sp_devolucion_obtener(IN p_id_lista INT)
BEGIN
    SELECT lv.id_lista, lv.id_reserva, lv.id_equipo, e.codigo, e.nombre AS equipo,
           lv.id_usuario, u.nombre AS responsable, lv.tipo, lv.condicion,
           lv.accesorios, lv.observaciones, lv.fecha_hora
    FROM lista_verificacion lv
    JOIN equipo e ON e.id_equipo = lv.id_equipo
    JOIN usuario u ON u.id_usuario = lv.id_usuario
    WHERE lv.id_lista = p_id_lista AND lv.tipo = 'Devolucion';
END //

CREATE PROCEDURE sp_devolucion_fotos(IN p_id_lista INT)
BEGIN
    SELECT id_foto, id_lista, ruta FROM foto WHERE id_lista = p_id_lista ORDER BY id_foto;
END //

CREATE PROCEDURE sp_devolucion_agregar_foto(
    IN p_id_lista INT,
    IN p_ruta VARCHAR(255),
    IN p_id_usuario INT,
    OUT p_id_foto INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_id_foto = NULL;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    SET p_id_foto = NULL;
    START TRANSACTION;

    SELECT COUNT(*) INTO v_existe
    FROM lista_verificacion WHERE id_lista = p_id_lista AND tipo = 'Devolucion';

    IF v_existe = 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe una lista de devolucion con ese ID';
        LEAVE proc;
    END IF;

    INSERT INTO foto (id_lista, ruta) VALUES (p_id_lista, p_ruta);
    SET p_id_foto = LAST_INSERT_ID();

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Foto de devolucion agregada', 'Salida y devolucion',
            CONCAT('Lista ', p_id_lista, ', foto ', p_id_foto));

    COMMIT;
    SET p_mensaje = 'OK: foto registrada';
END //

-- Incidentes de una devolución, con el cargo que ya tengan
CREATE PROCEDURE sp_devolucion_incidentes(IN p_id_lista INT)
BEGIN
    SELECT i.id_incidente, i.tipo, i.descripcion, i.dias_retraso,
           c.id_cargo, c.concepto AS cargo_concepto, c.monto AS cargo_monto
    FROM incidente i
    LEFT JOIN cargo c ON c.id_incidente = i.id_incidente
    WHERE i.id_lista = p_id_lista
    ORDER BY i.id_incidente;
END //

-- =====================================================================
-- CU-15 · LIQUIDAR CARGOS Y DEPÓSITO
-- (la liquidación transaccional la hace sp_liquidacion_liquidar, más abajo)
-- =====================================================================

-- Resumen para ver el saldo antes (o después) de liquidar
CREATE PROCEDURE sp_liquidacion_resumen(IN p_id_reserva INT)
BEGIN
    SELECT r.id_reserva, er.nombre AS estado, r.fecha_inicio, r.fecha_fin,
           r.id_cliente, c.nombre AS cliente, c.saldo AS saldo_cliente,
           r.deposito_garantia,
           IFNULL((SELECT SUM(ca.monto) FROM cargo ca WHERE ca.id_reserva = r.id_reserva), 0) AS total_cargos,
           r.deposito_garantia
             - IFNULL((SELECT SUM(ca.monto) FROM cargo ca WHERE ca.id_reserva = r.id_reserva), 0) AS saldo_proyectado,
           (SELECT COUNT(DISTINCT dr.id_equipo) FROM detalle_reserva dr
             WHERE dr.id_reserva = r.id_reserva) AS equipos_total,
           (SELECT COUNT(DISTINCT dr.id_equipo) FROM detalle_reserva dr
             WHERE dr.id_reserva = r.id_reserva
               AND EXISTS (SELECT 1 FROM lista_verificacion lv
                            WHERE lv.id_reserva = dr.id_reserva AND lv.id_equipo = dr.id_equipo
                              AND lv.tipo = 'Salida')) AS equipos_salidos,
           (SELECT COUNT(DISTINCT dr.id_equipo) FROM detalle_reserva dr
             WHERE dr.id_reserva = r.id_reserva
               AND EXISTS (SELECT 1 FROM lista_verificacion lv
                            WHERE lv.id_reserva = dr.id_reserva AND lv.id_equipo = dr.id_equipo
                              AND lv.tipo = 'Devolucion')) AS equipos_devueltos,
           (SELECT COUNT(*) FROM liquidacion l WHERE l.id_reserva = r.id_reserva) AS liquidada
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    WHERE r.id_reserva = p_id_reserva;
END //

-- CU-15 · Liquida una reserva. Es sp_liquidar_reserva (02) con UN cambio:
-- solo exige devolucion de los equipos que SALIERON. Un equipo que nunca salio
-- (RN-06, salida incompleta autorizada por el Administrador) no bloquea la liquidacion.
--   saldo = deposito - cargos
--     saldo >= 0: se devuelve al cliente
--     saldo <  0: el cliente debe pagar la diferencia (queda en su saldo)
CREATE PROCEDURE sp_liquidacion_liquidar(
    IN p_id_reserva INT,
    IN p_id_usuario INT,
    OUT p_saldo DECIMAL(10,2),
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado_reserva VARCHAR(20) DEFAULT NULL;
    DECLARE v_id_cliente INT;
    DECLARE v_deposito DECIMAL(10,2) DEFAULT 0;
    DECLARE v_cargos DECIMAL(10,2) DEFAULT 0;
    DECLARE v_salidos INT DEFAULT 0;
    DECLARE v_sin_salir INT DEFAULT 0;
    DECLARE v_pendientes INT DEFAULT 0;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_saldo = NULL;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    SET p_saldo = NULL;
    START TRANSACTION;

    SELECT er.nombre, r.id_cliente, r.deposito_garantia
      INTO v_estado_reserva, v_id_cliente, v_deposito
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_estado_reserva IS NULL OR v_estado_reserva <> 'En curso' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva no existe o no esta En curso';
        LEAVE proc;
    END IF;

    IF EXISTS (SELECT 1 FROM liquidacion WHERE id_reserva = p_id_reserva) THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva ya fue liquidada';
        LEAVE proc;
    END IF;

    -- Equipos de la reserva que SI salieron
    SELECT COUNT(DISTINCT dr.id_equipo) INTO v_salidos
    FROM detalle_reserva dr
    WHERE dr.id_reserva = p_id_reserva
      AND EXISTS (SELECT 1 FROM lista_verificacion lv
                  WHERE lv.id_reserva = dr.id_reserva AND lv.id_equipo = dr.id_equipo
                    AND lv.tipo = 'Salida');

    IF v_salidos = 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: ningun equipo de la reserva ha salido';
        LEAVE proc;
    END IF;

    -- RN-06: un equipo que nunca salio solo se permite con autorizacion del Administrador
    SELECT COUNT(DISTINCT dr.id_equipo) INTO v_sin_salir
    FROM detalle_reserva dr
    WHERE dr.id_reserva = p_id_reserva
      AND NOT EXISTS (SELECT 1 FROM lista_verificacion lv
                      WHERE lv.id_reserva = dr.id_reserva AND lv.id_equipo = dr.id_equipo
                        AND lv.tipo = 'Salida');

    IF v_sin_salir > 0 AND NOT EXISTS (
           SELECT 1 FROM bitacora
           WHERE accion = 'Autorizacion salida incompleta'
             AND detalle LIKE CONCAT('Reserva ', p_id_reserva, ';%')) THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: ', v_sin_salir,
                               ' equipo(s) nunca salieron y la salida incompleta no fue autorizada (RN-06)');
        LEAVE proc;
    END IF;

    -- Los que salieron deben estar devueltos
    SELECT COUNT(DISTINCT dr.id_equipo) INTO v_pendientes
    FROM detalle_reserva dr
    WHERE dr.id_reserva = p_id_reserva
      AND EXISTS (SELECT 1 FROM lista_verificacion lv
                  WHERE lv.id_reserva = dr.id_reserva AND lv.id_equipo = dr.id_equipo
                    AND lv.tipo = 'Salida')
      AND NOT EXISTS (SELECT 1 FROM lista_verificacion lv
                      WHERE lv.id_reserva = dr.id_reserva AND lv.id_equipo = dr.id_equipo
                        AND lv.tipo = 'Devolucion');

    IF v_pendientes > 0 THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: faltan ', v_pendientes, ' equipo(s) por devolver');
        LEAVE proc;
    END IF;

    SELECT IFNULL(SUM(monto), 0) INTO v_cargos
    FROM cargo WHERE id_reserva = p_id_reserva;

    SET p_saldo = v_deposito - v_cargos;

    INSERT INTO liquidacion (id_reserva, id_usuario, total_cargos, deposito, saldo)
    VALUES (p_id_reserva, p_id_usuario, v_cargos, v_deposito, p_saldo);

    IF p_saldo < 0 THEN
        UPDATE cliente SET saldo = saldo + ABS(p_saldo) WHERE id_cliente = v_id_cliente;
    END IF;

    UPDATE reserva
    SET id_estado_reserva = (SELECT id_estado_reserva FROM estado_reserva WHERE nombre = 'Finalizada')
    WHERE id_reserva = p_id_reserva;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Liquidacion de reserva', 'Depositos y cargos',
            CONCAT('Reserva ', p_id_reserva, ', saldo ', p_saldo));

    COMMIT;
    SET p_mensaje = 'OK: reserva liquidada y finalizada';
END //

-- Incidentes de la reserva (daño, faltante, retraso) y si ya tienen cargo
CREATE PROCEDURE sp_liquidacion_incidentes(IN p_id_reserva INT)
BEGIN
    SELECT i.id_incidente, i.id_lista, i.id_equipo, e.codigo, e.nombre AS equipo,
           i.tipo, i.descripcion, i.dias_retraso, e.costo_adquisicion,
           c.id_cargo, c.monto AS monto_cargo,
           CASE WHEN i.tipo = 'Dano'
                THEN (SELECT m.costo FROM mantenimiento m
                       WHERE m.id_equipo = i.id_equipo AND m.tipo = 'Correctivo'
                       ORDER BY m.id_mantenimiento DESC LIMIT 1)
                ELSE NULL END AS costo_reparacion_registrado
    FROM incidente i
    JOIN lista_verificacion lv ON lv.id_lista = i.id_lista
    JOIN equipo e ON e.id_equipo = i.id_equipo
    LEFT JOIN cargo c ON c.id_incidente = i.id_incidente
    WHERE lv.id_reserva = p_id_reserva
    ORDER BY i.id_incidente;
END //

CREATE PROCEDURE sp_liquidacion_cargos(IN p_id_reserva INT)
BEGIN
    SELECT c.id_cargo, c.id_incidente, i.tipo AS tipo_incidente, c.concepto, c.monto
    FROM cargo c
    LEFT JOIN incidente i ON i.id_incidente = c.id_incidente
    WHERE c.id_reserva = p_id_reserva
    ORDER BY c.id_cargo;
END //

CREATE PROCEDURE sp_liquidacion_pagos(IN p_id_reserva INT)
BEGIN
    SELECT p.id_pago, p.tipo, p.monto, p.forma_pago, p.fecha_hora, u.nombre AS registrado_por
    FROM pago p
    JOIN usuario u ON u.id_usuario = p.id_usuario
    WHERE p.id_reserva = p_id_reserva AND p.tipo IN ('Cargo', 'Liquidacion')
    ORDER BY p.id_pago;
END //

CREATE PROCEDURE sp_liquidacion_listar()
BEGIN
    SELECT l.id_liquidacion, l.id_reserva, c.nombre AS cliente, l.total_cargos, l.deposito,
           l.saldo, l.fecha_hora
    FROM liquidacion l
    JOIN reserva r ON r.id_reserva = l.id_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    ORDER BY l.id_liquidacion DESC;
END //

CREATE PROCEDURE sp_liquidacion_obtener_por_id(IN p_id INT)
BEGIN
    SELECT l.id_liquidacion, l.id_reserva, c.nombre AS cliente, l.id_usuario,
           u.nombre AS liquidado_por, l.total_cargos, l.deposito, l.saldo, l.fecha_hora
    FROM liquidacion l
    JOIN reserva r ON r.id_reserva = l.id_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    JOIN usuario u ON u.id_usuario = l.id_usuario
    WHERE l.id_liquidacion = p_id;
END //

CREATE PROCEDURE sp_liquidacion_obtener_por_reserva(IN p_id_reserva INT)
BEGIN
    SELECT l.id_liquidacion, l.id_reserva, c.nombre AS cliente, l.id_usuario,
           u.nombre AS liquidado_por, l.total_cargos, l.deposito, l.saldo, l.fecha_hora
    FROM liquidacion l
    JOIN reserva r ON r.id_reserva = l.id_reserva
    JOIN cliente c ON c.id_cliente = r.id_cliente
    JOIN usuario u ON u.id_usuario = l.id_usuario
    WHERE l.id_reserva = p_id_reserva;
END //

CREATE PROCEDURE sp_liquidacion_cargo_obtener(IN p_id_cargo INT)
BEGIN
    SELECT c.id_cargo, c.id_reserva, c.id_incidente, c.concepto, c.monto,
           i.tipo AS tipo_incidente
    FROM cargo c
    LEFT JOIN incidente i ON i.id_incidente = c.id_incidente
    WHERE c.id_cargo = p_id_cargo;
END //

-- RN-09 y A3: registra el cargo por daño o faltante (el de retraso lo genera la devolución)
CREATE PROCEDURE sp_liquidacion_cargo_registrar(
    IN p_id_reserva INT,
    IN p_id_incidente INT,
    IN p_concepto VARCHAR(100),
    IN p_monto DECIMAL(10,2),
    IN p_id_usuario INT,
    OUT p_id_cargo INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_tipo_inc VARCHAR(15) DEFAULT NULL;
    DECLARE v_costo_adq DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_pertenece INT DEFAULT 0;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_id_cargo = NULL;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    SET p_id_cargo = NULL;
    START TRANSACTION;

    SELECT er.nombre INTO v_estado
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_estado IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva no existe';
        LEAVE proc;
    END IF;

    IF v_estado <> 'En curso' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: solo se registran cargos en una reserva En curso (estado: ', v_estado, ')');
        LEAVE proc;
    END IF;

    IF p_monto IS NULL OR p_monto <= 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el monto debe ser mayor a 0';
        LEAVE proc;
    END IF;

    IF p_id_incidente IS NOT NULL THEN
        SELECT COUNT(*) INTO v_pertenece
        FROM incidente i
        JOIN lista_verificacion lv ON lv.id_lista = i.id_lista
        WHERE i.id_incidente = p_id_incidente AND lv.id_reserva = p_id_reserva;

        IF v_pertenece = 0 THEN
            ROLLBACK;
            SET p_mensaje = 'ERROR: el incidente no existe o no pertenece a esta reserva';
            LEAVE proc;
        END IF;

        SELECT i.tipo, e.costo_adquisicion INTO v_tipo_inc, v_costo_adq
        FROM incidente i
        JOIN equipo e ON e.id_equipo = i.id_equipo
        WHERE i.id_incidente = p_id_incidente;

        IF v_tipo_inc = 'Retraso' THEN
            ROLLBACK;
            SET p_mensaje = 'ERROR: el cargo por retraso se genera automaticamente en la devolucion';
            LEAVE proc;
        END IF;

        IF EXISTS (SELECT 1 FROM cargo WHERE id_incidente = p_id_incidente) THEN
            ROLLBACK;
            SET p_mensaje = 'ERROR: el incidente ya tiene un cargo; use el ajuste de cargo';
            LEAVE proc;
        END IF;

        -- RN-09: el cargo no puede pasar del costo de adquisición del equipo
        IF p_monto > v_costo_adq THEN
            ROLLBACK;
            SET p_mensaje = CONCAT('ERROR: el cargo no puede pasar del costo de adquisicion del equipo (', v_costo_adq, ')');
            LEAVE proc;
        END IF;
    END IF;

    INSERT INTO cargo (id_reserva, id_incidente, concepto, monto)
    VALUES (p_id_reserva, p_id_incidente, p_concepto, p_monto);
    SET p_id_cargo = LAST_INSERT_ID();

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Cargo registrado', 'Depositos y cargos',
            CONCAT('Reserva ', p_id_reserva, ', cargo ', p_id_cargo, ', monto ', p_monto));

    COMMIT;
    SET p_mensaje = 'OK: cargo registrado';
END //

-- A3: el Administrador ajusta un cargo cuestionado por el cliente (con bitácora)
CREATE PROCEDURE sp_liquidacion_cargo_ajustar(
    IN p_id_cargo INT,
    IN p_monto DECIMAL(10,2),
    IN p_motivo VARCHAR(200),
    IN p_id_usuario INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_id_reserva INT DEFAULT NULL;
    DECLARE v_monto_ant DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_tipo_inc VARCHAR(15) DEFAULT NULL;
    DECLARE v_costo_adq DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    START TRANSACTION;

    SELECT c.id_reserva, c.monto INTO v_id_reserva, v_monto_ant
    FROM cargo c WHERE c.id_cargo = p_id_cargo;

    IF v_id_reserva IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe un cargo con ese ID';
        LEAVE proc;
    END IF;

    -- Bloquea la reserva (igual que sp_liquidar_reserva) para no ajustar a mitad de una liquidación
    SELECT er.nombre INTO v_estado
    FROM reserva r
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE r.id_reserva = v_id_reserva
    FOR UPDATE;

    IF v_estado <> 'En curso' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: no se puede ajustar un cargo de una reserva ', v_estado, '; ya fue liquidada o cerrada');
        LEAVE proc;
    END IF;

    IF p_monto IS NULL OR p_monto < 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el monto no puede ser negativo';
        LEAVE proc;
    END IF;

    SELECT i.tipo, e.costo_adquisicion INTO v_tipo_inc, v_costo_adq
    FROM cargo c
    JOIN incidente i ON i.id_incidente = c.id_incidente
    JOIN equipo e ON e.id_equipo = i.id_equipo
    WHERE c.id_cargo = p_id_cargo;

    IF v_tipo_inc IN ('Dano', 'Faltante') AND p_monto > v_costo_adq THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el cargo no puede pasar del costo de adquisicion del equipo (', v_costo_adq, ')');
        LEAVE proc;
    END IF;

    UPDATE cargo SET monto = p_monto WHERE id_cargo = p_id_cargo;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Cargo ajustado', 'Depositos y cargos',
            CONCAT('Reserva ', v_id_reserva, ', cargo ', p_id_cargo, ': ', v_monto_ant,
                   ' -> ', p_monto, '; motivo: ', p_motivo));

    COMMIT;
    SET p_mensaje = 'OK: cargo ajustado';
END //

-- Paso 5 del CU-15: registra la devolución del saldo o el cobro adicional.
--   saldo > 0  -> se devuelve al cliente: pago tipo 'Liquidacion'.
--   saldo < 0  -> el cliente paga lo que debe: pago tipo 'Cargo' y baja el saldo del cliente.
CREATE PROCEDURE sp_liquidacion_registrar_pago(
    IN p_id_reserva INT,
    IN p_id_usuario INT,
    IN p_forma_pago VARCHAR(30),
    OUT p_id_pago INT,
    OUT p_tipo VARCHAR(20),
    OUT p_monto DECIMAL(10,2),
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_saldo DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_id_cliente INT DEFAULT NULL;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_id_pago = NULL;
        SET p_tipo = NULL;
        SET p_monto = NULL;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    SET p_id_pago = NULL;
    SET p_tipo = NULL;
    SET p_monto = NULL;
    START TRANSACTION;

    SELECT r.id_cliente INTO v_id_cliente
    FROM reserva r WHERE r.id_reserva = p_id_reserva
    FOR UPDATE;

    IF v_id_cliente IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva no existe';
        LEAVE proc;
    END IF;

    SELECT COUNT(*), MAX(l.saldo) INTO v_existe, v_saldo
    FROM liquidacion l WHERE l.id_reserva = p_id_reserva;

    IF v_existe = 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la reserva aun no ha sido liquidada';
        LEAVE proc;
    END IF;

    IF EXISTS (SELECT 1 FROM pago WHERE id_reserva = p_id_reserva AND tipo IN ('Cargo', 'Liquidacion')) THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el saldo de esta reserva ya fue registrado';
        LEAVE proc;
    END IF;

    IF v_saldo = 0 THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: la liquidacion no tiene saldo por devolver ni por cobrar';
        LEAVE proc;
    END IF;

    IF v_saldo > 0 THEN
        SET p_tipo = 'Liquidacion';
        SET p_monto = v_saldo;
    ELSE
        SET p_tipo = 'Cargo';
        SET p_monto = ABS(v_saldo);
        UPDATE cliente SET saldo = GREATEST(saldo - p_monto, 0) WHERE id_cliente = v_id_cliente;
    END IF;

    INSERT INTO pago (id_reserva, id_usuario, tipo, monto, forma_pago)
    VALUES (p_id_reserva, p_id_usuario, p_tipo, p_monto, p_forma_pago);
    SET p_id_pago = LAST_INSERT_ID();

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario,
            IF(v_saldo > 0, 'Devolucion de saldo al cliente', 'Cobro de saldo pendiente'),
            'Depositos y cargos',
            CONCAT('Reserva ', p_id_reserva, ', pago ', p_id_pago, ', monto ', p_monto));

    COMMIT;
    SET p_mensaje = 'OK: pago registrado';
END //

-- =====================================================================
-- CU-16 y CU-17 · MANTENIMIENTO
-- =====================================================================
CREATE PROCEDURE sp_mantenimiento_listar()
BEGIN
    SELECT m.id_mantenimiento, m.id_equipo, e.codigo, e.nombre AS equipo, m.tipo, m.criterio,
           m.dias_uso_limite, m.fecha_inicio, m.fecha_fin, m.costo, m.estado,
           m.id_proveedor, p.nombre AS proveedor
    FROM mantenimiento m
    JOIN equipo e ON e.id_equipo = m.id_equipo
    LEFT JOIN proveedor p ON p.id_proveedor = m.id_proveedor
    ORDER BY m.id_mantenimiento DESC;
END //

CREATE PROCEDURE sp_mantenimiento_obtener_por_id(IN p_id INT)
BEGIN
    SELECT m.id_mantenimiento, m.id_equipo, e.codigo, e.nombre AS equipo,
           ee.nombre AS estado_equipo, e.costo_adquisicion, e.dias_uso_acumulados,
           m.tipo, m.criterio, m.dias_uso_limite, m.fecha_inicio, m.fecha_fin, m.falla,
           m.costo, m.estado, m.id_proveedor, p.nombre AS proveedor
    FROM mantenimiento m
    JOIN equipo e ON e.id_equipo = m.id_equipo
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    LEFT JOIN proveedor p ON p.id_proveedor = m.id_proveedor
    WHERE m.id_mantenimiento = p_id;
END //

-- Historial de un equipo; "costo_acumulado" se calcula en el modelo con estas filas
CREATE PROCEDURE sp_mantenimiento_historial_equipo(IN p_id_equipo INT)
BEGIN
    SELECT m.id_mantenimiento, m.tipo, m.criterio, m.dias_uso_limite, m.fecha_inicio,
           m.fecha_fin, m.falla, m.costo, m.estado, m.id_proveedor, p.nombre AS proveedor
    FROM mantenimiento m
    LEFT JOIN proveedor p ON p.id_proveedor = m.id_proveedor
    WHERE m.id_equipo = p_id_equipo
    ORDER BY m.id_mantenimiento DESC;
END //

CREATE PROCEDURE sp_mantenimiento_equipo_obtener(IN p_id_equipo INT)
BEGIN
    SELECT e.id_equipo, e.codigo, e.nombre, ee.nombre AS estado,
           e.costo_adquisicion, e.dias_uso_acumulados
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo = p_id_equipo;
END //

CREATE PROCEDURE sp_mantenimiento_proveedor_listar()
BEGIN
    SELECT id_proveedor, nombre, telefono, correo FROM proveedor ORDER BY nombre;
END //

CREATE PROCEDURE sp_mantenimiento_proveedor_obtener(IN p_id INT)
BEGIN
    SELECT id_proveedor, nombre, telefono, correo FROM proveedor WHERE id_proveedor = p_id;
END //

CREATE PROCEDURE sp_mantenimiento_proveedor_duplicado(IN p_nombre VARCHAR(100))
BEGIN
    SELECT id_proveedor FROM proveedor WHERE nombre = p_nombre LIMIT 1;
END //

CREATE PROCEDURE sp_mantenimiento_proveedor_registrar(
    IN p_nombre VARCHAR(100),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(100)
)
BEGIN
    INSERT INTO proveedor (nombre, telefono, correo) VALUES (p_nombre, p_telefono, p_correo);
    SELECT LAST_INSERT_ID() AS id_proveedor;
END //

-- CU-16: programa un mantenimiento preventivo (por fecha o por días de uso)
CREATE PROCEDURE sp_mantenimiento_programar(
    IN p_id_equipo INT,
    IN p_id_usuario INT,
    IN p_criterio VARCHAR(10),
    IN p_dias_uso_limite INT,
    IN p_fecha_inicio DATE,
    IN p_fecha_fin DATE,
    IN p_id_proveedor INT,
    IN p_observaciones TEXT,
    OUT p_id_mantenimiento INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_id_conf INT DEFAULT NULL;
    DECLARE v_ini_conf DATE DEFAULT NULL;
    DECLARE v_fin_conf DATE DEFAULT NULL;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_id_mantenimiento = NULL;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    SET p_id_mantenimiento = NULL;

    IF p_criterio IS NULL OR p_criterio NOT IN ('Fecha', 'Uso') THEN
        SET p_mensaje = 'ERROR: el criterio debe ser Fecha o Uso';
        LEAVE proc;
    END IF;
    IF p_criterio = 'Uso' AND (p_dias_uso_limite IS NULL OR p_dias_uso_limite <= 0) THEN
        SET p_mensaje = 'ERROR: con criterio Uso debe indicar los dias de uso limite (mayor a 0)';
        LEAVE proc;
    END IF;
    IF p_fecha_inicio IS NULL OR p_fecha_fin IS NULL OR p_fecha_inicio > p_fecha_fin THEN
        SET p_mensaje = 'ERROR: rango de fechas invalido';
        LEAVE proc;
    END IF;
    IF p_fecha_inicio < CURDATE() THEN
        SET p_mensaje = 'ERROR: la fecha de inicio no puede ser anterior a hoy';
        LEAVE proc;
    END IF;
    IF p_id_proveedor IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM proveedor WHERE id_proveedor = p_id_proveedor) THEN
        SET p_mensaje = 'ERROR: el proveedor indicado no existe';
        LEAVE proc;
    END IF;

    START TRANSACTION;

    SELECT ee.nombre INTO v_estado
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo = p_id_equipo
    FOR UPDATE;

    IF v_estado IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el equipo no existe';
        LEAVE proc;
    END IF;

    IF v_estado = 'Baja' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el equipo esta dado de baja';
        LEAVE proc;
    END IF;

    -- A2: equipo ya en mantenimiento
    IF v_estado = 'Mantenimiento' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el equipo ya esta en mantenimiento';
        LEAVE proc;
    END IF;

    -- Otro mantenimiento programado o en proceso que se cruza
    SELECT m.id_mantenimiento INTO v_id_conf
    FROM mantenimiento m
    WHERE m.id_equipo = p_id_equipo
      AND m.estado IN ('Programado', 'En proceso')
      AND m.fecha_inicio <= p_fecha_fin
      AND IFNULL(m.fecha_fin, '9999-12-31') >= p_fecha_inicio
    LIMIT 1;

    IF v_id_conf IS NOT NULL THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el equipo ya tiene el mantenimiento #', v_id_conf, ' programado o en proceso en esas fechas');
        LEAVE proc;
    END IF;

    -- A1: choca con una reserva Confirmada o En curso -> se propone otra fecha
    SELECT r.id_reserva, r.fecha_inicio, r.fecha_fin INTO v_id_conf, v_ini_conf, v_fin_conf
    FROM reserva r
    JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE dr.id_equipo = p_id_equipo
      AND er.nombre IN ('Confirmada', 'En curso')
      AND r.fecha_inicio <= p_fecha_fin
      AND r.fecha_fin >= p_fecha_inicio
    ORDER BY r.fecha_fin DESC
    LIMIT 1;

    IF v_ini_conf IS NOT NULL THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: choca con la reserva #', v_id_conf, ' (', v_ini_conf, ' a ', v_fin_conf,
                               '). Fecha sugerida: a partir del ', DATE_ADD(v_fin_conf, INTERVAL 1 DAY));
        LEAVE proc;
    END IF;

    INSERT INTO mantenimiento (id_equipo, id_proveedor, tipo, criterio, dias_uso_limite,
                               fecha_inicio, fecha_fin, falla, costo, estado)
    VALUES (p_id_equipo, p_id_proveedor, 'Preventivo', p_criterio,
            IF(p_criterio = 'Uso', p_dias_uso_limite, NULL),
            p_fecha_inicio, p_fecha_fin, p_observaciones, 0, 'Programado');
    SET p_id_mantenimiento = LAST_INSERT_ID();

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Mantenimiento preventivo programado', 'Mantenimiento',
            CONCAT('Mantenimiento ', p_id_mantenimiento, ', equipo ', p_id_equipo,
                   ', ', p_fecha_inicio, ' a ', p_fecha_fin));

    COMMIT;
    SET p_mensaje = 'OK: mantenimiento preventivo programado';
END //

-- CU-17: registra un mantenimiento correctivo para un equipo que ya está en Mantenimiento
CREATE PROCEDURE sp_mantenimiento_registrar_correctivo(
    IN p_id_equipo INT,
    IN p_id_usuario INT,
    IN p_id_proveedor INT,
    IN p_falla TEXT,
    IN p_fecha_inicio DATE,
    OUT p_id_mantenimiento INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_abierto INT DEFAULT NULL;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_id_mantenimiento = NULL;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    SET p_id_mantenimiento = NULL;

    IF p_falla IS NULL OR TRIM(p_falla) = '' THEN
        SET p_mensaje = 'ERROR: debe describir la falla';
        LEAVE proc;
    END IF;
    IF p_fecha_inicio IS NULL OR p_fecha_inicio > CURDATE() THEN
        SET p_mensaje = 'ERROR: la fecha de ingreso es invalida (no puede ser futura)';
        LEAVE proc;
    END IF;
    IF p_id_proveedor IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM proveedor WHERE id_proveedor = p_id_proveedor) THEN
        SET p_mensaje = 'ERROR: el proveedor indicado no existe';
        LEAVE proc;
    END IF;

    START TRANSACTION;

    SELECT ee.nombre INTO v_estado
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo = p_id_equipo
    FOR UPDATE;

    IF v_estado IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el equipo no existe';
        LEAVE proc;
    END IF;

    -- Precondición del CU-17
    IF v_estado <> 'Mantenimiento' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el equipo debe estar en Mantenimiento para registrar un correctivo (estado: ', v_estado, ')');
        LEAVE proc;
    END IF;

    SELECT m.id_mantenimiento INTO v_abierto
    FROM mantenimiento m
    WHERE m.id_equipo = p_id_equipo AND m.tipo = 'Correctivo' AND m.estado = 'En proceso'
    LIMIT 1;

    IF v_abierto IS NOT NULL THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el equipo ya tiene el correctivo #', v_abierto, ' en proceso; complete sus datos con PUT mantenimiento/', v_abierto);
        LEAVE proc;
    END IF;

    INSERT INTO mantenimiento (id_equipo, id_proveedor, tipo, fecha_inicio, falla, costo, estado)
    VALUES (p_id_equipo, p_id_proveedor, 'Correctivo', p_fecha_inicio, p_falla, 0, 'En proceso');
    SET p_id_mantenimiento = LAST_INSERT_ID();

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Mantenimiento correctivo registrado', 'Mantenimiento',
            CONCAT('Mantenimiento ', p_id_mantenimiento, ', equipo ', p_id_equipo));

    COMMIT;
    SET p_mensaje = 'OK: mantenimiento correctivo registrado';
END //

-- Actualiza los datos de un mantenimiento abierto.
--   Programado: puede cambiar todo (el preventivo se revalida contra reservas).
--   En proceso: solo proveedor y falla/observaciones.
CREATE PROCEDURE sp_mantenimiento_actualizar(
    IN p_id_mantenimiento INT,
    IN p_id_usuario INT,
    IN p_id_proveedor INT,
    IN p_criterio VARCHAR(10),
    IN p_dias_uso_limite INT,
    IN p_fecha_inicio DATE,
    IN p_fecha_fin DATE,
    IN p_falla TEXT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_id_equipo INT DEFAULT NULL;
    DECLARE v_tipo VARCHAR(12) DEFAULT NULL;
    DECLARE v_estado VARCHAR(15) DEFAULT NULL;
    DECLARE v_id_conf INT DEFAULT NULL;
    DECLARE v_ini_conf DATE DEFAULT NULL;
    DECLARE v_fin_conf DATE DEFAULT NULL;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    IF p_id_proveedor IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM proveedor WHERE id_proveedor = p_id_proveedor) THEN
        SET p_mensaje = 'ERROR: el proveedor indicado no existe';
        LEAVE proc;
    END IF;

    START TRANSACTION;

    SELECT m.id_equipo, m.tipo, m.estado INTO v_id_equipo, v_tipo, v_estado
    FROM mantenimiento m WHERE m.id_mantenimiento = p_id_mantenimiento
    FOR UPDATE;

    IF v_id_equipo IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe un mantenimiento con ese ID';
        LEAVE proc;
    END IF;

    IF v_estado NOT IN ('Programado', 'En proceso') THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: un mantenimiento ', v_estado, ' ya no se puede modificar');
        LEAVE proc;
    END IF;

    IF v_tipo = 'Correctivo' AND (p_falla IS NULL OR TRIM(p_falla) = '') THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: debe describir la falla';
        LEAVE proc;
    END IF;

    IF v_estado = 'En proceso' THEN
        UPDATE mantenimiento
        SET id_proveedor = p_id_proveedor, falla = p_falla
        WHERE id_mantenimiento = p_id_mantenimiento;
    ELSE
        -- Programado (solo puede ser Preventivo)
        IF p_criterio IS NULL OR p_criterio NOT IN ('Fecha', 'Uso') THEN
            ROLLBACK;
            SET p_mensaje = 'ERROR: el criterio debe ser Fecha o Uso';
            LEAVE proc;
        END IF;
        IF p_criterio = 'Uso' AND (p_dias_uso_limite IS NULL OR p_dias_uso_limite <= 0) THEN
            ROLLBACK;
            SET p_mensaje = 'ERROR: con criterio Uso debe indicar los dias de uso limite (mayor a 0)';
            LEAVE proc;
        END IF;
        IF p_fecha_inicio IS NULL OR p_fecha_fin IS NULL OR p_fecha_inicio > p_fecha_fin THEN
            ROLLBACK;
            SET p_mensaje = 'ERROR: rango de fechas invalido';
            LEAVE proc;
        END IF;
        IF p_fecha_inicio < CURDATE() THEN
            ROLLBACK;
            SET p_mensaje = 'ERROR: la fecha de inicio no puede ser anterior a hoy';
            LEAVE proc;
        END IF;

        SELECT m.id_mantenimiento INTO v_id_conf
        FROM mantenimiento m
        WHERE m.id_equipo = v_id_equipo
          AND m.id_mantenimiento <> p_id_mantenimiento
          AND m.estado IN ('Programado', 'En proceso')
          AND m.fecha_inicio <= p_fecha_fin
          AND IFNULL(m.fecha_fin, '9999-12-31') >= p_fecha_inicio
        LIMIT 1;

        IF v_id_conf IS NOT NULL THEN
            ROLLBACK;
            SET p_mensaje = CONCAT('ERROR: el equipo ya tiene el mantenimiento #', v_id_conf, ' programado o en proceso en esas fechas');
            LEAVE proc;
        END IF;

        SELECT r.id_reserva, r.fecha_inicio, r.fecha_fin INTO v_id_conf, v_ini_conf, v_fin_conf
        FROM reserva r
        JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva
        JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
        WHERE dr.id_equipo = v_id_equipo
          AND er.nombre IN ('Confirmada', 'En curso')
          AND r.fecha_inicio <= p_fecha_fin
          AND r.fecha_fin >= p_fecha_inicio
        ORDER BY r.fecha_fin DESC
        LIMIT 1;

        IF v_ini_conf IS NOT NULL THEN
            ROLLBACK;
            SET p_mensaje = CONCAT('ERROR: choca con la reserva #', v_id_conf, ' (', v_ini_conf, ' a ', v_fin_conf,
                                   '). Fecha sugerida: a partir del ', DATE_ADD(v_fin_conf, INTERVAL 1 DAY));
            LEAVE proc;
        END IF;

        UPDATE mantenimiento
        SET id_proveedor = p_id_proveedor, criterio = p_criterio,
            dias_uso_limite = IF(p_criterio = 'Uso', p_dias_uso_limite, NULL),
            fecha_inicio = p_fecha_inicio, fecha_fin = p_fecha_fin, falla = p_falla
        WHERE id_mantenimiento = p_id_mantenimiento;
    END IF;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Mantenimiento actualizado', 'Mantenimiento',
            CONCAT('Mantenimiento ', p_id_mantenimiento, ', equipo ', v_id_equipo));

    COMMIT;
    SET p_mensaje = 'OK: mantenimiento actualizado';
END //

-- Inicia un mantenimiento programado: el equipo pasa a Mantenimiento (RN-01)
CREATE PROCEDURE sp_mantenimiento_iniciar(
    IN p_id_mantenimiento INT,
    IN p_id_usuario INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_id_equipo INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(15) DEFAULT NULL;
    DECLARE v_fecha_ini DATE DEFAULT NULL;
    DECLARE v_estado_equipo VARCHAR(20) DEFAULT NULL;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    START TRANSACTION;

    SELECT m.id_equipo, m.estado, m.fecha_inicio INTO v_id_equipo, v_estado, v_fecha_ini
    FROM mantenimiento m WHERE m.id_mantenimiento = p_id_mantenimiento
    FOR UPDATE;

    IF v_id_equipo IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe un mantenimiento con ese ID';
        LEAVE proc;
    END IF;

    IF v_estado <> 'Programado' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: solo se puede iniciar un mantenimiento Programado (estado: ', v_estado, ')');
        LEAVE proc;
    END IF;

    IF v_fecha_ini > CURDATE() THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el mantenimiento esta programado para el ', v_fecha_ini, '; aun no se puede iniciar');
        LEAVE proc;
    END IF;

    SELECT ee.nombre INTO v_estado_equipo
    FROM equipo e
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    WHERE e.id_equipo = v_id_equipo
    FOR UPDATE;

    IF v_estado_equipo <> 'Disponible' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el equipo debe estar Disponible para iniciar el mantenimiento (estado: ', v_estado_equipo, ')');
        LEAVE proc;
    END IF;

    UPDATE mantenimiento SET estado = 'En proceso' WHERE id_mantenimiento = p_id_mantenimiento;

    UPDATE equipo
    SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Mantenimiento')
    WHERE id_equipo = v_id_equipo;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Mantenimiento iniciado', 'Mantenimiento',
            CONCAT('Mantenimiento ', p_id_mantenimiento, ', equipo ', v_id_equipo));

    COMMIT;
    SET p_mensaje = 'OK: mantenimiento iniciado; el equipo paso a Mantenimiento';
END //

-- CU-17: termina el mantenimiento, registra costo y fecha de salida y devuelve el equipo a Disponible
CREATE PROCEDURE sp_mantenimiento_finalizar(
    IN p_id_mantenimiento INT,
    IN p_id_usuario INT,
    IN p_costo DECIMAL(10,2),
    IN p_fecha_fin DATE,
    IN p_id_proveedor INT,
    IN p_autorizado TINYINT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_id_equipo INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(15) DEFAULT NULL;
    DECLARE v_fecha_ini DATE DEFAULT NULL;
    DECLARE v_costo_adq DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_otros INT DEFAULT 0;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    IF p_costo IS NULL OR p_costo < 0 THEN
        SET p_mensaje = 'ERROR: el costo debe ser un numero mayor o igual a 0';
        LEAVE proc;
    END IF;
    IF p_id_proveedor IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM proveedor WHERE id_proveedor = p_id_proveedor) THEN
        SET p_mensaje = 'ERROR: el proveedor indicado no existe';
        LEAVE proc;
    END IF;

    START TRANSACTION;

    SELECT m.id_equipo, m.estado, m.fecha_inicio INTO v_id_equipo, v_estado, v_fecha_ini
    FROM mantenimiento m WHERE m.id_mantenimiento = p_id_mantenimiento
    FOR UPDATE;

    IF v_id_equipo IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe un mantenimiento con ese ID';
        LEAVE proc;
    END IF;

    IF v_estado = 'Programado' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: el mantenimiento aun no se ha iniciado';
        LEAVE proc;
    END IF;
    IF v_estado <> 'En proceso' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el mantenimiento ya esta ', v_estado);
        LEAVE proc;
    END IF;

    IF p_fecha_fin IS NULL OR p_fecha_fin < v_fecha_ini THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: la fecha de salida no puede ser anterior a la de ingreso (', v_fecha_ini, ')');
        LEAVE proc;
    END IF;

    -- A2 (CU-17): costo mayor al límite requiere autorización del Administrador.
    -- Límite = costo de adquisición del equipo (RN-09).
    SELECT e.costo_adquisicion INTO v_costo_adq FROM equipo e WHERE e.id_equipo = v_id_equipo FOR UPDATE;
    IF p_costo > v_costo_adq AND IFNULL(p_autorizado, 0) <> 1 THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el costo supera el limite (', v_costo_adq, '); requiere autorizacion del Administrador');
        LEAVE proc;
    END IF;

    UPDATE mantenimiento
    SET estado = 'Finalizado', costo = p_costo, fecha_fin = p_fecha_fin,
        id_proveedor = IFNULL(p_id_proveedor, id_proveedor)
    WHERE id_mantenimiento = p_id_mantenimiento;

    -- RN-07: el equipo vuelve a Disponible solo si no le queda otro mantenimiento en proceso
    SELECT COUNT(*) INTO v_otros
    FROM mantenimiento
    WHERE id_equipo = v_id_equipo AND estado = 'En proceso';

    IF v_otros = 0 THEN
        UPDATE equipo
        SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Disponible')
        WHERE id_equipo = v_id_equipo
          AND id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Mantenimiento');
    END IF;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Mantenimiento finalizado', 'Mantenimiento',
            CONCAT('Mantenimiento ', p_id_mantenimiento, ', equipo ', v_id_equipo, ', costo ', p_costo));

    COMMIT;
    SET p_mensaje = IF(v_otros = 0,
                       'OK: mantenimiento finalizado; el equipo quedo Disponible',
                       'OK: mantenimiento finalizado; el equipo sigue en Mantenimiento por otro mantenimiento en proceso');
END //

-- Cancela un mantenimiento que todavía no empezó
CREATE PROCEDURE sp_mantenimiento_cancelar(
    IN p_id_mantenimiento INT,
    IN p_id_usuario INT,
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_id_equipo INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(15) DEFAULT NULL;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    START TRANSACTION;

    SELECT m.id_equipo, m.estado INTO v_id_equipo, v_estado
    FROM mantenimiento m WHERE m.id_mantenimiento = p_id_mantenimiento
    FOR UPDATE;

    IF v_id_equipo IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe un mantenimiento con ese ID';
        LEAVE proc;
    END IF;

    IF v_estado <> 'Programado' THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: solo se puede cancelar un mantenimiento Programado (estado: ', v_estado, ')');
        LEAVE proc;
    END IF;

    UPDATE mantenimiento SET estado = 'Cancelado' WHERE id_mantenimiento = p_id_mantenimiento;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Mantenimiento cancelado', 'Mantenimiento',
            CONCAT('Mantenimiento ', p_id_mantenimiento, ', equipo ', v_id_equipo));

    COMMIT;
    SET p_mensaje = 'OK: mantenimiento cancelado';
END //

-- A1 (CU-17): reparación no viable -> el Administrador da de baja el equipo
CREATE PROCEDURE sp_mantenimiento_dar_baja(
    IN p_id_mantenimiento INT,
    IN p_id_usuario INT,
    IN p_motivo VARCHAR(200),
    OUT p_mensaje VARCHAR(200)
)
proc: BEGIN
    DECLARE v_id_equipo INT DEFAULT NULL;
    DECLARE v_estado VARCHAR(15) DEFAULT NULL;
    DECLARE v_tipo VARCHAR(12) DEFAULT NULL;
    DECLARE v_reservas INT DEFAULT 0;
    DECLARE v_err TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_mensaje = LEFT(CONCAT('ERROR: no se registro ningun cambio | ', IFNULL(v_err, '')), 200);
    END;

    START TRANSACTION;

    SELECT m.id_equipo, m.estado, m.tipo INTO v_id_equipo, v_estado, v_tipo
    FROM mantenimiento m WHERE m.id_mantenimiento = p_id_mantenimiento
    FOR UPDATE;

    IF v_id_equipo IS NULL THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: no existe un mantenimiento con ese ID';
        LEAVE proc;
    END IF;

    IF v_tipo <> 'Correctivo' OR v_estado <> 'En proceso' THEN
        ROLLBACK;
        SET p_mensaje = 'ERROR: solo se da de baja un equipo desde un correctivo En proceso';
        LEAVE proc;
    END IF;

    -- No se da de baja con reservas pendientes: Confirmadas, o En curso con el equipo aún sin devolver
    SELECT COUNT(DISTINCT r.id_reserva) INTO v_reservas
    FROM reserva r
    JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE dr.id_equipo = v_id_equipo
      AND (er.nombre = 'Confirmada'
           OR (er.nombre = 'En curso'
               AND NOT EXISTS (SELECT 1 FROM lista_verificacion lv
                                WHERE lv.id_reserva = r.id_reserva AND lv.id_equipo = v_id_equipo
                                  AND lv.tipo = 'Devolucion')));

    IF v_reservas > 0 THEN
        ROLLBACK;
        SET p_mensaje = CONCAT('ERROR: el equipo tiene ', v_reservas, ' reserva(s) pendiente(s); resuelvalas antes de darlo de baja');
        LEAVE proc;
    END IF;

    UPDATE mantenimiento
    SET estado = 'Cancelado', fecha_fin = CURDATE(),
        falla = CONCAT(IFNULL(falla, ''), ' | Reparacion no viable: ', p_motivo)
    WHERE id_mantenimiento = p_id_mantenimiento;

    UPDATE equipo
    SET id_estado_equipo = (SELECT id_estado_equipo FROM estado_equipo WHERE nombre = 'Baja')
    WHERE id_equipo = v_id_equipo;

    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, 'Equipo dado de baja (reparacion no viable)', 'Mantenimiento',
            CONCAT('Mantenimiento ', p_id_mantenimiento, ', equipo ', v_id_equipo, '; motivo: ', p_motivo));

    COMMIT;
    SET p_mensaje = 'OK: equipo dado de baja';
END //

-- =====================================================================
-- COTIZACIONES (CU-06, CU-07, CU-08)
-- =====================================================================

-- Nota: estos procedimientos NO hacen COMMIT; la transaccion la abre el PHP (PDO).
-- Usa version_cotizacion.costo_personal (columna agregada al 01_tablas.sql).
-- sp_cotizacion_crear_reserva crea la reserva en estado 'Pendiente'.

-- RN-11: las cotizaciones vigentes con fecha_vigencia pasada pasan a Vencida
CREATE PROCEDURE sp_cotizacion_vencer()
BEGIN
    UPDATE cotizacion
    SET estado = 'Vencida'
    WHERE estado = 'Vigente' AND fecha_vigencia < CURDATE();
END //

-- A2 (CU-06): ¿existe el cliente? También trae el saldo para la alerta
CREATE PROCEDURE sp_cotizacion_cliente(IN p_id INT)
BEGIN
    SELECT id_cliente, nombre, saldo
    FROM cliente
    WHERE id_cliente = p_id;
END //

-- Datos de un equipo o kit a cotizar (p_tipo: 'equipo' o 'kit', 6 letras)
CREATE PROCEDURE sp_cotizacion_item(IN p_tipo VARCHAR(6), IN p_id INT)
BEGIN
    IF p_tipo = 'equipo' THEN
        SELECT e.id_equipo AS id, e.codigo, e.nombre, e.tarifa_dia
        FROM equipo e
        WHERE e.id_equipo = p_id;
    ELSE
        SELECT k.id_kit AS id, k.codigo, k.nombre, k.tarifa_dia
        FROM kit k
        WHERE k.id_kit = p_id AND k.activo = 1;
    END IF;
END //

-- Cabecera de la cotización: nace Vigente, con vigencia de 15 días (RN-11)
CREATE PROCEDURE sp_cotizacion_crear(IN p_id_cliente INT, IN p_id_usuario INT)
BEGIN
    INSERT INTO cotizacion (id_cliente, id_usuario, estado, fecha_vigencia)
    VALUES (p_id_cliente, p_id_usuario, 'Vigente', DATE_ADD(CURDATE(), INTERVAL 15 DAY));
    SELECT LAST_INSERT_ID() AS id_cotizacion;
END //

-- Bloquea la fila de la cotización dentro de una transacción y devuelve su estado
CREATE PROCEDURE sp_cotizacion_estado(IN p_id INT)
BEGIN
    SELECT estado FROM cotizacion WHERE id_cotizacion = p_id FOR UPDATE;
END //

-- CU-06 (versión 1) y CU-07 (versión n+1). Nunca borra versiones anteriores
CREATE PROCEDURE sp_cotizacion_nueva_version(
    IN p_id_cotizacion INT,
    IN p_inicio DATE,
    IN p_fin DATE,
    IN p_descuento DECIMAL(5,2),
    IN p_transporte DECIMAL(10,2),
    -- NUEVO costo_personal: costo del personal técnico que se cobra en esta versión
    IN p_personal DECIMAL(10,2)
)
BEGIN
    DECLARE v_num INT;
    SELECT IFNULL(MAX(numero_version), 0) + 1 INTO v_num
    FROM version_cotizacion
    WHERE id_cotizacion = p_id_cotizacion;

    INSERT INTO version_cotizacion
        -- NUEVO costo_personal: se guarda por separado, igual que costo_transporte
        (id_cotizacion, numero_version, fecha_inicio, fecha_fin, descuento_pct, costo_transporte, costo_personal, total)
    VALUES
        (p_id_cotizacion, v_num, p_inicio, p_fin, p_descuento, p_transporte, p_personal, 0);

    SELECT LAST_INSERT_ID() AS id_version, v_num AS numero_version;
END //

-- Agrega una línea. La tarifa sale de la tabla, nunca del body
CREATE PROCEDURE sp_cotizacion_agregar_linea(
    IN p_id_version INT,
    IN p_tipo VARCHAR(6),
    IN p_id INT,
    IN p_dias INT
)
BEGIN
    DECLARE v_tarifa DECIMAL(10,2);

    IF p_tipo = 'equipo' THEN
        SELECT tarifa_dia INTO v_tarifa FROM equipo WHERE id_equipo = p_id;
        INSERT INTO detalle_cotizacion (id_version, id_equipo, id_kit, dias, tarifa_aplicada, subtotal)
        VALUES (p_id_version, p_id, NULL, p_dias, v_tarifa, v_tarifa * p_dias);
    ELSE
        SELECT tarifa_dia INTO v_tarifa FROM kit WHERE id_kit = p_id;
        INSERT INTO detalle_cotizacion (id_version, id_equipo, id_kit, dias, tarifa_aplicada, subtotal)
        VALUES (p_id_version, NULL, p_id, p_dias, v_tarifa, v_tarifa * p_dias);
    END IF;
END //

-- total = suma de subtotales con el descuento + transporte + personal técnico
-- (el descuento solo aplica a los equipos: no aplica al transporte ni al personal)
CREATE PROCEDURE sp_cotizacion_cerrar_version(IN p_id_version INT)
BEGIN
    UPDATE version_cotizacion v
    SET v.total = ROUND(
        (SELECT IFNULL(SUM(d.subtotal), 0)
         FROM detalle_cotizacion d
         WHERE d.id_version = p_id_version) * (1 - v.descuento_pct / 100)
        + v.costo_transporte
        -- NUEVO costo_personal: se suma al total sin descuento
        + v.costo_personal, 2)
    WHERE v.id_version = p_id_version;

    SELECT total FROM version_cotizacion WHERE id_version = p_id_version;
END //

CREATE PROCEDURE sp_cotizacion_listar()
BEGIN
    SELECT c.id_cotizacion, c.id_cliente, cl.nombre AS cliente,
           c.id_usuario, u.nombre AS vendedor,
           c.estado, c.fecha_creacion, c.fecha_vigencia,
           v.numero_version AS version_actual, v.total
    FROM cotizacion c
    JOIN cliente cl ON cl.id_cliente = c.id_cliente
    JOIN usuario u  ON u.id_usuario = c.id_usuario
    LEFT JOIN version_cotizacion v
           ON v.id_cotizacion = c.id_cotizacion
          AND v.numero_version = (SELECT MAX(v2.numero_version)
                                  FROM version_cotizacion v2
                                  WHERE v2.id_cotizacion = c.id_cotizacion)
    ORDER BY c.id_cotizacion DESC;
END //

CREATE PROCEDURE sp_cotizacion_obtener(IN p_id INT)
BEGIN
    SELECT c.id_cotizacion, c.id_cliente, cl.nombre AS cliente,
           c.id_usuario, u.nombre AS vendedor,
           c.estado, c.fecha_creacion, c.fecha_vigencia
    FROM cotizacion c
    JOIN cliente cl ON cl.id_cliente = c.id_cliente
    JOIN usuario u  ON u.id_usuario = c.id_usuario
    WHERE c.id_cotizacion = p_id;
END //

CREATE PROCEDURE sp_cotizacion_versiones(IN p_id INT)
BEGIN
    -- NUEVO costo_personal: el GET de la cotización ahora también lo muestra
    SELECT id_version, numero_version, fecha_inicio, fecha_fin,
           descuento_pct, costo_transporte, costo_personal, total
    FROM version_cotizacion
    WHERE id_cotizacion = p_id
    ORDER BY numero_version;
END //

-- Líneas de todas las versiones de una cotización
CREATE PROCEDURE sp_cotizacion_detalle(IN p_id INT)
BEGIN
    SELECT d.id_detalle_cot, d.id_version,
           d.id_equipo, e.nombre AS equipo,
           d.id_kit, k.nombre AS kit,
           CASE WHEN d.id_equipo IS NOT NULL THEN 'equipo' ELSE 'kit' END AS tipo,
           COALESCE(d.id_equipo, d.id_kit) AS id_item,
           COALESCE(e.codigo, k.codigo) AS codigo,
           COALESCE(e.nombre, k.nombre) AS nombre,
           d.dias, d.tarifa_aplicada, d.subtotal
    FROM detalle_cotizacion d
    LEFT JOIN equipo e ON e.id_equipo = d.id_equipo
    LEFT JOIN kit k    ON k.id_kit = d.id_kit
    JOIN version_cotizacion v ON v.id_version = d.id_version
    WHERE v.id_cotizacion = p_id
    ORDER BY d.id_version, d.id_detalle_cot;
END //

-- Versión a convertir: la indicada o, si p_numero_version es NULL, la más reciente
CREATE PROCEDURE sp_cotizacion_version_convertir(IN p_id_cotizacion INT, IN p_numero_version INT)
BEGIN
    SELECT id_version, numero_version, fecha_inicio, fecha_fin, total
    FROM version_cotizacion
    WHERE id_cotizacion = p_id_cotizacion
      AND numero_version = IFNULL(p_numero_version,
          (SELECT MAX(v2.numero_version)
           FROM version_cotizacion v2
           WHERE v2.id_cotizacion = p_id_cotizacion));
END //

-- Líneas (equipo o kit) de una versión, para volver a verificar disponibilidad
CREATE PROCEDURE sp_cotizacion_lineas_version(IN p_id_version INT)
BEGIN
    SELECT CASE WHEN id_equipo IS NOT NULL THEN 'equipo' ELSE 'kit' END AS tipo,
           COALESCE(id_equipo, id_kit) AS id_item
    FROM detalle_cotizacion
    WHERE id_version = p_id_version
    ORDER BY id_detalle_cot;
END //

-- Cabecera de la reserva con los datos de la versión. Estado: Pendiente.
-- anticipo y deposito_garantia quedan en 0: los define el CU-09.
CREATE PROCEDURE sp_cotizacion_crear_reserva(
    IN p_id_cotizacion INT,
    IN p_id_version INT,
    IN p_id_usuario INT
)
BEGIN
    DECLARE v_estado INT DEFAULT NULL;

    SELECT id_estado_reserva INTO v_estado
    FROM estado_reserva WHERE nombre = 'Pendiente';

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falta el estado Pendiente en estado_reserva';
    END IF;

    INSERT INTO reserva
        (id_cotizacion, id_cliente, id_usuario, id_estado_reserva, fecha_inicio, fecha_fin, total)
    SELECT c.id_cotizacion, c.id_cliente, p_id_usuario, v_estado, v.fecha_inicio, v.fecha_fin, v.total
    FROM cotizacion c
    JOIN version_cotizacion v
      ON v.id_cotizacion = c.id_cotizacion AND v.id_version = p_id_version
    WHERE c.id_cotizacion = p_id_cotizacion;

    SELECT LAST_INSERT_ID() AS id_reserva;
END //

-- Líneas de la reserva. detalle_reserva exige id_equipo, así que:
--  * una línea de equipo pasa tal cual (id_kit NULL);
--  * una línea de kit genera una fila por cada equipo componente, con id_kit marcado.
--    La tarifa y el subtotal del kit van en la fila de su primer componente y las
--    demás filas llevan 0, para que la suma de subtotales no cambie.
CREATE PROCEDURE sp_cotizacion_reserva_detalle(IN p_id_reserva INT, IN p_id_version INT)
BEGIN
    INSERT INTO detalle_reserva (id_reserva, id_equipo, id_kit, tarifa_dia, dias, subtotal)
    SELECT p_id_reserva, d.id_equipo, NULL, d.tarifa_aplicada, d.dias, d.subtotal
    FROM detalle_cotizacion d
    WHERE d.id_version = p_id_version AND d.id_equipo IS NOT NULL;

    INSERT INTO detalle_reserva (id_reserva, id_equipo, id_kit, tarifa_dia, dias, subtotal)
    SELECT p_id_reserva, dk.id_equipo, d.id_kit,
           IF(dk.id_equipo = (SELECT MIN(x.id_equipo) FROM detalle_kit x WHERE x.id_kit = d.id_kit),
              d.tarifa_aplicada, 0),
           d.dias,
           IF(dk.id_equipo = (SELECT MIN(x.id_equipo) FROM detalle_kit x WHERE x.id_kit = d.id_kit),
              d.subtotal, 0)
    FROM detalle_cotizacion d
    JOIN detalle_kit dk ON dk.id_kit = d.id_kit
    WHERE d.id_version = p_id_version AND d.id_kit IS NOT NULL;
END //

-- Solo cambia si sigue Vigente. Devuelve cuántas filas cambió (1 = ok, 0 = ya no estaba Vigente)
CREATE PROCEDURE sp_cotizacion_marcar_convertida(IN p_id INT)
BEGIN
    UPDATE cotizacion
    SET estado = 'Convertida'
    WHERE id_cotizacion = p_id AND estado = 'Vigente';
    SELECT ROW_COUNT() AS filas;
END //

-- Evento opcional de la reserva (lo usa el Ciclo 5 para asignar técnicos)
CREATE PROCEDURE sp_cotizacion_crear_evento(
    IN p_id_reserva INT,
    IN p_nombre VARCHAR(100),
    IN p_tipo VARCHAR(30),
    IN p_lugar VARCHAR(150),
    IN p_inicio DATE,
    IN p_fin DATE
)
BEGIN
    INSERT INTO evento (id_reserva, nombre, tipo, lugar, fecha_inicio, fecha_fin)
    VALUES (p_id_reserva, p_nombre, p_tipo, p_lugar, p_inicio, p_fin);
END //

CREATE PROCEDURE sp_bitacora_registrar(
    IN p_id_usuario INT,
    IN p_accion VARCHAR(100),
    IN p_modulo VARCHAR(50),
    IN p_detalle TEXT
)
BEGIN
    INSERT INTO bitacora (id_usuario, accion, modulo, detalle)
    VALUES (p_id_usuario, p_accion, p_modulo, p_detalle);
END //

-- =====================================================================
-- INDICADORES DE OPERACION
-- =====================================================================

-- ---------------------------------------------------------------------
-- Estado de la bodega (foto de hoy)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_indicador_bodega_estado()
BEGIN
    SELECT
        (SELECT COUNT(*) FROM equipo)                                                   AS equipos_total,
        (SELECT COUNT(*) FROM equipo e JOIN estado_equipo s ON s.id_estado_equipo = e.id_estado_equipo
          WHERE s.nombre = 'Disponible')                                                AS equipos_disponibles,
        (SELECT COUNT(*) FROM equipo e JOIN estado_equipo s ON s.id_estado_equipo = e.id_estado_equipo
          WHERE s.nombre = 'Alquilado')                                                 AS equipos_alquilados,
        (SELECT COUNT(*) FROM equipo e JOIN estado_equipo s ON s.id_estado_equipo = e.id_estado_equipo
          WHERE s.nombre = 'Mantenimiento')                                             AS equipos_en_mantenimiento,
        (SELECT COUNT(*) FROM equipo e JOIN estado_equipo s ON s.id_estado_equipo = e.id_estado_equipo
          WHERE s.nombre = 'Baja')                                                      AS equipos_de_baja,
        (SELECT COUNT(*) FROM reserva r JOIN estado_reserva s ON s.id_estado_reserva = r.id_estado_reserva
          WHERE s.nombre = 'Confirmada')                                                AS reservas_confirmadas,
        (SELECT COUNT(*) FROM reserva r JOIN estado_reserva s ON s.id_estado_reserva = r.id_estado_reserva
          WHERE s.nombre = 'En curso')                                                  AS reservas_en_curso,
        (SELECT COUNT(*) FROM reserva r JOIN estado_reserva s ON s.id_estado_reserva = r.id_estado_reserva
          WHERE s.nombre = 'En curso' AND r.fecha_fin < CURDATE())                      AS reservas_en_retraso,
        (SELECT COUNT(*)
           FROM lista_verificacion s
           JOIN reserva r ON r.id_reserva = s.id_reserva
           JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
          WHERE s.tipo = 'Salida' AND er.nombre = 'En curso'
            AND NOT EXISTS (SELECT 1 FROM lista_verificacion d
                             WHERE d.id_reserva = s.id_reserva AND d.id_equipo = s.id_equipo
                               AND d.tipo = 'Devolucion'))                              AS equipos_por_devolver,
        (SELECT COUNT(*) FROM reserva r JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
          WHERE er.nombre = 'En curso'
            AND EXISTS (SELECT 1 FROM lista_verificacion s WHERE s.id_reserva = r.id_reserva AND s.tipo = 'Salida')
            AND NOT EXISTS (SELECT 1 FROM lista_verificacion s
                             WHERE s.id_reserva = r.id_reserva AND s.tipo = 'Salida'
                               AND NOT EXISTS (SELECT 1 FROM lista_verificacion d
                                                WHERE d.id_reserva = s.id_reserva AND d.id_equipo = s.id_equipo
                                                  AND d.tipo = 'Devolucion')))          AS reservas_por_liquidar,
        (SELECT COUNT(*) FROM mantenimiento WHERE estado = 'En proceso')                AS mantenimientos_en_proceso,
        (SELECT COUNT(*) FROM mantenimiento WHERE estado = 'Programado')                AS mantenimientos_programados,
        (SELECT COUNT(*) FROM mantenimiento
          WHERE estado = 'Programado' AND fecha_inicio BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY))
                                                                                        AS mantenimientos_proximos_7_dias;
END //

-- ---------------------------------------------------------------------
-- Indicadores por equipo (una fila por equipo)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_indicador_equipos(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    DECLARE v_hasta DATE;
    SET v_hasta = LEAST(p_hasta, CURDATE());

    SELECT x.*,
           -- Utilización
           IF(x.dias_disponibles > 0, ROUND(LEAST(100, x.dias_alquilados * 100 / x.dias_disponibles), 2), NULL) AS utilizacion_pct,
           -- Retorno de inversión (toda la vida del equipo)
           IF(x.costo_adquisicion > 0, ROUND(x.ingreso_acumulado * 100 / x.costo_adquisicion, 2), NULL)         AS retorno_inversion_pct,
           -- Costo de mantenimiento relativo (del periodo)
           IF(x.ingreso_periodo > 0, ROUND(x.gasto_mantenimiento * 100 / x.ingreso_periodo, 2), NULL)           AS costo_relativo_pct
    FROM (
        SELECT e.id_equipo, e.codigo, e.nombre, c.nombre AS categoria, s.nombre AS estado,
               e.costo_adquisicion,
               -- días disponibles = días desde la adquisición - días en mantenimiento
               GREATEST(0,
                   IF(v_hasta < GREATEST(p_desde, IFNULL(e.fecha_adquisicion, p_desde)), 0,
                      DATEDIFF(v_hasta, GREATEST(p_desde, IFNULL(e.fecha_adquisicion, p_desde))) + 1)
                   - IFNULL((SELECT SUM(GREATEST(0,
                         DATEDIFF(LEAST(IFNULL(m.fecha_fin, v_hasta), v_hasta),
                                  GREATEST(m.fecha_inicio, p_desde, IFNULL(e.fecha_adquisicion, p_desde))) + 1))
                       FROM mantenimiento m
                      WHERE m.id_equipo = e.id_equipo AND m.estado IN ('En proceso','Finalizado')), 0)
               ) AS dias_disponibles,
               -- días alquilados (reservas En curso o Finalizada) dentro del periodo
               IFNULL((SELECT SUM(GREATEST(0,
                         DATEDIFF(LEAST(r.fecha_fin, v_hasta), GREATEST(r.fecha_inicio, p_desde)) + 1))
                       FROM detalle_reserva d
                       JOIN reserva r ON r.id_reserva = d.id_reserva
                       JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
                      WHERE d.id_equipo = e.id_equipo AND er.nombre IN ('En curso','Finalizada')), 0) AS dias_alquilados,
               -- ingreso por alquiler del periodo (reservas Finalizada), prorrateado por días dentro del periodo
               IFNULL((SELECT ROUND(SUM(d.subtotal * GREATEST(0,
                         DATEDIFF(LEAST(r.fecha_fin, v_hasta), GREATEST(r.fecha_inicio, p_desde)) + 1)
                         / (DATEDIFF(r.fecha_fin, r.fecha_inicio) + 1)), 2)
                       FROM detalle_reserva d
                       JOIN reserva r ON r.id_reserva = d.id_reserva
                       JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
                      WHERE d.id_equipo = e.id_equipo AND er.nombre = 'Finalizada'), 0) AS ingreso_periodo,
               -- ingreso por alquiler de toda la vida del equipo
               IFNULL((SELECT SUM(d.subtotal)
                       FROM detalle_reserva d
                       JOIN reserva r ON r.id_reserva = d.id_reserva
                       JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
                      WHERE d.id_equipo = e.id_equipo AND er.nombre = 'Finalizada'), 0) AS ingreso_acumulado,
               -- gasto de mantenimiento finalizado en el periodo
               IFNULL((SELECT SUM(m.costo) FROM mantenimiento m
                      WHERE m.id_equipo = e.id_equipo AND m.estado = 'Finalizado'
                        AND m.fecha_fin BETWEEN p_desde AND v_hasta), 0) AS gasto_mantenimiento
        FROM equipo e
        JOIN categoria c       ON c.id_categoria = e.id_categoria
        JOIN estado_equipo s   ON s.id_estado_equipo = e.id_estado_equipo
    ) x
    ORDER BY x.codigo;
END //

-- ---------------------------------------------------------------------
-- Tasa de incidentes: reservas devueltas en el periodo y cuántas tuvieron daño o faltante
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_indicador_incidentes(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    DECLARE v_hasta DATE;
    SET v_hasta = LEAST(p_hasta, CURDATE());

    SELECT
        (SELECT COUNT(DISTINCT lv.id_reserva) FROM lista_verificacion lv
          WHERE lv.tipo = 'Devolucion' AND DATE(lv.fecha_hora) BETWEEN p_desde AND v_hasta)  AS reservas_devueltas,
        (SELECT COUNT(DISTINCT lv.id_reserva) FROM lista_verificacion lv
           JOIN incidente i ON i.id_lista = lv.id_lista
          WHERE lv.tipo = 'Devolucion' AND DATE(lv.fecha_hora) BETWEEN p_desde AND v_hasta
            AND i.tipo IN ('Dano','Faltante'))                                              AS reservas_con_incidente,
        (SELECT COUNT(*) FROM lista_verificacion lv
           JOIN incidente i ON i.id_lista = lv.id_lista
          WHERE lv.tipo = 'Devolucion' AND DATE(lv.fecha_hora) BETWEEN p_desde AND v_hasta
            AND i.tipo = 'Dano')                                                            AS incidentes_dano,
        (SELECT COUNT(*) FROM lista_verificacion lv
           JOIN incidente i ON i.id_lista = lv.id_lista
          WHERE lv.tipo = 'Devolucion' AND DATE(lv.fecha_hora) BETWEEN p_desde AND v_hasta
            AND i.tipo = 'Faltante')                                                        AS incidentes_faltante,
        (SELECT COUNT(*) FROM lista_verificacion lv
           JOIN incidente i ON i.id_lista = lv.id_lista
          WHERE lv.tipo = 'Devolucion' AND DATE(lv.fecha_hora) BETWEEN p_desde AND v_hasta
            AND i.tipo = 'Retraso')                                                         AS incidentes_retraso;
END //

-- =====================================================================
-- DASHBOARD E INDICADORES (CU-21)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Una fila por equipo: insumos de utilizacion, ingreso, ROI y costo de
-- mantenimiento relativo.
--   dias_disponibles = dias del periodo (desde la fecha de adquisicion)
--                      menos dias en mantenimiento (no Cancelado)
--   ingreso_acumulado = ingresos de toda la vida del equipo (para el ROI)
--   costo_mantenimiento = mantenimientos En proceso/Finalizado cuya fecha
--                         de cierre (o de inicio, si no hay) cae en el periodo
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_dashboard_equipos(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    SELECT e.id_equipo, e.codigo, e.nombre,
           c.nombre AS categoria, ee.nombre AS estado,
           e.costo_adquisicion,
           GREATEST(0,
               CASE WHEN e.fecha_adquisicion IS NOT NULL AND e.fecha_adquisicion > p_desde
                    THEN DATEDIFF(p_hasta, e.fecha_adquisicion) + 1
                    ELSE DATEDIFF(p_hasta, p_desde) + 1 END
- IFNULL(md.dias_mant, 0)) AS dias_disponibles,
           IFNULL(al.dias_alquilados, 0)  AS dias_alquilados,
           IFNULL(ip.ingreso, 0)          AS ingreso_periodo,
           IFNULL(ia.ingreso, 0)          AS ingreso_acumulado,
           IFNULL(mc.costo, 0)            AS costo_mantenimiento
    FROM equipo e
    JOIN categoria c      ON c.id_categoria = e.id_categoria
    JOIN estado_equipo ee ON ee.id_estado_equipo = e.id_estado_equipo
    -- dias alquilados dentro del periodo (una vez por reserva y equipo)
    LEFT JOIN (
        SELECT x.id_equipo,
               SUM(GREATEST(0, DATEDIFF(LEAST(x.fecha_fin, p_hasta),
                                        GREATEST(x.fecha_inicio, p_desde)) + 1)) AS dias_alquilados
        FROM (SELECT DISTINCT dr.id_reserva, dr.id_equipo, r.fecha_inicio, r.fecha_fin
              FROM detalle_reserva dr
              JOIN reserva r ON r.id_reserva = dr.id_reserva
              JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
              WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')) x
        WHERE x.fecha_inicio <= p_hasta AND x.fecha_fin >= p_desde
        GROUP BY x.id_equipo
    ) al ON al.id_equipo = e.id_equipo
    -- dias en mantenimiento dentro del periodo
    LEFT JOIN (
        SELECT m.id_equipo,
               SUM(GREATEST(0, DATEDIFF(LEAST(IFNULL(m.fecha_fin, p_hasta), p_hasta),
                                        GREATEST(m.fecha_inicio, p_desde)) + 1)) AS dias_mant
        FROM mantenimiento m
        WHERE m.estado <> 'Cancelado'
          AND m.fecha_inicio <= p_hasta
          AND IFNULL(m.fecha_fin, '9999-12-31') >= p_desde
        GROUP BY m.id_equipo
    ) md ON md.id_equipo = e.id_equipo
    -- ingreso del periodo
    LEFT JOIN (
        SELECT dr.id_equipo, SUM(dr.subtotal) AS ingreso
        FROM detalle_reserva dr
        JOIN reserva r ON r.id_reserva = dr.id_reserva
        JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
        WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
          AND r.fecha_inicio BETWEEN p_desde AND p_hasta
        GROUP BY dr.id_equipo
    ) ip ON ip.id_equipo = e.id_equipo
    -- ingreso acumulado (toda la vida)
    LEFT JOIN (
        SELECT dr.id_equipo, SUM(dr.subtotal) AS ingreso
        FROM detalle_reserva dr
        JOIN reserva r ON r.id_reserva = dr.id_reserva
        JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
        WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
        GROUP BY dr.id_equipo
    ) ia ON ia.id_equipo = e.id_equipo
    -- gasto de mantenimiento del periodo
    LEFT JOIN (
        SELECT m.id_equipo, SUM(m.costo) AS costo
        FROM mantenimiento m
        WHERE m.estado IN ('En proceso', 'Finalizado')
          AND IFNULL(m.fecha_fin, m.fecha_inicio) BETWEEN p_desde AND p_hasta
        GROUP BY m.id_equipo
    ) mc ON mc.id_equipo = e.id_equipo
    ORDER BY e.codigo;
END //

-- ---------------------------------------------------------------------
-- Una sola fila con los conteos de los indicadores generales
--   alquileres_totales / con_incidente: solo reservas que ya salieron
--   (En curso o Finalizada); incidente = Dano o Faltante (no Retraso)
--   clientes recurrentes: 2 o mas alquileres en el periodo
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_dashboard_resumen(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    SELECT
        (SELECT COUNT(*) FROM cotizacion q
          WHERE DATE(q.fecha_creacion) BETWEEN p_desde AND p_hasta) AS cotizaciones_emitidas,
        (SELECT COUNT(*) FROM cotizacion q
          WHERE q.estado = 'Convertida'
            AND DATE(q.fecha_creacion) BETWEEN p_desde AND p_hasta) AS cotizaciones_convertidas,
        (SELECT COUNT(*) FROM reserva r
           JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
          WHERE er.nombre IN ('En curso', 'Finalizada')
            AND r.fecha_inicio BETWEEN p_desde AND p_hasta) AS alquileres_totales,
        (SELECT COUNT(DISTINCT lv.id_reserva) FROM incidente i
           JOIN lista_verificacion lv ON lv.id_lista = i.id_lista
           JOIN reserva r ON r.id_reserva = lv.id_reserva
           JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
          WHERE i.tipo IN ('Dano', 'Faltante')
            AND er.nombre IN ('En curso', 'Finalizada')
            AND r.fecha_inicio BETWEEN p_desde AND p_hasta) AS alquileres_con_incidente,
        (SELECT COUNT(*) FROM (
            SELECT r.id_cliente FROM reserva r
              JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
             WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
               AND r.fecha_inicio BETWEEN p_desde AND p_hasta
             GROUP BY r.id_cliente) t) AS clientes_periodo,
        (SELECT COUNT(*) FROM (
            SELECT r.id_cliente FROM reserva r
              JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
             WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
               AND r.fecha_inicio BETWEEN p_desde AND p_hasta
             GROUP BY r.id_cliente HAVING COUNT(*) >= 2) t) AS clientes_recurrentes,
        (SELECT IFNULL(SUM(dr.subtotal), 0) FROM detalle_reserva dr
           JOIN reserva r ON r.id_reserva = dr.id_reserva
           JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
          WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
            AND r.fecha_inicio BETWEEN p_desde AND p_hasta) AS ingreso_total;
END //

-- Grafico: ingresos por categoria de equipo (incluye categorias en 0)
CREATE PROCEDURE sp_dashboard_ingresos_categoria(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    SELECT c.id_categoria, c.nombre AS categoria,
           IFNULL(SUM(x.subtotal), 0) AS ingreso,
           COUNT(DISTINCT x.id_reserva) AS alquileres
    FROM categoria c
    LEFT JOIN (
        SELECT e.id_categoria, dr.subtotal, dr.id_reserva
        FROM detalle_reserva dr
        JOIN reserva r ON r.id_reserva = dr.id_reserva
        JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
        JOIN equipo e ON e.id_equipo = dr.id_equipo
        WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
          AND r.fecha_inicio BETWEEN p_desde AND p_hasta
    ) x ON x.id_categoria = c.id_categoria
    GROUP BY c.id_categoria, c.nombre
    ORDER BY ingreso DESC, c.nombre;
END //

-- Grafico: ingresos por mes (solo meses con movimiento; el Model rellena los vacios)
CREATE PROCEDURE sp_dashboard_ingresos_mes(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    SELECT DATE_FORMAT(r.fecha_inicio, '%Y-%m') AS anio_mes,
           SUM(dr.subtotal) AS ingreso,
           COUNT(DISTINCT r.id_reserva) AS alquileres
    FROM detalle_reserva dr
    JOIN reserva r ON r.id_reserva = dr.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
      AND r.fecha_inicio BETWEEN p_desde AND p_hasta
    GROUP BY DATE_FORMAT(r.fecha_inicio, '%Y-%m')
    ORDER BY anio_mes;
END //

-- Calendario de ocupacion: reservas (Confirmada, En curso, Finalizada) y mantenimientos
-- que se cruzan con el periodo. Mantenimiento sin fecha de fin = abierto hasta el fin del periodo.
CREATE PROCEDURE sp_dashboard_calendario_equipos(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    SELECT 'Reserva' AS tipo, e.id_equipo, e.codigo, e.nombre AS equipo,
           r.id_reserva AS referencia,
           CONCAT('Reserva #', r.id_reserva, ' - ', cl.nombre) AS detalle,
           er.nombre AS estado, r.fecha_inicio, r.fecha_fin
    FROM (SELECT DISTINCT id_reserva, id_equipo FROM detalle_reserva) dr
    JOIN reserva r ON r.id_reserva = dr.id_reserva
    JOIN cliente cl ON cl.id_cliente = r.id_cliente
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    JOIN equipo e ON e.id_equipo = dr.id_equipo
    WHERE er.nombre IN ('Confirmada', 'En curso', 'Finalizada')
      AND r.fecha_inicio <= p_hasta AND r.fecha_fin >= p_desde

    UNION ALL

    SELECT 'Mantenimiento', e.id_equipo, e.codigo, e.nombre,
           m.id_mantenimiento,
           CONCAT('Mantenimiento ', m.tipo),
           m.estado, m.fecha_inicio, IFNULL(m.fecha_fin, p_hasta)
    FROM mantenimiento m
    JOIN equipo e ON e.id_equipo = m.id_equipo
    WHERE m.estado <> 'Cancelado'
      AND m.fecha_inicio <= p_hasta
      AND IFNULL(m.fecha_fin, '9999-12-31') >= p_desde

    ORDER BY fecha_inicio, codigo;
END //

-- Calendario de eventos (de reservas no canceladas) que se cruzan con el periodo
CREATE PROCEDURE sp_dashboard_calendario_eventos(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de fechas invalido';
    END IF;

    SELECT ev.id_evento, ev.nombre, ev.tipo, ev.lugar,
           ev.fecha_inicio, ev.fecha_fin,
           r.id_reserva, er.nombre AS estado_reserva, cl.nombre AS cliente
    FROM evento ev
    JOIN reserva r ON r.id_reserva = ev.id_reserva
    JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
    JOIN cliente cl ON cl.id_cliente = r.id_cliente
    WHERE er.nombre <> 'Cancelada'
      AND ev.fecha_inicio <= p_hasta AND ev.fecha_fin >= p_desde
    ORDER BY ev.fecha_inicio, ev.id_evento;
END //

-- Estado de la bodega: equipos por estado (incluye estados en 0)
CREATE PROCEDURE sp_dashboard_bodega()
BEGIN
    SELECT ee.nombre AS estado, COUNT(e.id_equipo) AS cantidad
    FROM estado_equipo ee
    LEFT JOIN equipo e ON e.id_estado_equipo = ee.id_estado_equipo
    GROUP BY ee.id_estado_equipo, ee.nombre
    ORDER BY ee.id_estado_equipo;
END //

-- Alertas de bodega (una fila): devoluciones atrasadas, salidas de hoy y mantenimientos abiertos
CREATE PROCEDURE sp_dashboard_bodega_alertas()
BEGIN
    SELECT
        (SELECT COUNT(*) FROM reserva r
           JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
          WHERE er.nombre = 'En curso' AND r.fecha_fin < CURDATE()) AS devoluciones_atrasadas,
        (SELECT COUNT(*) FROM reserva r
           JOIN estado_reserva er ON er.id_estado_reserva = r.id_estado_reserva
          WHERE er.nombre = 'Confirmada' AND r.fecha_inicio = CURDATE()) AS salidas_hoy,
        (SELECT COUNT(*) FROM mantenimiento m
          WHERE m.estado IN ('Programado', 'En proceso')) AS mantenimientos_abiertos;
END //

DELIMITER ;