<?php
// SRC/Routes/devolucion.php  ·  CU-14 Registrar devolución de equipos
use App\Controllers\DevolucionController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new DevolucionController($method, $route, $params, $data, $headers);

$id = $params[1] ?? '';

// Rutas más largas primero
$app->getReserva('devolucion/reserva/' . ($params[2] ?? ''));
$app->postFoto('devolucion/' . $id . '/foto');

$app->post('devolucion');
$app->getAll('devolucion');
$app->getDevolucion('devolucion/' . $id);

echo json_encode(responseHTTP::status404());
