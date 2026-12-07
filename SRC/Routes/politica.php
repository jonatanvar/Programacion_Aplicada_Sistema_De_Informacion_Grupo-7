<?php
use App\Controllers\PoliticaController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new PoliticaController($method, $route, $params, $data, $headers);

$app->getAll('politica');
$app->put('politica');

echo json_encode(responseHTTP::status404());
