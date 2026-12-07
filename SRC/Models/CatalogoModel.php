<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

// CU-22: consultas de solo lectura para sistemas externos
class CatalogoModel extends connectionDB
{
    private static function consultar(string $sql, array $p = []): array
    {
        $stmt = self::getConnection()->prepare($sql);
        $stmt->execute($p);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    // Devuelve el equipo o kit publicado en el catálogo, o null
    private static function buscar(string $tipo, int $id): ?array
    {
        $sp = $tipo === 'kit' ? 'sp_catalogo_kit' : 'sp_catalogo_equipo';
        return self::consultar("CALL $sp(:id)", [':id' => $id])[0] ?? null;
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("CatalogoModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    final public static function catalogo()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', [
                'equipos' => self::consultar('CALL sp_catalogo_equipos()'),
                'kits'    => self::consultar('CALL sp_catalogo_kits()'),
            ]);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'catalogo');
        }
    }

    final public static function detalle(string $tipo, int $id)
    {
        try {
            $item = self::buscar($tipo, $id);
            if (!$item) {
                // A3: inexistente (o fuera del catálogo)
                return responseHTTP::status404("No existe ese $tipo en el catálogo.");
            }
            if ($tipo === 'kit') {
                $item['equipos'] = self::consultar('CALL sp_catalogo_kit_equipos(:id)', [':id' => $id]);
            }
            return responseHTTP::status200('Consulta exitosa.', $item);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'detalle');
        }
    }

    // Equipos libres en el rango (RN-01, RN-02, RN-03 viven en el procedimiento)
    final public static function disponibles(string $ini, string $fin)
    {
        try {
            $res = self::consultar('CALL sp_equipos_disponibles(:ini, :fin, NULL)', [':ini' => $ini, ':fin' => $fin]);
            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'disponibles');
        }
    }

    final public static function disponibilidad(string $tipo, int $id, string $ini, string $fin)
    {
        try {
            if (!self::buscar($tipo, $id)) {
                return responseHTTP::status404("No existe ese $tipo en el catálogo.");
            }
            $filas = self::consultar(
                'CALL sp_verificar_disponibilidad(:tipo, :id, :ini, :fin, NULL)',
                [':tipo' => $tipo, ':id' => $id, ':ini' => $ini, ':fin' => $fin]
            );
            // Mínima exposición: no se envía el número ni el estado de las reservas
            $conflictos = array_map(fn($c) => [
                'codigo'       => $c['codigo'],
                'motivo'       => $c['motivo'],
                'fecha_inicio' => $c['fecha_inicio'],
                'fecha_fin'    => $c['fecha_fin'] === '9999-12-31' ? null : $c['fecha_fin'],
            ], $filas);

            return responseHTTP::status200(
                $conflictos ? 'No disponible en ese rango.' : 'Disponible.',
                ['disponible' => !$conflictos, 'conflictos' => $conflictos]
            );
        } catch (\PDOException $e) {
            return self::errorBD($e, 'disponibilidad');
        }
    }
}