<?php
namespace App\Models;

use App\Config\responseHTTP;
use App\DB\connectionDB;

class ContratoModel extends connectionDB
{
    /* ---------- Auxiliares ---------- */
    private static function filas(\PDO $con, string $sql, array $params = []): array
    {
        $stmt = $con->prepare($sql);
        $stmt->execute($params);
        $filas = $stmt->fetchAll(\PDO::FETCH_ASSOC);
        $stmt->closeCursor();
        return $filas;
    }

    private static function dinero($v): string
    {
        return number_format((float) $v, 2);
    }

    // Texto de las condiciones del contrato, con las reglas del informe (RN-04, 05, 08, 09, 12)
    private static function condiciones(array $c, array $politica): array
    {
        $saldo = (float) $c['total'] - (float) $c['anticipo'];

        $tramos = [];
        foreach ($politica as $t) {
            $rango = ($t['dias_max'] === null)
                ? $t['dias_min'] . ' días o más'
                : $t['dias_min'] . ' a ' . $t['dias_max'] . ' días';
            $pct = rtrim(rtrim(number_format((float) $t['porcentaje_penalizacion'], 2, '.', ''), '0'), '.');
            $tramos[] = "$rango: $pct %";
        }

        $condiciones = [
            'El arrendatario recibe en buen estado los equipos detallados en este contrato y se obliga a devolverlos con sus accesorios el ' . $c['fecha_fin'] . '.',
            'El valor del alquiler es ' . self::dinero($c['total']) . '. Se recibió un anticipo de ' . self::dinero($c['anticipo']) . ' y el saldo del alquiler es ' . self::dinero($saldo) . '.',
            'Se establece un depósito de garantía de ' . self::dinero($c['deposito_garantia']) . '. Al devolver los equipos se descuentan del depósito los cargos por daño, faltante o retraso; si sobra, se devuelve al cliente, y si los cargos pasan del depósito, el cliente paga la diferencia.',
            'Cada día de retraso en la devolución se cobra como un día adicional de tarifa.',
            'Los daños se cobran al costo real de reparación, sin pasar del costo de adquisición del equipo.',
        ];
        if ($tramos) {
            $condiciones[] = 'En caso de cancelación o cambio de fechas se retiene un porcentaje del anticipo según los días de anticipación: ' . implode('; ', $tramos) . '.';
        }
        return $condiciones;
    }

    // Reúne todos los datos del contrato (paso 1 del CU-10). Devuelve null si no existe.
    private static function armar(\PDO $con, int $id): ?array
    {
        $f = self::filas($con, 'CALL sp_contrato_obtener(:id)', [':id' => $id]);
        if (!$f) {
            return null;
        }
        $c = $f[0];
        $idReserva = (int) $c['id_reserva'];

        $equipos  = self::filas($con, 'CALL sp_reserva_detalle(:id)', [':id' => $idReserva]);
        $pagos    = self::filas($con, 'CALL sp_reserva_pagos(:id)', [':id' => $idReserva]);
        $politica = self::filas($con, 'CALL sp_politica_listar()');

        return [
            'contrato' => [
                'id_contrato'     => (int) $c['id_contrato'],
                'numero'          => $c['numero'],
                'version'         => (int) $c['version'],
                'fecha_emision'   => $c['fecha_emision'],
                'vigente'         => (int) $c['vigente'] === 1,
                'version_vigente' => (int) $c['version_vigente'],
            ],
            'cliente' => [
                'id_cliente'     => (int) $c['id_cliente'],
                'nombre'         => $c['cliente'],
                'tipo'           => $c['tipo_cliente'],
                'identificacion' => $c['identificacion'],
                'telefono'       => $c['telefono'],
                'correo'         => $c['correo'],
                'direccion'      => $c['direccion'],
            ],
            'reserva' => [
                'id_reserva'        => $idReserva,
                'estado'            => $c['estado_reserva'],
                'fecha_inicio'      => $c['fecha_inicio'],
                'fecha_fin'         => $c['fecha_fin'],
                'dias'              => (int) $c['dias'],
                'total'             => $c['total'],
                'anticipo'          => $c['anticipo'],
                'deposito_garantia' => $c['deposito_garantia'],
                'saldo_por_pagar'   => number_format((float) $c['total'] - (float) $c['anticipo'], 2, '.', ''),
            ],
            'equipos'     => $equipos,
            'pagos'       => $pagos,
            'condiciones' => self::condiciones($c, $politica),
        ];
    }

    private static function errorBD(\PDOException $e, string $donde)
    {
        error_log("ContratoModel::$donde -> " . $e->getMessage());
        die(json_encode(responseHTTP::status500()));
    }

    /* ---------- Consultas ---------- */
    final public static function getAll()
    {
        try {
            $res = self::filas(self::getConnection(), 'CALL sp_contrato_listar()');
            return responseHTTP::status200('Consulta exitosa.', $res);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getAll');
        }
    }

    final public static function getOne(int $id)
    {
        try {
            $data = self::armar(self::getConnection(), $id);
            if (!$data) {
                return responseHTTP::status400('No existe un contrato con ese ID.');
            }
            return responseHTTP::status200('Consulta exitosa.', $data);
        } catch (\PDOException $e) {
            return self::errorBD($e, 'getOne');
        }
    }

final public static function imprimir(int $id, int $idUsuario)
{
    try {
        $con  = self::getConnection();
        $data = self::armar($con, $id);

        if (!$data) {
            return responseHTTP::status400(
                'No existe un contrato con ese ID.'
            );
        }

        // DEF-07: impedir imprimir contratos de reservas no válidas.
        if (!in_array(
            $data['reserva']['estado'],
            ['Confirmada', 'En curso'],
            true
        )) {
            return responseHTTP::status400(
                'No se puede imprimir el contrato porque la reserva no está confirmada ni en curso.'
            );
        }

        // Verificar que sea la versión vigente.
        if (!$data['contrato']['vigente']) {
            return responseHTTP::status400(
                'Esta versión del contrato fue reemplazada por la versión '
                . $data['contrato']['version_vigente']
                . '. Imprima la versión vigente.'
            );
        }

        // Registrar la impresión mediante el procedimiento almacenado.
        $stmt = $con->prepare(
            'CALL sp_contrato_marcar_impresion(:u, :n, @previas)'
        );

        $stmt->execute([
            ':u' => $idUsuario,
            ':n' => $data['contrato']['numero']
        ]);

        $stmt->closeCursor();

        // Recuperar el número de impresiones anteriores.
        $q = $con->query(
            'SELECT @previas AS previas'
        );

        $previas = (int) $q->fetch(\PDO::FETCH_ASSOC)['previas'];

        $q->closeCursor();

        // Determinar si corresponde ORIGINAL o COPIA.
        $esCopia = $previas > 0;

        $data['impresion'] = [
            'leyenda' => $esCopia ? 'COPIA' : 'ORIGINAL',
            'es_copia' => $esCopia,
            'numero_impresion' => $previas + 1,
        ];

        return responseHTTP::status200(
            $esCopia
                ? 'Contrato listo para imprimir (COPIA).'
                : 'Contrato listo para imprimir (ORIGINAL).',
            $data
        );

    } catch (\PDOException $e) {
        return self::errorBD($e, 'imprimir');
    }
}

}