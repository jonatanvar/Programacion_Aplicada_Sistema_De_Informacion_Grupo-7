<?php

namespace App\Models;

use App\Config\responseHTTP;
use App\Config\Security;
use App\DB\connectionDB;
use App\DB\sql;

class UserModel extends connectionDB
{
    private static $nombre;
    private static $correo;
    private static $rol;
    private static $clave;

    // Hash ficticio para evitar diferencias de tiempo
    // cuando se intenta acceder con un correo inexistente.
    private static $hashFicticio = null;

    private const INTENTOS_MAXIMOS = 5;
    private const MINUTOS_BLOQUEO = 15;

    public function __construct(array $data)
    {
        self::$nombre = isset($data['nombre']) && is_string($data['nombre'])
            ? trim($data['nombre'])
            : null;

        self::$correo = isset($data['correo']) && is_string($data['correo'])
            ? strtolower(trim($data['correo']))
            : null;

        self::$rol = (int) ($data['rol'] ?? 0);
        self::$clave = $data['clave'] ?? null;
    }

    private static function existeUsuario(int $id): bool
    {
        $con = self::getConnection();
        $stmt = $con->prepare('CALL sp_usuario_obtener_por_id(:id)');
        $stmt->execute([':id' => $id]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();

        return (bool) $fila;
    }

    // RF-36: registra acciones en la bitácora.
    private static function bitacora(string $accion, string $detalle): void
    {
        try {
            $idActor = (int) (Security::getDataJwt()['id_usuario'] ?? 0);

            $stmt = self::getConnection()->prepare(
                'CALL sp_bitacora_registrar(:u, :a, :m, :d)'
            );

            $stmt->execute([
                ':u' => $idActor > 0 ? $idActor : null,
                ':a' => $accion,
                ':m' => 'Usuarios y roles',
                ':d' => $detalle,
            ]);

            $stmt->closeCursor();
        } catch (\PDOException $e) {
            error_log('UserModel::bitacora -> ' . $e->getMessage());
        }
    }

    // Genera una contraseña ficticia para realizar password_verify()
    // cuando el correo no existe.
    private static function obtenerHashFicticio(): string
    {
        if (self::$hashFicticio === null) {
            self::$hashFicticio = password_hash(
                bin2hex(random_bytes(32)),
                PASSWORD_DEFAULT
            );
        }

        return self::$hashFicticio;
    }

    // Respuesta uniforme para cualquier fallo de autenticación.
    private static function accesoDenegado()
    {
        return responseHTTP::status401(
            'Usuario o contraseña incorrectos.'
        );
    }

    // Consulta el último bloqueo registrado para el usuario.
    private static function obtenerBloqueo(int $idUsuario): ?array
    {
        $con = self::getConnection();

        $stmt = $con->prepare(
            "SELECT
                fecha_hora,
                (
                    DATE_ADD(fecha_hora, INTERVAL 15 MINUTE) > NOW()
                ) AS vigente
             FROM bitacora
             WHERE id_usuario = :id
               AND accion = 'Bloqueo temporal de acceso'
               AND modulo = 'Autenticacion'
             ORDER BY id_bitacora DESC
             LIMIT 1"
        );

        $stmt->execute([':id' => $idUsuario]);

        $bloqueo = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();

        return $bloqueo ?: null;
    }

    // Registra directamente el bloqueo en bitácora.
    private static function registrarBloqueo(int $idUsuario): void
    {
        $con = self::getConnection();

        $stmt = $con->prepare(
            "INSERT INTO bitacora
                (id_usuario, accion, modulo, detalle)
             VALUES
                (:id, 'Bloqueo temporal de acceso',
                 'Autenticacion',
                 'Bloqueo de 15 minutos por alcanzar cinco intentos fallidos')"
        );

        $stmt->execute([':id' => $idUsuario]);
        $stmt->closeCursor();
    }

    final public static function post()
    {
        if (
            !is_string(self::$nombre) ||
            !is_string(self::$correo) ||
            !is_string(self::$clave)
        ) {
            return responseHTTP::status400(
                'Los campos nombre, correo y clave deben ser cadenas de texto.'
            );
        }

        if (
            mb_strlen(self::$nombre, 'UTF-8') > 100 ||
            mb_strlen(self::$correo, 'UTF-8') > 100
        ) {
            return responseHTTP::status400(
                'El nombre y el correo no pueden superar los 100 caracteres.'
            );
        }

        if (
            sql::verificarRegistro(
                'CALL sp_usuario_consultar_correo(:correo)',
                ':correo',
                self::$correo
            )
        ) {
            return responseHTTP::status400(
                'El correo ya está registrado en la BD.'
            );
        }

        try {
            $con = self::getConnection();

            $stmt = $con->prepare(
                'CALL sp_usuario_registrar(:rol, :nombre, :correo, :hash)'
            );

            $stmt->execute([
                ':rol'    => self::$rol,
                ':nombre' => self::$nombre,
                ':correo' => self::$correo,
                ':hash'   => Security::createPassword(self::$clave),
            ]);

            $stmt->closeCursor();

            self::bitacora(
                'Crear usuario',
                'Correo ' . self::$correo . ', rol ' . self::$rol
            );

            return responseHTTP::status201(
                'Usuario registrado exitosamente.'
            );
        } catch (\PDOException $e) {
            error_log('UserModel::post -> ' . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }

    // DEF-10: autenticación con bloqueo temporal y respuesta uniforme.
    final public static function login(string $correo, string $clave)
    {
        $con = null;

        try {
            $correo = strtolower(trim($correo));

            $con = self::getConnection();
            $con->beginTransaction();

            // Bloquea la fila del usuario para serializar
            // los intentos de inicio de sesión concurrentes.
            $stmt = $con->prepare(
                "SELECT
                    u.id_usuario,
                    u.id_rol,
                    r.nombre AS rol,
                    u.nombre,
                    u.correo,
                    u.contrasena_hash,
                    u.activo,
                    u.intentos_fallidos
                 FROM usuario u
                 JOIN rol r ON r.id_rol = u.id_rol
                 WHERE u.correo = :correo
                 LIMIT 1
                 FOR UPDATE"
            );

            $stmt->execute([':correo' => $correo]);

            $usuario = $stmt->fetch(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();

            // Correo inexistente: realizar una verificación ficticia.
            if (!$usuario) {
                password_verify($clave, self::obtenerHashFicticio());

                $con->rollBack();

                return self::accesoDenegado();
            }

            $idUsuario = (int) $usuario['id_usuario'];

            // Se verifica la contraseña incluso si la cuenta está bloqueada,
            // para reducir diferencias de tiempo de respuesta.
            $claveCorrecta = Security::validatePassword(
                $clave,
                $usuario['contrasena_hash']
            );

            // Las cuentas inactivas tampoco pueden autenticarse.
            if ((int) $usuario['activo'] !== 1) {
                $con->rollBack();

                return self::accesoDenegado();
            }

            // Consultar el último bloqueo registrado.
            $bloqueo = self::obtenerBloqueo($idUsuario);

            if ($bloqueo && (int) $bloqueo['vigente'] === 1) {
                // No se extiende el bloqueo por nuevos intentos.
                $con->rollBack();

                return self::accesoDenegado();
            }

            // Si el bloqueo expiró, reiniciar el contador.
            // También recupera cuentas antiguas que quedaron
            // con cinco intentos antes de implementar DEF-10.
            if (
                (int) $usuario['intentos_fallidos'] >= self::INTENTOS_MAXIMOS
            ) {
                $reset = $con->prepare(
                    'UPDATE usuario
                     SET intentos_fallidos = 0
                     WHERE id_usuario = :id'
                );

                $reset->execute([':id' => $idUsuario]);
                $reset->closeCursor();

                $usuario['intentos_fallidos'] = 0;
            }

            // Contraseña correcta.
            if ($claveCorrecta) {
                $stmt = $con->prepare(
                    'CALL sp_usuario_registrar_acceso(:id)'
                );

                $stmt->execute([':id' => $idUsuario]);
                $stmt->closeCursor();

                $con->commit();

                $token = Security::createTokenJwt(
                    Security::secretKey(),
                    [
                        'id_usuario' => $idUsuario,
                        'id_rol' => (int) $usuario['id_rol'],
                    ]
                );

                return responseHTTP::status200(
                    'Inicio de sesión exitoso.',
                    [
                        'nombre' => $usuario['nombre'],
                        'id_rol' => (int) $usuario['id_rol'],
                        'token' => $token,
                    ]
                );
            }

            // Contraseña incorrecta: incrementar el contador
            // mediante el procedimiento almacenado existente.
            $stmt = $con->prepare(
                'CALL sp_usuario_intento_fallido(:id)'
            );

            $stmt->execute([':id' => $idUsuario]);
            $stmt->closeCursor();

            // Consultar el contador actualizado.
            $stmt = $con->prepare(
                'SELECT intentos_fallidos
                 FROM usuario
                 WHERE id_usuario = :id'
            );

            $stmt->execute([':id' => $idUsuario]);

            $intentos = (int) $stmt->fetchColumn();
            $stmt->closeCursor();

            // Al quinto fallo, registrar el bloqueo de 15 minutos.
            if ($intentos >= self::INTENTOS_MAXIMOS) {
                self::registrarBloqueo($idUsuario);
            }

            $con->commit();

            return self::accesoDenegado();

        } catch (\Throwable $e) {
            if ($con instanceof \PDO && $con->inTransaction()) {
                $con->rollBack();
            }

            error_log('UserModel::login -> ' . $e->getMessage());

            die(json_encode(responseHTTP::status500()));
        }
    }

    final public static function getAll()
    {
        try {
            $con = self::getConnection();
            $stmt = $con->prepare('CALL sp_usuario_listar()');
            $stmt->execute();

            $res = $stmt->fetchAll(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();

            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            error_log('UserModel::getAll -> ' . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }

    final public static function getUser(int $id)
    {
        try {
            $con = self::getConnection();
            $stmt = $con->prepare(
                'CALL sp_usuario_obtener_por_id(:id)'
            );

            $stmt->execute([':id' => $id]);

            $res = $stmt->fetch(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();

            if (!$res) {
                return responseHTTP::status400(
                    'No existe un usuario con ese ID.'
                );
            }

            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            error_log('UserModel::getUser -> ' . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }

    // PATCH: actualizar solo la contraseña.
    final public static function patchPassword(int $id, string $clave)
    {
        try {
            if (!self::existeUsuario($id)) {
                return responseHTTP::status400(
                    'No existe un usuario con ese ID.'
                );
            }

            $con = self::getConnection();

            $stmt = $con->prepare(
                'CALL sp_usuario_actualizar_clave(:id, :hash)'
            );

            $stmt->execute([
                ':id' => $id,
                ':hash' => Security::createPassword($clave),
            ]);

            $stmt->closeCursor();

            self::bitacora('Cambiar clave', 'Usuario ' . $id);

            return responseHTTP::status200(
                'Contraseña actualizada exitosamente.',
                []
            );
        } catch (\PDOException $e) {
            error_log('UserModel::patchPassword -> ' . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }

    // PUT: actualización total.
    final public static function putUser(int $id, array $d)
    {
        if (
            !isset($d['nombre']) ||
            !is_string($d['nombre']) ||
            !isset($d['correo']) ||
            !is_string($d['correo'])
        ) {
            return responseHTTP::status400(
                'Los campos nombre y correo deben ser cadenas de texto.'
            );
        }

        $nombre = trim($d['nombre']);
        $correo = strtolower(trim($d['correo']));

        if (
            mb_strlen($nombre, 'UTF-8') > 100 ||
            mb_strlen($correo, 'UTF-8') > 100
        ) {
            return responseHTTP::status400(
                'El nombre y el correo no pueden superar los 100 caracteres.'
            );
        }

        try {
            if (!self::existeUsuario($id)) {
                return responseHTTP::status400(
                    'No existe un usuario con ese ID.'
                );
            }

            $con = self::getConnection();

            $stmt = $con->prepare(
                'CALL sp_usuario_actualizar(:id, :rol, :nombre, :correo, :activo)'
            );

            $stmt->execute([
                ':id' => $id,
                ':rol' => (int) $d['rol'],
                ':nombre' => $nombre,
                ':correo' => $correo,
                ':activo' => (int) $d['activo'],
            ]);

            $stmt->closeCursor();

            self::bitacora(
                'Editar usuario',
                'Usuario ' . $id .
                ', rol ' . (int) $d['rol'] .
                ', activo ' . (int) $d['activo']
            );

            return responseHTTP::status200(
                'Usuario actualizado exitosamente.',
                []
            );
        } catch (\PDOException $e) {
            if (($e->errorInfo[1] ?? 0) === 1062) {
                return responseHTTP::status400(
                    'Ese correo ya está registrado por otro usuario.'
                );
            }

            error_log('UserModel::putUser -> ' . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }

    // DELETE: baja lógica.
    final public static function deleteUser(int $id)
    {
        try {
            if (!self::existeUsuario($id)) {
                return responseHTTP::status400(
                    'No existe un usuario con ese ID.'
                );
            }

            $con = self::getConnection();

            $stmt = $con->prepare(
                'CALL sp_usuario_desactivar(:id)'
            );

            $stmt->execute([':id' => $id]);
            $stmt->closeCursor();

            self::bitacora('Desactivar usuario', 'Usuario ' . $id);

            return responseHTTP::status200(
                'Usuario desactivado exitosamente.',
                []
            );
        } catch (\PDOException $e) {
            error_log('UserModel::deleteUser -> ' . $e->getMessage());
            die(json_encode(responseHTTP::status500()));
        }
    }
}
