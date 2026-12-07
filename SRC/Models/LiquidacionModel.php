<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

/**
 * CU-15 · Liquidar cargos y depósito (y cargos por daño o faltante).
 * La liquidación la hace sp_liquidacion_liquidar (script 30), que es transaccional:
 * suma los cargos, calcula el saldo contra el depósito y finaliza la reserva.
 * Solo exige devolver los equipos que SALIERON (RN-06: un equipo que nunca salió, con
 * salida incompleta autorizada por el Administrador, no bloquea la liquidación).
 * Este modelo agrega la consulta previa, el registro de cargos, el ajuste (A3)
 * y el pago del saldo.
 */
class LiquidacionModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function filas(string $sql, array $params = []): array
    {
        $stmt = self::getConnection()->prepare($sql);
        $stmt->execute($params);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    private static function fila(string $sql, array $params = []): ?array
    {
        $filas = self::filas($sql, $params);
        return $filas[0] ?? null;
    }

    // Llama a un procedimiento con parámetros OUT usando UNA sola conexión
    // (las variables @x viven en la conexión, por eso no se llama getConnection() dos veces)
    private static function ejecutarOut(string $sql, array $params, array $outs): array
    {
        $con  = self::getConnection();
        $stmt = $con->prepare($sql);
        $stmt->execute($params);
        $stmt->closeCursor();
        $cols = implode(', ', array_map(fn ($o) => "@$o AS $o", $outs));
        $res  = $con->query("SELECT $cols")->fetch(\PDO::FETCH_ASSOC);
        return $res ?: [];
    }

    private const ERROR_SQL = 'ERROR: no se registro ningun cambio';

    // Convierte el mensaje del procedimiento en una respuesta de error
    private static function fallo(?string $mensaje, string $donde)
    {
        $mensaje = (string) $mensaje;
        if ($mensaje === '' || str_starts_with($mensaje, self::ERROR_SQL)) {
            error_log("LiquidacionModel::$donde -> $mensaje");
            die(json_encode(responseHTTP::status500()));
        }
        $texto = ucfirst(preg_replace('/^ERROR:\s*/', '', $mensaje));
        return responseHTTP::status400(rtrim($texto, '.') . '.');
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        $codigo = (int) ($e->errorInfo[1] ?? 0);
        if ($codigo === 1452) {
            return responseHTTP::status400('Un dato relacionado no existe.');
        }
        error_log("LiquidacionModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_liquidacion_listar()'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    // Comprobante de una liquidación (por id_liquidacion)
    final public static function getOne(int $id)
    {
        try {
            $liq = self::fila('CALL sp_liquidacion_obtener_por_id(:id)', [':id' => $id]);
            if (!$liq) {
                return responseHTTP::status400('No existe una liquidación con ese ID.');
            }
            return responseHTTP::status200('Consulta exitosa.', self::comprobante($liq));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    // Texto con lo que pasa con el saldo (paso 5 del CU)
    private static function interpretarSaldo(float $saldo): string
    {
        if ($saldo > 0) {
            return 'Se debe devolver al cliente ' . number_format($saldo, 2, '.', '') . ' del depósito.';
        }
        if ($saldo < 0) {
            return 'Los cargos superan el depósito: el cliente debe pagar ' . number_format(abs($saldo), 2, '.', '')
                . ' (queda como saldo pendiente del cliente).';
        }
        return 'Los cargos igualan el depósito: no hay saldo por devolver ni por cobrar.';
    }

    private static function comprobante(array $liq): array
    {
        $liq['resultado'] = self::interpretarSaldo((float) $liq['saldo']);
        $liq['cargos']    = self::filas('CALL sp_liquidacion_cargos(:r)', [':r' => $liq['id_reserva']]);
        $liq['pagos']     = self::filas('CALL sp_liquidacion_pagos(:r)', [':r' => $liq['id_reserva']]);
        return $liq;
    }

    // Paso 1 al 3 del CU: resumen de la reserva, incidentes, cargos y saldo proyectado
    final public static function getReserva(int $idReserva)
    {
        try {
            $res = self::fila('CALL sp_liquidacion_resumen(:r)', [':r' => $idReserva]);
            if (!$res) {
                return responseHTTP::status400('No existe una reserva con ese ID.');
            }
            $salidos    = (int) $res['equipos_salidos'];
            $pendientes = $salidos - (int) $res['equipos_devueltos'];
            $sinSalir   = (int) $res['equipos_total'] - $salidos;
            $autorizada = $sinSalir > 0 && (int) (self::fila('CALL sp_salida_autorizada(:r)', [':r' => $idReserva])['autorizaciones'] ?? 0) > 0;
            $res['equipos_pendientes_de_devolucion'] = $pendientes;
            $res['equipos_sin_salir'] = $sinSalir;
            $res['salida_incompleta_autorizada'] = $autorizada;
            $res['incidentes'] = self::filas('CALL sp_liquidacion_incidentes(:r)', [':r' => $idReserva]);
            $res['cargos']     = self::filas('CALL sp_liquidacion_cargos(:r)', [':r' => $idReserva]);
            // RN-06: lo que nunca salió solo se permite con autorización del Administrador
            $res['puede_liquidar'] = $res['estado'] === 'En curso' && (int) $res['liquidada'] === 0
                && $salidos > 0 && $pendientes === 0 && ($sinSalir === 0 || $autorizada);
            $res['resultado_proyectado'] = self::interpretarSaldo((float) $res['saldo_proyectado']);

            $liq = self::fila('CALL sp_liquidacion_obtener_por_reserva(:r)', [':r' => $idReserva]);
            $res['liquidacion'] = $liq ? self::comprobante($liq) : null;
            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getReserva');
        }
    }

    /* ---------- Liquidar ---------- */
    final public static function liquidar(int $idReserva, int $idUsuario)
    {
        try {
            $res = self::fila('CALL sp_liquidacion_resumen(:r)', [':r' => $idReserva]);
            if (!$res) {
                return responseHTTP::status400('No existe una reserva con ese ID.');
            }
            if ((int) $res['liquidada'] > 0) {
                return responseHTTP::status400('La reserva ya fue liquidada.');
            }
            if ($res['estado'] !== 'En curso') {
                return responseHTTP::status400('La reserva está ' . $res['estado'] . '; solo se liquida una reserva En curso.');
            }
            if ((int) $res['equipos_salidos'] === 0) {
                return responseHTTP::status400('No se puede liquidar: ningún equipo de la reserva ha salido.');
            }
            // Solo se exige la devolución de los equipos que salieron (RN-06)
            $pendientes = (int) $res['equipos_salidos'] - (int) $res['equipos_devueltos'];
            if ($pendientes > 0) {
                return responseHTTP::status400("No se puede liquidar: faltan $pendientes equipo(s) por devolver.");
            }

            // Si queda algún equipo que nunca salió sin autorización del Administrador, el procedimiento lo rechaza (RN-06)
            $out = self::ejecutarOut('CALL sp_liquidacion_liquidar(:r, :u, @saldo, @msg)',
                [':r' => $idReserva, ':u' => $idUsuario], ['saldo', 'msg']);
            if (!isset($out['msg']) || !str_starts_with($out['msg'], 'OK')) {
                return self::fallo($out['msg'] ?? null, 'liquidar');
            }

            $liq = self::fila('CALL sp_liquidacion_obtener_por_reserva(:r)', [':r' => $idReserva]);
            return responseHTTP::status201('Reserva liquidada y finalizada exitosamente.', self::comprobante($liq));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'liquidar');
        }
    }

    /* ---------- Cargos ---------- */
    // $d: id_reserva, id_incidente (o null), concepto, monto
    final public static function postCargo(array $d, int $idUsuario)
    {
        try {
            $o = self::ejecutarOut('CALL sp_liquidacion_cargo_registrar(:r, :i, :c, :m, :u, @id_cargo, @msg)',
                [':r' => $d['id_reserva'], ':i' => $d['id_incidente'], ':c' => $d['concepto'],
                 ':m' => $d['monto'], ':u' => $idUsuario], ['id_cargo', 'msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'postCargo');
            }
            $cargo = self::fila('CALL sp_liquidacion_cargo_obtener(:id)', [':id' => (int) $o['id_cargo']]);
            return responseHTTP::status201('Cargo registrado exitosamente.', $cargo);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'postCargo');
        }
    }

    // A3: el Administrador ajusta un cargo cuestionado
    final public static function patchCargo(int $idCargo, float $monto, string $motivo, int $idUsuario)
    {
        try {
            if (!self::fila('CALL sp_liquidacion_cargo_obtener(:id)', [':id' => $idCargo])) {
                return responseHTTP::status400('No existe un cargo con ese ID.');
            }
            $o = self::ejecutarOut('CALL sp_liquidacion_cargo_ajustar(:id, :m, :mot, :u, @msg)',
                [':id' => $idCargo, ':m' => $monto, ':mot' => $motivo, ':u' => $idUsuario], ['msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'patchCargo');
            }
            $cargo = self::fila('CALL sp_liquidacion_cargo_obtener(:id)', [':id' => $idCargo]);
            return responseHTTP::status200('Cargo ajustado exitosamente.', $cargo);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'patchCargo');
        }
    }

    /* ---------- Pago del saldo ---------- */
    final public static function postPago(int $idReserva, string $formaPago, int $idUsuario)
    {
        try {
            $o = self::ejecutarOut('CALL sp_liquidacion_registrar_pago(:r, :u, :f, @id_pago, @tipo, @monto, @msg)',
                [':r' => $idReserva, ':u' => $idUsuario, ':f' => $formaPago], ['id_pago', 'tipo', 'monto', 'msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'postPago');
            }
            $texto = $o['tipo'] === 'Liquidacion'
                ? 'Devolución del saldo al cliente registrada.'
                : 'Cobro del saldo pendiente registrado.';
            return responseHTTP::status201($texto, [
                'id_pago'    => (int) $o['id_pago'],
                'tipo'       => $o['tipo'],
                'monto'      => $o['monto'],
                'forma_pago' => $formaPago,
            ]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'postPago');
        }
    }
}
