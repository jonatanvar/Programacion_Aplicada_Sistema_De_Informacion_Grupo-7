<?php
// SRC/Routes/liquidacion.php  ·  CU-15 Liquidar cargos y depósito
use App\Controllers\LiquidacionController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new LiquidacionController($method, $route, $params, $data, $headers);

$id = $params[1] ?? '';

// Rutas más largas primero
$app->patchCargo('liquidacion/cargo/' . ($params[2] ?? ''));
$app->getReserva('liquidacion/reserva/' . ($params[2] ?? ''));
$app->postPago('liquidacion/' . $id . '/pago');

$app->postCargo('liquidacion/cargo');
$app->post('liquidacion');
$app->getAll('liquidacion');
$app->getLiquidacion('liquidacion/' . $id);

echo json_encode(responseHTTP::status404());
