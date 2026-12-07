<?php
namespace App\Controllers;

use App\Config\responseHTTP;
use App\Config\Security;
use App\Models\DevolucionModel;

/**
 * CU-14 · Registrar devolución de equipos
 * Permisos (matriz "Salida y devolución"): Bodega crea y lee; Administrador solo lee;
 * Ventas y Técnico no tienen acceso.
 *
 * Las listas de verificación son un historial: no se modifican ni se borran,
 * por eso no hay PUT ni DELETE (esas rutas responden 404).
 */
class DevolucionController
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

    // El usuario sale del JWT, nunca del body
    private function idUsuario(): int
    {
        return (int) (Security::getDataJwt()['id_usuario'] ?? 0);
    }

    // Valida una ruta de fotografía (solo se guarda la ruta, no el archivo)
    private static function validarRuta($ruta): ?string
    {
        if (!is_string($ruta) || trim($ruta) === '') {
            return 'La ruta de la foto es requerida.';
        }
        $ruta = trim($ruta);
        if (mb_strlen($ruta, 'UTF-8') > 255) {
            return 'La ruta de la foto no puede pasar de 255 caracteres.';
        }
        if (str_contains($ruta, '..') || str_contains($ruta, "\0") || preg_match('/[\x00-\x1F]/', $ruta)) {
            return 'La ruta de la foto no es válida.';
        }
        if (!preg_match('/\.(jpe?g|png|webp)$/i', $ruta)) {
            return 'La foto debe ser una imagen .jpg, .jpeg, .png o .webp.';
        }
        return null;
    }

    // true/false/1/0 -> 1 o 0; null si no es un valor booleano
    private static function booleano($v): ?int
    {
        if (is_bool($v)) {
            return $v ? 1 : 0;
        }
        if (is_int($v)) {
            return ($v === 1 || $v === 0) ? $v : null;
        }
        if (is_string($v)) {
            $limpio = strtolower(trim($v));
            if ($limpio === '1' || $limpio === 'true') {
                return 1;
            }
            if ($limpio === '0' || $limpio === 'false') {
                return 0;
            }
        }
        return null;
    }

    // Devuelve un mensaje de error o null si todo está bien
    private static function validar($d): ?string
    {
        if (!is_array($d)) {
            return 'Debe enviar los datos de la devolución en formato JSON.';
        }
        if (!array_key_exists('id_reserva', $d) || !self::idEnRango($d['id_reserva'])) {
            return 'El campo id_reserva es requerido y debe ser un ID entero válido.';
        }

        $tieneId  = array_key_exists('id_equipo', $d) && $d['id_equipo'] !== null && $d['id_equipo'] !== '';
        $tieneCod = array_key_exists('codigo', $d) && $d['codigo'] !== null && (!is_string($d['codigo']) || trim($d['codigo']) !== '');
        if (!$tieneId && !$tieneCod) {
            return 'Debe indicar el equipo por su código (codigo) o por su ID (id_equipo).';
        }
        if ($tieneId && !self::idEnRango($d['id_equipo'])) {
            return 'El id_equipo debe ser un ID entero válido.';
        }
        if ($tieneCod && (!is_string($d['codigo']) || mb_strlen(trim($d['codigo']), 'UTF-8') > 20)) {
            return 'El código del equipo no es válido (máximo 20 caracteres).';
        }

        if (!array_key_exists('condicion', $d) || !is_string($d['condicion']) || trim($d['condicion']) === '') {
            return 'El campo condicion es requerido.';
        }
        if (mb_strlen(trim($d['condicion']), 'UTF-8') > 20) {
            return 'La condición no puede pasar de 20 caracteres.';
        }
        foreach (['accesorios', 'observaciones', 'descripcion'] as $c) {
            if (array_key_exists($c, $d) && $d[$c] !== null && (!is_string($d[$c]) || mb_strlen($d[$c], 'UTF-8') > 5000)) {
                return "El campo $c no es válido (texto de hasta 5000 caracteres).";
            }
        }

        foreach (['hay_dano', 'hay_faltante'] as $c) {
            if (array_key_exists($c, $d) && $d[$c] !== null && self::booleano($d[$c]) === null) {
                return "El campo $c debe ser true o false.";
            }
        }
        $dano = self::booleano($d['hay_dano'] ?? false) ?? 0;
        $falt = self::booleano($d['hay_faltante'] ?? false) ?? 0;

        // A1 y A2: con daño o faltante hay que describirlo
        if (($dano === 1 || $falt === 1) && (!array_key_exists('descripcion', $d) || !is_string($d['descripcion']) || trim($d['descripcion']) === '')) {
            return 'Con daño o faltante debe describirlo en el campo descripcion.';
        }

        if (array_key_exists('fotos', $d) && $d['fotos'] !== null) {
            if (!is_array($d['fotos']) || count($d['fotos']) > 10) {
                return 'Las fotos deben enviarse como una lista de hasta 10 rutas.';
            }
            foreach ($d['fotos'] as $f) {
                if ($e = self::validarRuta($f)) {
                    return $e;
                }
            }
        }
        // A1: el daño se registra con fotografías
        if ($dano === 1 && empty($d['fotos'])) {
            return 'Con daño debe adjuntar al menos una fotografía en el campo fotos.';
        }
        return null;
    }

    private static function limpiar(array $d): array
    {
        $tieneId = array_key_exists('id_equipo', $d) && $d['id_equipo'] !== null && $d['id_equipo'] !== '';
        $dano = self::booleano($d['hay_dano'] ?? false) ?? 0;
        $falt = self::booleano($d['hay_faltante'] ?? false) ?? 0;
        return [
            'id_reserva'    => (int) $d['id_reserva'],
            'id_equipo'     => $tieneId ? (int) $d['id_equipo'] : null,
            'codigo'        => !$tieneId ? trim((string) $d['codigo']) : null,
            'condicion'     => trim($d['condicion']),
            'accesorios'    => isset($d['accesorios']) ? trim($d['accesorios']) : null,
            'observaciones' => isset($d['observaciones']) ? trim($d['observaciones']) : null,
            'hay_dano'      => $dano,
            'hay_faltante'  => $falt,
            'descripcion'   => ($dano === 1 || $falt === 1) ? trim((string) $d['descripcion']) : null,
            'fotos'         => array_map('trim', $d['fotos'] ?? []),
        ];
    }

    /* ---------- Rutas ---------- */
    // POST devolucion   (Bodega)
    final public function post(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([3]);

            $error = self::validar($this->data);
            if ($error) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(DevolucionModel::post(self::limpiar($this->data), $this->idUsuario()));
            }
            exit;
        }
    }

    // GET devolucion   (Administrador y Bodega)
    final public function getAll(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            echo json_encode(DevolucionModel::getAll());
            exit;
        }
    }

    // GET devolucion/{id_lista}   (Administrador y Bodega)
    final public function getDevolucion(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la lista no es válido o está fuera de rango.'));
            } else {
                echo json_encode(DevolucionModel::getOne((int) $id));
            }
            exit;
        }
    }

    // GET devolucion/reserva/{id_reserva}   (Administrador y Bodega): el contrato con sus equipos y su lista de salida
    final public function getReserva(string $endpoint)
    {
        if ($this->method === 'get' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([1, 3]);
            $id = $this->params[2] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la reserva no es válido o está fuera de rango.'));
            } else {
                echo json_encode(DevolucionModel::getReserva((int) $id));
            }
            exit;
        }
    }

    // POST devolucion/{id_lista}/foto   (Bodega)   body: {"ruta": "uploads/devolucion_001.jpg"}
    final public function postFoto(string $endpoint)
    {
        if ($this->method === 'post' && $endpoint === $this->route) {
            Security::validateTokenJwt($this->headers, Security::secretKey());
            $this->permitirRoles([3]);
            $id = $this->params[1] ?? '';

            if (!self::idEnRango($id)) {
                echo json_encode(responseHTTP::status400('El ID de la lista no es válido o está fuera de rango.'));
            } elseif (!is_array($this->data)) {
                echo json_encode(responseHTTP::status400('Debe enviar los datos en formato JSON.'));
            } elseif ($error = self::validarRuta($this->data['ruta'] ?? null)) {
                echo json_encode(responseHTTP::status400($error));
            } else {
                echo json_encode(DevolucionModel::agregarFoto((int) $id, trim($this->data['ruta']), $this->idUsuario()));
            }
            exit;
        }
    }
}