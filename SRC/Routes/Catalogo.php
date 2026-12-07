<?php
// SRC/Routes/catalogo.php  (CU-22, solo lectura)
use App\Controllers\CatalogoController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$headers = getallheaders();

$app = new CatalogoController($method, $route, $params, $headers);

$app->catalogo('catalogo');
$app->disponibles('catalogo/disponibles/' . ($params[2] ?? '') . '/' . ($params[3] ?? ''));
$app->disponibilidad('catalogo/disponibilidad/' . implode('/', array_slice($params, 2, 4)));
$app->detalle('catalogo/equipo/' . ($params[2] ?? ''));
$app->detalle('catalogo/kit/' . ($params[2] ?? ''));

echo json_encode(responseHTTP::status404());