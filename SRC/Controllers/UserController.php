<?php

namespace App\Controllers;

use App\Config\responseHTTP;
use App\Models\UserModel;
use App\Config\Security;

class UserController
{
    private static $validar_texto = '/^[\p{L} ]+$/uD';
    private static $roles         = ['1', '2', '3', '4'];
    private const MAX_ID          = 2147483647;

    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private $data,
        private array  $headers
    ) {}

    // POST user (solo Administrador)
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            $d = $this->data;
            $campos = ['nombre', 'correo', 'rol', 'clave', 'confirmaClave'];

            if (!is_array($d)) {
                $this->error400('Todos los campos son requeridos, proceda a llenarlos.');
            }

            $d = $this->normalizarCampos($d, $campos);

            if (
                $d['nombre'] === '' || $d['correo'] === '' || $d['rol'] === ''
                || $d['clave'] === '' || $d['confirmaClave'] === ''
            ) {
                $this->error400('Todos los campos son requeridos, proceda a llenarlos.');
            }

            $this->validarDatosUsuario($d);
            $this->validarClave($d['clave'], $d['confirmaClave']);

            new UserModel($d);
            echo json_encode(UserModel::post());
            exit;
        }
    }

    // POST user/login o POST auth
    final public function login(string $endpoint)
    {
        if ($this->method === 'post' && ($endpoint === $this->route || $this->route === 'user/login')) {
            $d = $this->data;

            if (!is_array($d)) {
                $this->error400('Todos los campos son requeridos, proceda a llenarlos.');
            }

            $d['correo'] = $d['correo'] ?? '';
            $d['clave']  = $d['clave'] ?? '';

            $d = $this->normalizarCampos($d, ['correo', 'clave']);

            $correo = strtolower($d['correo']);
            $clave  = $d['clave'];

            if ($correo === '' || $clave === '') {
                $this->error400('Todos los campos son requeridos, proceda a llenarlos.');
            }

            if (
                mb_strlen($correo, 'UTF-8') > 100 ||
                !filter_var($correo, FILTER_VALIDATE_EMAIL)
            ) {
                $this->error400('El correo debe tener el formato correcto.');
            }

            echo json_encode(UserModel::login($correo, $clave));
            exit;
        }
    }

    // GET user (solo Administrador)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            echo json_encode(UserModel::getAll());
            exit;
        }
    }

    // GET user/{id}
    final public function getUser(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            $id = $this->validarId($this->params[1] ?? '');

            echo json_encode(UserModel::getUser($id));
            exit;
        }
    }

    // PATCH user/password/{id}
    final public function patchPassword(string $endpoint)
    {
        if ($this->method === 'patch' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $payload = Security::getDataJwt();
            $id      = $this->validarId($this->params[2] ?? '');

            if ((int) ($payload['id_rol'] ?? 0) !== 1 && (int) ($payload['id_usuario'] ?? 0) !== $id) {
                $this->responder(responseHTTP::status403('Solo puedes actualizar tu propia contraseña.'));
            }

            $d = $this->data;

            if (!is_array($d)) {
                $this->error400('Debe enviar clave y confirmaClave.');
            }

            $d = $this->normalizarCampos($d, ['clave', 'confirmaClave']);

            if ($d['clave'] === '' || $d['confirmaClave'] === '') {
                $this->error400('Debe enviar clave y confirmaClave.');
            }

            $this->validarClave($d['clave'], $d['confirmaClave']);

            echo json_encode(UserModel::patchPassword($id, $d['clave']));
            exit;
        }
    }

    // PUT user/{id} (solo Administrador)
    final public function putUser(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            $id      = $this->validarId($this->params[1] ?? '');
            $payload = Security::getDataJwt();
            $d       = $this->data;

            if (!is_array($d)) {
                $this->error400('Debe enviar nombre, correo, rol y activo.');
            }

            $d = $this->normalizarCampos($d, ['nombre', 'correo', 'rol', 'activo']);

            if ($d['nombre'] === '' || $d['correo'] === '' || $d['rol'] === '' || $d['activo'] === '') {
                $this->error400('Debe enviar nombre, correo, rol y activo.');
            }

            $this->validarDatosUsuario($d);

            if (!in_array($d['activo'], ['0', '1'], true)) {
                $this->error400('El campo activo debe ser 0 o 1.');
            }

            if ($id === (int) ($payload['id_usuario'] ?? 0) && $d['activo'] === '0') {
                $this->error400('No puedes desactivar tu propia cuenta.');
            }

            if ($id === (int) ($payload['id_usuario'] ?? 0) && $d['rol'] !== (string) ($payload['id_rol'] ?? '')) {
                $this->error400('No puedes cambiar tu propio rol.');
            }

            echo json_encode(UserModel::putUser($id, $d));
            exit;
        }
    }

    // DELETE user/{id}
    final public function deleteUser(string $endpoint)
    {
        if ($this->method === 'delete' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            $id      = $this->validarId($this->params[1] ?? '');
            $payload = Security::getDataJwt();

            if ($id === (int) ($payload['id_usuario'] ?? 0)) {
                $this->error400('No puedes desactivar tu propia cuenta.');
            }

            echo json_encode(UserModel::deleteUser($id));
            exit;
        }
    }

    // ───────────── Funciones auxiliares ─────────────

    private function validarPermisoAdmin(): void
    {
        $payload = Security::getDataJwt();

        if ((int) ($payload['id_rol'] ?? 0) !== 1) {
            $this->responder(responseHTTP::status403('Solo un administrador puede realizar esta acción.'));
        }
    }

    private function responder($respuesta): void
    {
        echo json_encode($respuesta);
        exit;
    }

    private function error400(string $mensaje): void
    {
        $this->responder(responseHTTP::status400($mensaje));
    }

    /**
     * Valida los tipos de los campos antes de realizar operaciones
     * de texto. Los campos de texto deben llegar como strings reales.
     *
     * Los campos rol y activo pueden llegar como números o strings,
     * para conservar la compatibilidad con el formato JSON existente.
     */
    private function normalizarCampos(array $d, array $campos): array
    {
        $camposTexto = ['nombre', 'correo', 'clave', 'confirmaClave'];

        foreach ($campos as $campo) {

            if (!array_key_exists($campo, $d) || $d[$campo] === null) {
                $this->error400("El campo {$campo} es requerido.");
            }

            // Los campos de texto deben ser strings.
            if (in_array($campo, $camposTexto, true)) {

                if (!is_string($d[$campo])) {
                    $this->error400("El campo {$campo} debe ser una cadena de texto.");
                }

            } else {

                // Para campos como rol y activo se permiten
                // valores escalares, pero no arreglos, objetos ni booleanos.
                if (!is_scalar($d[$campo]) || is_bool($d[$campo])) {
                    $this->error400("El campo {$campo} tiene un formato inválido.");
                }

                $d[$campo] = (string) $d[$campo];
            }

            // Las contraseñas no se recortan para no modificar
            // el valor que el usuario realmente proporcionó.
            if ($campo !== 'clave' && $campo !== 'confirmaClave') {
                $d[$campo] = trim($d[$campo]);
            }
        }

        return $d;
    }

    private function validarDatosUsuario(array $d): void
    {
        // Nombre: máximo 100 caracteres UTF-8.
        if (mb_strlen($d['nombre'], 'UTF-8') > 100) {
            $this->error400('El nombre no puede superar los 100 caracteres.');
        }

        if (!preg_match(self::$validar_texto, $d['nombre'])) {
            $this->error400('En el campo nombre debe ingresar solo texto.');
        }

        // Correo: máximo 100 caracteres UTF-8.
        if (mb_strlen($d['correo'], 'UTF-8') > 100) {
            $this->error400('El correo no puede superar los 100 caracteres.');
        }

        if (!filter_var($d['correo'], FILTER_VALIDATE_EMAIL)) {
            $this->error400('El correo debe tener el formato correcto.');
        }

        if (!in_array($d['rol'], self::$roles, true)) {
            $this->error400('El rol es inválido.');
        }
    }

    private function validarClave(string $clave, string $confirma): void
    {
        if ($clave !== $confirma) {
            $this->error400('Las contraseñas no coinciden.');
        }

        if (strlen($clave) < 8) {
            $this->error400('La contraseña debe tener al menos 8 caracteres.');
        }

        if (strlen($clave) > 72) {
            $this->error400('La contraseña es demasiado larga (máximo 72 bytes).');
        }
    }

    // Valida que el ID sea numérico y esté entre 1 y el máximo de un INT.
    private function validarId($id): int
    {
        if (is_int($id)) {
            if ($id < 1 || $id > self::MAX_ID) {
                $this->error400('El ID del usuario no es válido o está fuera de rango.');
            }

            return $id;
        }

        if (!is_string($id) || !ctype_digit($id)) {
            $this->error400('El ID del usuario debe contener solo números.');
        }

        $limpio = ltrim($id, '0');

        if ($limpio === '' || strlen($limpio) > 10) {
            $this->error400('El ID del usuario no es válido o está fuera de rango.');
        }

        $num = (int) $limpio;

        if ($num < 1 || $num > self::MAX_ID) {
            $this->error400('El ID del usuario no es válido o está fuera de rango.');
        }

        return $num;
    }
}
