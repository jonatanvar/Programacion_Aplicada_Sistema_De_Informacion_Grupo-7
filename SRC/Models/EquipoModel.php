<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class EquipoModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function obtener(int $id): ?array
    {
        $stmt = self::getConnection()->prepare('CALL sp_equipo_obtener_por_id(:id)');
        $stmt->execute([':id' => $id]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $fila ?: null;
    }

    private static function duplicado(string $codigo, string $serie, ?int $excluir): ?string
    {
        $stmt = self::getConnection()->prepare('CALL sp_equipo_duplicado(:c, :s, :x)');
        $stmt->execute([':c' => $codigo, ':s' => $serie, ':x' => $excluir]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        if (!$fila) {
            return null;
        }
        return strcasecmp($fila['codigo'], $codigo) === 0 ? 'codigo' : 'numero_serie';
    }

    private static function nombreEstado(int $id): ?string
    {
        $stmt = self::getConnection()->prepare('CALL sp_equipo_estado_nombre(:id)');
        $stmt->execute([':id' => $id]);
        $n = $stmt->fetchColumn();
        $stmt->closeCursor();
        return $n === false ? null : (string) $n;
    }

    // A2 y RN-03: reservas Confirmadas o En curso
    private static function reservasActivas(int $id): int
    {
        $stmt = self::getConnection()->prepare('CALL sp_equipo_reservas_activas(:id)');
        $stmt->execute([':id' => $id]);
        $n = (int) $stmt->fetchColumn();
        $stmt->closeCursor();
        return $n;
    }

    // RN-07: mantenimientos "En proceso"
    private static function mantenimientosEnProceso(int $id): int
    {
        $stmt = self::getConnection()->prepare('CALL sp_equipo_mantenimiento_activo(:id)');
        $stmt->execute([':id' => $id]);
        $n = (int) $stmt->fetchColumn();
        $stmt->closeCursor();
        return $n;
    }

    private static function kits(int $id): array
    {
        $stmt = self::getConnection()->prepare('CALL sp_equipo_kits(:id)');
        $stmt->execute([':id' => $id]);
        $kits = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $kits;
    }

    private static function advertenciaKits(int $id): array
    {
        $kits = self::kits($id);
        if (!$kits) {
            return [];
        }
        return ['advertencia' => 'El equipo pertenece al/los kit(s): '
            . implode(', ', array_column($kits, 'nombre')) . '. Revise esos kits.'];
    }

    private static function parametros(array $d): array
    {
        return [
            ':codigo' => $d['codigo'],
            ':serie'  => $d['numero_serie'],
            ':nombre' => $d['nombre'],
            ':cat'    => $d['id_categoria'],
            ':estado' => $d['id_estado_equipo'],
            ':costo'  => $d['costo_adquisicion'],
            ':tarifa' => $d['tarifa_dia'],
            ':fecha'  => $d['fecha_adquisicion'],
        ];
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        $codigo = (int) ($e->errorInfo[1] ?? 0);
        if ($codigo === 1452) {
            return responseHTTP::status400('La categoría o el estado indicado no existe.');
        }
        if ($codigo === 1062) {
            return responseHTTP::status400('Ya existe un equipo con ese código.');
        }
        error_log("EquipoModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- C R U D ---------- */
    final public static function getAll()
    {
        try {
            $stmt = self::getConnection()->prepare('CALL sp_equipo_listar()');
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
            $fila = self::obtener($id);
            if (!$fila) {
                return responseHTTP::status400('No existe un equipo con ese ID.');
            }
            $fila['kits'] = self::kits($id);
            return responseHTTP::status200('Consulta exitosa.', $fila);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    final public static function post(array $d)
    {
        try {
            $campo = self::duplicado($d['codigo'], $d['numero_serie'], null);
            if ($campo === 'codigo') {
                return responseHTTP::status400('Ya existe un equipo con ese código.');
            }
            if ($campo === 'numero_serie') {
                return responseHTTP::status400('Ya existe un equipo con ese número de serie.');
            }
            if (self::nombreEstado($d['id_estado_equipo']) === null) {
                return responseHTTP::status400('El estado indicado no existe.');
            }

            $stmt = self::getConnection()->prepare(
                'CALL sp_equipo_registrar(:codigo, :serie, :nombre, :cat, :estado, :costo, :tarifa, :fecha)'
            );
            $stmt->execute(self::parametros($d));
            $id = $stmt->fetchColumn();
            $stmt->closeCursor();
            return responseHTTP::status201('Equipo registrado exitosamente. ID: ' . $id);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'post');
        }
    }

    final public static function put(int $id, array $d)
    {
        try {
            $actual = self::obtener($id);
            if (!$actual) {
                return responseHTTP::status400('No existe un equipo con ese ID.');
            }

            $campo = self::duplicado($d['codigo'], $d['numero_serie'], $id);
            if ($campo === 'codigo') {
                return responseHTTP::status400('Ese código ya pertenece a otro equipo.');
            }
            if ($campo === 'numero_serie') {
                return responseHTTP::status400('Ese número de serie ya pertenece a otro equipo.');
            }

            $estadoNuevo = self::nombreEstado($d['id_estado_equipo']);
            if ($estadoNuevo === null) {
                return responseHTTP::status400('El estado indicado no existe.');
            }

            // RN-07: un equipo en Mantenimiento no vuelve a estar disponible
            // hasta terminar su mantenimiento
            if ($actual['estado'] === 'Mantenimiento'
                && in_array($estadoNuevo, ['Disponible', 'Alquilado'], true)
                && self::mantenimientosEnProceso($id) > 0) {
                return responseHTTP::status400('No se puede cambiar el estado: el equipo tiene un mantenimiento en proceso. Debe finalizarse primero.');
            }

            // A2: no dar de baja con reservas Confirmadas / En curso
            $aBaja = ($estadoNuevo === 'Baja' && $actual['estado'] !== 'Baja');
            if ($aBaja) {
                $n = self::reservasActivas($id);
                if ($n > 0) {
                    return responseHTTP::status400("No se puede dar de baja: el equipo tiene $n reserva(s) Confirmada(s) o En curso.");
                }
            }

            $stmt = self::getConnection()->prepare(
                'CALL sp_equipo_actualizar(:id, :codigo, :serie, :nombre, :cat, :estado, :costo, :tarifa, :fecha)'
            );
            $stmt->execute([':id' => $id] + self::parametros($d));
            $stmt->closeCursor();

            return responseHTTP::status200(
                'Equipo actualizado exitosamente.',
                $aBaja ? self::advertenciaKits($id) : []
            );
        } catch (\PDOException $e) {
            return self::errorBD($e, 'put');
        }
    }

    // DELETE = baja lógica (estado "Baja")
    final public static function delete(int $id)
    {
        try {
            $actual = self::obtener($id);
            if (!$actual) {
                return responseHTTP::status400('No existe un equipo con ese ID.');
            }
            if ($actual['estado'] === 'Baja') {
                return responseHTTP::status400('El equipo ya está dado de baja.');
            }

            $n = self::reservasActivas($id);
            if ($n > 0) {
                return responseHTTP::status400("No se puede dar de baja: el equipo tiene $n reserva(s) Confirmada(s) o En curso.");
            }

            $stmt = self::getConnection()->prepare('CALL sp_equipo_baja(:id)');
            $stmt->execute([':id' => $id]);
            $stmt->closeCursor();

            return responseHTTP::status200('Equipo dado de baja exitosamente.', self::advertenciaKits($id));
        } catch (\PDOException $e) {
            return self::errorBD($e, 'delete');
        }
    }

    /* ---------- CU-23: identificar por código ---------- */
    final public static function getPorCodigo(string $codigo)
    {
        try {
            $stmt = self::getConnection()->prepare('CALL sp_equipo_obtener_por_codigo(:c)');
            $stmt->execute([':c' => $codigo]);
            $equipo = $stmt->fetch(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();

            // A1: código inexistente
            if (!$equipo) {
                return responseHTTP::status400('No existe un equipo con ese código.');
            }

            // A2 (baja) y RN-01 (mantenimiento no puede salir)
            $equipo['alerta'] = match ($equipo['estado']) {
                'Baja'          => 'ALERTA: el equipo está dado de baja.',
                'Mantenimiento' => 'ALERTA: el equipo está en mantenimiento y no puede reservarse ni salir.',
                default         => null,
            };
            return responseHTTP::status200('Equipo identificado.', $equipo);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getPorCodigo');
        }
    }

    /* ---------- Disponibilidad ---------- */
    final public static function disponibles(string $ini, string $fin)
    {
        try {
            $stmt = self::getConnection()->prepare('CALL sp_equipos_disponibles(:ini, :fin, NULL)');
            $stmt->execute([':ini' => $ini, ':fin' => $fin]);
            $res = $stmt->fetchAll(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();
            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'disponibles');
        }
    }

    final public static function verificar(string $tipo, int $id, string $ini, string $fin)
    {
        try {
            // El procedimiento devuelve "cero filas = disponible", así que aquí
            // validamos antes que el equipo/kit exista, esté activo y no esté vacío
            if ($tipo === 'equipo') {
                if (!self::obtener($id)) {
                    return responseHTTP::status400('No existe un equipo con ese ID.');
                }
            } else {
                $st = self::getConnection()->prepare('CALL sp_kit_obtener_por_id(:id)');
                $st->execute([':id' => $id]);
                $kit = $st->fetch(\PDO::FETCH_ASSOC);
                $st->closeCursor();
                if (!$kit) {
                    return responseHTTP::status400('No existe un kit con ese ID.');
                }
                if ((int) $kit['activo'] !== 1) {
                    return responseHTTP::status400('El kit está inactivo.');
                }
                if ((int) $kit['total_equipos'] === 0) {
                    return responseHTTP::status400('El kit no tiene equipos.');
                }
            }

            $stmt = self::getConnection()->prepare('CALL sp_verificar_disponibilidad(:tipo, :id, :ini, :fin, NULL)');
            $stmt->execute([':tipo' => $tipo, ':id' => $id, ':ini' => $ini, ':fin' => $fin]);
            $conflictos = $stmt->fetchAll(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();
            return responseHTTP::status200(
                $conflictos ? 'No disponible en ese rango.' : 'Disponible.',
                ['disponible' => count($conflictos) === 0, 'conflictos' => $conflictos]
            );
        } catch (\PDOException $e) {
            return self::errorBD($e, 'verificar');
        }
    }
}