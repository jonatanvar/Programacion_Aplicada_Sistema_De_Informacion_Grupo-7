<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\IndicadorModel;

/**
 * Dashboard · Indicadores de operación (solo lectura).
 * Permisos: Administrador ve todo. Bodega ve estado de la bodega, costo de mantenimiento
 * e incidentes (sin ingresos, utilización ni retorno de inversión). Ventas y Técnico: 403.
 * El rol sale del JWT, nunca del cuerpo ni de la URL.
 *
 *   GET indicador/bodega                        estado de la bodega (hoy)        (Admin, Bodega)
 *   GET indicador/operacion/{desde}/{hasta}     indicadores por equipo y tasa de  (Admin, Bodega)
 *                                               incidentes; fechas AAAA-MM-DD
 */
class IndicadorController
{
    private const FECHA_MIN   = '2000-01-01';
    private const FECHA_MAX   = '2100-12-31';
    private const MAX_DIAS    = 1830; // 5 años

    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private $data,
        private array  $headers
    ) {}

    private function rol(): int
    {
        return (int) (Security::getDataJwt()['id_rol'] ?? 0);
    }

    private function permitirRoles(array $roles): void
    {
        if (!in_array($this->rol(), $roles, true)) {
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }
    }

    // AAAA-MM-DD real (rechaza 2026-02-30, 2026-2-3, textos y fechas fuera de rango)
    private static function fechaValida($v): ?string
    {
        if (!is_string($v) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $v)) {
            return null;
        }
        $d = \DateTime::createFromFormat('Y-m-d', $v);
        if (!$d || $d->format('Y-m-d') !== $v) {
            return null;
        }
        return ($v >= self::FECHA_MIN && $v <= self::FECHA_MAX) ? $v : null;
    }

    // GET indicador/bodega   (Administrador y Bodega)
    final public function getBodega(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            echo json_encode(IndicadorModel::getBodega());
            exit;
        }
    }

    // GET indicador/operacion/{desde}/{hasta}   (Administrador y Bodega)
    final public function getOperacion(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);

            $desde = self::fechaValida($this->params[2] ?? null);
            $hasta = self::fechaValida($this->params[3] ?? null);
            if ($desde === null || $hasta === null) {
                echo json_encode(responseHTTP::status400('Indique las fechas desde y hasta con formato AAAA-MM-DD (entre 2000 y 2100).'));
                exit;
            }
            if ($desde > $hasta) {
                echo json_encode(responseHTTP::status400('La fecha desde no puede ser posterior a la fecha hasta.'));
                exit;
            }
            $dias = (int) (new \DateTime($desde))->diff(new \DateTime($hasta))->days + 1;
            if ($dias > self::MAX_DIAS) {
                echo json_encode(responseHTTP::status400('El rango no puede superar 5 años.'));
                exit;
            }
            echo json_encode(IndicadorModel::getOperacion($desde, $hasta, $this->rol() === 1));
            exit;
        }
    }
}
