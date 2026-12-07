<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\LiquidacionModel;

/**
 * CU-15 · Liquidar cargos y depósito
 * Permisos (matriz "Depósitos y cargos"): Administrador crea, lee y edita;
 * Bodega crea y lee; Ventas solo lee; Técnico no tiene acceso.
 *
 *   POST  liquidacion                      liquidar una reserva           (Admin, Bodega)
 *   POST  liquidacion/cargo                registrar cargo por daño/faltante (Admin, Bodega)
 *   PATCH liquidacion/cargo/{id_cargo}     ajustar un cargo (A3)          (solo Admin)
 *   POST  liquidacion/{id_reserva}/pago    registrar devolución o cobro del saldo (Admin, Bodega)
 *   GET   liquidacion                      listar                         (Admin, Ventas, Bodega)
 *   GET   liquidacion/{id_liquidacion}     comprobante                    (Admin, Ventas, Bodega)
 *   GET   liquidacion/reserva/{id_reserva} saldo proyectado, incidentes y cargos (Admin, Ventas, Bodega)
 *
 * Una liquidación no se modifica ni se borra (es un registro contable): no hay PUT ni DELETE.
 */
class LiquidacionController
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

    private function permitirRoles(array $roles): void
    {
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);
        if (!in_array($rol, $roles, true)) {
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }
    }

    private function idUsuario(): int
    {
        return (int) (Security::getDataJwt()['id_usuario'] ?? 0);
    }

    // Un monto válido: número, con máximo 2 decimales, entre $min y 99,999,999.99
    private static function montoValido($m, float $min, bool $incluyeMin): bool
    {
        if (is_bool($m) || !is_scalar($m)) {
            return false;
        }
        if (is_int($m) || is_float($m)) {
            if (!is_finite((float) $m)) {
                return false;
            }
            $num = (float) $m;
        } elseif (is_string($m)) {
            $str = trim($m);
            if ($str === '' || stripos($str, 'e') !== false || !preg_match('/^[0-9]+(\.[0-9]{1,2})?$/', $str)) {
                return false;
            }
            $num = (float) $str;
        } else {
            return false;
        }

        if (round($num, 2) !== $num || $num > self::MAX_MONTO) {
            return false;
        }
        return $incluyeMin ? $num >= $min : $num > $min;
    }

    /* ---------- Rutas ---------- */
    // POST liquidacion   body: {"id_reserva": 5}
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);

            if (!is_array($this->data) || !array_key_exists('id_reserva', $this->data) || !self::idEnRango($this->data['id_reserva'])) {
                echo json_encode(responseHTTP::status400('El campo id_reserva es requerido y debe ser un ID entero válido.'));
            } else {
                echo json_encode(LiquidacionModel::liquidar((int) $this->data['id_reserva'], $this->idUsuario()));
            }
            exit;
        }
    }

    // POST liquidacion/cargo   body: {"id_reserva": 5, "id_incidente": 3, "concepto": "...", "monto": 1500}
    final public function postCargo(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $d = $this->data;

            if (!is_array($d)) {
                $error = 'Debe enviar los datos del cargo en formato JSON.';
            } elseif (!array_key_exists('id_reserva', $d) || !self::idEnRango($d['id_reserva'])) {
                $error = 'El campo id_reserva es requerido y debe ser un ID entero válido.';
            } elseif (array_key_exists('id_incidente', $d) && $d['id_incidente'] !== null && !self::idEnRango($d['id_incidente'])) {
                $error = 'El id_incidente debe ser un ID entero válido.';
            } elseif (!array_key_exists('concepto', $d) || !is_string($d['concepto']) || trim($d['concepto']) === '') {
                $error = 'El campo concepto es requerido.';
            } elseif (mb_strlen(trim($d['concepto']), 'UTF-8') > 100) {
                $error = 'El concepto no puede pasar de 100 caracteres.';
            } elseif (!array_key_exists('monto', $d) || !self::montoValido($d['monto'], 0, false)) {
                $error = 'El monto es requerido y debe ser un número mayor a 0 (máximo 2 decimales y hasta 99,999,999.99).';
            } else {
                $error = null;
            }

            if ($error) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                $idIncidente = (array_key_exists('id_incidente', $d) && $d['id_incidente'] !== null) ? (int) $d['id_incidente'] : null;
                echo json_encode(LiquidacionModel::postCargo([
                    'id_reserva'   => (int) $d['id_reserva'],
                    'id_incidente' => $idIncidente,
                    'concepto'     => trim($d['concepto']),
                    'monto'        => round((float) $d['monto'], 2),
                ], $this->idUsuario()));
            }
            exit;
        }
    }

    // PATCH liquidacion/cargo/{id_cargo}   (solo Administrador)   body: {"monto": 900, "motivo": "..."}
    final public function patchCargo(string $endpoint)
    {
        if ($this->method === 'patch' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1]);
            $id = $this->params[2] ?? '';
            $d  = $this->data;

            if (!self::idEnRango($id)) {
                $error = 'El ID del cargo no es válido o está fuera de rango.';
            } elseif (!is_array($d)) {
                $error = 'Debe enviar los datos en formato JSON.';
            } elseif (!array_key_exists('monto', $d) || !self::montoValido($d['monto'], 0, true)) {
                $error = 'El monto es requerido y debe ser un número mayor o igual a 0 (máximo 2 decimales y hasta 99,999,999.99).';
            } elseif (!array_key_exists('motivo', $d) || !is_string($d['motivo']) || trim($d['motivo']) === '') {
                $error = 'El campo motivo es requerido.';
            } elseif (mb_strlen(trim($d['motivo']), 'UTF-8') > 200) {
                $error = 'El motivo no puede pasar de 200 caracteres.';
            } else {
                $error = null;
            }

            if ($error) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(LiquidacionModel::patchCargo(
                    (int) $id,
                    round((float) $d['monto'], 2),
                    trim($d['motivo']),
                    $this->idUsuario()
                ));
            }
            exit;
        }
    }

    // POST liquidacion/{id_reserva}/pago   body: {"forma_pago": "Efectivo"}
    final public function postPago(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $id = $this->params[1] ?? '';
            $d  = $this->data;

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la reserva no es válido o está fuera de rango.'));
            } elseif (!is_array($d) || !array_key_exists('forma_pago', $d) || !is_string($d['forma_pago']) || trim($d['forma_pago']) === '') {
                echo json_encode(responseHTTP::status400('El campo forma_pago es requerido.'));
            } elseif (mb_strlen(trim($d['forma_pago']), 'UTF-8') > 30) {
                echo json_encode(responseHTTP::status400('La forma de pago no puede pasar de 30 caracteres.'));
            } else {
                echo json_encode(LiquidacionModel::postPago((int) $id, trim($d['forma_pago']), $this->idUsuario()));
            }
            exit;
        }
    }

    // GET liquidacion   (Administrador, Ventas y Bodega)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);
            echo json_encode(LiquidacionModel::getAll());
            exit;
        }
    }

    // GET liquidacion/{id_liquidacion}   (Administrador, Ventas y Bodega)
    final public function getLiquidacion(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);
            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la liquidación no es válido o está fuera de rango.'));
            } else {
                echo json_encode(LiquidacionModel::getOne((int) $id));
            }
            exit;
        }
    }

    // GET liquidacion/reserva/{id_reserva}   (Administrador, Ventas y Bodega)
    final public function getReserva(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);
            $id = $this->params[2] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la reserva no es válido o está fuera de rango.'));
            } else {
                echo json_encode(LiquidacionModel::getReserva((int) $id));
            }
            exit;
        }
    }
}