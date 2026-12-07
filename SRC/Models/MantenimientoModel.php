<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

/**
 * CU-16 · Programar mantenimiento preventivo y CU-17 · Registrar mantenimiento correctivo.
 * Cada cambio de estado (iniciar, finalizar, dar de baja) es un procedimiento
 * transaccional que también cambia el estado del equipo (RN-01 y RN-07).
 */
class MantenimientoModel extends connectionDB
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
            error_log("MantenimientoModel::$donde -> $mensaje");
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
        error_log("MantenimientoModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    // Un mantenimiento con los datos del equipo
    private static function obtener(int $id): ?array
    {
        return self::fila('CALL sp_mantenimiento_obtener_por_id(:id)', [':id' => $id]);
    }

    private static function sinPermisoPreventivo()
    {
        return responseHTTP::status403('Solo el Administrador puede gestionar un mantenimiento preventivo.');
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_mantenimiento_listar()'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $fila = self::obtener($id);
            if (!$fila) {
                return responseHTTP::status400('No existe un mantenimiento con ese ID.');
            }
            return responseHTTP::status200('Consulta exitosa.', $fila);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    // Historial de un equipo con el costo acumulado de sus mantenimientos finalizados
    final public static function getHistorial(int $idEquipo)
    {
        try {
            $equipo = self::fila('CALL sp_mantenimiento_equipo_obtener(:id)', [':id' => $idEquipo]);
            if (!$equipo) {
                return responseHTTP::status400('No existe un equipo con ese ID.');
            }
            $historial = self::filas('CALL sp_mantenimiento_historial_equipo(:id)', [':id' => $idEquipo]);
            $costo = 0.0;
            foreach ($historial as $h) {
                if ($h['estado'] === 'Finalizado') {
                    $costo += (float) $h['costo'];
                }
            }
            $equipo['costo_acumulado'] = number_format($costo, 2, '.', '');
            $equipo['total_mantenimientos'] = count($historial);
            $equipo['mantenimientos'] = $historial;
            return responseHTTP::status200('Consulta exitosa.', $equipo);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getHistorial');
        }
    }

    /* ---------- Proveedores ---------- */
    final public static function getProveedores()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_mantenimiento_proveedor_listar()'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getProveedores');
        }
    }

    final public static function postProveedor(array $d)
    {
        try {
            if (self::fila('CALL sp_mantenimiento_proveedor_duplicado(:n)', [':n' => $d['nombre']])) {
                return responseHTTP::status400('Ya existe un proveedor con ese nombre.');
            }
            $r = self::fila('CALL sp_mantenimiento_proveedor_registrar(:n, :t, :c)',
                [':n' => $d['nombre'], ':t' => $d['telefono'], ':c' => $d['correo']]);
            $prov = self::fila('CALL sp_mantenimiento_proveedor_obtener(:id)', [':id' => (int) $r['id_proveedor']]);
            return responseHTTP::status201('Proveedor registrado exitosamente.', $prov);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'postProveedor');
        }
    }

    /* ---------- CU-16 y CU-17: registrar ---------- */
    /**
     * $d (ya validado por el controlador):
     *   tipo, id_equipo, id_proveedor|null
     *   Preventivo: criterio, dias_uso_limite|null, fecha_inicio, fecha_fin, observaciones|null
     *   Correctivo: falla, fecha_inicio
     */
    final public static function post(array $d, int $rol, int $idUsuario)
    {
        try {
            if ($d['tipo'] === 'Preventivo' && $rol !== 1) {
                return self::sinPermisoPreventivo();
            }
            $equipo = self::fila('CALL sp_mantenimiento_equipo_obtener(:id)', [':id' => $d['id_equipo']]);
            if (!$equipo) {
                return responseHTTP::status400('No existe un equipo con ese ID.');
            }

            if ($d['tipo'] === 'Preventivo') {
                $o = self::ejecutarOut(
                    'CALL sp_mantenimiento_programar(:e, :u, :crit, :lim, :ini, :fin, :prov, :obs, @id, @msg)',
                    [':e' => $d['id_equipo'], ':u' => $idUsuario, ':crit' => $d['criterio'], ':lim' => $d['dias_uso_limite'],
                     ':ini' => $d['fecha_inicio'], ':fin' => $d['fecha_fin'], ':prov' => $d['id_proveedor'],
                     ':obs' => $d['observaciones']],
                    ['id', 'msg']
                );
            } else {
                $o = self::ejecutarOut(
                    'CALL sp_mantenimiento_registrar_correctivo(:e, :u, :prov, :falla, :ini, @id, @msg)',
                    [':e' => $d['id_equipo'], ':u' => $idUsuario, ':prov' => $d['id_proveedor'],
                     ':falla' => $d['falla'], ':ini' => $d['fecha_inicio']],
                    ['id', 'msg']
                );
            }
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'post');
            }
            $fila = self::obtener((int) $o['id']);
            $texto = $d['tipo'] === 'Preventivo'
                ? 'Mantenimiento preventivo programado exitosamente. El equipo queda bloqueado en esas fechas.'
                : 'Mantenimiento correctivo registrado exitosamente.';
            return responseHTTP::status201($texto, $fila);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'post');
        }
    }

    /* ---------- Actualizar datos ---------- */
    // $d trae solo los campos enviados; los que no vienen se mantienen
    final public static function put(int $id, array $d, int $rol, int $idUsuario)
    {
        try {
            $actual = self::obtener($id);
            if (!$actual) {
                return responseHTTP::status400('No existe un mantenimiento con ese ID.');
            }
            if ($actual['tipo'] === 'Preventivo' && $rol !== 1) {
                return self::sinPermisoPreventivo();
            }
            $v = fn (string $k) => array_key_exists($k, $d) ? $d[$k] : $actual[$k];

            $o = self::ejecutarOut(
                'CALL sp_mantenimiento_actualizar(:id, :u, :prov, :crit, :lim, :ini, :fin, :falla, @msg)',
                [':id' => $id, ':u' => $idUsuario, ':prov' => $v('id_proveedor'), ':crit' => $v('criterio'),
                 ':lim' => $v('dias_uso_limite'), ':ini' => $v('fecha_inicio'), ':fin' => $v('fecha_fin'),
                 ':falla' => $v('falla')],
                ['msg']
            );
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'put');
            }
            return responseHTTP::status200('Mantenimiento actualizado exitosamente.', self::obtener($id));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'put');
        }
    }

    /* ---------- Cambios de estado ---------- */
    // Inicia un preventivo programado: el equipo pasa a Mantenimiento
    final public static function iniciar(int $id, int $idUsuario)
    {
        try {
            if (!self::obtener($id)) {
                return responseHTTP::status400('No existe un mantenimiento con ese ID.');
            }
            $o = self::ejecutarOut('CALL sp_mantenimiento_iniciar(:id, :u, @msg)', [':id' => $id, ':u' => $idUsuario], ['msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'iniciar');
            }
            return responseHTTP::status200('Mantenimiento iniciado. El equipo pasó a Mantenimiento.', self::obtener($id));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'iniciar');
        }
    }

    // CU-17: registra costo y fecha de salida; el equipo vuelve a Disponible
    final public static function finalizar(int $id, array $d, int $rol, int $idUsuario)
    {
        try {
            $actual = self::obtener($id);
            if (!$actual) {
                return responseHTTP::status400('No existe un mantenimiento con ese ID.');
            }
            if ($actual['tipo'] === 'Preventivo' && $rol !== 1) {
                return self::sinPermisoPreventivo();
            }
            // A2: costo mayor al límite (costo de adquisición del equipo) requiere al Administrador
            if ($actual['estado'] === 'En proceso' && $d['costo'] > (float) $actual['costo_adquisicion'] && $rol !== 1) {
                return responseHTTP::status403('El costo (' . number_format($d['costo'], 2, '.', '')
                    . ') supera el límite del equipo (' . $actual['costo_adquisicion']
                    . '). Requiere la autorización del Administrador.');
            }

            $o = self::ejecutarOut(
                'CALL sp_mantenimiento_finalizar(:id, :u, :costo, :fin, :prov, :aut, @msg)',
                [':id' => $id, ':u' => $idUsuario, ':costo' => $d['costo'], ':fin' => $d['fecha_fin'],
                 ':prov' => $d['id_proveedor'], ':aut' => $rol === 1 ? 1 : 0],
                ['msg']
            );
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'finalizar');
            }
            return responseHTTP::status200(ucfirst(rtrim(preg_replace('/^OK:\s*/', '', $o['msg']), '.')) . '.', self::obtener($id));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'finalizar');
        }
    }

    // Baja lógica: cancela un mantenimiento que todavía no empezó
    final public static function cancelar(int $id, int $idUsuario)
    {
        try {
            if (!self::obtener($id)) {
                return responseHTTP::status400('No existe un mantenimiento con ese ID.');
            }
            $o = self::ejecutarOut('CALL sp_mantenimiento_cancelar(:id, :u, @msg)', [':id' => $id, ':u' => $idUsuario], ['msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'cancelar');
            }
            return responseHTTP::status200('Mantenimiento cancelado exitosamente.', self::obtener($id));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'cancelar');
        }
    }

    // CU-17 A1: reparación no viable -> el equipo se da de baja
    final public static function darBaja(int $id, string $motivo, int $idUsuario)
    {
        try {
            if (!self::obtener($id)) {
                return responseHTTP::status400('No existe un mantenimiento con ese ID.');
            }
            $o = self::ejecutarOut('CALL sp_mantenimiento_dar_baja(:id, :u, :m, @msg)',
                [':id' => $id, ':u' => $idUsuario, ':m' => $motivo], ['msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'darBaja');
            }
            return responseHTTP::status200('El equipo fue dado de baja por reparación no viable.', self::obtener($id));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'darBaja');
        }
    }
}
