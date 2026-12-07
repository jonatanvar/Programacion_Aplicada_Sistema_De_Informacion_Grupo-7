<?php
namespace App\Config;

use App\Config\Reglas;

class Temporada
{
    // $fecha en formato AAAA-MM-DD. Se evalúa el mes de la fecha de inicio del alquiler
    public static function esBaja(string $fecha): bool
    {
        return Reglas::esTemporadaBaja($fecha);
    }
}