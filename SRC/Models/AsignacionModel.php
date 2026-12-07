<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class AsignacionModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function filas(string $sql, array $p = []): array
    {
        $stmt = self::getConnection()->prepare($sql);
        $stmt->execute($p);
        $res = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $res;
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("AsignacionModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function eventos()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_asignacion_eventos()'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'eventos');
        }
    }

    final public static function disponibles(int $evento, ?int $especialidad)
    {
        try {
            if (!self::filas('CALL sp_asignacion_evento_obtener(:id)', [':id' => $evento])) {
                return responseHTTP::status400('No existe un evento con ese ID.');
            }
            $res = self::filas('CALL sp_asignacion_disponibles(:ev, :es)',
                [':ev' => $evento, ':es' => $especialidad]);
            // A1: sin técnicos disponibles
            $msg = $res ? 'Consulta exitosa.'
                : 'No hay técnicos disponibles. Ajuste la solicitud o contrate personal externo.';
            return responseHTTP::status200($msg, $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'disponibles');
        }
    }

    final public static function getAll()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_asignacion_listar(NULL)'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $res = self::filas('CALL sp_asignacion_listar(:id)', [':id' => $id]);
            if (!$res) {
                return responseHTTP::status400('No existe una asignación con ese ID.');
            }
            return responseHTTP::status200('Consulta exitosa.', $res[0]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    /* ---------- Escritura ---------- */
    // $id null = nueva asignación; con valor = reasignar o revisar fechas (A4)
    final public static function guardar(?int $id, ?int $evento, int $tecnico, int $usuario)
    {
        try {
            $r = self::filas('CALL sp_asignacion_guardar(:id, :ev, :tec, :usu)',
                [':id' => $id, ':ev' => $evento, ':tec' => $tecnico, ':usu' => $usuario])[0];
            if ((int) $r['ok'] !== 1) {
                return responseHTTP::status400($r['mensaje']);
            }
            $datos = self::filas('CALL sp_asignacion_listar(:id)', [':id' => (int) $r['id_asignacion']])[0];
            return $id === null
                ? responseHTTP::status201('Técnico asignado exitosamente. ID: ' . $r['id_asignacion'], $datos)
                : responseHTTP::status200('Asignación actualizada exitosamente.', $datos);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'guardar');
        }
    }
}
