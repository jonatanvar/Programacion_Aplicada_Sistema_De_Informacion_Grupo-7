<?php
// SRC/Routes/cliente.php
use App\Controllers\ClienteController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new ClienteController($method, $route, $params, $data, $headers);

$app->post('cliente');
$app->getAll('cliente');
$app->buscar('cliente/buscar/' . ($params[2] ?? ''));
$app->getCliente('cliente/' . ($params[1] ?? ''));
$app->putCliente('cliente/' . ($params[1] ?? ''));

echo json_encode(responseHTTP::status404());