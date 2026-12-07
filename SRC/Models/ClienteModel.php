<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class ClienteModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function consultar(string $sql, array $p = []): array
    {
        $stmt = self::getConnection()->prepare($sql);
        $stmt->execute($p);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    private static function obtener(int $id): ?array
    {
        return self::consultar('CALL sp_cliente_obtener_por_id(:id)', [':id' => $id])[0] ?? null;
    }

    // A1: devuelve el mensaje de aviso o null si no hay duplicado
    private static function errorDuplicado(array $d, ?int $excluir): ?string
    {
        $fila = self::consultar('CALL sp_cliente_duplicado(:i, :c, :t, :x)', [
            ':i' => $d['identificacion'], ':c' => $d['correo'],
            ':t' => $d['telefono'], ':x' => $excluir,
        ])[0] ?? null;

        if (!$fila) {
            return null;
        }
        $dato = $d['identificacion'] !== null ? 'esa identificación' : 'ese correo o teléfono';
        return "Cliente duplicado: {$fila['nombre']} (ID {$fila['id_cliente']}) ya tiene $dato.";
    }

    // A2: alerta de saldo pendiente
    private static function conAlerta(array $c): array
    {
        $c['alerta'] = (float) $c['saldo'] > 0
            ? 'El cliente tiene un saldo pendiente de L ' . number_format((float) $c['saldo'], 2) . '.'
            : null;
        return $c;
    }

    private static function parametros(array $d): array
    {
        return [
            ':nombre' => $d['nombre'],
            ':tipo'   => $d['tipo'],
            ':ident'  => $d['identificacion'],
            ':tel'    => $d['telefono'],
            ':correo' => $d['correo'],
            ':dir'    => $d['direccion'],
            ':calif'  => $d['calificacion'],
        ];
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("ClienteModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            $res = self::consultar('CALL sp_cliente_listar()');
            return responseHTTP::status200('Consulta exitosa.', array_map(fn($c) => self::conAlerta($c), $res));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function buscar(string $texto)
    {
        try {
            $res = self::consultar('CALL sp_cliente_buscar(:t)', [':t' => $texto]);
            return responseHTTP::status200(
                $res ? 'Consulta exitosa.' : 'No se encontraron clientes.',
                array_map(fn($c) => self::conAlerta($c), $res)
            );
        } catch (\PDOException $e) {
            return self::errorBD($e, 'buscar');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $c = self::obtener($id);
            if (!$c) {
                return responseHTTP::status400('No existe un cliente con ese ID.');
            }
            $c = self::conAlerta($c);
            $c['historial'] = self::consultar('CALL sp_cliente_historial(:id)', [':id' => $id]);
            return responseHTTP::status200('Consulta exitosa.', $c);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    /* ---------- Escritura ---------- */
    final public static function post(array $d)
    {
        try {
            if ($msg = self::errorDuplicado($d, null)) {
                return responseHTTP::status400($msg);
            }
            $d['calificacion'] = $d['calificacion'] ?? 5;
            $res = self::consultar(
                'CALL sp_cliente_registrar(:nombre, :tipo, :ident, :tel, :correo, :dir, :calif)',
                self::parametros($d)
            );
            return responseHTTP::status201('Cliente registrado exitosamente. ID: ' . $res[0]['id_cliente']);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'post');
        }
    }

    final public static function put(int $id, array $d)
    {
        try {
            $actual = self::obtener($id);
            if (!$actual) {
                return responseHTTP::status400('No existe un cliente con ese ID.');
            }
            if ($msg = self::errorDuplicado($d, $id)) {
                return responseHTTP::status400($msg);
            }
            // Si no envían calificación, se conserva la actual
            $d['calificacion'] = $d['calificacion'] ?? (int) $actual['calificacion'];

            $stmt = self::getConnection()->prepare(
                'CALL sp_cliente_actualizar(:id, :nombre, :tipo, :ident, :tel, :correo, :dir, :calif)'
            );
            $stmt->execute([':id' => $id] + self::parametros($d));
            $stmt->closeCursor();
            return responseHTTP::status200('Cliente actualizado exitosamente.');
        } catch (\PDOException $e) {
            return self::errorBD($e, 'put');
        }
    }
}