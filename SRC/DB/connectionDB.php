<?php
namespace App\DB; // coincide con la carpeta SRC/DB

use App\Config\responseHTTP;
use PDO;

// Preparamos los datos de conexión (mismo directorio)
require __DIR__ . '/dataDB.php';

class connectionDB
{
    private static $host = '';
    private static $user = '';
    private static $pass = '';

    final public static function inicializar($host, $user, $pass)
    {
        // self = la clase (para propiedades estáticas); this = un objeto ya creado
        self::$host = $host;
        self::$user = $user;
        self::$pass = $pass;
    }

    final public static function getConnection()
    {
        try {
            $opt = [PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC];

            $pdo = new PDO(self::$host, self::$user, self::$pass, $opt);
            $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

            error_log("Conexión exitosa"); // solo para la prueba
            return $pdo;
        } catch (\PDOException $e) {
            error_log("Error en la conexión a la BD! ERROR: " . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }
}