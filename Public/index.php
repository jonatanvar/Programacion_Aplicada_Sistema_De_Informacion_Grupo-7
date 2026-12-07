<?php
use App\Config\errorlogs;
use App\Config\responseHTTP;

require dirname(__DIR__) . '/vendor/autoload.php';
errorlogs::activa_error_logs();
header('Content-Type: application/json; charset=utf-8');

if (isset($_GET['route'])) {
    $url   = explode('/', $_GET['route']);
    $lista = [
    'auth',
    'user',
    'equipo',
    'kit',
    'salida',
    'devolucion',
    'liquidacion',
    'mantenimiento',
    'cliente',
    'catalogo',
    'cotizacion',
    'politica',
    'reserva',
    'contrato',
    'tecnico',
    'asignacion',
    'mis_asignaciones',
    'indicador',
    'dashboard',
];
    $file  = dirname(__DIR__) . '/SRC/Routes/' . $url[0] . '.php';

    if (!in_array($url[0], $lista)) {
        //  error_log('Esto es una prueba de un error'); // quita el // para probar el log
        echo json_encode(responseHTTP::status400());
        exit;
    }

    if (!file_exists($file) || !is_readable($file)) {
        echo json_encode(responseHTTP::status400());
    } else {
        require $file;
        exit;
    }
} else {
    echo json_encode(responseHTTP::status404());
}