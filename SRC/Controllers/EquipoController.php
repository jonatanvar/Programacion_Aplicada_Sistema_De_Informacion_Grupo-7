<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\EquipoModel;

class EquipoController
{
    private const MAX_INT_ID = 2147483647;
    private const MAX_MONTO = 99999999.99;

    public function __construct(
        private string $method,
        private string $route,
        private array $params,
        private $data,
        private array $headers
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
     * Valida un monto para DECIMAL(10,2).
     * Acepta valores enteros, flotantes y cadenas numéricas.
     * No permite más de dos decimales ni superar 99,999,999.99.
     */
    private static function montoValido(
        $valor,
        bool $permitirCero = false
    ): bool {
        if (is_bool($valor) || !is_scalar($valor)) {
            return false;
        }

        if (is_int($valor)) {
            $num = (float) $valor;
        } elseif (is_float($valor)) {
            if (!is_finite($valor)) {
                return false;
            }

            // Evita que el redondeo posterior provoque un desbordamiento.
            if (round($valor, 2) != $valor) {
                return false;
            }

            $num = $valor;
        } elseif (is_string($valor)) {
            $str = trim($valor);

            // Evita notación científica, signos y más de dos decimales.
            if (
                $str === '' ||
                !preg_match('/^\d+(?:\.\d{1,2})?$/D', $str)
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

    private static function fechaValida($f): bool
    {
        if (
            !is_string($f) ||
            !preg_match('/^\d{4}-\d{2}-\d{2}$/D', $f)
        ) {
            return false;
        }

        $d = \DateTime::createFromFormat('!Y-m-d', $f);

        if (!$d || $d->format('Y-m-d') !== $f) {
            return false;
        }

        $anio = (int) substr($f, 0, 4);

        return $anio >= 1900 && $anio <= 2100;
    }

    // Roles permitidos según la matriz de permisos
    // 1 Admin, 2 Ventas, 3 Bodega, 4 Técnico.
    private function permitirRoles(array $roles): void
    {
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);

        if (!in_array($rol, $roles, true)) {
            echo json_encode(
                responseHTTP::status403(
                    'No tiene permisos para esta acción.'
                )
            );
            exit;
        }
    }

    private function soloAdmin(): void
    {
        $this->permitirRoles([1]);
    }

    // Devuelve un mensaje de error o null si todo está bien.
    private static function validar($d): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos del equipo en formato JSON.';
        }

        foreach ([
            'codigo',
            'numero_serie',
            'nombre',
            'id_categoria',
            'id_estado_equipo',
            'costo_adquisicion',
            'tarifa_dia'
        ] as $c) {
            if (
                !array_key_exists($c, $d) ||
                $d[$c] === null ||
                is_bool($d[$c]) ||
                !is_scalar($d[$c])
            ) {
                return "El campo $c es requerido o no es válido.";
            }

            if (trim((string) $d[$c]) === '') {
                return "El campo $c es requerido.";
            }
        }

        if (
            mb_strlen(trim((string) $d['codigo']), 'UTF-8') > 20
        ) {
            return 'El código no puede pasar de 20 caracteres.';
        }

        if (
            mb_strlen(trim((string) $d['numero_serie']), 'UTF-8') > 50
        ) {
            return 'El número de serie no puede pasar de 50 caracteres.';
        }

        if (
            mb_strlen(trim((string) $d['nombre']), 'UTF-8') > 100
        ) {
            return 'El nombre no puede pasar de 100 caracteres.';
        }

        if (!self::idEnRango($d['id_categoria'])) {
            return 'La categoría debe ser un ID entero válido.';
        }

        if (!self::idEnRango($d['id_estado_equipo'])) {
            return 'El estado debe ser un ID entero válido.';
        }

        if (!self::montoValido($d['costo_adquisicion'], true)) {
            return 'El costo debe ser un número mayor o igual a 0, con hasta 2 decimales y no exceder 99,999,999.99.';
        }

        if (!self::montoValido($d['tarifa_dia'], false)) {
            return 'La tarifa diaria debe ser un número mayor a 0, con hasta 2 decimales y no exceder 99,999,999.99.';
        }

        if (
            array_key_exists('fecha_adquisicion', $d) &&
            $d['fecha_adquisicion'] !== null &&
            $d['fecha_adquisicion'] !== ''
        ) {
            if (!self::fechaValida($d['fecha_adquisicion'])) {
                return 'La fecha de adquisición debe tener el formato AAAA-MM-DD válido.';
            }
        }

        return null;
    }

    private static function limpiar(array $d): array
    {
        $fecha = $d['fecha_adquisicion'] ?? null;

        return [
            'codigo' => trim((string) $d['codigo']),
            'numero_serie' => trim((string) $d['numero_serie']),
            'nombre' => trim((string) $d['nombre']),
            'id_categoria' => (int) $d['id_categoria'],
            'id_estado_equipo' => (int) $d['id_estado_equipo'],
            'costo_adquisicion' => round((float) $d['costo_adquisicion'], 2),
            'tarifa_dia' => round((float) $d['tarifa_dia'], 2),
            'fecha_adquisicion' => (
                is_string($fecha) && trim($fecha) !== ''
            ) ? trim($fecha) : null,
        ];
    }

    /* ---------- CRUD ---------- */

    // POST equipo (solo Administrador).
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->soloAdmin();

            $error = self::validar($this->data);

            if ($error) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(
                    EquipoModel::post(self::limpiar($this->data))
                );
            }

