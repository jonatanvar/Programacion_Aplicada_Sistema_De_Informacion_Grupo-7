<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\MantenimientoModel;

/**
 * CU-16 · Programar mantenimiento preventivo
 * CU-17 · Registrar mantenimiento correctivo
 *
 * Permisos (matriz "Mantenimiento"): Administrador crea, lee y edita; Bodega crea y lee;
 * Ventas y Técnico no tienen acceso.
 * Reglas de los CU sobre la matriz:
 *   - El preventivo (CU-16) es del Administrador: Bodega recibe 403.
 *   - El correctivo (CU-17) lo registra y lo termina Bodega (también el Administrador).
 *   - Dar de baja un equipo (CU-17 A1) e iniciar o cancelar un preventivo: solo Administrador.
 *   - Si el costo supera el límite del equipo (su costo de adquisición), finaliza el Administrador.
 *
 *   POST   mantenimiento                       programar preventivo / registrar correctivo
 *   GET    mantenimiento                       listar
 *   GET    mantenimiento/{id}                  consultar uno
 *   GET    mantenimiento/equipo/{id_equipo}    historial y costo acumulado del equipo
 *   PUT    mantenimiento/{id}                  actualizar datos (mientras esté Programado o En proceso)
 *   PATCH  mantenimiento/iniciar/{id}          iniciar un preventivo (el equipo pasa a Mantenimiento)
 *   PATCH  mantenimiento/finalizar/{id}        registrar costo y fecha de salida (el equipo vuelve a Disponible)
 *   PATCH  mantenimiento/baja/{id}             reparación no viable: dar de baja el equipo
 *   DELETE mantenimiento/{id}                  baja lógica: cancelar un preventivo que no ha empezado
 *   GET    mantenimiento/proveedor             listar proveedores
 *   POST   mantenimiento/proveedor             registrar proveedor
 */
