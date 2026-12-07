<?php
namespace App\Config;

use Dotenv\Dotenv;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

class Security
{
    private static $jwt_data; // datos decodificados del JWT

    /******* Acceder a la secret key *******/
    final public static function secretKey()
    {
        $dotenv = Dotenv::createImmutable(dirname(__DIR__, 2));
        $dotenv->load();
        return $_ENV['SECRET_KEY'];
    }

    /******* Encriptar la contraseña (hash) *******/
    final public static function createPassword(string $pass)
    {
        return password_hash($pass, PASSWORD_DEFAULT);
    }

    /******* Validar que las contraseñas coincidan *******/
    final public static function validatePassword(string $pw, string $pwh)
    {
        if (password_verify($pw, $pwh)) {
            return true;
        }
        error_log('La contraseña es incorrecta');
        return false;
    }
        /******* Obtener los datos decodificados del JWT como arreglo *******/
    final public static function getDataJwt(): array
    {
    $userData = self::$jwt_data->data ?? null;
    if (is_object($userData)) {
        return (array) $userData;
    }
    if (is_array($userData)) {
        return $userData;
        }
    return [];
}

    /******* Crear el JWT *******/
    final public static function createTokenJwt(string $key, array $data)
    {
        $payload = array(
            "iat"  => time(),                // cuándo se creó
            "exp"  => time() + (60 * 60 * 1000), // expira en 6 horas
            "data" => $data                  // datos del usuario
        );
        return JWT::encode($payload, $key, 'HS256');
    }

/******* Validar el JWT de la cabecera Authorization *******/
final public static function validateTokenJwt(array $headers, string $key)
{
    // Normalizamos: funciona igual en Thunder Client, Postman o Insomnia
    $headers = array_change_key_case($headers, CASE_LOWER);

    if (!isset($headers['authorization'])) {
        die(json_encode(responseHTTP::status400('El token de acceso es requerido.')));
    }

    try {
        // Formato esperado: "Bearer <token>"
        $partes = explode(' ', $headers['authorization']);
        if (count($partes) !== 2 || strtolower($partes[0]) !== 'bearer') {
            die(json_encode(responseHTTP::status400('Formato de token inválido.')));
        }

        $data = JWT::decode($partes[1], new Key($key, 'HS256'));
        self::$jwt_data = $data;
        return $data;
    } catch (\Throwable $e) {
        error_log('Token inválido o expiró: ' . $e->getMessage());
        die(json_encode(responseHTTP::status401('Token inválido o ha expirado.')));
    }
}
}