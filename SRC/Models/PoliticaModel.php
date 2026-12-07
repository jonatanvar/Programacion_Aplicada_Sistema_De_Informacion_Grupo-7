<?php

namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class PoliticaModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function listar(): array
    {
        $stmt = self::getConnection()->prepare('CALL sp_politica_listar()');
        $stmt->execute();
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("PoliticaModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consulta ---------- */
    final public static function getAll()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::listar());
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    /* ---------- Actualización (CU-12) ----------
       Reemplaza TODOS los tramos vigentes por los nuevos. Los anteriores
       quedan inactivos (historial) y el cambio se registra en bitácora
       como fotografía histórica en JSON.
       Todo en una transacción: o se guarda completo o no se guarda nada. */
    final public static function reemplazar(array $tramos, int $idUsuario)
    {
        $pdo = null;

        try {
            $pdo = self::getConnection();
            $pdo->beginTransaction();

            // Desactivar los tramos de la política anterior.
            $stmt = $pdo->prepare('CALL sp_politica_desactivar()');
            $stmt->execute();
            $stmt->closeCursor();

            // Insertar los nuevos tramos y preparar su fotografía histórica.
            $ins = $pdo->prepare('CALL sp_politica_insertar(:min, :max, :pct)');

            $tramosHistoricos = [];

            foreach ($tramos as $t) {
                $ins->execute([
                    ':min' => $t['dias_min'],
                    ':max' => $t['dias_max'],
                    ':pct' => $t['porcentaje_penalizacion'],
                ]);
                $ins->closeCursor();

                $tramosHistoricos[] = [
                    'dias_min' => (int) $t['dias_min'],
                    'dias_max' => ($t['dias_max'] === null || $t['dias_max'] === '')
                        ? null
                        : (int) $t['dias_max'],
                    'porcentaje_penalizacion' => (float) $t['porcentaje_penalizacion'],
                ];
            }

            // Guardar la configuración completa en bitácora como JSON.
            $instantanea = [
                'tipo' => 'SNAPSHOT_POLITICA_CANCELACION',
                'tramos' => $tramosHistoricos,
            ];

            $detalle = json_encode(
                $instantanea,
                JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
            );

            if ($detalle === false) {
                throw new \PDOException('No se pudo generar la fotografía histórica de la política');
            }

            $bit = $pdo->prepare('CALL sp_politica_bitacora(:u, :d)');
            $bit->execute([
                ':u' => $idUsuario,
                ':d' => $detalle,
            ]);
            $bit->closeCursor();

            $pdo->commit();

            return responseHTTP::status200(
                'Política de cancelación actualizada. No afecta reservas ya confirmadas.',
                self::listar()
            );

        } catch (\PDOException $e) {
            if ($pdo && $pdo->inTransaction()) {
                $pdo->rollBack();
            }

            return self::errorBD($e, 'reemplazar');
        }
    }
}