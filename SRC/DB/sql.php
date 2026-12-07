<?php
namespace App\DB;

use App\Config\responseHTTP;

class sql extends connectionDB
{
    // Devuelve true si la consulta trae al menos una fila
    public static function verificarRegistro(string $sql, string $condicion, string $param): bool
    {
        try {
            $con   = self::getConnection();
            $query = $con->prepare($sql);                // consulta preparada
            $query->execute([$condicion => $param]);     // ej: [':dni' => '123']
            $existe = $query->fetch() !== false;         // ¿hay una fila?
            $query->closeCursor();                       // libera el resultado del CALL
            return $existe;
        } catch (\PDOException $e) {
            error_log('sql::verificarRegistro -> ' . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }
}