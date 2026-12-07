<?php
use App\Controllers\CotizacionController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new CotizacionController($method, $route, $params, $data, $headers);

$app->post('cotizacion');                                        // CU-06
$app->getAll('cotizacion');
$app->getCotizacion('cotizacion/' . ($params[1] ?? ''));
$app->postVersion('cotizacion/version/' . ($params[2] ?? ''));   // CU-07
$app->postConvertir('cotizacion/convertir/' . ($params[2] ?? ''));   // CU-08

echo json_encode(responseHTTP::status404());