<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\CatalogoModel;

class CatalogoController
{
    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private array  $headers
    ) {}

    /* ---------- Auxiliares ---------- */
    private function coincide(string $endpoint): bool
    {
        return $this->method === 'get' && $endpoint === $this->route;
    }

    // A1: token inválido o vencido = 401 (Security). A2: rol sin permiso = 403
    private function autorizar(): void
    {
        Security::validateTokenJwt($this->headers, Security::secretKey());
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);
        if (!in_array($rol, [1, 2, 3], true)) {
            die(json_encode(responseHTTP::status403('No tiene permisos para esta acción.')));
        }
    }

    private static function fechaValida(string $f): bool
    {
        $d = \DateTime::createFromFormat('Y-m-d', $f);
        return $d && $d->format('Y-m-d') === $f;
    }

    private static function rangoValido(string $ini, string $fin): bool
    {
        return self::fechaValida($ini) && self::fechaValida($fin) && $ini <= $fin;
    }

    private static function responder(array $respuesta): void
    {
        echo json_encode($respuesta);
        exit;
    }

    /* ---------- Endpoints (solo GET) ---------- */
    // GET catalogo
    final public function catalogo(string $endpoint)
    {
        if ($this->coincide($endpoint)) {
            $this->autorizar();
            self::responder(CatalogoModel::catalogo());
        }
    }

    // GET catalogo/{equipo|kit}/{id}
    final public function detalle(string $endpoint)
    {
        if ($this->coincide($endpoint)) {
            $this->autorizar();
            $tipo = $this->params[1] ?? '';
            $id   = $this->params[2] ?? '';
            if (!ctype_digit($id)) {
                self::responder(responseHTTP::status400('El ID debe contener solo números.'));
            }
            self::responder(CatalogoModel::detalle($tipo, (int) $id));
        }
    }

    // GET catalogo/disponibles/{inicio}/{fin}
    final public function disponibles(string $endpoint)
    {
        if ($this->coincide($endpoint)) {
            $this->autorizar();
            $ini = $this->params[2] ?? '';
            $fin = $this->params[3] ?? '';
            if (!self::rangoValido($ini, $fin)) {
                self::responder(responseHTTP::status400('Rango de fechas inválido (AAAA-MM-DD).'));
            }
            self::responder(CatalogoModel::disponibles($ini, $fin));
        }
    }

    // GET catalogo/disponibilidad/{equipo|kit}/{id}/{inicio}/{fin}
    final public function disponibilidad(string $endpoint)
    {
        if ($this->coincide($endpoint)) {
            $this->autorizar();
            [$tipo, $id, $ini, $fin] = array_pad(array_slice($this->params, 2, 4), 4, '');
            if (!in_array($tipo, ['equipo', 'kit'], true)) {
                self::responder(responseHTTP::status400("El tipo debe ser 'equipo' o 'kit'."));
            }
            if (!ctype_digit($id)) {
                self::responder(responseHTTP::status400('El ID debe contener solo números.'));
            }
            if (!self::rangoValido($ini, $fin)) {
                self::responder(responseHTTP::status400('Rango de fechas inválido (AAAA-MM-DD).'));
            }
            self::responder(CatalogoModel::disponibilidad($tipo, (int) $id, $ini, $fin));
        }
    }
}