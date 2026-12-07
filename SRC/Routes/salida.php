<?php
// SRC/Routes/salida.php  ·  CU-13 Registrar salida de equipos
use App\Controllers\SalidaController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new SalidaController($method, $route, $params, $data, $headers);

$id = $params[1] ?? '';

// Rutas más largas primero
$app->postAutorizar('salida/autorizar/' . ($params[2] ?? ''));
$app->getReserva('salida/reserva/' . ($params[2] ?? ''));
$app->postFoto('salida/' . $id . '/foto');

$app->post('salida');
$app->getAll('salida');
$app->getSalida('salida/' . $id);

echo json_encode(responseHTTP::status404());
