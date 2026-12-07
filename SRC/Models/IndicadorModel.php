<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

/**
 * Dashboard · Indicadores de operación. Solo lectura.
 * Los cálculos están en los procedimientos sp_indicador_* (script 32); aquí se arman los
 * totales y se quitan los datos de dinero a quien no es Administrador.
 */
class IndicadorModel extends connectionDB
{
    private static function filas(string $sql, array $params = []): array
    {
        $stmt = self::getConnection()->prepare($sql);
        $stmt->execute($params);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("IndicadorModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    private static function dinero(float $n): string
    {
        return number_format($n, 2, '.', '');
    }

    private static function pct(float $parte, float $total): ?string
    {
        return $total > 0 ? number_format($parte * 100 / $total, 2, '.', '') : null;
    }

    /* ---------- Estado de la bodega ---------- */
    final public static function getBodega()
    {
        try {
            $f = self::filas('CALL sp_indicador_bodega_estado()')[0] ?? [];
            return responseHTTP::status200('Consulta exitosa.', $f);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getBodega');
        }
    }

    /* ---------- Indicadores por equipo e incidentes ---------- */
    final public static function getOperacion(string $desde, string $hasta, bool $esAdmin)
    {
        try {
            $equipos = self::filas('CALL sp_indicador_equipos(:d, :h)', [':d' => $desde, ':h' => $hasta]);
            $inc     = self::filas('CALL sp_indicador_incidentes(:d, :h)', [':d' => $desde, ':h' => $hasta])[0] ?? [];

            $ingreso = $gasto = $costos = $acum = 0.0;
            $alq = $disp = 0;
            foreach ($equipos as $e) {
                $ingreso += (float) $e['ingreso_periodo'];
                $gasto   += (float) $e['gasto_mantenimiento'];
                $acum    += (float) $e['ingreso_acumulado'];
                $costos  += (float) $e['costo_adquisicion'];
                $alq     += (int) $e['dias_alquilados'];
                $disp    += (int) $e['dias_disponibles'];
            }
            $devueltas = (int) ($inc['reservas_devueltas'] ?? 0);
            $conInc    = (int) ($inc['reservas_con_incidente'] ?? 0);
            $incidentes = $inc + ['tasa_incidentes_pct' => self::pct($conInc, $devueltas)];

            $resumen = [
                'gasto_mantenimiento'  => self::dinero($gasto),
                'costo_relativo_pct'   => self::pct($gasto, $ingreso),
            ];

            if ($esAdmin) {
                $resumen += [
                    'ingreso_periodo'      => self::dinero($ingreso),
                    'dias_alquilados'      => $alq,
                    'dias_disponibles'     => $disp,
                    'utilizacion_pct'      => $disp > 0 ? number_format(min(100, $alq * 100 / $disp), 2, '.', '') : null,
                    'retorno_inversion_pct' => self::pct($acum, $costos),
                    'equipos_con_ingreso'  => count(array_filter($equipos, fn ($e) => (float) $e['ingreso_periodo'] > 0)),
                ];
            } else {
                // Bodega no ve ingresos, utilización ni retorno de inversión
                $campos = ['id_equipo', 'codigo', 'nombre', 'categoria', 'estado', 'gasto_mantenimiento', 'costo_relativo_pct'];
                $equipos = array_map(fn ($e) => array_intersect_key($e, array_flip($campos)), $equipos);
            }

            return responseHTTP::status200('Consulta exitosa.', [
                'periodo'    => [
                    'desde'         => $desde,
                    'hasta'         => $hasta,
                    'hasta_efectivo' => min($hasta, date('Y-m-d')),
                ],
                'resumen'    => $resumen,
                'incidentes' => $incidentes,
                'equipos'    => $equipos,
            ]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOperacion');
        }
    }
}
