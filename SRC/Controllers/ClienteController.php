<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\ClienteModel;

class ClienteController
{
    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private $data,
        private array  $headers
    ) {}

    /* ---------- Auxiliares ---------- */
    // Valida token y rol (1 Administrador, 2 Ventas, 3 Bodega, 4 Técnico)
    private function autorizar(array $roles): void
    {
        Security::validateTokenJwt($this->headers, Security::secretKey());
        $rol = (int) (Security::getDataJwt()['id_rol'] ?? 0);
        if (!in_array($rol, $roles, true)) {
            die(json_encode(responseHTTP::status403('No tiene permisos para esta acción.')));
        }
    }
    // Devuelve un mensaje de error o null si todo está bien
    private static function validar($d): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos del cliente en formato JSON.';
        }
        $maximos = ['nombre' => 100, 'tipo' => 15, 'identificacion' => 30,
                    'telefono' => 20, 'correo' => 100, 'direccion' => 200];
        foreach ($maximos as $campo => $max) {
            if (isset($d[$campo]) && !is_string($d[$campo])) {
                return "El campo $campo debe ser texto.";
            }
            if (isset($d[$campo]) && mb_strlen(trim($d[$campo])) > $max) {
                return "El campo $campo no puede pasar de $max caracteres.";
            }
        }
        foreach (['nombre', 'tipo'] as $campo) {
            if (trim($d[$campo] ?? '') === '') {
                return "El campo $campo es requerido.";
            }
        }
        if (!in_array(trim($d['tipo']), ['Persona', 'Empresa'], true)) {
            return "El tipo debe ser 'Persona' o 'Empresa'.";
        }
        $tel    = trim($d['telefono'] ?? '');
        $correo = trim($d['correo'] ?? '');
        if ($tel === '' && $correo === '') {
            return 'Debe enviar al menos un teléfono o un correo.';
        }
        if ($tel !== '' && !preg_match('/^[0-9+() -]{8,20}$/', $tel)) {
            return 'El teléfono no es válido (8 a 20 caracteres: números, espacios, +, -, paréntesis).';
        }
        if ($correo !== '' && !filter_var($correo, FILTER_VALIDATE_EMAIL)) {
            return 'El correo no es válido.';
        }
        if (isset($d['calificacion'])
            && !in_array($d['calificacion'], [1, 2, 3, 4, 5, '1', '2', '3', '4', '5'], true)) {
            return 'La calificación debe ser un número entero del 1 al 5.';
        }
        return null;
    }

    // Lista blanca: solo pasan estos campos (el saldo nunca se acepta)
    private static function limpiar(array $d): array
    {
        $texto = fn(string $c) => trim($d[$c] ?? '') === '' ? null : trim($d[$c]);
        return [
            'nombre'         => $texto('nombre'),
            'tipo'           => $texto('tipo'),
            'identificacion' => $texto('identificacion'),
            'telefono'       => $texto('telefono'),
            'correo'         => $texto('correo'),
            'direccion'      => $texto('direccion'),
            'calificacion'   => isset($d['calificacion']) ? (int) $d['calificacion'] : null,
        ];
    }

    /* ---------- Endpoints ---------- */
    // POST cliente
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            $this->autorizar([1, 2]);
            $error = self::validar($this->data);
            echo json_encode($error
                ? responseHTTP::status400($error)
                : ClienteModel::post(self::limpiar($this->data)));
            exit;
        }
    }

    // GET cliente
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->autorizar([1, 2, 3]);
            echo json_encode(ClienteModel::getAll());
            exit;
        }
    }

    // GET cliente/buscar/{texto}
    final public function buscar(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->autorizar([1, 2, 3]);
            $texto = trim($this->params[2] ?? '');
            echo json_encode($texto === '' || mb_strlen($texto) > 100
                ? responseHTTP::status400('Escriba un texto de búsqueda de hasta 100 caracteres.')
                : ClienteModel::buscar($texto));
            exit;
        }
    }

    // GET cliente/{id}  (datos, alerta e historial)
    final public function getCliente(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->autorizar([1, 2, 3]);
            $id = $this->params[1] ?? '';
            echo json_encode(!ctype_digit($id)
                ? responseHTTP::status400('El ID debe contener solo números.')
                : ClienteModel::getOne((int) $id));
            exit;
        }
    }

    // PUT cliente/{id}
    final public function putCliente(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            $this->autorizar([1, 2]);
            $id = $this->params[1] ?? '';
            if (!ctype_digit($id)) {
                echo json_encode(responseHTTP::status400('El ID debe contener solo números.'));
            } elseif ($error = self::validar($this->data)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(ClienteModel::put((int) $id, self::limpiar($this->data)));
            }
            exit;
        }
    }
}