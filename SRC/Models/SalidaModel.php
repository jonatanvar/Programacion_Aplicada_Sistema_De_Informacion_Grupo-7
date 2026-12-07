<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

/**
 * CU-13 · Registrar salida de equipos.
 * El cambio de estado y el responsable los guarda sp_registrar_salida (script 02),
 * que es transaccional. Este modelo valida las reglas del CU antes de llamarlo.
 */
class SalidaModel extends connectionDB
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
            error_log("SalidaModel::$donde -> $mensaje");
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
        error_log("SalidaModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_salida_listar()'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $lista = self::fila('CALL sp_salida_obtener(:id)', [':id' => $id]);
            if (!$lista) {
                return responseHTTP::status400('No existe una lista de salida con ese ID.');
            }
            $lista['fotos'] = self::filas('CALL sp_salida_fotos(:id)', [':id' => $id]);
            return responseHTTP::status200('Consulta exitosa.', $lista);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    // Paso 1 del CU: Bodega busca el contrato (la reserva) y ve sus equipos
    final public static function getReserva(int $idReserva)
    {
        try {
            $reserva = self::fila('CALL sp_salida_reserva_obtener(:id)', [':id' => $idReserva]);
            if (!$reserva) {
                return responseHTTP::status400('No existe una reserva con ese ID.');
            }
            $equipos = self::filas('CALL sp_salida_reserva_equipos(:id)', [':id' => $idReserva]);
            $noDisp  = array_filter($equipos, fn ($e) => $e['estado_equipo'] !== 'Disponible'
                                                      && (int) $e['salida_registrada'] === 0);
            $aut = (int) (self::fila('CALL sp_salida_autorizada(:id)', [':id' => $idReserva])['autorizaciones'] ?? 0);

            $reserva['equipos']              = $equipos;
            $reserva['equipos_sin_salida']   = count(array_filter($equipos, fn ($e) => (int) $e['salida_registrada'] === 0));
            $reserva['equipos_no_disponibles'] = array_values(array_column($noDisp, 'codigo'));
            $reserva['salida_incompleta_autorizada'] = $aut > 0;
            return responseHTTP::status200('Consulta exitosa.', $reserva);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getReserva');
        }
    }

    /* ---------- Registro de la salida ---------- */
    /**
     * $d: id_reserva, id_equipo|codigo, condicion, accesorios, observaciones, fotos[]
     */
    final public static function post(array $d, int $idUsuario)
    {
        try {
            $reserva = self::fila('CALL sp_salida_reserva_obtener(:id)', [':id' => $d['id_reserva']]);
            if (!$reserva) {
                return responseHTTP::status400('No existe una reserva con ese ID.');
            }
            if (!in_array($reserva['estado'], ['Confirmada', 'En curso'], true)) {
                return responseHTTP::status400('La reserva está ' . $reserva['estado']
                    . '; solo se entregan equipos de una reserva Confirmada o En curso.');
            }

            $equipos = self::filas('CALL sp_salida_reserva_equipos(:id)', [':id' => $d['id_reserva']]);

            // A2: el equipo se identifica por código (lector de barras) o por ID
            if ($d['codigo'] !== null) {
                $hallado = self::fila('CALL sp_salida_buscar_equipo(:c)', [':c' => $d['codigo']]);
                if (!$hallado) {
                    return responseHTTP::status400('No se encontró un equipo con el código ' . $d['codigo'] . '. Verifique el código.');
                }
                $idEquipo = (int) $hallado['id_equipo'];
            } else {
                $idEquipo = (int) $d['id_equipo'];
            }

            $equipo = null;
            foreach ($equipos as $e) {
                if ((int) $e['id_equipo'] === $idEquipo) {
                    $equipo = $e;
                    break;
                }
            }
            if (!$equipo) {
                return responseHTTP::status400('El equipo indicado no pertenece a esta reserva.');
            }
            if ((int) $equipo['salida_registrada'] > 0) {
                return responseHTTP::status400('El equipo ' . $equipo['codigo'] . ' ya tiene su salida registrada en esta reserva.');
            }

            // A1 / RN-01: equipo en mantenimiento o dado de baja no sale; se avisa a Ventas
            if (in_array($equipo['estado_equipo'], ['Mantenimiento', 'Baja'], true)) {
                $st = self::getConnection()->prepare('CALL sp_salida_registrar_aviso(:r, :e, :u, :m)');
                $st->execute([':r' => $d['id_reserva'], ':e' => $idEquipo, ':u' => $idUsuario,
                              ':m' => 'El equipo ' . $equipo['codigo'] . ' esta en ' . $equipo['estado_equipo']]);
                $st->closeCursor();
                return responseHTTP::status400('El equipo ' . $equipo['codigo'] . ' está en '
                    . $equipo['estado_equipo'] . ' y no puede salir. Se dejó aviso a Ventas para ofrecer una alternativa.');
            }

            // RN-06: el contrato no sale con equipos faltantes sin autorización del Administrador
            if ($reserva['estado'] === 'Confirmada') {
                $faltantes = array_values(array_column(
                    array_filter($equipos, fn ($e) => $e['estado_equipo'] !== 'Disponible'),
                    'codigo'
                ));
                if ($faltantes) {
                    $aut = (int) (self::fila('CALL sp_salida_autorizada(:id)', [':id' => $d['id_reserva']])['autorizaciones'] ?? 0);
                    if ($aut === 0) {
                        return responseHTTP::status400('El contrato tiene equipos no disponibles ('
                            . implode(', ', $faltantes) . '). No puede salir incompleto sin la autorización del Administrador.');
                    }
                }
            }

            // Registro transaccional (cambia el equipo a Alquilado y la reserva a En curso)
            $out = self::ejecutarOut(
                'CALL sp_registrar_salida(:r, :e, :u, :cond, :acc, :obs, @id_lista, @msg)',
                [':r' => $d['id_reserva'], ':e' => $idEquipo, ':u' => $idUsuario,
                 ':cond' => $d['condicion'], ':acc' => $d['accesorios'], ':obs' => $d['observaciones']],
                ['id_lista', 'msg']
            );
            if (!isset($out['msg']) || !str_starts_with($out['msg'], 'OK')) {
                return self::fallo($out['msg'] ?? null, 'post');
            }
            $idLista = (int) $out['id_lista'];

            // Las fotos se guardan con el id de la lista de salida
            $guardadas = 0;
            $fallidas  = 0;
            foreach ($d['fotos'] as $ruta) {
                $o = self::ejecutarOut('CALL sp_salida_agregar_foto(:l, :ruta, :u, @id_foto, @msg)',
                    [':l' => $idLista, ':ruta' => $ruta, ':u' => $idUsuario], ['id_foto', 'msg']);
                if (isset($o['msg']) && str_starts_with($o['msg'], 'OK')) {
                    $guardadas++;
                } else {
                    $fallidas++;
                    error_log('SalidaModel::post foto -> ' . ($o['msg'] ?? ''));
                }
            }

            $pendientes = count(array_filter(
                self::filas('CALL sp_salida_reserva_equipos(:id)', [':id' => $d['id_reserva']]),
                fn ($e) => (int) $e['salida_registrada'] === 0
            ));
            $data = [
                'id_lista'               => $idLista,
                'id_reserva'             => $d['id_reserva'],
                'id_equipo'              => $idEquipo,
                'codigo'                 => $equipo['codigo'],
                'estado_equipo'          => 'Alquilado',
                'estado_reserva'         => 'En curso',
                'fotos_guardadas'        => $guardadas,
                'equipos_pendientes_de_salida' => $pendientes,
            ];
            if ($fallidas > 0) {
                $data['advertencia'] = "No se pudieron guardar $fallidas foto(s); agréguelas con POST salida/$idLista/foto.";
            }
            return responseHTTP::status201('Salida registrada exitosamente. ID de lista: ' . $idLista, $data);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'post');
        }
    }

    // Agrega una fotografía (ruta) a una lista de salida ya registrada
    final public static function agregarFoto(int $idLista, string $ruta, int $idUsuario)
    {
        try {
            $o = self::ejecutarOut('CALL sp_salida_agregar_foto(:l, :ruta, :u, @id_foto, @msg)',
                [':l' => $idLista, ':ruta' => $ruta, ':u' => $idUsuario], ['id_foto', 'msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'agregarFoto');
            }
            return responseHTTP::status201('Foto registrada exitosamente.', ['id_foto' => (int) $o['id_foto']]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'agregarFoto');
        }
    }

    // RN-06: el Administrador autoriza que el contrato salga con equipos no disponibles
    final public static function autorizar(int $idReserva, string $motivo, int $idUsuario)
    {
        try {
            $o = self::ejecutarOut('CALL sp_salida_autorizar(:r, :u, :m, @msg)',
                [':r' => $idReserva, ':u' => $idUsuario, ':m' => $motivo], ['msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'autorizar');
            }
            return responseHTTP::status200('Salida incompleta autorizada. Bodega ya puede registrar la salida.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'autorizar');
        }
    }
}
