<?php
use App\Controllers\AsignacionController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new AsignacionController($method, $route, $params, $data, $headers);

$id = $params[1] ?? '';

$app->getEventos('asignacion/eventos');
$app->getDisponibles('asignacion/disponibles/' . implode('/', array_slice($params, 2, 2)));
$app->post('asignacion');
$app->getAll('asignacion');
$app->getAsignacion('asignacion/' . $id);
$app->putAsignacion('asignacion/' . $id);

echo json_encode(responseHTTP::status404());