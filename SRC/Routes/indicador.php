<?php
// SRC/Routes/indicador.php  ·  Dashboard: indicadores de operación (solo lectura)
use App\Controllers\IndicadorController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new IndicadorController($method, $route, $params, $data, $headers);

$app->getBodega('indicador/bodega');
$app->getOperacion('indicador/operacion/' . ($params[2] ?? '') . '/' . ($params[3] ?? ''));

echo json_encode(responseHTTP::status404());
