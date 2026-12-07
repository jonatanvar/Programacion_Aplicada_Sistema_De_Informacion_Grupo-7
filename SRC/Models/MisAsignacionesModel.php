<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class MisAsignacionesModel extends connectionDB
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

    // El técnico sale de la cuenta del JWT, nunca del body
    private static function miTecnico(int $usuario): int
    {
        $r = self::filas('CALL sp_asignacion_mi_tecnico(:u)', [':u' => $usuario]);
        if (!$r) {
            die(json_encode(responseHTTP::status400('Su cuenta no está enlazada a ningún técnico.')));
        }
        return (int) $r[0]['id_tecnico'];
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("MisAsignacionesModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function listar(int $usuario)
    {
        try {
            $res = self::filas('CALL sp_asignacion_mis_listar(:t)', [':t' => self::miTecnico($usuario)]);
            return responseHTTP::status200($res ? 'Consulta exitosa.' : 'No tiene asignaciones.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'listar');
        }
    }

    // Pagos calculados (RN-13); las asignaciones rechazadas no se pagan
    final public static function pagos(int $usuario)
    {
        try {
            $res = self::filas('CALL sp_asignacion_mis_listar(:t)', [':t' => self::miTecnico($usuario)]);
            $detalle = array_values(array_filter($res, fn($a) => $a['estado'] !== 'Rechazada'));
            $total = ['Confirmada' => 0.0, 'Pendiente' => 0.0];
            foreach ($detalle as $a) {
                $total[$a['estado']] += (float) $a['pago_calculado'];
            }
            return responseHTTP::status200('Consulta exitosa.', [
                'total_confirmado' => number_format($total['Confirmada'], 2, '.', ''),
                'total_pendiente'  => number_format($total['Pendiente'], 2, '.', ''),
                'detalle'          => $detalle,
            ]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'pagos');
        }
    }

    /* ---------- Respuesta del técnico ---------- */
    final public static function responder(int $id, int $usuario, string $estado)
    {
        try {
            $r = self::filas('CALL sp_asignacion_responder(:id, :t, :u, :e)', [
                ':id' => $id, ':t' => self::miTecnico($usuario), ':u' => $usuario, ':e' => $estado,
            ])[0];
            if ((int) $r['codigo'] === 403) {
                return responseHTTP::status403($r['mensaje']);
            }
            if ((int) $r['codigo'] !== 200) {
                return responseHTTP::status400($r['mensaje']);
            }
            // A1: al rechazar queda para que el Administrador busque otro técnico
            return responseHTTP::status200($estado === 'Confirmada'
                ? 'Asignación confirmada.'
                : 'Asignación rechazada. Queda pendiente de que el Administrador la reasigne.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'responder');
        }
    }
}
