<?php
namespace App\Config;

/**
 * Reglas de negocio fijas (RN-xx) en un solo lugar.
 * Si una regla cambia, se edita aquí y no en cada modelo.
 */
final class Reglas
{
    // RN-15: sesión y bloqueo
    public const TOKEN_HORAS        = 2;
    public const INTENTOS_MAXIMOS   = 5;

    // RN-04 y RN-05
    public const ANTICIPO_MINIMO    = 0.30;  // 30 % del total
    public const DEPOSITO_GARANTIA  = 0.20;  // 20 % del valor del alquiler

    // RN-10: descuentos
    public const DESC_DESDE_5       = 0.05;  // 5 % desde 5 equipos
    public const DESC_DESDE_10      = 0.10;  // 10 % desde 10 equipos
    public const DESC_TEMP_BAJA     = 0.10;  // 10 % adicional en temporada baja
    public const TEMP_BAJA_MES_INI  = 6;     // 1 de junio
    public const TEMP_BAJA_MES_FIN  = 9;     // 30 de septiembre

    // RN-11
    public const VIGENCIA_COTIZACION_DIAS = 15;

    /** ¿La fecha (Y-m-d) cae en temporada baja? */
    public static function esTemporadaBaja(string $fecha): bool
    {
        $mes = (int) date('n', strtotime($fecha));
        return $mes >= self::TEMP_BAJA_MES_INI && $mes <= self::TEMP_BAJA_MES_FIN;
    }

    /** Descuento por cantidad de equipos (0, 0.05 o 0.10) */
    public static function descuentoPorCantidad(int $equipos): float
    {
        if ($equipos >= 10) return self::DESC_DESDE_10;
        if ($equipos >= 5)  return self::DESC_DESDE_5;
        return 0.0;
    }
}