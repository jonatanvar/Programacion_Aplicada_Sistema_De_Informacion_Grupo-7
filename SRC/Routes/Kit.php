<?php
// SRC/Routes/kit.php
use App\Controllers\KitController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new KitController($method, $route, $params, $data, $headers);

$id = $params[1] ?? '';
$eq = $params[3] ?? '';

// Equipos dentro del kit (rutas más largas primero)
$app->agregarEquipo('kit/' . $id . '/equipo');
$app->quitarEquipo('kit/' . $id . '/equipo/' . $eq);

// CRUD del kit
$app->post('kit');
$app->getAll('kit');
$app->getKit('kit/' . $id);
$app->putKit('kit/' . $id);
$app->deleteKit('kit/' . $id);

echo json_encode(responseHTTP::status404());