<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\MisAsignacionesModel;

class MisAsignacionesController
{
    private const MAX_INT_ID = 2147483647;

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

    // CU-20: solo el rol Técnico (4). Devuelve el id_usuario del JWT
    private function soloTecnico(): int
    {
        Security::validateTokenJwt($this->headers, Security::secretKey());
        $jwt = Security::getDataJwt();
        if ((int) ($jwt['id_rol'] ?? 0) !== 4) {
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }
        return (int) ($jwt['id_usuario'] ?? 0);
    }

    private function responder(string $estado): void
    {
        $usuario = $this->soloTecnico();
        $id = $this->params[2] ?? '';
        if (!self::idEnRango($id)) {
            echo json_encode(responseHTTP::status400('El ID de la asignación no es válido o está fuera de rango.'));
        } else {
            echo json_encode(MisAsignacionesModel::responder((int) $id, $usuario, $estado));
        }
        exit;
    }

    /* ---------- Rutas ---------- */
    // GET mis_asignaciones
    final public function getMias(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            echo json_encode(MisAsignacionesModel::listar($this->soloTecnico()));
            exit;
        }
    }

    // GET mis_asignaciones/pagos
    final public function getPagos(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            echo json_encode(MisAsignacionesModel::pagos($this->soloTecnico()));
            exit;
        }
    }

    // PATCH mis_asignaciones/confirmar/{id}
    final public function confirmar(string $endpoint)
    {
        if ($this->method === 'patch' && $endpoint === $this->route) {
            $this->responder('Confirmada');
        }
    }

    // PATCH mis_asignaciones/rechazar/{id}
    final public function rechazar(string $endpoint)
    {
        if ($this->method === 'patch' && $endpoint === $this->route) {
            $this->responder('Rechazada');
        }
    }
}