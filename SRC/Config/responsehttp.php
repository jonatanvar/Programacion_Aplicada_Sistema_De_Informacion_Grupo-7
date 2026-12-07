<?php
namespace App\Config;

class responseHTTP
{
    // Estructura de toda respuesta
    public static $mensaje = array(
        'status'      => '',
        'message'     => '',
        'description' => '',
        'data'        => ''
    );

    // Método interno que arma la respuesta y fija el código HTTP
    private static function responder(int $codigo, string $mensaje, string $descripcion, $data = '')
    {
        self::$mensaje['status']      = (string) $codigo;
        self::$mensaje['message']     = $mensaje;
        self::$mensaje['description'] = $descripcion;
        self::$mensaje['data']        = $data;
        http_response_code($codigo);
        return self::$mensaje;
    }

    final public static function status200(string $res = 'OK', $data = '')
    {
        return self::responder(200, $res, 'La solicitud se procesó correctamente.', $data);
    }

    final public static function status201(string $res = 'Creado', $data = '')
    {
        return self::responder(201, $res, 'El recurso se creó correctamente.', $data);
    }

    final public static function status400(string $res = 'Solicitud incorrecta')
    {
        return self::responder(400, $res, 'La solicitud está mal formada o le faltan datos requeridos.');
    }

    final public static function status401(string $res = 'No autorizado')
    {
        return self::responder(401, $res, 'Debes autenticarte con credenciales o un token válido para acceder.');
    }

    final public static function status403(string $res = 'Acceso prohibido')
    {
        return self::responder(403, $res, 'Estás autenticado, pero tu rol no tiene permiso para este recurso.');
    }

    final public static function status404(string $res = 'Recurso no encontrado')
    {
        return self::responder(404, $res, 'La ruta o el recurso solicitado no existe.');
    }

    final public static function status500(string $res = 'Error interno del servidor')
    {
        return self::responder(500, $res, 'Ocurrió un error inesperado. Ya quedó registrado en el log.');
    }
}