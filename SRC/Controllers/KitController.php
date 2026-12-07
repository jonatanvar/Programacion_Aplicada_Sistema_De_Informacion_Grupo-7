<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\KitModel;

class KitController
{
    private const MAX_INT_ID = 2147483647;
    private const MAX_TARIFA = 99999999.99;

    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private $data,
        private array  $headers
    ) {}

    /* ---------- Auxiliares ---------- */
    // Roles según la matriz: 1 Administrador, 2 Ventas, 3 Bodega, 4 Técnico
    private function permitirRoles(array $roles): void
    {
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);
        if (!in_array($rol, $roles, true)) {
            die(json_encode(responseHTTP::status403('No tiene permisos para esta acción.')));
        }
    }

    private function soloAdmin(): void
    {
        $this->permitirRoles([1]);
    }

    private static function idEnRango($valor): bool
    {
        if (is_int($valor)) {
            return $valor >= 1 && $valor <= self::MAX_INT_ID;
        }
        if (is_string($valor) && ctype_digit($valor)) {
            $num = (float) $valor;
            return $num >= 1 && $num <= self::MAX_INT_ID;
        }
        return false;
    }

    /**
     * Valida una tarifa compatible con DECIMAL(10,2).
     * Acepta como máximo dos decimales y un valor máximo de 99,999,999.99.
     */
    private static function tarifaValida($valor): bool
    {
        if (is_bool($valor) || !is_scalar($valor)) {
            return false;
        }

        // Evita notación científica, valores negativos y más de dos decimales.
        if (!preg_match('/^\d+(?:\.\d{1,2})?$/D', (string) $valor)) {
            return false;
        }

        $tarifa = (float) $valor;

        return is_finite($tarifa)
            && $tarifa > 0
            && $tarifa <= self::MAX_TARIFA;
    }

    // Valida los campos comunes (codigo, nombre, tarifa_dia)
    private static function validarBase($d): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos del kit en formato JSON.';
        }

        foreach (['codigo', 'nombre', 'tarifa_dia'] as $c) {
            if (!isset($d[$c]) || is_bool($d[$c]) || (is_scalar($d[$c]) && trim((string) $d[$c]) === '')) {
                return "El campo $c es requerido.";
            }

            if (!is_scalar($d[$c])) {
                return "El campo $c no es válido.";
            }
        }

        if (strlen(trim((string) $d['codigo'])) > 20) {
            return 'El código no puede pasar de 20 caracteres.';
        }

        if (strlen(trim((string) $d['nombre'])) > 100) {
            return 'El nombre no puede pasar de 100 caracteres.';
        }

        if (!self::tarifaValida($d['tarifa_dia'])) {
            return 'La tarifa diaria debe ser mayor a 0, tener como máximo dos decimales y no exceder 99,999,999.99.';
        }

        return null;
    }

    private static function validarPost($d): ?string
    {
        if ($e = self::validarBase($d)) {
            return $e;
        }

        if (!isset($d['equipos']) || !is_array($d['equipos']) || count($d['equipos']) === 0) {
            return 'El kit debe incluir al menos un equipo en "equipos" (lista de IDs).';
        }

        foreach ($d['equipos'] as $id) {
            if (!self::idEnRango($id)) {
                return 'Cada equipo de la lista debe ser un ID entero válido.';
            }
        }

        return null;
    }

    private static function validarPut($d): ?string
    {
        if ($e = self::validarBase($d)) {
            return $e;
        }

        if (!isset($d['activo']) || !in_array($d['activo'], [0, 1, '0', '1'], true)) {
            return 'El campo activo es requerido (0 o 1).';
        }

        return null;
    }

    private function idValido(string $id): bool
    {
        return self::idEnRango($id);
    }

    /* ---------- C R U D ---------- */
    // POST kit   (solo Administrador)
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->soloAdmin();

            if ($error = self::validarPost($this->data)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                $d = [
                    'codigo'     => trim((string) $this->data['codigo']),
                    'nombre'     => trim((string) $this->data['nombre']),
                    'tarifa_dia' => (float) $this->data['tarifa_dia'],
                    'equipos'    => array_values(array_unique(array_map('intval', $this->data['equipos']))),
                ];

                echo json_encode(KitModel::post($d));
            }

            exit;
        }
    }

    // GET kit   (Administrador, Ventas y Bodega)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);

            echo json_encode(KitModel::getAll());
            exit;
        }
    }

    // GET kit/{id}   (Administrador, Ventas y Bodega)
    final public function getKit(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);

            $id = $this->params[1] ?? '';

            if (!$this->idValido($id)) {
                echo json_encode(responseHTTP::status400('El ID del kit no es válido o está fuera de rango.'));
            } else {
                echo json_encode(KitModel::getOne((int) $id));
            }

            exit;
        }
    }

    // PUT kit/{id}   (solo Administrador)
    final public function putKit(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->soloAdmin();

            $id = $this->params[1] ?? '';

            if (!$this->idValido($id)) {
                echo json_encode(responseHTTP::status400('El ID del kit no es válido o está fuera de rango.'));
            } elseif ($error = self::validarPut($this->data)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                $d = [
                    'codigo'     => trim((string) $this->data['codigo']),
                    'nombre'     => trim((string) $this->data['nombre']),
                    'tarifa_dia' => (float) $this->data['tarifa_dia'],
                    'activo'     => (int) $this->data['activo'],
                ];

                echo json_encode(KitModel::put((int) $id, $d));
            }

            exit;
        }
    }

    // DELETE kit/{id}   (baja lógica, solo Administrador)
    final public function deleteKit(string $endpoint)
    {
        if ($this->method === 'delete' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->soloAdmin();

            $id = $this->params[1] ?? '';

            if (!$this->idValido($id)) {
                echo json_encode(responseHTTP::status400('El ID del kit no es válido o está fuera de rango.'));
            } else {
                echo json_encode(KitModel::delete((int) $id));
            }

            exit;
        }
    }

    /* ---------- Equipos del kit (solo Administrador) ---------- */
    // POST kit/{id}/equipo   body: {"id_equipo": 3}
    final public function agregarEquipo(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->soloAdmin();

            $id = $this->params[1] ?? '';
            $eq = is_array($this->data) ? ($this->data['id_equipo'] ?? null) : null;

            if (!$this->idValido($id)) {
                echo json_encode(responseHTTP::status400('El ID del kit no es válido o está fuera de rango.'));
            } elseif (!self::idEnRango($eq)) {
                echo json_encode(responseHTTP::status400('El campo id_equipo es requerido y debe ser un entero válido.'));
            } else {
                echo json_encode(KitModel::agregarEquipo((int) $id, (int) $eq));
            }

            exit;
        }
    }

    // DELETE kit/{id}/equipo/{id_equipo}
    final public function quitarEquipo(string $endpoint)
    {
        if ($this->method === 'delete' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->soloAdmin();

            $id = $this->params[1] ?? '';
            $eq = $this->params[3] ?? '';

            if (!$this->idValido($id) || !$this->idValido($eq)) {
                echo json_encode(responseHTTP::status400('Los IDs no son válidos o están fuera de rango.'));
            } else {
                echo json_encode(KitModel::quitarEquipo((int) $id, (int) $eq));
            }

            exit;
        }
    }
}
