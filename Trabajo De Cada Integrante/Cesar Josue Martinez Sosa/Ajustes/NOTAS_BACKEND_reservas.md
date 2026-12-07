# Notas del frontend sobre el backend — Módulo Reservas, Contratos y Política (CU-09 a CU-12)

Regla: el frontend no modifica el backend. Aquí se registran las observaciones encontradas durante la integración y pruebas.

1. **`POST reserva/{id}/fechas` (CU-11) — Sin revalidación de anticipo al cambiar fechas:** Al extender las fechas de una reserva confirmada, el backend recalcula `total` y `deposito_garantia`, pero no exige que el anticipo pagado cubra al menos el 30 % del nuevo total; al acortar fechas tampoco ajusta ni registra reembolso si el anticipo supera el nuevo total.
2. **`POST reserva/{id}/cancelar` (CU-11) — Penalización sin movimiento financiero en `pago`:** Al cancelar con penalización (25 % o 50 %), el procedimiento registra el cálculo en `bitacora`, pero no crea asiento de retención ni reembolso en la tabla `pago`.
3. **Impresión de contrato (`POST contrato/{id}/imprimir` — CU-10):** En la versión actual de `ContratoModel::imprimir`, el backend ya valida que la reserva esté en estado `Confirmada` o `En curso` (`DEF-07`) y que el contrato sea la versión vigente; el frontend igualmente deshabilita el botón de impresión en contratos reemplazados o de reservas canceladas/finalizadas.
4. **Política de cancelación (`PUT politica` — CU-12):** El backend valida cobertura continua desde el día `0` hasta `dias_max: null` (`DEF-17`). El frontend replica exactamente esas validaciones antes de enviar la petición.
5. **Integración en pestañas (`reservas.js`):** Como `js/shell.js` no debe modificarse y solo expone la entrada de menú `id: 'reservas'`, los casos `CU-10` (`contratos.js`) y `CU-12` (`politica.js`) se montan como pestañas dentro de `js/modulos/reservas.js`, siguiendo el mismo patrón de `equipos.js` y `kits.js`.
