<?php

namespace App\Controllers;
use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\ReservaModel;

class ReservaController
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
     * Valida importes compatibles con DECIMAL(10,2).
     * Acepta como máximo dos decimales y respeta el límite establecido.
     */
    private static function montoValido($valor, bool $permitirCero = false): bool
    {
        if (is_bool($valor) || !is_scalar($valor)) {
            return false;
        }

        if (is_int($valor) || is_float($valor)) {
            if (!is_finite((float) $valor)) {
                return false;
            }

            $num = (float) $valor;

            // Evita aceptar valores float con más de dos decimales.
            if (round($num, 2) !== $num) {
                return false;
            }

        } elseif (is_string($valor)) {
            $str = trim($valor);

            // Rechaza notación científica y más de dos decimales.
            if (
                $str === ''
                || stripos($str, 'e') !== false
                || !preg_match('/^\d+(?:\.\d{1,2})?$/D', $str)
            ) {
                return false;
            }

            $num = (float) $str;

        } else {
            return false;
        }

        if (!is_finite($num) || $num > self::MAX_MONTO) {
            return false;
        }

        if ($permitirCero) {
            return $num >= 0;
        }

        return $num > 0;
    }

    // Roles permitidos según la matriz de permisos (1 Admin, 2 Ventas, 3 Bodega, 4 Técnico).
    // Devuelve el rol del usuario.
    private function permitirRoles(array $roles): int
    {
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);

        if (!in_array($rol, $roles, true)) {
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }

        return $rol;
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

    private static function esBool($v): bool
    {
        if (is_bool($v)) {
            return true;
        }

        if (is_int($v)) {
            return $v === 0 || $v === 1;
        }

        if (is_string($v)) {
            return in_array(strtolower(trim($v)), ['0', '1', 'true', 'false'], true);
        }

        return false;
    }

    private static function aBool($v): bool
    {
        if (is_bool($v)) {
            return $v;
        }

        if (is_int($v)) {
            return $v === 1;
        }

        if (is_string($v)) {
            return in_array(strtolower(trim($v)), ['1', 'true'], true);
        }

        return false;
    }

    // Campos opcionales "confirmar" y "exonerar_penalizacion" (true o false)
    private static function validarBooleanos(array $d): ?string
    {
        foreach (['confirmar', 'exonerar_penalizacion'] as $k) {
            if (array_key_exists($k, $d) && $d[$k] !== null && !self::esBool($d[$k])) {
                return "El campo $k debe ser true o false.";
            }
        }

        return null;
    }

    // Devuelve un mensaje de error o null si todo está bien
    private static function validarConfirmar($d): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos en formato JSON.';
        }

        if (!array_key_exists('monto_anticipo', $d) || !self::montoValido($d['monto_anticipo'], false)) {
            return 'El monto del anticipo debe ser un número mayor a 0, con hasta 2 decimales y no exceder 99,999,999.99.';
        }

        if (!array_key_exists('forma_pago', $d) || !is_string($d['forma_pago']) || trim($d['forma_pago']) === '') {
            return 'El campo forma_pago es requerido.';
        }

        if (mb_strlen(trim($d['forma_pago']), 'UTF-8') > 30) {
            return 'La forma de pago no puede pasar de 30 caracteres.';
        }

        return null;
    }

    private static function validarFechas($d): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos en formato JSON.';
        }

        foreach (['fecha_inicio', 'fecha_fin'] as $c) {
            if (!array_key_exists($c, $d) || !is_string($d[$c]) || trim($d[$c]) === '') {
                return "El campo $c es requerido.";
            }

            if (!self::fechaValida(trim($d[$c]))) {
                return "El campo $c debe tener el formato AAAA-MM-DD válido.";
            }
        }

        $ini = trim($d['fecha_inicio']);
        $fin = trim($d['fecha_fin']);

        if ($ini > $fin) {
            return 'La fecha de inicio no puede ser posterior a la fecha de fin.';
        }

        if ($ini < date('Y-m-d')) {
            return 'La fecha de inicio no puede estar en el pasado.';
        }

        return self::validarBooleanos($d);
    }

    private static function validarCancelar($d): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos en formato JSON.';
        }

        if (!array_key_exists('motivo', $d) || !is_string($d['motivo']) || trim($d['motivo']) === '') {
            return 'El motivo de la cancelación es requerido.';
        }

        if (mb_strlen(trim($d['motivo']), 'UTF-8') > 200) {
            return 'El motivo no puede pasar de 200 caracteres.';
        }

        return self::validarBooleanos($d);
    }

    // A7: la excepción a la política solo la autoriza el Administrador
    private function exigirAdminSiHayExcepcion(bool $exonerar, int $rol): void
    {
        if ($exonerar && $rol !== 1) {
            echo json_encode(responseHTTP::status403('La excepción a la política requiere autorización del Administrador.'));
            exit;
        }
    }

    /* ---------- Endpoints ---------- */

    // GET reserva (Administrador, Ventas y Bodega)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);

            echo json_encode(ReservaModel::getAll());
            exit;
        }
    }

    // GET reserva/{id} (Administrador, Ventas y Bodega)
    final public function getReserva(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);

            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la reserva no es válido o está fuera de rango.'));
            } else {
                echo json_encode(ReservaModel::getOne((int) $id));
            }

            exit;
        }
    }

    // POST reserva/{id}/confirmar (Administrador y Ventas) - CU-09
    // Cuerpo: {"monto_anticipo": 315, "forma_pago": "Efectivo"}
    final public function confirmar(string $endpoint)
{
    if ($this->method === 'post' && $endpoint === $this->route) {
        Security::validateTokenJwt($this->headers, Security::secretKey());
        $this->permitirRoles([1, 2]);

        $id = $this->params[1] ?? '';

        if (!self::idEnRango($id)) {
            echo json_encode(responseHTTP::status400(
                'El ID de la reserva no es válido o está fuera de rango.'
            ));
        } elseif ($error = self::validarConfirmar($this->data)) {
            echo json_encode(responseHTTP::status400($error));
        } else {
            $id = (int) $id;

            // Consultar la reserva antes de confirmarla.
            $consulta = ReservaModel::getOne($id);

            if (($consulta['status'] ?? '') !== '200') {
                echo json_encode($consulta);
            } else {
                $fechaInicio = $consulta['data']['fecha_inicio'] ?? null;

                // Rechazar reservas cuya fecha de inicio ya pasó.
                if (!$fechaInicio || $fechaInicio < date('Y-m-d')) {
                    echo json_encode(responseHTTP::status400(
                        'No se puede confirmar una reserva cuya fecha de inicio ya pasó.'
                    ));
                } else {
                    $idUsuario = (int) (
                        Security::getDataJwt()['id_usuario'] ?? 0
                    );

                    echo json_encode(ReservaModel::confirmar(
                        $id,
                        round((float) $this->data['monto_anticipo'], 2),
                        trim($this->data['forma_pago']),
                        $idUsuario
                    ));
                }
            }
        }

        exit;
    }
}
    // POST reserva/{id}/fechas (Administrador y Ventas) - CU-11, cambiar fechas
    // Cuerpo: {"fecha_inicio":"2027-01-12","fecha_fin":"2027-01-14","confirmar":false,"exonerar_penalizacion":false}
    // Sin "confirmar": true solo devuelve la vista previa.
    final public function cambiarFechas(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $rol = $this->permitirRoles([1, 2]);
            $id  = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la reserva no es válido o está fuera de rango.'));
            } elseif ($error = self::validarFechas($this->data)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                $exonerar = self::aBool($this->data['exonerar_penalizacion'] ?? false);
                $this->exigirAdminSiHayExcepcion($exonerar, $rol);

                $idUsuario = (int) (Security::getDataJwt()['id_usuario'] ?? 0); // del JWT, nunca del body

                echo json_encode(ReservaModel::cambiarFechas(
                    (int) $id,
                    trim($this->data['fecha_inicio']),
                    trim($this->data['fecha_fin']),
                    $exonerar,
                    self::aBool($this->data['confirmar'] ?? false),
                    $idUsuario
                ));
            }

            exit;
        }
    }

    // POST reserva/{id}/cancelar (Administrador y Ventas) - CU-11, cancelar
    // Cuerpo: {"motivo":"El cliente ya no lo necesita","confirmar":false,"exonerar_penalizacion":false}
    // Sin "confirmar": true solo devuelve la penalización calculada.
    final public function cancelar(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $rol = $this->permitirRoles([1, 2]);

            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la reserva no es válido o está fuera de rango.'));
            } elseif ($error = self::validarCancelar($this->data)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                $exonerar = self::aBool($this->data['exonerar_penalizacion'] ?? false);
                $this->exigirAdminSiHayExcepcion($exonerar, $rol);

                $idUsuario = (int) (Security::getDataJwt()['id_usuario'] ?? 0); // del JWT, nunca del body

                echo json_encode(ReservaModel::cancelar(
                    (int) $id,
                    trim($this->data['motivo']),
                    $exonerar,
                    self::aBool($this->data['confirmar'] ?? false),
                    $idUsuario
                ));
            }

            exit;
        }
    }
}