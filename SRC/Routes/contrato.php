<?php
use App\Controllers\ContratoController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new ContratoController($method, $route, $params, $data, $headers);

$app->getAll('contrato');
$app->getContrato('contrato/' . ($params[1] ?? ''));
$app->imprimir('contrato/' . ($params[1] ?? '') . '/imprimir');

echo json_encode(responseHTTP::status404());
