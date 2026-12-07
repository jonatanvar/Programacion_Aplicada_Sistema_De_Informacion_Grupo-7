<?php
namespace App\Config;

class errorlogs
{
    public static function activa_error_logs()
    {
        error_reporting(E_ALL);                    // activamos todos los errores de PHP
        ini_set('ignore_repeated_errors', TRUE);
        ini_set('display_errors', FALSE);          // NO mostrarlos en pantalla
        ini_set('log_errors', TRUE);               // guardarlos en un archivo
        ini_set('error_log', dirname(__DIR__) . '/Logs/php-error.log');
        date_default_timezone_set('America/Tegucigalpa'); // zona horaria
    }
}