<?php
use App\Controllers\EquipoController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new EquipoController($method, $route, $params, $data, $headers);

$app->post('equipo');
$app->getAll('equipo');

// CU-23: identificar por código
$app->getPorCodigo('equipo/codigo/' . ($params[2] ?? ''));

$app->getEquipo('equipo/' . ($params[1] ?? ''));
$app->putEquipo('equipo/' . ($params[1] ?? ''));
$app->deleteEquipo('equipo/' . ($params[1] ?? ''));

// Disponibilidad
$app->getDisponibles('equipo/disponibles/' . ($params[2] ?? '') . '/' . ($params[3] ?? ''));
$app->verificar('equipo/verificar/' . implode('/', array_slice($params, 2, 4)));

echo json_encode(responseHTTP::status404());