<?php

namespace App\Controllers;

use App\Config\responseHTTP;
use App\Models\TecnicoModel;
use App\Config\Security;

class TecnicoController
{
    private static $validar_nombre   = '/^\p{L}[\p{L} .\'-]*$/uD';
    private static $validar_telefono = '/^[0-9+() -]+$/D';
    private const MAX_ID             = 2147483647;
    private const TARIFA_MAXIMA      = 99999999;

    public function __construct(
        private string $method,
        private string $route,
        private array  $params,
        private $data,
        private array  $headers
    ) {}

    // POST tecnico (solo Administrador)
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            $d = $this->validarDatosTecnico($this->data, false);

            echo json_encode(TecnicoModel::post($d));
            exit;
        }
    }

    // GET tecnico (Administrador: todos · Técnico: solo el suyo)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());

            echo json_encode(TecnicoModel::getAll($this->idUsuarioDelFiltro()));
            exit;
        }
    }

    // GET tecnico/especialidades (solo Administrador)
    final public function getEspecialidades(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            echo json_encode(TecnicoModel::especialidades());
            exit;
        }
    }

    // GET tecnico/{id} (Administrador: cualquiera · Técnico: solo el suyo)
    final public function getTecnico(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());

            $idUsuario = $this->idUsuarioDelFiltro();
            $id        = $this->validarId($this->params[1] ?? '');

            echo json_encode(TecnicoModel::getOne($id, $idUsuario));
            exit;
        }
    }

    // PUT tecnico/{id} (solo Administrador)
    final public function putTecnico(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            $id = $this->validarId($this->params[1] ?? '');
            $d  = $this->validarDatosTecnico($this->data, true);

            echo json_encode(TecnicoModel::put($id, $d));
            exit;
        }
    }

    // DELETE tecnico/{id} (solo Administrador) = baja lógica
    final public function deleteTecnico(string $endpoint)
    {
        if ($this->method === 'delete' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->validarPermisoAdmin();

            $id = $this->validarId($this->params[1] ?? '');

            echo json_encode(TecnicoModel::delete($id));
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

    /**
     * Administrador (1) → null (ve todo).
     * Técnico (4)       → su id_usuario (el modelo solo le muestra lo propio).
     * Ventas/Bodega     → 403.
     */
    private function idUsuarioDelFiltro(): ?int
    {
        $payload = Security::getDataJwt();
        $rol     = (int) ($payload['id_rol'] ?? 0);

        if ($rol === 1) {
            return null;
        }

        if ($rol === 4) {
            $idUsuario = (int) ($payload['id_usuario'] ?? 0);

            if ($idUsuario < 1) {
                $this->responder(responseHTTP::status403('No tiene permisos para consultar técnicos.'));
            }

            return $idUsuario;
        }

        $this->responder(responseHTTP::status403('No tiene permisos para consultar técnicos.'));
    }

    private function responder($respuesta): never
    {
        echo json_encode($respuesta);
        exit;
    }

    private function error400(string $mensaje): never
    {
        $this->responder(responseHTTP::status400($mensaje));
    }

    /**
     * Valida y normaliza el cuerpo. Devuelve los datos con los tipos que el modelo espera:
     * id_usuario (int|null), id_especialidad (int), nombre (string), telefono (string|null),
     * tarifa_dia (string numérico) y, al editar, activo (int 0|1).
     */
    private function validarDatosTecnico($d, bool $esEdicion): array
    {
        if (!is_array($d)) {
            $this->error400('Todos los campos son requeridos, proceda a llenarlos.');
        }

        // ----- nombre -----
        if (!array_key_exists('nombre', $d) || !is_string($d['nombre'])) {
            $this->error400('El campo nombre es requerido y debe ser una cadena de texto.');
        }
        $nombre = trim($d['nombre']);
        if ($nombre === '') {
            $this->error400('El campo nombre es requerido.');
        }
        if (mb_strlen($nombre, 'UTF-8') > 100) {
            $this->error400('El nombre no puede superar los 100 caracteres.');
        }
        if (!preg_match(self::$validar_nombre, $nombre)) {
            $this->error400('En el campo nombre debe ingresar solo texto.');
        }

        // ----- especialidad -----
        $especialidad = $this->validarId($d['id_especialidad'] ?? '', 'La especialidad');

        // ----- tarifa -----
        $tarifa = $this->validarTarifa($d['tarifa_dia'] ?? null);

        // ----- teléfono (opcional) -----
        $telefono = null;
        if (array_key_exists('telefono', $d) && $d['telefono'] !== null) {
            if (!is_string($d['telefono'])) {
                $this->error400('El campo teléfono debe ser una cadena de texto.');
            }
            $t = trim($d['telefono']);
            if ($t !== '') {
                if (strlen($t) > 20) {
                    $this->error400('El teléfono no puede superar los 20 caracteres.');
                }
                if (!preg_match(self::$validar_telefono, $t)) {
                    $this->error400('El teléfono solo puede contener números, espacios y los símbolos + ( ) -.');
                }
                $telefono = $t;
            }
        }

        // ----- cuenta de acceso (opcional; al editar la clave debe venir, aunque sea null) -----
        if ($esEdicion && !array_key_exists('id_usuario', $d)) {
            $this->error400('El campo id_usuario es requerido (envíe un número o null).');
        }
        $idUsuario = null;
        if (array_key_exists('id_usuario', $d) && $d['id_usuario'] !== null && $d['id_usuario'] !== '') {
            $idUsuario = $this->validarId($d['id_usuario'], 'La cuenta de usuario');
        }

        $datos = [
            'id_usuario'      => $idUsuario,
            'id_especialidad' => $especialidad,
            'nombre'          => $nombre,
            'telefono'        => $telefono,
            'tarifa_dia'      => $tarifa,
        ];

        // ----- activo (solo al editar) -----
        if ($esEdicion) {
            if (!array_key_exists('activo', $d) || $d['activo'] === null || is_bool($d['activo']) || !is_scalar($d['activo'])) {
                $this->error400('El campo activo es requerido y debe ser 0 o 1.');
            }
            if (!in_array((string) $d['activo'], ['0', '1'], true)) {
                $this->error400('El campo activo debe ser 0 o 1.');
            }
            $datos['activo'] = (int) $d['activo'];
        }

        return $datos;
    }

    // Tarifa: mayor a 0, máximo 99,999,999 y hasta 2 decimales. Devuelve un string numérico.
    private function validarTarifa($valor): string
    {
        if (is_bool($valor) || $valor === null || !is_scalar($valor)) {
            $this->error400('La tarifa por día es requerida y debe ser un número.');
        }

        if (is_float($valor)) {
            if (!is_finite($valor) || abs(round($valor, 2) - $valor) > 1e-9) {
                $this->error400('La tarifa debe ser un número con hasta 2 decimales.');
            }
            $texto = number_format($valor, 2, '.', '');
        } else {
            $texto = trim((string) $valor);
        }

        if (!preg_match('/^\d+(\.\d{1,2})?$/D', $texto)) {
            $this->error400('La tarifa debe ser un número con hasta 2 decimales.');
        }

        $n = (float) $texto;

        if ($n <= 0) {
            $this->error400('La tarifa debe ser mayor a 0.');
        }

        if ($n > self::TARIFA_MAXIMA) {
            $this->error400('La tarifa no puede superar 99,999,999.');
        }

        return $texto;
    }

    // Valida que el ID sea numérico y esté entre 1 y el máximo de un INT.
    private function validarId($id, string $sujeto = 'El ID del técnico'): int
    {
        $soloNumeros = "$sujeto debe contener solo números.";
        $fueraRango  = "$sujeto no es válido o está fuera de rango.";

        if (is_int($id)) {
            if ($id < 1 || $id > self::MAX_ID) {
                $this->error400($fueraRango);
            }

            return $id;
        }

        if (!is_string($id) || !ctype_digit($id)) {
            $this->error400($soloNumeros);
        }

        $limpio = ltrim($id, '0');

        if ($limpio === '' || strlen($limpio) > 10) {
            $this->error400($fueraRango);
        }

        $num = (int) $limpio;

        if ($num < 1 || $num > self::MAX_ID) {
            $this->error400($fueraRango);
        }

        return $num;
    }
}
