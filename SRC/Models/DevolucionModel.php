<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

/**
 * CU-14 · Registrar devolución de equipos.
 * La devolución (lista, incidentes, cargo por retraso, estado del equipo y mantenimiento
 * correctivo si hay daño) la guarda sp_registrar_devolucion (script 02), que es
 * transaccional. Este modelo valida las reglas del CU antes de llamarlo.
 */
class DevolucionModel extends connectionDB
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
            error_log("DevolucionModel::$donde -> $mensaje");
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
        error_log("DevolucionModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_devolucion_listar()'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $lista = self::fila('CALL sp_devolucion_obtener(:id)', [':id' => $id]);
            if (!$lista) {
                return responseHTTP::status400('No existe una lista de devolución con ese ID.');
            }
            $lista['fotos']      = self::filas('CALL sp_devolucion_fotos(:id)', [':id' => $id]);
            $lista['incidentes'] = self::filas('CALL sp_devolucion_incidentes(:id)', [':id' => $id]);
            return responseHTTP::status200('Consulta exitosa.', $lista);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    // Paso 1 y 2 del CU: el contrato, sus equipos y la lista de salida de cada uno
    final public static function getReserva(int $idReserva)
    {
        try {
            $reserva = self::fila('CALL sp_devolucion_reserva_obtener(:id)', [':id' => $idReserva]);
            if (!$reserva) {
                return responseHTTP::status400('No existe una reserva con ese ID.');
            }
            $equipos = self::filas('CALL sp_devolucion_reserva_equipos(:id)', [':id' => $idReserva]);
            $reserva['equipos'] = $equipos;
            $reserva['equipos_pendientes_de_devolucion'] = count(array_filter(
                $equipos, fn ($e) => (int) $e['salida_registrada'] > 0 && (int) $e['devolucion_registrada'] === 0
            ));  // solo cuentan los equipos que salieron (RN-06)
            return responseHTTP::status200('Consulta exitosa.', $reserva);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getReserva');
        }
    }

    /* ---------- Registro de la devolución ---------- */
    /**
     * $d: id_reserva, id_equipo|codigo, condicion, accesorios, observaciones,
     *     hay_dano (0/1), hay_faltante (0/1), descripcion, fotos[]
     */
    final public static function post(array $d, int $idUsuario)
    {
        try {
            $reserva = self::fila('CALL sp_devolucion_reserva_obtener(:id)', [':id' => $d['id_reserva']]);
            if (!$reserva) {
                return responseHTTP::status400('No existe una reserva con ese ID.');
            }
            if ($reserva['estado'] !== 'En curso') {
                return responseHTTP::status400('La reserva está ' . $reserva['estado']
                    . '; solo se reciben equipos de una reserva En curso.');
            }

            $equipos = self::filas('CALL sp_devolucion_reserva_equipos(:id)', [':id' => $d['id_reserva']]);

            // Paso 1: el equipo se identifica escaneando su código (CU-23) o por ID
            if ($d['codigo'] !== null) {
                $hallado = self::fila('CALL sp_devolucion_buscar_equipo(:c)', [':c' => $d['codigo']]);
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
            if ((int) $equipo['devolucion_registrada'] > 0) {
                return responseHTTP::status400('El equipo ' . $equipo['codigo'] . ' ya fue devuelto en esta reserva.');
            }
            if ((int) $equipo['salida_registrada'] === 0 || $equipo['estado_equipo'] !== 'Alquilado') {
                return responseHTTP::status400('El equipo ' . $equipo['codigo']
                    . ' no está Alquilado en esta reserva; no tiene una salida registrada.');
            }

            // Registro transaccional
            $out = self::ejecutarOut(
                'CALL sp_registrar_devolucion(:r, :e, :u, :cond, :acc, :obs, :dano, :falt, :descr, @id_lista, @msg)',
                [':r' => $d['id_reserva'], ':e' => $idEquipo, ':u' => $idUsuario,
                 ':cond' => $d['condicion'], ':acc' => $d['accesorios'], ':obs' => $d['observaciones'],
                 ':dano' => $d['hay_dano'], ':falt' => $d['hay_faltante'], ':descr' => $d['descripcion']],
                ['id_lista', 'msg']
            );
            if (!isset($out['msg']) || !str_starts_with($out['msg'], 'OK')) {
                return self::fallo($out['msg'] ?? null, 'post');
            }
            $idLista = (int) $out['id_lista'];

            // Fotografías de la devolución (obligatorias si hay daño: A1)
            $guardadas = 0;
            $fallidas  = 0;
            foreach ($d['fotos'] as $ruta) {
                $o = self::ejecutarOut('CALL sp_devolucion_agregar_foto(:l, :ruta, :u, @id_foto, @msg)',
                    [':l' => $idLista, ':ruta' => $ruta, ':u' => $idUsuario], ['id_foto', 'msg']);
                if (isset($o['msg']) && str_starts_with($o['msg'], 'OK')) {
                    $guardadas++;
                } else {
                    $fallidas++;
                    error_log('DevolucionModel::post foto -> ' . ($o['msg'] ?? ''));
                }
            }

            // Resultado: paso 4 (comparar con la salida) y paso 6 (continuar con la liquidación)
            $incidentes = self::filas('CALL sp_devolucion_incidentes(:l)', [':l' => $idLista]);
            $diasRetraso = 0;
            foreach ($incidentes as $i) {
                if ($i['tipo'] === 'Retraso') {
                    $diasRetraso = (int) $i['dias_retraso'];
                }
            }
            $equiposAhora = self::filas('CALL sp_devolucion_reserva_equipos(:id)', [':id' => $d['id_reserva']]);
            $estadoFinal = null;
            foreach ($equiposAhora as $e) {
                if ((int) $e['id_equipo'] === $idEquipo) {
                    $estadoFinal = $e['estado_equipo'];
                }
            }
            // Solo cuentan los equipos que salieron: uno que nunca salió (RN-06) no se puede devolver
            $pendientes = count(array_filter($equiposAhora, fn ($e) => (int) $e['salida_registrada'] > 0 && (int) $e['devolucion_registrada'] === 0));

            $data = [
                'id_lista'      => $idLista,
                'id_reserva'    => $d['id_reserva'],
                'id_equipo'     => $idEquipo,
                'codigo'        => $equipo['codigo'],
                'estado_equipo' => $estadoFinal,
                'dias_retraso'  => $diasRetraso,
                'incidentes'    => $incidentes,
                'comparacion'   => [
                    'condicion_salida'     => $equipo['condicion_salida'],
                    'condicion_devolucion' => $d['condicion'],
                    'cambio_condicion'     => strcasecmp((string) $equipo['condicion_salida'], $d['condicion']) !== 0,
                    'accesorios_salida'    => $equipo['accesorios_salida'],
                    'accesorios_devolucion' => $d['accesorios'],
                ],
                'fotos_guardadas' => $guardadas,
                'equipos_pendientes_de_devolucion' => $pendientes,
                'listo_para_liquidar' => $pendientes === 0,
            ];
            if ($d['hay_dano'] === 1) {
                $data['mantenimiento'] = 'El equipo pasó a Mantenimiento y se abrió un correctivo (CU-17).';
            }
            if ($fallidas > 0) {
                $data['advertencia'] = "No se pudieron guardar $fallidas foto(s); agréguelas con POST devolucion/$idLista/foto.";
            }
            return responseHTTP::status201('Devolución registrada exitosamente. ID de lista: ' . $idLista, $data);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'post');
        }
    }

    // Agrega una fotografía (ruta) a una lista de devolución ya registrada
    final public static function agregarFoto(int $idLista, string $ruta, int $idUsuario)
    {
        try {
            $o = self::ejecutarOut('CALL sp_devolucion_agregar_foto(:l, :ruta, :u, @id_foto, @msg)',
                [':l' => $idLista, ':ruta' => $ruta, ':u' => $idUsuario], ['id_foto', 'msg']);
            if (!isset($o['msg']) || !str_starts_with($o['msg'], 'OK')) {
                return self::fallo($o['msg'] ?? null, 'agregarFoto');
            }
            return responseHTTP::status201('Foto registrada exitosamente.', ['id_foto' => (int) $o['id_foto']]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'agregarFoto');
        }
    }
}
