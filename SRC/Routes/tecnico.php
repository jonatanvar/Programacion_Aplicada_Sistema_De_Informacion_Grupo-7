<?php
use App\Controllers\TecnicoController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new TecnicoController($method, $route, $params, $data, $headers);

$id = $params[1] ?? '';

$app->post('tecnico');
$app->getAll('tecnico');
$app->getEspecialidades('tecnico/especialidades');
$app->getTecnico('tecnico/' . $id);
$app->putTecnico('tecnico/' . $id);
$app->deleteTecnico('tecnico/' . $id);

echo json_encode(responseHTTP::status404());
