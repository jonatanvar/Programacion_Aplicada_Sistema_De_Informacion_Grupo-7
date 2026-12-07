<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\PoliticaModel;

class PoliticaController
{
    private const DIAS_TOPE = 3650;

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
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }
    }

    // dias_max ausente, null o vacío = sin límite superior
    private static function maxDe(array $t): ?int
    {
        $m = $t['dias_max'] ?? null;
        return ($m === null || $m === '') ? null : (int) $m;
    }

    private static function porcentajeValido($pct): bool
    {
        if (is_bool($pct) || !is_scalar($pct)) {
            return false;
        }
        if (is_int($pct) || is_float($pct)) {
            if (!is_finite((float) $pct)) {
                return false;
            }
            $num = (float) $pct;
        } elseif (is_string($pct)) {
            $str = trim($pct);
            if ($str === '' || stripos($str, 'e') !== false || !preg_match('/^[0-9]+(\.[0-9]{1,2})?$/', $str)) {
                return false;
            }
            $num = (float) $str;
        } else {
            return false;
        }
        return $num >= 0 && $num <= 100;
    }

    // DEF-17: garantiza cobertura desde el día 0, sin huecos ni superposiciones
    private static function validar($d): ?string
    {
        if (!is_array($d) || !isset($d['tramos']) || !is_array($d['tramos']) || count($d['tramos']) === 0) {
            return 'Debe proporcionar al menos un tramo de politica';
        }

        $tramos = array_values($d['tramos']);

        foreach ($tramos as $i => $t) {
            if (!is_array($t)) {
                return 'El tramo ' . ($i + 1) . ' no es valido';
            }

            $min = $t['dias_min'] ?? null;
            $max = $t['dias_max'] ?? null;
            $pct = $t['porcentaje_penalizacion'] ?? null;

            // Validar dias_min
            if ($min === null || is_bool($min) || (!is_int($min) && (!is_string($min) || !ctype_digit($min)))) {
                return 'El dia minimo del tramo ' . ($i + 1) . ' debe ser un entero positivo o cero';
            }

            $min = (int) $min;

            if ($min < 0 || $min > self::DIAS_TOPE) {
                return 'El dia minimo del tramo ' . ($i + 1) . ' esta fuera del rango permitido';
            }

            // Validar dias_max
            if ($max !== null && $max !== '') {
                if (is_bool($max) || (!is_int($max) && (!is_string($max) || !ctype_digit($max)))) {
                    return 'El dia maximo del tramo ' . ($i + 1) . ' debe ser un entero o NULL';
                }

                $max = (int) $max;

                if ($max < $min || $max > self::DIAS_TOPE) {
                    return 'El dia maximo del tramo ' . ($i + 1) . ' no es valido';
                }
            }

            // Validar porcentaje
            if (!self::porcentajeValido($pct)) {
                return 'El porcentaje del tramo ' . ($i + 1) . ' debe estar entre 0 y 100';
            }
        }

        // Ordenar los tramos por dia minimo
        usort($tramos, function ($a, $b) {
            return (int) $a['dias_min'] <=> (int) $b['dias_min'];
        });

        // DEF-17: la cobertura debe comenzar en el dia 0
        if ((int) $tramos[0]['dias_min'] !== 0) {
            return 'La politica debe comenzar en el dia 0';
        }

        // DEF-17: impedir huecos y superposiciones
        for ($i = 1; $i < count($tramos); $i++) {
            $maxAnterior = self::maxDe($tramos[$i - 1]);
            $minActual = (int) $tramos[$i]['dias_min'];

            if ($maxAnterior === null) {
                return 'No puede existir un tramo despues de uno sin limite maximo';
            }

            if ($minActual <= $maxAnterior) {
                return 'Los tramos de la politica no pueden superponerse';
            }

            if ($minActual !== $maxAnterior + 1) {
                return 'La politica no puede tener huecos entre los tramos';
            }
        }

        // DEF-17: el ultimo tramo debe cubrir todos los dias restantes
        $ultimo = $tramos[count($tramos) - 1];

        if (self::maxDe($ultimo) !== null) {
            return 'El ultimo tramo debe tener el dia maximo NULL para cubrir todos los dias restantes';
        }

        return null;
    }

    private static function limpiar(array $d): array
    {
        $tramos = [];
        foreach (array_values($d['tramos']) as $t) {
            $tramos[] = [
                'dias_min'                => (int) $t['dias_min'],
                'dias_max'                => self::maxDe($t),
                'porcentaje_penalizacion' => round((float) $t['porcentaje_penalizacion'], 2),
            ];
        }
        usort($tramos, fn($a, $b) => $a['dias_min'] <=> $b['dias_min']);
        return $tramos;
    }

    /* ---------- Endpoints ---------- */
    // GET politica   (Administrador, Ventas y Bodega)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);
            echo json_encode(PoliticaModel::getAll());
            exit;
        }
    }

    // PUT politica   (solo Administrador) - reemplaza todos los tramos vigentes
    final public function put(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1]);

            $error = self::validar($this->data);
            if ($error) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                $idUsuario = (int) (Security::getDataJwt()['id_usuario'] ?? 0);   // del JWT, nunca del body
                echo json_encode(PoliticaModel::reemplazar(self::limpiar($this->data), $idUsuario));
            }
            exit;
        }
    }
}