<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class TecnicoModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function filas(string $sql, array $p = []): array
    {
        $stmt = self::getConnection()->prepare($sql);
        $stmt->execute($p);
        $res = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $res;
    }

    private static function obtener(int $id): ?array
    {
        return self::filas('CALL sp_tecnico_obtener_por_id(:id)', [':id' => $id])[0] ?? null;
    }

    // Devuelve un mensaje de error o null si especialidad y cuenta son válidas
    private static function validarRelaciones(array $d, ?int $excluir): ?string
    {
        $esp = self::filas('CALL sp_tecnico_especialidad_existe(:id)', [':id' => $d['id_especialidad']]);
        if ((int) $esp[0]['total'] === 0) {
            return 'La especialidad indicada no existe.';
        }
        if ($d['id_usuario'] === null) {
            return null;
        }
        $u = self::filas('CALL sp_tecnico_usuario_validar(:u, :x)',
            [':u' => $d['id_usuario'], ':x' => $excluir])[0] ?? null;
        if (!$u) {
            return 'La cuenta de usuario indicada no existe.';
        }
        if ($u['rol'] !== 'Tecnico' || (int) $u['activo'] !== 1) {
            return 'La cuenta debe estar activa y tener el rol Técnico.';
        }
        if ((int) $u['enlazado'] > 0) {
            return 'Esa cuenta ya está enlazada a otro técnico.';
        }
        return null;
    }

    // A1: no se desactiva un técnico con asignaciones futuras
    private static function bloqueoA1(int $id): ?string
    {
        $r = self::filas('CALL sp_tecnico_asignaciones_futuras(:id)', [':id' => $id]);
        $n = (int) $r[0]['total'];
        return $n > 0
            ? "No se puede desactivar: el técnico tiene $n asignación(es) futura(s). Primero debe reasignarlas."
            : null;
    }

    private static function parametros(array $d): array
    {
        return [
            ':usuario'      => $d['id_usuario'],
            ':especialidad' => $d['id_especialidad'],
            ':nombre'       => $d['nombre'],
            ':telefono'     => $d['telefono'],
            ':tarifa'       => $d['tarifa_dia'],
        ];
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        $codigo = (int) ($e->errorInfo[1] ?? 0);
        if ($codigo === 1452) {
            return responseHTTP::status400('Un dato relacionado no existe.');
        }
        if ($codigo === 1062) {
            return responseHTTP::status400('Esa cuenta ya está enlazada a otro técnico.');
        }
        error_log("TecnicoModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    // $idUsuario con valor = el rol Técnico solo ve lo propio
    final public static function getAll(?int $idUsuario)
    {
        try {
            $res = self::filas('CALL sp_tecnico_listar(:u)', [':u' => $idUsuario]);
            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id, ?int $idUsuario)
    {
        try {
            $fila = self::obtener($id);
            if ($idUsuario !== null && (!$fila || (int) $fila['id_usuario'] !== $idUsuario)) {
                return responseHTTP::status403('Solo puede consultar su propio registro.');
            }
            if (!$fila) {
                return responseHTTP::status400('No existe un técnico con ese ID.');
            }
            return responseHTTP::status200('Consulta exitosa.', $fila);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    final public static function especialidades()
    {
        try {
            return responseHTTP::status200('Consulta exitosa.', self::filas('CALL sp_tecnico_especialidades()'));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'especialidades');
        }
    }

    /* ---------- Escritura ---------- */
    final public static function post(array $d)
    {
        try {
            if ($error = self::validarRelaciones($d, null)) {
                return responseHTTP::status400($error);
            }
            $r = self::filas(
                'CALL sp_tecnico_registrar(:usuario, :especialidad, :nombre, :telefono, :tarifa)',
                self::parametros($d)
            );
            return responseHTTP::status201('Técnico registrado exitosamente. ID: ' . $r[0]['id_tecnico']);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'post');
        }
    }

    final public static function put(int $id, array $d)
    {
        try {
            $actual = self::obtener($id);
            if (!$actual) {
                return responseHTTP::status400('No existe un técnico con ese ID.');
            }
            if ($error = self::validarRelaciones($d, $id)) {
                return responseHTTP::status400($error);
            }
            if ((int) $actual['activo'] === 1 && $d['activo'] === 0 && ($error = self::bloqueoA1($id))) {
                return responseHTTP::status400($error);
            }
            self::filas(
                'CALL sp_tecnico_actualizar(:id, :usuario, :especialidad, :nombre, :telefono, :tarifa, :activo)',
                [':id' => $id, ':activo' => $d['activo']] + self::parametros($d)
            );
            return responseHTTP::status200('Técnico actualizado exitosamente.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'put');
        }
    }

    // DELETE = baja lógica (activo = 0)
    final public static function delete(int $id)
    {
        try {
            $actual = self::obtener($id);
            if (!$actual) {
                return responseHTTP::status400('No existe un técnico con ese ID.');
            }
            if ((int) $actual['activo'] === 0) {
                return responseHTTP::status400('El técnico ya está inactivo.');
            }
            if ($error = self::bloqueoA1($id)) {
                return responseHTTP::status400($error);
            }
            self::filas('CALL sp_tecnico_baja(:id)', [':id' => $id]);
            return responseHTTP::status200('Técnico desactivado exitosamente.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'delete');
        }
    }
}
