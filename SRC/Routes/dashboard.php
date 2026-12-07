<?php
use App\Controllers\DashboardController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new DashboardController($method, $route, $params, $data, $headers);

$app->indicadores('dashboard/indicadores/' . ($params[2] ?? '') . '/' . ($params[3] ?? ''));
$app->ingresos('dashboard/ingresos/' . ($params[2] ?? '') . '/' . ($params[3] ?? ''));
$app->calendario('dashboard/calendario/' . ($params[2] ?? '') . '/' . ($params[3] ?? ''));
$app->bodega('dashboard/bodega');

echo json_encode(responseHTTP::status404());
