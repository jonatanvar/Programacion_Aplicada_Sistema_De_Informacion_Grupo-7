<?php
namespace App\Models;

use App\Config\Reglas;
use App\Config\responseHTTP;
use App\Config\Temporada;
use App\DB\connectionDB;

class CotizacionModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */

    // RN-11: marca como Vencidas las cotizaciones cuya vigencia ya pasó
    private static function vencer(): void
    {
        $stmt = self::getConnection()->prepare('CALL sp_cotizacion_vencer()');
        $stmt->execute();
        $stmt->closeCursor();
    }

    private static function cabecera(int $id): ?array
    {
        $stmt = self::getConnection()->prepare('CALL sp_cotizacion_obtener(:id)');
        $stmt->execute([':id' => $id]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $fila ?: null;
    }

    private static function cliente(int $id): ?array
    {
        $stmt = self::getConnection()->prepare('CALL sp_cotizacion_cliente(:id)');
        $stmt->execute([':id' => $id]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $fila ?: null;
    }

    private static function item(string $tipo, int $id): ?array
    {
        $stmt = self::getConnection()->prepare('CALL sp_cotizacion_item(:tipo, :id)');
        $stmt->execute([':tipo' => $tipo, ':id' => $id]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $fila ?: null;
    }

    // Reutiliza sp_verificar_disponibilidad (CU-05). Sin filas = disponible
    private static function conflictos(string $tipo, int $id, string $ini, string $fin): array
    {
        $stmt = self::getConnection()->prepare('CALL sp_verificar_disponibilidad(:tipo, :id, :ini, :fin, NULL)');
        $stmt->execute([':tipo' => $tipo, ':id' => $id, ':ini' => $ini, ':fin' => $fin]);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    // Usa la MISMA conexión de la transacción (si no, el bloqueo no se comparte)
    private static function estadoBloqueado(\PDO $pdo, int $id): ?string
    {
        $stmt = $pdo->prepare('CALL sp_cotizacion_estado(:id)');
        $stmt->execute([':id' => $id]);
        $e = $stmt->fetchColumn();
        $stmt->closeCursor();
        return $e === false ? null : (string) $e;
    }

    // RN-10: 5 % desde 5 equipos o kits, 10 % desde 10, y 10 % extra en temporada baja
    private static function descuentoAutomatico(int $items, bool $temporadaBaja): float
    {
        $pct = Reglas::descuentoPorCantidad($items) * 100;
        return $pct + ($temporadaBaja ? Reglas::DESC_TEMP_BAJA * 100 : 0.0);
    }

    // Valida existencia y disponibilidad de cada línea y define el descuento.
    // Devuelve ['respuesta' => ...] si hay que cortar, o los datos listos para guardar.
    private static function preparar(array $d, int $rol): array
    {
        $ini  = $d['fecha_inicio'];
        $fin  = $d['fecha_fin'];
        $dias = (new \DateTime($ini))->diff(new \DateTime($fin))->days + 1;   // RN-02: rango cerrado

        $lineas = [];
        $problemas = [];
        foreach ($d['lineas'] as $l) {
            $tipo = $l['tipo'];
            $id   = (int) $l['id'];

            if (!self::item($tipo, $id)) {
                return ['respuesta' => responseHTTP::status400("No existe el $tipo con ID $id (o el kit está inactivo).")];
            }
            // A1 (CU-06): equipo o kit no disponible
            foreach (self::conflictos($tipo, $id, $ini, $fin) as $c) {
                $periodo = $c['fecha_inicio'] ? " ({$c['fecha_inicio']} a {$c['fecha_fin']})" : '';
                $problemas[] = "{$c['codigo']} {$c['nombre']}: {$c['motivo']} - {$c['detalle']}$periodo";
            }
            $lineas[] = ['tipo' => $tipo, 'id' => $id];
        }
        if ($problemas) {
            return ['respuesta' => responseHTTP::status400(
                'Sin disponibilidad en el rango indicado. ' . implode('; ', $problemas)
            )];
        }

        // La temporada baja la define el servidor según el mes de inicio, no el usuario
        $automatico = self::descuentoAutomatico(count($lineas), Temporada::esBaja($ini));
        $descuento  = isset($d['descuento_pct']) ? (float) $d['descuento_pct'] : $automatico;
        // RN-10: un descuento mayor al de la política requiere al Administrador
        if ($descuento > $automatico && $rol !== 1) {
            return ['respuesta' => responseHTTP::status403(
                'Un descuento mayor al que corresponde por política requiere al Administrador.'
            )];
        }

        return ['lineas' => $lineas, 'dias' => $dias, 'descuento' => $descuento];
    }

    // Debe llamarse dentro de una transacción abierta
    private static function guardarVersion(\PDO $pdo, int $idCot, array $d, array $p): array
    {
        // NUEVO costo_personal: el procedimiento ahora recibe también el costo del personal técnico
        $stmt = $pdo->prepare('CALL sp_cotizacion_nueva_version(:cot, :ini, :fin, :dto, :trans, :pers)');
        $stmt->execute([
            ':cot'   => $idCot,
            ':ini'   => $d['fecha_inicio'],
            ':fin'   => $d['fecha_fin'],
            ':dto'   => $p['descuento'],
            ':trans' => $d['costo_transporte'],
            ':pers'  => $d['costo_personal'],   // NUEVO costo_personal
        ]);
        $v = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();

        foreach ($p['lineas'] as $l) {
            $stmt = $pdo->prepare('CALL sp_cotizacion_agregar_linea(:v, :tipo, :id, :dias)');
            $stmt->execute([
                ':v'    => $v['id_version'],
                ':tipo' => $l['tipo'],
                ':id'   => $l['id'],
                ':dias' => $p['dias'],
            ]);
            $stmt->closeCursor();
        }

        $stmt = $pdo->prepare('CALL sp_cotizacion_cerrar_version(:v)');
        $stmt->execute([':v' => $v['id_version']]);
        $total = $stmt->fetchColumn();
        $stmt->closeCursor();

        return [
            'id_version'     => (int) $v['id_version'],
            'numero_version' => (int) $v['numero_version'],
            'total'          => (float) $total,
        ];
    }

    // Conexión donde está abierta la transacción actual
    private static ?\PDO $tx = null;

    private static function deshacer(): void
    {
        if (self::$tx && self::$tx->inTransaction()) {
            self::$tx->rollBack();
        }
        self::$tx = null;
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        self::deshacer();
        $codigo = (int) ($e->errorInfo[1] ?? 0);
        if ($codigo === 1452) {
            return responseHTTP::status400('Un dato relacionado (cliente, usuario, equipo o kit) no existe.');
        }
        if ($codigo === 1062) {
            return responseHTTP::status400('La versión ya existe; intente de nuevo.');
        }
        error_log("CotizacionModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            self::vencer();
            $stmt = self::getConnection()->prepare('CALL sp_cotizacion_listar()');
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
            self::vencer();
            $cot = self::cabecera($id);
            if (!$cot) {
                return responseHTTP::status400('No existe una cotización con ese ID.');
            }

            $pdo = self::getConnection();

            $stmt = $pdo->prepare('CALL sp_cotizacion_versiones(:id)');
            $stmt->execute([':id' => $id]);
            $versiones = $stmt->fetchAll(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();

            $stmt = $pdo->prepare('CALL sp_cotizacion_detalle(:id)');
            $stmt->execute([':id' => $id]);
            $lineas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
            $stmt->closeCursor();

            foreach ($versiones as &$v) {
                $v['detalle'] = array_values(array_filter(
                    $lineas,
                    fn($l) => (int) $l['id_version'] === (int) $v['id_version']
                ));
            }
            unset($v);

            $cot['versiones'] = $versiones;
            return responseHTTP::status200('Consulta exitosa.', $cot);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

    /* ---------- CU-06: elaborar cotización ---------- */
    final public static function post(array $d, int $idUsuario, int $rol)
    {
        try {
            // A2: cliente no registrado
            $cliente = self::cliente($d['id_cliente']);
            if (!$cliente) {
                return responseHTTP::status400('El cliente no está registrado. Regístrelo primero (CU-04).');
            }

            $p = self::preparar($d, $rol);
            if (isset($p['respuesta'])) {
                return $p['respuesta'];
            }

            // Cabecera + versión 1 + detalle: todo o nada
            $pdo = self::getConnection();
            self::$tx = $pdo;
            $pdo->beginTransaction();

            $stmt = $pdo->prepare('CALL sp_cotizacion_crear(:cli, :usr)');
            $stmt->execute([':cli' => $d['id_cliente'], ':usr' => $idUsuario]);
            $idCot = (int) $stmt->fetchColumn();
            $stmt->closeCursor();

            $v = self::guardarVersion($pdo, $idCot, $d, $p);
            $pdo->commit();

            $msg = "Cotización registrada exitosamente. ID: $idCot (versión {$v['numero_version']}, "
                 . "descuento {$p['descuento']} %, total: " . number_format($v['total'], 2, '.', '') . ').';
            if ((float) $cliente['saldo'] > 0) {
                $msg .= ' Atención: el cliente tiene un saldo pendiente de '
                      . number_format((float) $cliente['saldo'], 2, '.', '') . '.';
            }
            return responseHTTP::status201($msg);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'post');
        }
    }

    /* ---------- CU-07: nueva versión de una cotización ---------- */
    final public static function nuevaVersion(int $id, array $d, int $rol)
    {
        try {
            self::vencer();
            $cot = self::cabecera($id);
            if (!$cot) {
                return responseHTTP::status400('No existe una cotización con ese ID.');
            }
            if ($cot['estado'] === 'Convertida') {   // A1
                return responseHTTP::status400('La cotización ya fue convertida en reserva y no admite nuevas versiones.');
            }
            if ($cot['estado'] === 'Vencida') {      // A2
                return responseHTTP::status400('La cotización está vencida. Debe crear una nueva cotización.');
            }

            $p = self::preparar($d, $rol);
            if (isset($p['respuesta'])) {
                return $p['respuesta'];
            }

            $pdo = self::getConnection();
            self::$tx = $pdo;
            $pdo->beginTransaction();

            // Bloquea la cotización y confirma que sigue Vigente
            if (self::estadoBloqueado($pdo, $id) !== 'Vigente') {
                $pdo->rollBack();
                return responseHTTP::status400('La cotización cambió de estado y ya no admite nuevas versiones.');
            }

            $v = self::guardarVersion($pdo, $id, $d, $p);
            $pdo->commit();

            return responseHTTP::status201(
                "Nueva versión registrada. Cotización ID: $id (versión {$v['numero_version']}, "
                . "descuento {$p['descuento']} %, total: " . number_format($v['total'], 2, '.', '') . ').'
            );
        } catch (\PDOException $e) {
            return self::errorBD($e, 'nuevaVersion');
        }
    }

    /* ---------- CU-08: convertir cotización en reserva ---------- */
    private static function versionParaConvertir(int $id, ?int $numero): ?array
    {
        $stmt = self::getConnection()->prepare('CALL sp_cotizacion_version_convertir(:id, :n)');
        $stmt->execute([':id' => $id, ':n' => $numero]);
        $fila = $stmt->fetch(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $fila ?: null;
    }

    private static function lineasVersion(int $idVersion): array
    {
        $stmt = self::getConnection()->prepare('CALL sp_cotizacion_lineas_version(:v)');
        $stmt->execute([':v' => $idVersion]);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    // $d puede traer 'numero_version' (por defecto, la más reciente) y 'evento' (opcional)
    final public static function convertir(int $id, array $d, int $idUsuario)
    {
        try {
            self::vencer();
            $cot = self::cabecera($id);
            if (!$cot) {
                return responseHTTP::status400('No existe una cotización con ese ID.');
            }
            if ($cot['estado'] === 'Convertida') {   // A3
                return responseHTTP::status400('La cotización ya fue convertida en reserva.');
            }
            if ($cot['estado'] === 'Vencida') {      // A1 / RN-11
                return responseHTTP::status400('La cotización está vencida y no puede convertirse (RN-11). Cree una nueva cotización.');
            }

            $numero = isset($d['numero_version']) ? (int) $d['numero_version'] : null;
            $ver = self::versionParaConvertir($id, $numero);
            if (!$ver) {
                return responseHTTP::status400('La cotización no tiene esa versión.');
            }
            if ($ver['fecha_inicio'] < date('Y-m-d')) {
                return responseHTTP::status400('Las fechas de esa versión ya pasaron. Cree una nueva versión con fechas vigentes (CU-07).');
            }

            // Paso 2: verificar de nuevo la disponibilidad de cada línea (CU-05)
            $lineas = self::lineasVersion((int) $ver['id_version']);
            if (!$lineas) {
                return responseHTTP::status400('La versión no tiene líneas para convertir.');
            }
            $problemas = [];
            foreach ($lineas as $l) {
                foreach (self::conflictos($l['tipo'], (int) $l['id_item'], $ver['fecha_inicio'], $ver['fecha_fin']) as $c) {
                    $periodo = $c['fecha_inicio'] ? " ({$c['fecha_inicio']} a {$c['fecha_fin']})" : '';
                    $problemas[] = "{$c['codigo']} {$c['nombre']}: {$c['motivo']} - {$c['detalle']}$periodo";
                }
            }
            if ($problemas) {   // A2
                return responseHTTP::status400(
                    'Un equipo ya no está disponible. Vuelva a cotizar con otras fechas o equipos. ' . implode('; ', $problemas)
                );
            }

            // Reserva + líneas + cotización Convertida (+ evento): todo o nada
            $pdo = self::getConnection();
            self::$tx = $pdo;
            $pdo->beginTransaction();

            if (self::estadoBloqueado($pdo, $id) !== 'Vigente') {
                $pdo->rollBack();
                return responseHTTP::status400('La cotización ya fue convertida o venció mientras se procesaba.');
            }

            $stmt = $pdo->prepare('CALL sp_cotizacion_crear_reserva(:cot, :ver, :usr)');
            $stmt->execute([':cot' => $id, ':ver' => $ver['id_version'], ':usr' => $idUsuario]);
            $idReserva = (int) $stmt->fetchColumn();
            $stmt->closeCursor();

            $stmt = $pdo->prepare('CALL sp_cotizacion_reserva_detalle(:res, :ver)');
            $stmt->execute([':res' => $idReserva, ':ver' => $ver['id_version']]);
            $stmt->closeCursor();

            $stmt = $pdo->prepare('CALL sp_cotizacion_marcar_convertida(:cot)');
            $stmt->execute([':cot' => $id]);
            $filas = (int) $stmt->fetchColumn();
            $stmt->closeCursor();
            if ($filas !== 1) {
                $pdo->rollBack();
                return responseHTTP::status400('No se pudo marcar la cotización como convertida. No se registró ningún cambio.');
            }

            if (!empty($d['evento'])) {
                $e = $d['evento'];
                $stmt = $pdo->prepare('CALL sp_cotizacion_crear_evento(:res, :nom, :tipo, :lugar, :ini, :fin)');
                $stmt->execute([
                    ':res'   => $idReserva,
                    ':nom'   => $e['nombre'],
                    ':tipo'  => $e['tipo'],
                    ':lugar' => $e['lugar'] ?? null,
                    ':ini'   => $ver['fecha_inicio'],
                    ':fin'   => $ver['fecha_fin'],
                ]);
                $stmt->closeCursor();
            }

            $pdo->commit();

            return responseHTTP::status201(
                "Reserva creada a partir de la cotización $id (versión {$ver['numero_version']}). "
                . "Reserva ID: $idReserva, estado Pendiente, total: " . number_format((float) $ver['total'], 2, '.', '')
                . '. Registre el anticipo para confirmarla (CU-09).'
            );
        } catch (\PDOException $e) {
            return self::errorBD($e, 'convertir');
        }
    }
}