class MantenimientoController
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

    private function rol(): int
    {
        return (int) (Security::getDataJwt()['id_rol'] ?? 0);
    }

    // Fecha en formato AAAA-MM-DD y que exista en el calendario
    private static function fechaValida($f): bool
    {
        if (!is_string($f) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $f)) {
            return false;
        }
        $d = \DateTime::createFromFormat('Y-m-d', $f);
        if (!$d || $d->format('Y-m-d') !== $f) {
            return false;
        }
        $anio = (int) substr($f, 0, 4);
        return $anio >= 1900 && $anio <= 2100;
    }

    private static function idValido($v): bool
    {
        return self::idEnRango($v);
    }

    private static function montoValido($m): bool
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
        return $num >= 0 && $num <= self::MAX_MONTO;
    }

    private static function textoValido($v, int $max): bool
    {
        return is_string($v) && trim($v) !== '' && mb_strlen(trim($v), 'UTF-8') <= $max;
    }

    private function responderError(string $mensaje): void
    {
        echo json_encode(responseHTTP::status400($mensaje));
        exit;
    }

    // ID numérico de la ruta (posición $pos) o error 400
    private function idRuta(int $pos): int
    {
        $id = $this->params[$pos] ?? '';
        if (!self::idEnRango($id)) {
            $this->responderError('El ID no es válido o está fuera de rango.');
        }
        return (int) $id;
    }

    /* ---------- Rutas ---------- */
    // POST mantenimiento
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $d = $this->data;

            if (!is_array($d)) {
                $this->responderError('Debe enviar los datos del mantenimiento en formato JSON.');
            }
            if (!array_key_exists('tipo', $d) || !is_string($d['tipo']) || !in_array($d['tipo'], ['Preventivo', 'Correctivo'], true)) {
                $this->responderError("El tipo debe ser 'Preventivo' o 'Correctivo'.");
            }
            // CU-16: el preventivo es del Administrador
            if ($d['tipo'] === 'Preventivo' && $this->rol() !== 1) {
                echo json_encode(responseHTTP::status403('Solo el Administrador puede programar un mantenimiento preventivo.'));
                exit;
            }
            if (!array_key_exists('id_equipo', $d) || !self::idValido($d['id_equipo'])) {
                $this->responderError('El campo id_equipo es requerido y debe ser un ID entero válido.');
            }
            if (array_key_exists('id_proveedor', $d) && $d['id_proveedor'] !== null && !self::idValido($d['id_proveedor'])) {
                $this->responderError('El id_proveedor debe ser un ID entero válido.');
            }

            $datos = [
                'tipo'            => $d['tipo'],
                'id_equipo'       => (int) $d['id_equipo'],
                'id_proveedor'    => (array_key_exists('id_proveedor', $d) && $d['id_proveedor'] !== null) ? (int) $d['id_proveedor'] : null,
                'criterio'        => null,
                'dias_uso_limite' => null,
                'fecha_inicio'    => null,
                'fecha_fin'       => null,
                'observaciones'   => null,
                'falla'           => null,
            ];

            if ($d['tipo'] === 'Preventivo') {
                if (!array_key_exists('criterio', $d) || !is_string($d['criterio']) || !in_array($d['criterio'], ['Fecha', 'Uso'], true)) {
                    $this->responderError("El criterio debe ser 'Fecha' o 'Uso'.");
                }
                if ($d['criterio'] === 'Uso') {
                    if (!array_key_exists('dias_uso_limite', $d) || !self::idValido($d['dias_uso_limite']) || (int) $d['dias_uso_limite'] > 99999) {
                        $this->responderError('Con criterio Uso, dias_uso_limite debe ser un entero entre 1 y 99999.');
                    }
                    $datos['dias_uso_limite'] = (int) $d['dias_uso_limite'];
                }
                foreach (['fecha_inicio', 'fecha_fin'] as $c) {
                    if (!array_key_exists($c, $d) || !self::fechaValida($d[$c])) {
                        $this->responderError("El campo $c es requerido con formato AAAA-MM-DD válido.");
                    }
                }
                if ($d['fecha_inicio'] > $d['fecha_fin']) {
                    $this->responderError('La fecha de inicio no puede ser posterior a la fecha de fin.');
                }
                if ($d['fecha_inicio'] < date('Y-m-d')) {
                    $this->responderError('La fecha de inicio no puede ser anterior a hoy.');
                }
                if (array_key_exists('observaciones', $d) && $d['observaciones'] !== null) {
                    if (!is_string($d['observaciones']) || mb_strlen($d['observaciones'], 'UTF-8') > 5000) {
                        $this->responderError('Las observaciones no son válidas (texto de hasta 5000 caracteres).');
                    }
                }
                $datos['criterio']      = $d['criterio'];
                $datos['fecha_inicio']  = $d['fecha_inicio'];
                $datos['fecha_fin']     = $d['fecha_fin'];
                $datos['observaciones'] = (array_key_exists('observaciones', $d) && is_string($d['observaciones'])) ? trim($d['observaciones']) : null;
            } else {
                if (!array_key_exists('falla', $d) || !self::textoValido($d['falla'], 5000)) {
                    $this->responderError('El campo falla es requerido (descripción de hasta 5000 caracteres).');
                }
                $inicio = (array_key_exists('fecha_inicio', $d) && $d['fecha_inicio'] !== null && $d['fecha_inicio'] !== '') ? $d['fecha_inicio'] : date('Y-m-d');
                if (!self::fechaValida($inicio)) {
                    $this->responderError('La fecha de ingreso debe tener formato AAAA-MM-DD válido.');
                }
                if ($inicio > date('Y-m-d')) {
                    $this->responderError('La fecha de ingreso no puede ser futura.');
                }
                $datos['falla']        = trim($d['falla']);
                $datos['fecha_inicio'] = $inicio;
            }

            echo json_encode(MantenimientoModel::post($datos, $this->rol(), $this->idUsuario()));
            exit;
        }
    }

    // POST mantenimiento/proveedor
    final public function postProveedor(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $d = $this->data;

            if (!is_array($d) || !array_key_exists('nombre', $d) || !self::textoValido($d['nombre'], 100)) {
                $this->responderError('El campo nombre es requerido (máximo 100 caracteres).');
            }
            if (array_key_exists('telefono', $d) && $d['telefono'] !== null) {
                if (!is_string($d['telefono']) || mb_strlen($d['telefono'], 'UTF-8') > 20) {
                    $this->responderError('El teléfono no puede pasar de 20 caracteres.');
                }
            }
            if (array_key_exists('correo', $d) && $d['correo'] !== null && $d['correo'] !== '') {
                if (!is_string($d['correo']) || mb_strlen($d['correo'], 'UTF-8') > 100
                    || !filter_var(trim($d['correo']), FILTER_VALIDATE_EMAIL)) {
                    $this->responderError('El correo no es válido.');
                }
            }
            echo json_encode(MantenimientoModel::postProveedor([
                'nombre'   => trim($d['nombre']),
                'telefono' => (array_key_exists('telefono', $d) && is_string($d['telefono'])) ? trim($d['telefono']) : null,
                'correo'   => (array_key_exists('correo', $d) && is_string($d['correo']) && trim($d['correo']) !== '') ? trim($d['correo']) : null,
            ]));
            exit;
        }
    }

    // GET mantenimiento/proveedor
    final public function getProveedores(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            echo json_encode(MantenimientoModel::getProveedores());
            exit;
        }
    }

    // GET mantenimiento
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            echo json_encode(MantenimientoModel::getAll());
            exit;
        }
    }

    // GET mantenimiento/{id}
    final public function getMantenimiento(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            echo json_encode(MantenimientoModel::getOne($this->idRuta(1)));
            exit;
        }
    }

    // GET mantenimiento/equipo/{id_equipo}
    final public function getHistorial(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            echo json_encode(MantenimientoModel::getHistorial($this->idRuta(2)));
            exit;
        }
    }

    // PUT mantenimiento/{id}   (se actualizan solo los campos enviados)
    final public function put(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $id = $this->idRuta(1);
            $d  = $this->data;

            if (!is_array($d) || !$d) {
                $this->responderError('Debe enviar al menos un campo para actualizar.');
            }
            $campos = [];
            if (array_key_exists('id_proveedor', $d)) {
                if ($d['id_proveedor'] !== null && !self::idValido($d['id_proveedor'])) {
                    $this->responderError('El id_proveedor debe ser un ID entero válido o null.');
                }
                $campos['id_proveedor'] = $d['id_proveedor'] === null ? null : (int) $d['id_proveedor'];
            }
            if (array_key_exists('falla', $d)) {
                if ($d['falla'] !== null && (!is_string($d['falla']) || mb_strlen($d['falla'], 'UTF-8') > 5000)) {
                    $this->responderError('La falla u observaciones no son válidas (texto de hasta 5000 caracteres).');
                }
                $campos['falla'] = $d['falla'] === null ? null : trim($d['falla']);
            }
            if (array_key_exists('criterio', $d)) {
                if (!is_string($d['criterio']) || !in_array($d['criterio'], ['Fecha', 'Uso'], true)) {
                    $this->responderError("El criterio debe ser 'Fecha' o 'Uso'.");
                }
                $campos['criterio'] = $d['criterio'];
            }
            if (array_key_exists('dias_uso_limite', $d)) {
                if ($d['dias_uso_limite'] !== null && (!self::idValido($d['dias_uso_limite']) || (int) $d['dias_uso_limite'] > 99999)) {
                    $this->responderError('dias_uso_limite debe ser un entero entre 1 y 99999 o null.');
                }
                $campos['dias_uso_limite'] = $d['dias_uso_limite'] === null ? null : (int) $d['dias_uso_limite'];
            }
            foreach (['fecha_inicio', 'fecha_fin'] as $c) {
                if (array_key_exists($c, $d)) {
                    if (!self::fechaValida($d[$c])) {
                        $this->responderError("El campo $c debe tener formato AAAA-MM-DD válido.");
                    }
                    $campos[$c] = $d[$c];
                }
            }
            echo json_encode(MantenimientoModel::put($id, $campos, $this->rol(), $this->idUsuario()));
            exit;
        }
    }

    // PATCH mantenimiento/iniciar/{id}   (solo Administrador)
    final public function patchIniciar(string $endpoint)
    {
        if ($this->method === 'patch' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1]);
            echo json_encode(MantenimientoModel::iniciar($this->idRuta(2), $this->idUsuario()));
            exit;
        }
    }

    // PATCH mantenimiento/finalizar/{id}   body: {"costo": 350.00, "fecha_fin": "2026-11-28", "id_proveedor": 1}
    final public function patchFinalizar(string $endpoint)
    {
        if ($this->method === 'patch' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $id = $this->idRuta(2);
            $d  = $this->data;

            if (!is_array($d)) {
                $this->responderError('Debe enviar los datos en formato JSON.');
            }
            if (!array_key_exists('costo', $d) || !self::montoValido($d['costo'])) {
                $this->responderError('El costo es requerido y debe ser un número mayor o igual a 0 (máximo 2 decimales y hasta 99,999,999.99).');
            }
            $fin = (array_key_exists('fecha_fin', $d) && $d['fecha_fin'] !== null && $d['fecha_fin'] !== '') ? $d['fecha_fin'] : date('Y-m-d');
            if (!self::fechaValida($fin)) {
                $this->responderError('La fecha de salida debe tener formato AAAA-MM-DD válido.');
            }
            if ($fin > date('Y-m-d')) {
                $this->responderError('La fecha de salida no puede ser futura.');
            }
            if (array_key_exists('id_proveedor', $d) && $d['id_proveedor'] !== null && !self::idValido($d['id_proveedor'])) {
                $this->responderError('El id_proveedor debe ser un ID entero válido.');
            }
            echo json_encode(MantenimientoModel::finalizar($id, [
                'costo'        => round((float) $d['costo'], 2),
                'fecha_fin'    => $fin,
                'id_proveedor' => (array_key_exists('id_proveedor', $d) && $d['id_proveedor'] !== null) ? (int) $d['id_proveedor'] : null,
            ], $this->rol(), $this->idUsuario()));
            exit;
        }
    }

    // PATCH mantenimiento/baja/{id}   (solo Administrador)   body: {"motivo": "..."}
    final public function patchBaja(string $endpoint)
    {
        if ($this->method === 'patch' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1]);
            $id = $this->idRuta(2);
            $d  = $this->data;

            if (!is_array($d) || !array_key_exists('motivo', $d) || !self::textoValido($d['motivo'], 200)) {
                $this->responderError('El campo motivo es requerido (máximo 200 caracteres).');
            }
            echo json_encode(MantenimientoModel::darBaja($id, trim($d['motivo']), $this->idUsuario()));
            exit;
        }
    }

    // DELETE mantenimiento/{id}   (baja lógica: cancela, nunca borra la fila; solo Administrador)
    final public function delete(string $endpoint)
    {
        if ($this->method === 'delete' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1]);
            echo json_encode(MantenimientoModel::cancelar($this->idRuta(1), $this->idUsuario()));
            exit;
        }
    }
}