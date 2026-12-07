<?php
use App\Controllers\ReservaController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new ReservaController($method, $route, $params, $data, $headers);

$app->getAll('reserva');
$app->getReserva('reserva/' . ($params[1] ?? ''));
$app->confirmar('reserva/' . ($params[1] ?? '') . '/confirmar');
$app->cambiarFechas('reserva/' . ($params[1] ?? '') . '/fechas');
$app->cancelar('reserva/' . ($params[1] ?? '') . '/cancelar');

echo json_encode(responseHTTP::status404());
