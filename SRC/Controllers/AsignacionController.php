<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\AsignacionModel;

class AsignacionController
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

    // CU-19: solo el Administrador (1)
    private function soloAdmin(): void
    {
        Security::validateTokenJwt($this->headers, Security::secretKey());
        if ((int) (Security::getDataJwt()['id_rol'] ?? 0) !== 1) {
            echo json_encode(responseHTTP::status403('No tiene permisos para esta acción.'));
            exit;
        }
    }

    private function idRuta(int $posicion): int
    {
        $id = $this->params[$posicion] ?? '';
        if (!self::idEnRango($id)) {
            echo json_encode(responseHTTP::status400('El ID no es válido o está fuera de rango.'));
            exit;
        }
        return (int) $id;
    }

    // Campo numérico obligatorio del body
    private function campo(string $nombre): int
    {
        $v = is_array($this->data) && array_key_exists($nombre, $this->data) ? $this->data[$nombre] : null;
        if (!self::idEnRango($v)) {
            echo json_encode(responseHTTP::status400("El campo $nombre es requerido y debe ser un ID entero válido."));
            exit;
        }
        return (int) $v;
    }

    private function usuario(): int
    {
        return (int) (Security::getDataJwt()['id_usuario'] ?? 0);
    }

    /* ---------- Rutas ---------- */
    // GET asignacion/eventos
    final public function getEventos(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->soloAdmin();
            echo json_encode(AsignacionModel::eventos());
            exit;
        }
    }

    // GET asignacion/disponibles/{id_evento}[/{id_especialidad}]
    final public function getDisponibles(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->soloAdmin();
            $evento = $this->idRuta(2);
            $esp = isset($this->params[3]) ? $this->idRuta(3) : null;
            echo json_encode(AsignacionModel::disponibles($evento, $esp));
            exit;
        }
    }

    // GET asignacion
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->soloAdmin();
            echo json_encode(AsignacionModel::getAll());
            exit;
        }
    }

    // GET asignacion/{id}
    final public function getAsignacion(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            $this->soloAdmin();
            echo json_encode(AsignacionModel::getOne($this->idRuta(1)));
            exit;
        }
    }

    // POST asignacion   body: {"id_evento": 1, "id_tecnico": 1}
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            $this->soloAdmin();
            if (!is_array($this->data)) {
                echo json_encode(responseHTTP::status400('Debe enviar los datos de la asignación en formato JSON.'));
                exit;
            }
            $evento  = $this->campo('id_evento');
            $tecnico = $this->campo('id_tecnico');
            echo json_encode(AsignacionModel::guardar(null, $evento, $tecnico, $this->usuario()));
            exit;
        }
    }

    // PUT asignacion/{id}   body: {"id_tecnico": 2}
    final public function putAsignacion(string $endpoint)
    {
        if ($this->method === 'put' && $endpoint === $this->route) {
            $this->soloAdmin();
            $id = $this->idRuta(1);
            if (!is_array($this->data)) {
                echo json_encode(responseHTTP::status400('Debe enviar los datos de la asignación en formato JSON.'));
                exit;
            }
            $tecnico = $this->campo('id_tecnico');
            echo json_encode(AsignacionModel::guardar($id, null, $tecnico, $this->usuario()));
            exit;
        }
    }
}