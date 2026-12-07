<?php
// SRC/Routes/mantenimiento.php  ·  CU-16 Mantenimiento preventivo y CU-17 Mantenimiento correctivo
use App\Controllers\MantenimientoController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new MantenimientoController($method, $route, $params, $data, $headers);

$id = $params[1] ?? '';

// Rutas especiales primero
$app->patchIniciar('mantenimiento/iniciar/' . ($params[2] ?? ''));
$app->patchFinalizar('mantenimiento/finalizar/' . ($params[2] ?? ''));
$app->patchBaja('mantenimiento/baja/' . ($params[2] ?? ''));
$app->getHistorial('mantenimiento/equipo/' . ($params[2] ?? ''));
$app->postProveedor('mantenimiento/proveedor');
$app->getProveedores('mantenimiento/proveedor');

$app->post('mantenimiento');
$app->getAll('mantenimiento');
$app->getMantenimiento('mantenimiento/' . $id);
$app->put('mantenimiento/' . $id);
$app->delete('mantenimiento/' . $id);

echo json_encode(responseHTTP::status404());
