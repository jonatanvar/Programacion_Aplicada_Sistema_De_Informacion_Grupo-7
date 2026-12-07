<?php
namespace App\Models;

use App\Config\Reglas;
use App\Config\responseHTTP;
use App\DB\connectionDB;

class DashboardModel extends connectionDB
{
    private const NA = 'N/A';   // CU-21 A2: división entre cero

    /* ---------- Auxiliares ---------- */
    private static function filas(\PDO $con, string $sql, array $params = []): array
    {
        $stmt = $con->prepare($sql);
        $stmt->execute($params);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    // Porcentaje (num / den * 100) o "N/A" si el denominador es 0
    private static function pct(float $num, float $den, int $dec = 2)
    {
        return $den > 0 ? round($num / $den * 100, $dec) : self::NA;
    }

    // Razón (num / den) o "N/A" si el denominador es 0
    private static function razon(float $num, float $den, int $dec = 4)
    {
        return $den > 0 ? round($num / $den, $dec) : self::NA;
    }

    private static function dias(string $desde, string $hasta): int
    {
        return (int) (new \DateTime($desde))->diff(new \DateTime($hasta))->days + 1;
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("DashboardModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Indicadores (7) ---------- */
    final public static function indicadores(string $desde, string $hasta)
    {
        try {
            $con = self::getConnection();
            $p   = [':d' => $desde, ':h' => $hasta];

            $filas = self::filas($con, 'CALL sp_dashboard_equipos(:d, :h)', $p);
            $r     = self::filas($con, 'CALL sp_dashboard_resumen(:d, :h)', $p)[0] ?? [];

            $equipos = [];
            $sumAlq = 0;
            $sumDisp = 0;
            foreach ($filas as $f) {
                $disp    = (int) $f['dias_disponibles'];
                $alq     = (int) $f['dias_alquilados'];
                $ingP    = (float) $f['ingreso_periodo'];
                $ingA    = (float) $f['ingreso_acumulado'];
                $costoM  = (float) $f['costo_mantenimiento'];
                $costoAd = (float) $f['costo_adquisicion'];
                $sumAlq  += $alq;
                $sumDisp += $disp;

                $util = $disp > 0 ? round(min($alq / $disp, 1) * 100, 2) : self::NA;
                $roi  = self::razon($ingA, $costoAd);
                $rel  = self::razon($costoM, $ingP);

                $equipos[] = [
                    'id_equipo'                   => (int) $f['id_equipo'],
                    'codigo'                      => $f['codigo'],
                    'nombre'                      => $f['nombre'],
                    'categoria'                   => $f['categoria'],
                    'estado'                      => $f['estado'],
                    'dias_disponibles'            => $disp,
                    'dias_alquilados'             => $alq,
                    'utilizacion_pct'             => $util,
                    'ingreso_periodo'             => $ingP,
                    'ingreso_acumulado'           => $ingA,
                    'costo_adquisicion'           => $costoAd,
                    'roi'                         => $roi,
                    'roi_pct'                     => $roi === self::NA ? self::NA : round($roi * 100, 2),
                    'costo_mantenimiento'         => $costoM,
                    'costo_mantenimiento_relativo' => $rel,
                ];
            }

            $emitidas    = (int) ($r['cotizaciones_emitidas'] ?? 0);
            $convertidas = (int) ($r['cotizaciones_convertidas'] ?? 0);
            $alquileres  = (int) ($r['alquileres_totales'] ?? 0);
            $conInc      = (int) ($r['alquileres_con_incidente'] ?? 0);
            $clientes    = (int) ($r['clientes_periodo'] ?? 0);
            $recurrentes = (int) ($r['clientes_recurrentes'] ?? 0);
            $ingresoTot  = (float) ($r['ingreso_total'] ?? 0);

            $data = [
                'periodo' => ['desde' => $desde, 'hasta' => $hasta, 'dias' => self::dias($desde, $hasta)],
                'generales' => [
                    'utilizacion_global_pct' => self::pct($sumAlq, $sumDisp),
                    'ingreso_total'          => $ingresoTot,
                    'conversion_cotizaciones' => [
                        'emitidas'    => $emitidas,
                        'convertidas' => $convertidas,
                        'porcentaje'  => self::pct($convertidas, $emitidas),
                    ],
                    'tasa_incidentes' => [
                        'alquileres_con_incidente' => $conInc,
                        'alquileres_totales'       => $alquileres,
                        'porcentaje'               => self::pct($conInc, $alquileres),
                    ],
                    'clientes_recurrentes' => [
                        'recurrentes'      => $recurrentes,
                        'clientes_periodo' => $clientes,
                        'porcentaje'       => self::pct($recurrentes, $clientes),
                    ],
                ],
                'equipos'   => $equipos,
                'criterios' => [
                    'alquiler'            => 'Reserva Confirmada, En curso o Finalizada; pertenece al periodo si su fecha de inicio cae en él.',
                    'utilizacion'         => 'Días alquilados ÷ días disponibles × 100 (días disponibles = días del periodo menos días en mantenimiento).',
                    'ingreso'             => 'Suma de los subtotales de las líneas de reserva del equipo.',
                    'roi'                 => 'Ingresos acumulados (de toda la vida del equipo) ÷ costo de adquisición.',
                    'costo_mantenimiento_relativo' => 'Gasto de mantenimiento del periodo ÷ ingresos del equipo en el periodo.',
                    'conversion'          => 'Cotizaciones convertidas ÷ cotizaciones emitidas en el periodo × 100.',
                    'tasa_incidentes'     => 'Alquileres (En curso o Finalizada) con daño o faltante ÷ alquileres totales × 100.',
                    'clientes_recurrentes' => 'Clientes con 2 o más alquileres en el periodo ÷ clientes del periodo × 100.',
                    'na'                  => 'N/A = el denominador es 0.',
                ],
            ];

            // A1: sin datos en el periodo
            $sinDatos = $sumAlq === 0 && $ingresoTot == 0 && $emitidas === 0 && $alquileres === 0;
            if ($sinDatos) {
                return responseHTTP::status200('No hay datos de alquileres en el periodo seleccionado.', $data);
            }
            return responseHTTP::status200('Consulta exitosa.', $data);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'indicadores');
        }
    }

    /* ---------- Gráficos de ingresos: categoría, mes, trimestre y temporada ---------- */
    final public static function ingresos(string $desde, string $hasta)
    {
        try {
            $con = self::getConnection();
            $p   = [':d' => $desde, ':h' => $hasta];

            $cats  = self::filas($con, 'CALL sp_dashboard_ingresos_categoria(:d, :h)', $p);
            $meses = self::filas($con, 'CALL sp_dashboard_ingresos_mes(:d, :h)', $p);

            $total = 0.0;
            foreach ($cats as $c) {
                $total += (float) $c['ingreso'];
            }

            $porCategoria = [];
            foreach ($cats as $c) {
                $ing = (float) $c['ingreso'];
                $porCategoria[] = [
                    'id_categoria' => (int) $c['id_categoria'],
                    'categoria'    => $c['categoria'],
                    'ingreso'      => $ing,
                    'alquileres'   => (int) $c['alquileres'],
                    'porcentaje'   => self::pct($ing, $total),
                ];
            }

            // Rellena los meses sin movimiento con 0 (para que el gráfico no tenga huecos)
            $mapa = [];
            foreach ($meses as $m) {
                $mapa[$m['anio_mes']] = ['ingreso' => (float) $m['ingreso'], 'alquileres' => (int) $m['alquileres']];
            }
            $porMes = [];
            $porTrimestre = [];
            $porTemporada = [
                'Baja' => ['ingreso' => 0.0, 'alquileres' => 0],
                'Alta' => ['ingreso' => 0.0, 'alquileres' => 0],
            ];
            $cursor = (new \DateTime($desde))->modify('first day of this month');
            $fin    = new \DateTime($hasta);
            while ($cursor <= $fin) {
                $clave = $cursor->format('Y-m');
                $ing   = $mapa[$clave]['ingreso'] ?? 0.0;
                $alq   = $mapa[$clave]['alquileres'] ?? 0;
                $temp  = Reglas::esTemporadaBaja($clave . '-01') ? 'Baja' : 'Alta';   // una sola fuente: Reglas.php
                $trim  = $cursor->format('Y') . '-T' . (int) ceil((int) $cursor->format('n') / 3);

                $porMes[] = ['mes' => $clave, 'temporada' => $temp, 'ingreso' => $ing, 'alquileres' => $alq];
                $porTrimestre[$trim]['trimestre'] = $trim;
                $porTrimestre[$trim]['ingreso']   = ($porTrimestre[$trim]['ingreso'] ?? 0.0) + $ing;
                $porTrimestre[$trim]['alquileres'] = ($porTrimestre[$trim]['alquileres'] ?? 0) + $alq;
                $porTemporada[$temp]['ingreso']   += $ing;
                $porTemporada[$temp]['alquileres'] += $alq;

                $cursor->modify('first day of next month');
            }

            $temporadas = [];
            foreach ($porTemporada as $nombre => $t) {
                $temporadas[] = [
                    'temporada'  => $nombre,
                    'ingreso'    => $t['ingreso'],
                    'alquileres' => $t['alquileres'],
                    'porcentaje' => self::pct($t['ingreso'], $total),
                ];
            }

            $data = [
                'periodo'       => ['desde' => $desde, 'hasta' => $hasta],
                'ingreso_total' => $total,
                'por_categoria' => $porCategoria,
                'por_mes'       => $porMes,
                'por_trimestre' => array_values($porTrimestre),
                'por_temporada' => $temporadas,
                'criterios'     => [
                    'temporada_baja' => 'Meses definidos en Reglas.php (TEMP_BAJA_MES_INI a TEMP_BAJA_MES_FIN).',
                    'ingreso'        => 'Suma de subtotales de reservas Confirmada, En curso o Finalizada, por mes de inicio.',
                ],
            ];

            if ($total == 0) {
                return responseHTTP::status200('No hay ingresos en el periodo seleccionado.', $data);
            }
            return responseHTTP::status200('Consulta exitosa.', $data);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'ingresos');
        }
    }

    /* ---------- Calendario de ocupación ---------- */
    final public static function calendario(string $desde, string $hasta)
    {
        try {
            $con = self::getConnection();
            $p   = [':d' => $desde, ':h' => $hasta];

            $ocupacion = self::filas($con, 'CALL sp_dashboard_calendario_equipos(:d, :h)', $p);
            $eventos   = self::filas($con, 'CALL sp_dashboard_calendario_eventos(:d, :h)', $p);

            foreach ($ocupacion as &$o) {
                $o['id_equipo']  = (int) $o['id_equipo'];
                $o['referencia'] = (int) $o['referencia'];
            }
            unset($o);
            foreach ($eventos as &$e) {
                $e['id_evento']  = (int) $e['id_evento'];
                $e['id_reserva'] = (int) $e['id_reserva'];
            }
            unset($e);

            $data = [
                'periodo'   => ['desde' => $desde, 'hasta' => $hasta],
                'ocupacion' => $ocupacion,
                'eventos'   => $eventos,
            ];
            if (!$ocupacion && !$eventos) {
                return responseHTTP::status200('No hay ocupación ni eventos en el periodo seleccionado.', $data);
            }
            return responseHTTP::status200('Consulta exitosa.', $data);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'calendario');
        }
    }

    /* ---------- Estado de la bodega ---------- */
    final public static function bodega()
    {
        try {
            $con     = self::getConnection();
            $estados = self::filas($con, 'CALL sp_dashboard_bodega()');
            $alertas = self::filas($con, 'CALL sp_dashboard_bodega_alertas()')[0] ?? [];

            $total = 0;
            $lista = [];
            foreach ($estados as $e) {
                $n = (int) $e['cantidad'];
                $total += $n;
                $lista[] = ['estado' => $e['estado'], 'cantidad' => $n];
            }
            foreach ($lista as &$l) {
                $l['porcentaje'] = self::pct($l['cantidad'], $total);
            }
            unset($l);

            return responseHTTP::status200('Consulta exitosa.', [
                'total_equipos' => $total,
                'estados'       => $lista,
                'alertas'       => [
                    'devoluciones_atrasadas'  => (int) ($alertas['devoluciones_atrasadas'] ?? 0),
                    'salidas_hoy'             => (int) ($alertas['salidas_hoy'] ?? 0),
                    'mantenimientos_abiertos' => (int) ($alertas['mantenimientos_abiertos'] ?? 0),
                ],
            ]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'bodega');
        }
    }
}