            exit;
        }
    }

    // GET equipo (Administrador, Ventas y Bodega).
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->permitirRoles([1, 2, 3]);

            echo json_encode(EquipoModel::getAll());
            exit;
        }
    }

    // GET equipo/{id} (Administrador, Ventas y Bodega).
    final public function getEquipo(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->permitirRoles([1, 2, 3]);

            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(
                    responseHTTP::status400(
                        'El ID del equipo no es válido o está fuera de rango.'
                    )
                );
            } else {
                echo json_encode(EquipoModel::getOne((int) $id));
            }

            exit;
        }
    }

    // PUT equipo/{id} (solo Administrador).
    final public function putEquipo(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->soloAdmin();

            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(
                    responseHTTP::status400(
                        'El ID del equipo no es válido o está fuera de rango.'
                    )
                );
            } elseif ($error = self::validar($this->data)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(
                    EquipoModel::put(
                        (int) $id,
                        self::limpiar($this->data)
                    )
                );
            }

            exit;
        }
    }

    // DELETE equipo/{id} (baja lógica, solo Administrador).
    final public function deleteEquipo(string $endpoint)
    {
        if ($this->method === 'delete' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->soloAdmin();

            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(
                    responseHTTP::status400(
                        'El ID del equipo no es válido o está fuera de rango.'
                    )
                );
            } else {
                echo json_encode(EquipoModel::delete((int) $id));
            }

            exit;
        }
    }

    /* ---------- CU-23 (Administrador y Bodega) ---------- */

    // GET equipo/codigo/{codigo}.
    final public function getPorCodigo(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->permitirRoles([1, 3]);

            $codigo = is_string($this->params[2] ?? null)
                ? trim($this->params[2])
                : '';

            if (!preg_match('/^[A-Za-z0-9-]{1,20}$/', $codigo)) {
                echo json_encode(
                    responseHTTP::status400(
                        'Código inválido: use hasta 20 letras, números o guiones.'
                    )
                );
            } else {
                echo json_encode(EquipoModel::getPorCodigo($codigo));
            }

            exit;
        }
    }

    /* ---------- Disponibilidad (Administrador, Ventas y Bodega) ---------- */

    // GET equipo/disponibles/AAAA-MM-DD/AAAA-MM-DD.
    final public function getDisponibles(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->permitirRoles([1, 2, 3]);

            $ini = $this->params[2] ?? '';
            $fin = $this->params[3] ?? '';

            if (
                !self::fechaValida($ini) ||
                !self::fechaValida($fin)
            ) {
                echo json_encode(
                    responseHTTP::status400(
                        'Fechas inválidas. Use el formato AAAA-MM-DD válido.'
                    )
                );
            } elseif ($ini > $fin) {
                echo json_encode(
                    responseHTTP::status400(
                        'La fecha inicial no puede ser mayor a la final.'
                    )
                );
            } else {
                echo json_encode(
                    EquipoModel::disponibles($ini, $fin)
                );
            }

            exit;
        }
    }

    // GET equipo/verificar/{equipo|kit}/{id}/AAAA-MM-DD/AAAA-MM-DD.
    final public function verificar(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt(
                $this->headers,
                Security::secretKey()
            );

            $this->permitirRoles([1, 2, 3]);

            $tipo = $this->params[2] ?? '';
            $id = $this->params[3] ?? '';
            $ini = $this->params[4] ?? '';
            $fin = $this->params[5] ?? '';

            if (!in_array($tipo, ['equipo', 'kit'], true)) {
                echo json_encode(
                    responseHTTP::status400(
                        "El tipo debe ser 'equipo' o 'kit'."
                    )
                );
            } elseif (!self::idEnRango($id)) {
                echo json_encode(
                    responseHTTP::status400(
                        'El ID no es válido o está fuera de rango.'
                    )
                );
            } elseif (
                !self::fechaValida($ini) ||
                !self::fechaValida($fin) ||
                $ini > $fin
            ) {
                echo json_encode(
                    responseHTTP::status400(
                        'Rango de fechas inválido (AAAA-MM-DD).'
                    )
                );
            } else {
                echo json_encode(
                    EquipoModel::verificar(
                        $tipo,
                        (int) $id,
                        $ini,
                        $fin
                    )
                );
            }

            exit;
        }
    }
}
