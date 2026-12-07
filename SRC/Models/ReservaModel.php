<?php
namespace App\Models;

use App\Config\Reglas;
use App\Config\responseHTTP;
use App\DB\connectionDB;

class ReservaModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function filas(\PDO $con, string $sql, array $params = []): array
    {
        $stmt = $con->prepare($sql);
        $stmt->execute($params);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    // Pendiente de confirmar: no Cancelada / En curso / Finalizada, sin anticipo y sin contrato
    private static function esPendiente(array $r, ?array $contrato): bool
    {
        return !in_array($r['estado'], ['Cancelada', 'En curso', 'Finalizada'], true)
            && (float) $r['anticipo'] == 0.0
            && $contrato === null;
    }

    // Detalle de los conflictos, usando el procedimiento de disponibilidad del CU-05.
    // Sin fechas, usa las de la reserva; con fechas, las nuevas (CU-11).
    private static function conflictos(\PDO $con, int $id, ?string $ini = null, ?string $fin = null): array
    {
        $res = self::filas($con, 'CALL sp_reserva_obtener(:id)', [':id' => $id]);
        if (!$res) {
            return ['conflictos' => []];
        }
        $ini = $ini ?? $res[0]['fecha_inicio'];
        $fin = $fin ?? $res[0]['fecha_fin'];

        $detalle    = self::filas($con, 'CALL sp_reserva_detalle(:id)', [':id' => $id]);
        $vistos     = [];
        $conflictos = [];
        foreach ($detalle as $linea) {
            if (isset($vistos[$linea['id_equipo']])) {
                continue;
            }
            $vistos[$linea['id_equipo']] = true;
            $c = self::filas(
                $con,
                'CALL sp_verificar_disponibilidad(:tipo, :id, :ini, :fin, :excluir)',
                [
                    ':tipo'    => 'equipo',
                    ':id'      => (int) $linea['id_equipo'],
                    ':ini'     => $ini,
                    ':fin'     => $fin,
                    ':excluir' => $id,
                ]
            );
            foreach ($c as $fila) {
                $conflictos[] = $fila;
            }
        }
        return ['conflictos' => $conflictos];
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("ReservaModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            $res = self::filas(self::getConnection(), 'CALL sp_reserva_listar()');
            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $con = self::getConnection();
            $res = self::filas($con, 'CALL sp_reserva_obtener(:id)', [':id' => $id]);
            if (!$res) {
                return responseHTTP::status400('No existe una reserva con ese ID.');
            }
            $r = $res[0];
            $r['detalle'] = self::filas($con, 'CALL sp_reserva_detalle(:id)', [':id' => $id]);
            $r['pagos']   = self::filas($con, 'CALL sp_reserva_pagos(:id)', [':id' => $id]);
            $contrato     = self::filas($con, 'CALL sp_reserva_contrato(:id)', [':id' => $id]);
            $r['contrato'] = $contrato[0] ?? null;

            // Datos para la pantalla de confirmación (RN-04 y RN-05)
            $r['pendiente_confirmacion'] = self::esPendiente($r, $r['contrato']);
            $r['anticipo_minimo']        = round((float) $r['total'] * Reglas::ANTICIPO_MINIMO, 2);
            $r['deposito_calculado']     = round((float) $r['total'] * Reglas::DEPOSITO_GARANTIA, 2);

            return responseHTTP::status200('Consulta exitosa.', $r);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    /* ---------- CU-09: confirmar reserva con anticipo ---------- */
    final public static function confirmar(int $id, float $monto, string $formaPago, int $idUsuario)
    {
        try {
            $con  = self::getConnection();   // misma conexión para leer los parámetros OUT
            $stmt = $con->prepare(
                'CALL sp_reserva_confirmar(:id, :u, :monto, :forma, :pa, :pd,
                                           @id_contrato, @numero, @deposito, @minimo, @codigo, @mensaje)'
            );
            $stmt->execute([
                ':id'    => $id,
                ':u'     => $idUsuario,
                ':monto' => $monto,
                ':forma' => $formaPago,
                ':pa'    => Reglas::ANTICIPO_MINIMO,   // RN-04
                ':pd'    => Reglas::DEPOSITO_GARANTIA, // RN-05
            ]);
            $stmt->closeCursor();

            $q   = $con->query('SELECT @id_contrato AS id_contrato, @numero AS numero, @deposito AS deposito,
                                       @minimo AS minimo, @codigo AS codigo, @mensaje AS mensaje');
            $out = $q->fetch(\PDO::FETCH_ASSOC);
            $q->closeCursor();

            switch ($out['codigo']) {
                case 'OK':
                    return responseHTTP::status200('Reserva confirmada. Contrato generado.', [
                        'id_reserva'        => $id,
                        'estado'            => 'Confirmada',
                        'anticipo'          => $monto,
                        'deposito_garantia' => (float) $out['deposito'],
                        'contrato'          => [
                            'id_contrato' => (int) $out['id_contrato'],
                            'numero'      => $out['numero'],
                        ],
                    ]);

                case 'SIN_DISPONIBILIDAD':   // A1
                    $r = responseHTTP::status400($out['mensaje'] . '. Cambie las fechas o los equipos.');
                    $r['data'] = self::conflictos($con, $id);
                    return $r;

                case 'FECHAS':
                    return responseHTTP::status400(
                        $out['mensaje'] ?? 'La fecha de inicio de la reserva ya pasó.'
                    );

                case 'ERROR_BD':             // A4: el procedimiento ya deshizo todo
                    error_log("ReservaModel::confirmar -> rollback en la reserva $id");
                    die(json_encode(responseHTTP::status500()));

                default:                     // NO_EXISTE, ESTADO, YA_CONFIRMADA, SIN_EQUIPOS, ANTICIPO (A2)
                    return responseHTTP::status400($out['mensaje'] ?? 'No se pudo confirmar la reserva.');
            }
        } catch (\PDOException $e) {
            return self::errorBD($e, 'confirmar');
        }
    }

    /* ---------- CU-11: cambiar fechas ----------
       Con $confirmar = false solo muestra la vista previa (disponibilidad, cargo y nuevo total);
       con true aplica el cambio y emite una nueva versión del contrato. */
    final public static function cambiarFechas(
        int $id, string $ini, string $fin, bool $exonerar, bool $confirmar, int $idUsuario
    ) {
        try {
            $con  = self::getConnection();
            $stmt = $con->prepare(
                'CALL sp_reserva_cambiar_fechas(:id, :u, :ini, :fin, :ex, :conf, :pd,
                    @codigo, @mensaje, @dias, @pct, @cargo_pol, @cargo, @total, @deposito, @contrato, @ver)'
            );
            $stmt->execute([
                ':id'   => $id,
                ':u'    => $idUsuario,
                ':ini'  => $ini,
                ':fin'  => $fin,
                ':ex'   => $exonerar ? 1 : 0,
                ':conf' => $confirmar ? 1 : 0,
                ':pd'   => Reglas::DEPOSITO_GARANTIA,   // RN-05
            ]);
            $stmt->closeCursor();

            $q = $con->query('SELECT @codigo AS codigo, @mensaje AS mensaje, @dias AS dias, @pct AS pct,
                                     @cargo_pol AS cargo_politica, @cargo AS cargo, @total AS total,
                                     @deposito AS deposito, @contrato AS contrato, @ver AS version');
            $o = $q->fetch(\PDO::FETCH_ASSOC);
            $q->closeCursor();

            switch ($o['codigo']) {
                case 'PREVIA':
                case 'OK':
                    $aplicado = $o['codigo'] === 'OK';
                    return responseHTTP::status200(
                        $aplicado
                            ? 'Fechas actualizadas. Se emitió una nueva versión del contrato.'
                            : 'Vista previa: no se guardó ningún cambio. Envíe "confirmar": true para aplicarlo.',
                        [
                            'id_reserva'           => $id,
                            'confirmada'           => $aplicado,
                            'nuevas_fechas'        => ['fecha_inicio' => $ini, 'fecha_fin' => $fin],
                            'dias_anticipacion'    => (int) $o['dias'],
                            'porcentaje_politica'  => (float) $o['pct'],
                            'cargo_segun_politica' => (float) $o['cargo_politica'],
                            'cargo_aplicado'       => (float) $o['cargo'],
                            'excepcion_admin'      => $exonerar,
                            'nuevo_total'          => (float) $o['total'],
                            'nuevo_deposito'       => (float) $o['deposito'],
                            'contrato'             => $aplicado
                                ? ['numero' => $o['contrato'], 'version' => (int) $o['version']]
                                : null,
                        ]
                    );

                case 'SIN_DISPONIBILIDAD':   // A5
                    $r = responseHTTP::status400($o['mensaje'] . '. Elija otras fechas.');
                    $r['data'] = self::conflictos($con, $id, $ini, $fin);
                    return $r;

                case 'ERROR_BD':
                    error_log("ReservaModel::cambiarFechas -> rollback en la reserva $id");
                    die(json_encode(responseHTTP::status500()));

                default:                     // NO_EXISTE, ESTADO, PENDIENTE, FECHAS, SIN_EQUIPOS, POLITICA
                    return responseHTTP::status400($o['mensaje'] ?? 'No se pudo cambiar las fechas.');
            }
        } catch (\PDOException $e) {
            return self::errorBD($e, 'cambiarFechas');
        }
    }

    /* ---------- CU-11: cancelar ----------
       Con $confirmar = false solo calcula la penalización; con true cancela. */
    final public static function cancelar(
        int $id, string $motivo, bool $exonerar, bool $confirmar, int $idUsuario
    ) {
        try {
            $con  = self::getConnection();
            $stmt = $con->prepare(
                'CALL sp_reserva_cancelar(:id, :u, :motivo, :ex, :conf,
                    @codigo, @mensaje, @dias, @pct, @anticipo, @pen_pol, @pen, @reembolso)'
            );
            $stmt->execute([
                ':id'     => $id,
                ':u'      => $idUsuario,
                ':motivo' => $motivo,
                ':ex'     => $exonerar ? 1 : 0,
                ':conf'   => $confirmar ? 1 : 0,
            ]);
            $stmt->closeCursor();

            $q = $con->query('SELECT @codigo AS codigo, @mensaje AS mensaje, @dias AS dias, @pct AS pct,
                                     @anticipo AS anticipo, @pen_pol AS pen_politica, @pen AS penalizacion,
                                     @reembolso AS reembolso');
            $o = $q->fetch(\PDO::FETCH_ASSOC);
            $q->closeCursor();

            switch ($o['codigo']) {
                case 'PREVIA':
                case 'OK':
                    $aplicado = $o['codigo'] === 'OK';
                    return responseHTTP::status200(
                        $aplicado
                            ? 'Reserva cancelada. Las fechas quedaron libres.'
                            : 'Vista previa: no se guardó ningún cambio. Envíe "confirmar": true para cancelar.',
                        [
                            'id_reserva'                  => $id,
                            'confirmada'                  => $aplicado,
                            'estado'                      => $aplicado ? 'Cancelada' : 'Confirmada',
                            'dias_anticipacion'           => (int) $o['dias'],
                            'porcentaje_politica'         => (float) $o['pct'],
                            'anticipo'                    => (float) $o['anticipo'],
                            'penalizacion_segun_politica' => (float) $o['pen_politica'],
                            'penalizacion_aplicada'       => (float) $o['penalizacion'],
                            'reembolso'                   => (float) $o['reembolso'],
                            'excepcion_admin'             => $exonerar,
                        ]
                    );

                case 'ERROR_BD':
                    error_log("ReservaModel::cancelar -> rollback en la reserva $id");
                    die(json_encode(responseHTTP::status500()));

                default:                     // NO_EXISTE, ESTADO, EN_CURSO (A6), POLITICA
                    return responseHTTP::status400($o['mensaje'] ?? 'No se pudo cancelar la reserva.');
            }
        } catch (\PDOException $e) {
            return self::errorBD($e, 'cancelar');
        }
    }
}