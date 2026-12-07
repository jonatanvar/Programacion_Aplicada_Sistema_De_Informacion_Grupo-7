<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\ContratoModel;

class ContratoController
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

    // Roles permitidos según la matriz de permisos (1 Admin, 2 Ventas, 3 Bodega, 4 Técnico)
    private function permitirRoles(array $roles): void
    {
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);
        if (!in_array($rol, $roles, true)) {
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }
    }

    /* ---------- Endpoints ---------- */
    // GET contrato   (Administrador, Ventas y Bodega)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);
            echo json_encode(ContratoModel::getAll());
            exit;
        }
    }

    // GET contrato/{id}   (Administrador, Ventas y Bodega) - solo consulta, no marca impresión
    final public function getContrato(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2, 3]);
            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID del contrato no es válido o está fuera de rango.'));
            } else {
                echo json_encode(ContratoModel::getOne((int) $id));
            }
            exit;
        }
    }

    // POST contrato/{id}/imprimir   (Administrador y Ventas) - CU-10, A1: la reimpresión es COPIA
    final public function imprimir(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 2]);
            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID del contrato no es válido o está fuera de rango.'));
            } else {
                $idUsuario = (int) (Security::getDataJwt()['id_usuario'] ?? 0);   // del JWT, nunca del body
                echo json_encode(ContratoModel::imprimir((int) $id, $idUsuario));
            }
            exit;
        }
    }
}