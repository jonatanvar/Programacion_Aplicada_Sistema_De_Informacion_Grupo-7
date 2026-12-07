<?php
use App\Controllers\MisAsignacionesController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new MisAsignacionesController($method, $route, $params, $data, $headers);

$app->getMias('mis_asignaciones');
$app->getPagos('mis_asignaciones/pagos');
$app->confirmar('mis_asignaciones/confirmar/' . ($params[2] ?? ''));
$app->rechazar('mis_asignaciones/rechazar/' . ($params[2] ?? ''));

echo json_encode(responseHTTP::status404());
