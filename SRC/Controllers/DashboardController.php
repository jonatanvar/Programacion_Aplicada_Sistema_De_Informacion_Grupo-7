<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\DashboardModel;

class DashboardController
{
    private const DIAS_MAX    = 1096;   // máximo 3 años por consulta (evita consultas gigantes)
    private const ANIO_MIN    = 2000;
    private const ANIO_MAX    = 2100;

    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private $data,
        private array  $headers
    ) {}

    /* ---------- Auxiliares ---------- */
    // Roles permitidos según la matriz de permisos (1 Admin, 2 Ventas, 3 Bodega, 4 Técnico)
    private function permitirRoles(array $roles): void
    {
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);
        if (!in_array($rol, $roles, true)) {
            die(json_encode(responseHTTP::status403('No tiene permisos para esta acción.')));
        }
    }

    private static function fechaValida(string $f): bool
    {
        $d = \DateTime::createFromFormat('Y-m-d', $f);
        return $d && $d->format('Y-m-d') === $f;
    }

    // Devuelve un mensaje de error o null si el periodo es válido (CU-21 A1/A3)
    private static function validarPeriodo(string $desde, string $hasta): ?string
    {
        foreach (['desde' => $desde, 'hasta' => $hasta] as $nombre => $f) {
            if (!self::fechaValida($f)) {
                return "La fecha '$nombre' debe tener el formato AAAA-MM-DD y ser una fecha real.";
            }
            $anio = (int) substr($f, 0, 4);
            if ($anio < self::ANIO_MIN || $anio > self::ANIO_MAX) {
                return "La fecha '$nombre' debe estar entre los años " . self::ANIO_MIN . ' y ' . self::ANIO_MAX . '.';
            }
        }
        if ($desde > $hasta) {
            return 'La fecha desde no puede ser posterior a la fecha hasta.';
        }
        $dias = (int) (new \DateTime($desde))->diff(new \DateTime($hasta))->days + 1;
        if ($dias > self::DIAS_MAX) {
            return 'El periodo no puede pasar de ' . self::DIAS_MAX . ' días (3 años).';
        }
        return null;
    }

    // Valida token, rol (solo Administrador) y periodo; luego ejecuta la consulta
    private function consultarPeriodo(string $metodoModelo): void
    {
        Security::validateTokenJwt($this->headers, Security::secretKey());
        $this->permitirRoles([1]);   // CU-21: actor principal Administrador

        $desde = $this->params[2] ?? '';
        $hasta = $this->params[3] ?? '';
        $error = self::validarPeriodo($desde, $hasta);

        if ($error) {
            echo json_encode(responseHTTP::status400($error));
        } else {
            echo json_encode(DashboardModel::$metodoModelo($desde, $hasta));
        }
        exit;
    }

    /* ---------- Endpoints (solo lectura, solo Administrador) ---------- */
    // GET dashboard/indicadores/{desde}/{hasta}
    final public function indicadores(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->consultarPeriodo('indicadores');
        }
    }

    // GET dashboard/ingresos/{desde}/{hasta}
    final public function ingresos(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->consultarPeriodo('ingresos');
        }
    }

    // GET dashboard/calendario/{desde}/{hasta}
    final public function calendario(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->consultarPeriodo('calendario');
        }
    }

    // GET dashboard/bodega
    final public function bodega(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1]);
            echo json_encode(DashboardModel::bodega());
            exit;
        }
    }
}
