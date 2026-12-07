<?php
// Prepara los datos para la conexión

use App\Config\errorlogs;
use App\DB\connectionDB;
use Dotenv\Dotenv;

// Activamos la configuración de errores
errorlogs::activa_error_logs();

// Cargamos las variables de entorno (la raíz está 2 niveles arriba de DB)
$dotenv = Dotenv::createImmutable(dirname(__DIR__, 2));
$dotenv->load();

// Arreglo con los datos de conexión
$data = array(
    "user"     => $_ENV['DB_USER'],
    "password" => $_ENV['DB_PASSWORD'],
    "DB"       => $_ENV['DB_NAME'],
    "IP"       => $_ENV['DB_HOST'],
    "port"     => $_ENV['DB_PORT']
);

// Cadena de conexión (DSN) para PDO
$host = 'mysql:host=' . $data['IP'] . ';port=' . $data['port'] . ';dbname=' . $data['DB'] . ';charset=utf8mb4';

// Inicializamos la clase con los datos
connectionDB::inicializar($host, $data['user'], $data['password']);