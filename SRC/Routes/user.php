<?php
use App\Controllers\UserController;
use App\Config\responseHTTP;

$method  = strtolower($_SERVER['REQUEST_METHOD']);
$route   = trim($_GET['route'] ?? '', '/');
$params  = explode('/', $route);
$data    = json_decode(file_get_contents('php://input'), true);
$headers = getallheaders();

$app = new UserController($method, $route, $params, $data, $headers);
$app->post('user');
$app->getAll('user');
$app->login('user/login');
$app->getUser('user/' . ($params[1] ?? ''));
$app->patchPassword('user/password/' . ($params[2] ?? ''));
$app->putUser('user/' . ($params[1] ?? ''));
$app->deleteUser('user/' . ($params[1] ?? ''));

echo json_encode(responseHTTP::status404());