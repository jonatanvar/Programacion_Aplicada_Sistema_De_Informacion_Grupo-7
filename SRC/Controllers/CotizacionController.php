<?php

namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\CotizacionModel;

class CotizacionController
{
    private const MAX_INT_ID = 2147483647;
    private const MAX_MONTO  = 99999999.99;

    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private $data,
        private array  $headers
    ) {}

    /* ---------- Auxiliares ---------- */

    private static function idEnRango($valor): bool
    {
        if (is_int($valor)) {
            return $valor >= 1 && $valor <= self::MAX_INT_ID;
        }

        if (is_string($valor) && ctype_digit($valor)) {
            $limpio = ltrim($valor, '0');

            if ($limpio === '' || strlen($limpio) > 10) {
                return false;
            }

            $num = (int) $limpio;
            return $num >= 1 && $num <= self::MAX_INT_ID;
        }

        return false;
    }

    /**
     * Valida importes y porcentajes.
     * Los valores monetarios deben ser compatibles con DECIMAL(10,2).
     * No se permite que un float tenga más de dos decimales.
     */
    private static function numeroValido($m, float $min, float $max, bool $incluyeMin): bool
    {
        if (is_bool($m) || !is_scalar($m)) {
            return false;
        }

        if (is_int($m) || is_float($m)) {
            if (!is_finite((float) $m)) {
                return false;
            }

            $num = (float) $m;

            // Evita aceptar floats con más de dos decimales.
            if (round($num, 2) !== $num) {
                return false;
            }

        } elseif (is_string($m)) {
            $str = trim($m);

            // Rechaza notación científica y más de dos decimales.
            if (
                $str === ''
                || stripos($str, 'e') !== false
                || !preg_match('/^[0-9]+(?:\.[0-9]{1,2})?$/D', $str)
            ) {
                return false;
            }

            $num = (float) $str;

        } else {
            return false;
        }

        if (!is_finite($num) || $num > $max) {
            return false;
        }

        return $incluyeMin ? $num >= $min : $num > $min;
    }

    private static function fechaValida($f): bool
    {
        if (!is_string($f) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $f)) {
            return false;
        }

        $d = \DateTime::createFromFormat('!Y-m-d', $f);

        if (!$d || $d->format('Y-m-d') !== $f) {
            return false;
        }

        $anio = (int) substr($f, 0, 4);
        return $anio >= 1900 && $anio <= 2100;
    }

    // Roles permitidos según la matriz de permisos (1 Admin, 2 Ventas, 3 Bodega, 4 Técnico)
    private function permitirRoles(array $roles): void
    {
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);

        if (!in_array($rol, $roles, true)) {
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }
    }

    private function rol(): int
    {
        return (int) (Security::getDataJwt()['id_rol'] ?? 0);
    }

    // El usuario sale del JWT, nunca del body
    private function idUsuario(): int
    {
        return (int) (Security::getDataJwt()['id_usuario'] ?? 0);
    }

    // Devuelve un mensaje de error o null si todo está bien
    private static function validar($d, bool $conCliente): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos de la cotización en formato JSON.';
        }

        if ($conCliente && (!array_key_exists('id_cliente', $d) || !self::idEnRango($d['id_cliente']))) {
            return 'El campo id_cliente es requerido y debe ser un ID entero válido.';
        }

        foreach (['fecha_inicio', 'fecha_fin'] as $c) {
            if (!array_key_exists($c, $d) || !self::fechaValida($d[$c])) {
                return "El campo $c es requerido (formato AAAA-MM-DD válido).";
            }
        }

        if ($d['fecha_inicio'] > $d['fecha_fin']) {
            return 'La fecha de inicio no puede ser mayor a la fecha de fin.';
        }

        if ($d['fecha_inicio'] < date('Y-m-d')) {
            return 'La fecha de inicio no puede ser anterior a hoy.';
        }

        if (!array_key_exists('lineas', $d) || !is_array($d['lineas']) || count($d['lineas']) === 0) {
            return 'Debe agregar al menos un equipo o kit en "lineas".';
        }

        $vistos = [];

        foreach (array_values($d['lineas']) as $i => $l) {
            $n = $i + 1;

            if (!is_array($l) || !is_string($l['tipo'] ?? null) || !in_array($l['tipo'], ['equipo', 'kit'], true)) {
                return "La línea $n debe tener tipo 'equipo' o 'kit'.";
            }

            if (!array_key_exists('id', $l) || !self::idEnRango($l['id'])) {
                return "La línea $n debe tener un id entero válido.";
            }

            $clave = $l['tipo'] . '-' . (int) $l['id'];

            if (isset($vistos[$clave])) {
                return "La línea $n repite el {$l['tipo']} con ID " . (int) $l['id'] . '.';
            }

            $vistos[$clave] = true;
        }

        if (
            array_key_exists('costo_transporte', $d)
            && $d['costo_transporte'] !== null
            && !self::numeroValido($d['costo_transporte'], 0, self::MAX_MONTO, true)
        ) {
            return 'El costo de transporte debe ser un número mayor o igual a 0 (máximo 2 decimales y hasta 99,999,999.99).';
        }

        // costo_personal: campo opcional, número mayor o igual a 0 (si no se envía, vale 0)
        if (
            array_key_exists('costo_personal', $d)
            && $d['costo_personal'] !== null
            && !self::numeroValido($d['costo_personal'], 0, self::MAX_MONTO, true)
        ) {
            return 'El costo del personal debe ser un número mayor o igual a 0 (máximo 2 decimales y hasta 99,999,999.99).';
        }

        if (
            array_key_exists('descuento_pct', $d)
            && $d['descuento_pct'] !== null
            && !self::numeroValido($d['descuento_pct'], 0, 100, true)
        ) {
            return 'El descuento debe ser un número entre 0 y 100 (máximo 2 decimales).';
        }

        return null;
    }

    private static function limpiar(array $d): array
    {
        return [
            'id_cliente'       => (array_key_exists('id_cliente', $d) && $d['id_cliente'] !== null) ? (int) $d['id_cliente'] : null,
            'fecha_inicio'     => $d['fecha_inicio'],
            'fecha_fin'        => $d['fecha_fin'],
            'lineas'           => array_map(
                fn($l) => ['tipo' => $l['tipo'], 'id' => (int) $l['id']],
                array_values($d['lineas'])
            ),
            'costo_transporte' => (array_key_exists('costo_transporte', $d) && $d['costo_transporte'] !== null) ? round((float) $d['costo_transporte'], 2) : 0.0,
            'costo_personal'   => (array_key_exists('costo_personal', $d) && $d['costo_personal'] !== null) ? round((float) $d['costo_personal'], 2) : 0.0,
            'descuento_pct'    => (array_key_exists('descuento_pct', $d) && $d['descuento_pct'] !== null) ? round((float) $d['descuento_pct'], 2) : null,
        ];
    }

    /* ---------- Rutas (Administrador y Ventas; Bodega y Técnico reciben 403) ---------- */

    // POST cotizacion (CU-06)
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2]);

            $error = self::validar($this->data, true);

            if ($error) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(CotizacionModel::post(self::limpiar($this->data), $this->idUsuario(), $this->rol()));
            }

            exit;
        }
    }

    // GET cotizacion
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2]);

            echo json_encode(CotizacionModel::getAll());
            exit;
        }
    }

    // GET cotizacion/{id} (con versiones y detalle)
    final public function getCotizacion(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2]);

            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la cotización no es válido o está fuera de rango.'));
            } else {
                echo json_encode(CotizacionModel::getOne((int) $id));
            }

            exit;
        }
    }

    // POST cotizacion/version/{id} (CU-07: nueva versión)
    final public function postVersion(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2]);

            $id = $this->params[2] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la cotización no es válido o está fuera de rango.'));
            } elseif ($error = self::validar($this->data, false)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(CotizacionModel::nuevaVersion((int) $id, self::limpiar($this->data), $this->rol()));
            }

            exit;
        }
    }

    // Body opcional: {"numero_version": 2, "evento": {"nombre": "...", "tipo": "...", "lugar": "..."}}
    private static function validarConversion($d): ?string
    {
        if ($d === null) {
            return null; // sin body: se convierte la versión más reciente, sin evento
        }

        if (!is_array($d)) {
            return 'Los datos deben enviarse en formato JSON.';
        }

        if (
            array_key_exists('numero_version', $d)
            && $d['numero_version'] !== null
            && !self::idEnRango($d['numero_version'])
        ) {
            return 'numero_version debe ser un ID entero válido.';
        }

        if (!empty($d['evento'])) {
            $e = $d['evento'];

            if (!is_array($e)) {
                return 'El evento debe ser un objeto con nombre, tipo y lugar.';
            }

            foreach (['nombre' => 100, 'tipo' => 30] as $c => $max) {
                if (!array_key_exists($c, $e) || !is_string($e[$c]) || trim($e[$c]) === '') {
                    return "El campo evento.$c es requerido.";
                }

                if (mb_strlen(trim($e[$c]), 'UTF-8') > $max) {
                    return "El campo evento.$c no puede pasar de $max caracteres.";
                }
            }

            if (array_key_exists('lugar', $e) && $e['lugar'] !== null) {
                if (!is_string($e['lugar']) || mb_strlen(trim($e['lugar']), 'UTF-8') > 150) {
                    return 'El campo evento.lugar no puede pasar de 150 caracteres.';
                }
            }
        }

        return null;
    }

    // POST cotizacion/convertir/{id} (CU-08)
    final public function postConvertir(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2]);

            $id = $this->params[2] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la cotización no es válido o está fuera de rango.'));
            } elseif ($error = self::validarConversion($this->data)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                $d = is_array($this->data) ? $this->data : [];

                if (!empty($d['evento'])) {
                    $d['evento'] = [
                        'nombre' => trim($d['evento']['nombre']),
                        'tipo'   => trim($d['evento']['tipo']),
                        'lugar'  => (array_key_exists('lugar', $d['evento']) && is_string($d['evento']['lugar']) && trim($d['evento']['lugar']) !== '') ? trim($d['evento']['lugar']) : null,
                    ];
                }

                echo json_encode(CotizacionModel::convertir((int) $id, $d, $this->idUsuario()));
            }

            exit;
        }
    }
}
