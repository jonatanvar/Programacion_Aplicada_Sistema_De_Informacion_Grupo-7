<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class KitModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function obtener(int $id): ?array
    {
        $stmt = self::getConnection()->prepare('CALL sp_kit_obtener_por_id(:id)');
        $stmt->execute([':id' => $id]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $fila ?: null;
    }

    private static function equiposDe(int $id): array
    {
        $stmt = self::getConnection()->prepare('CALL sp_kit_equipos(:id)');
        $stmt->execute([':id' => $id]);
        $res = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $res;
    }

    private static function codigoDuplicado(string $codigo, ?int $excluir): bool
    {
        $stmt = self::getConnection()->prepare('CALL sp_kit_duplicado(:c, :x)');
        $stmt->execute([':c' => $codigo, ':x' => $excluir]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return (bool) $fila;
    }

    private static function reservasActivas(int $id): int
    {
        $stmt = self::getConnection()->prepare('CALL sp_kit_reservas_activas(:id)');
        $stmt->execute([':id' => $id]);
        $n = (int) $stmt->fetchColumn();
        $stmt->closeCursor();
        return $n;
    }

    private static function estaEnKit(int $kit, int $equipo): bool
    {
        $stmt = self::getConnection()->prepare('CALL sp_kit_equipo_en_kit(:k, :e)');
        $stmt->execute([':k' => $kit, ':e' => $equipo]);
        $n = (int) $stmt->fetchColumn();
        $stmt->closeCursor();
        return $n > 0;
    }

    // Devuelve un mensaje de error si el equipo no existe o está de Baja; null si sirve
    private static function errorEquipo(int $idEquipo): ?string
    {
        $stmt = self::getConnection()->prepare('CALL sp_equipo_obtener_por_id(:id)');
        $stmt->execute([':id' => $idEquipo]);
        $e = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        if (!$e) {
            return "El equipo $idEquipo no existe.";
        }
        if ($e['estado'] === 'Baja') {
            return "El equipo {$e['codigo']} está dado de baja y no puede estar en un kit.";
        }
        return null;
    }

    // A3 (equipo en otro kit) y aviso de mantenimiento (RN-07)
    private static function advertencias(int $idKit, array $equipos): array
    {
        $avisos = [];
        foreach ($equipos as $idEquipo) {
            $stmt = self::getConnection()->prepare('CALL sp_equipo_kits(:id)');
            $stmt->execute([':id' => $idEquipo]);
            $kits = $stmt->fetchAll(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();

            $otros = array_filter($kits, fn($k) => (int) $k['id_kit'] !== $idKit);
            if ($otros) {
                $avisos[] = "El equipo $idEquipo ya está en: "
                    . implode(', ', array_column($otros, 'nombre')) . '.';
            }
        }

        foreach (self::equiposDe($idKit) as $e) {
            if (in_array((int) $e['id_equipo'], $equipos, true) && $e['estado'] === 'Mantenimiento') {
                $avisos[] = "El equipo {$e['codigo']} está en Mantenimiento.";
            }
        }

        return $avisos ? ['advertencias' => $avisos] : [];
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        $codigo = (int) ($e->errorInfo[1] ?? 0);
        if ($codigo === 1062) {
            return responseHTTP::status400('Ya existe un kit con ese código o el equipo ya está en el kit.');
        }
        if ($codigo === 1452) {
            return responseHTTP::status400('El kit o el equipo indicado no existe.');
        }
        error_log("KitModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- C R U D ---------- */
    final public static function getAll()
    {
        try {
            $stmt = self::getConnection()->prepare('CALL sp_kit_listar()');
            $stmt->execute();
            $res = $stmt->fetchAll(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();
            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $kit = self::obtener($id);
            if (!$kit) {
                return responseHTTP::status400('No existe un kit con ese ID.');
            }
            $kit['equipos'] = self::equiposDe($id);
            return responseHTTP::status200('Consulta exitosa.', $kit);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    // Crea el kit y sus equipos en una sola transacción (todo o nada)
    final public static function post(array $d)
    {
        $con = self::getConnection();
        try {
            if (count($d['equipos']) < 2) {
                return responseHTTP::status400('El kit necesita al menos 2 equipos.');
            }
            if (self::codigoDuplicado($d['codigo'], null)) {
                return responseHTTP::status400('Ya existe un kit con ese código.');
            }
            foreach ($d['equipos'] as $idEquipo) {
                if ($msg = self::errorEquipo($idEquipo)) {
                    return responseHTTP::status400($msg);
                }
            }

            $con->beginTransaction();
            $stmt = $con->prepare('CALL sp_kit_registrar(:c, :n, :t)');
            $stmt->execute([':c' => $d['codigo'], ':n' => $d['nombre'], ':t' => $d['tarifa_dia']]);
            $idKit = (int) $stmt->fetchColumn();
            $stmt->closeCursor();

            foreach ($d['equipos'] as $idEquipo) {
                $stmt = $con->prepare('CALL sp_kit_agregar_equipo(:k, :e)');
                $stmt->execute([':k' => $idKit, ':e' => $idEquipo]);
                $stmt->closeCursor();
            }
            $con->commit();

            return responseHTTP::status201(
                'Kit registrado exitosamente. ID: ' . $idKit,
                self::advertencias($idKit, $d['equipos'])
            );
        } catch (\PDOException $e) {
            if ($con->inTransaction()) {
                $con->rollBack();
            }
            return self::errorBD($e, 'post');
        }
    }

    // PUT: datos del kit (los equipos se manejan con kit/{id}/equipo)
    final public static function put(int $id, array $d)
    {
        try {
            $kit = self::obtener($id);
            if (!$kit) {
                return responseHTTP::status400('No existe un kit con ese ID.');
            }
            if (self::codigoDuplicado($d['codigo'], $id)) {
                return responseHTTP::status400('Ese código ya pertenece a otro kit.');
            }
            // Un kit activo necesita al menos 2 equipos
            if ($d['activo'] === 1 && (int) $kit['total_equipos'] < 2) {
                return responseHTTP::status400('No se puede activar un kit con menos de 2 equipos. Agregue equipos primero.');
            }
            // No desactivar un kit con reservas Confirmadas / En curso
            if ($d['activo'] === 0 && (int) $kit['activo'] === 1) {
                $n = self::reservasActivas($id);
                if ($n > 0) {
                    return responseHTTP::status400("No se puede desactivar: el kit tiene $n reserva(s) Confirmada(s) o En curso.");
                }
            }

            $stmt = self::getConnection()->prepare('CALL sp_kit_actualizar(:id, :c, :n, :t, :a)');
            $stmt->execute([':id' => $id, ':c' => $d['codigo'], ':n' => $d['nombre'],
                            ':t' => $d['tarifa_dia'], ':a' => $d['activo']]);
            $stmt->closeCursor();
            return responseHTTP::status200('Kit actualizado exitosamente.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'put');
        }
    }

    // DELETE = baja lógica (activo = 0)
    final public static function delete(int $id)
    {
        try {
            $kit = self::obtener($id);
            if (!$kit) {
                return responseHTTP::status400('No existe un kit con ese ID.');
            }
            if ((int) $kit['activo'] === 0) {
                return responseHTTP::status400('El kit ya está inactivo.');
            }
            $n = self::reservasActivas($id);
            if ($n > 0) {
                return responseHTTP::status400("No se puede dar de baja: el kit tiene $n reserva(s) Confirmada(s) o En curso.");
            }
            $stmt = self::getConnection()->prepare('CALL sp_kit_baja(:id)');
            $stmt->execute([':id' => $id]);
            $stmt->closeCursor();
            return responseHTTP::status200('Kit dado de baja exitosamente.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'delete');
        }
    }

    /* ---------- Equipos dentro del kit ---------- */
    final public static function agregarEquipo(int $idKit, int $idEquipo)
    {
        try {
            if (!self::obtener($idKit)) {
                return responseHTTP::status400('No existe un kit con ese ID.');
            }
            if ($msg = self::errorEquipo($idEquipo)) {
                return responseHTTP::status400($msg);
            }
            if (self::estaEnKit($idKit, $idEquipo)) {
                return responseHTTP::status400('Ese equipo ya está en el kit.');
            }
            $stmt = self::getConnection()->prepare('CALL sp_kit_agregar_equipo(:k, :e)');
            $stmt->execute([':k' => $idKit, ':e' => $idEquipo]);
            $stmt->closeCursor();
            return responseHTTP::status201(
                'Equipo agregado al kit.',
                self::advertencias($idKit, [$idEquipo])
            );
        } catch (\PDOException $e) {
            return self::errorBD($e, 'agregarEquipo');
        }
    }

    final public static function quitarEquipo(int $idKit, int $idEquipo)
    {
        try {
            $kit = self::obtener($idKit);
            if (!$kit) {
                return responseHTTP::status400('No existe un kit con ese ID.');
            }
            if (!self::estaEnKit($idKit, $idEquipo)) {
                return responseHTTP::status400('Ese equipo no está en el kit.');
            }
            if ((int) $kit['activo'] === 1 && (int) $kit['total_equipos'] <= 2) {
                return responseHTTP::status400('No se puede quitar el equipo: un kit activo requiere al menos 2 equipos. Desactive el kit primero.');
            }
            $stmt = self::getConnection()->prepare('CALL sp_kit_quitar_equipo(:k, :e)');
            $stmt->execute([':k' => $idKit, ':e' => $idEquipo]);
            $stmt->closeCursor();
            return responseHTTP::status200('Equipo quitado del kit.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'quitarEquipo');
        }
    }
}