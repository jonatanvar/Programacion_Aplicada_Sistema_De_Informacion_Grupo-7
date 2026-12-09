# Defecto DEF-04: cambio de fechas de una reserva

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

El DEF-04 viene de la lista `97_defectos_probables.md`. Lo estoy resolviendo junto con otro compañero, que ya había cerrado los tres primeros.

**Qué estaba mal en `sp_reserva_cambiar_fechas`.**

1. Al cambiar los días multiplicaba **todo** el total por los días nuevos entre los viejos, incluido el transporte y el personal, que no cambian con los días.
2. Al extender, el total subía y el anticipo no se revisaba: podía quedar por debajo del 30 % (RN-04).
3. Al acortar, si el anticipo quedaba por encima del nuevo total, no se ajustaba ni se devolvía nada.

**Corrección.**

- **Total (parte A).** Ahora solo cambia la parte de los equipos: `equipos con los días nuevos × (1 − descuento) + transporte + personal`. El descuento y los extras salen de la versión de cotización de la que viene la reserva. Como la reserva no guarda qué versión se convirtió, el procedimiento la **identifica por cálculo**: toma la versión cuyo descuento y extras reproducen el total actual. Si no hay coincidencia (por ejemplo, una reserva sin cotización), se mantiene el prorrateo anterior. No requirió cambios de tabla.
- **Al extender (parte B).** Si el anticipo no cubre el 30 % del nuevo total, el cambio se rechaza indicando el mínimo y lo que falta. El cliente puede completarlo enviando `anticipo_adicional` en la misma petición, y queda como un pago de tipo `Anticipo`. La vista previa también muestra el faltante.
- **Al acortar (parte C).** Si el anticipo supera el nuevo total, el exceso se registra como un pago de tipo `Reembolso` y el anticipo de la reserva baja al nuevo total.
- **Cambio de tabla.** El `CHECK` de `pago.tipo` ahora acepta también `Reembolso`:

```sql
ALTER TABLE pago DROP CONSTRAINT <nombre_del_check>,
  ADD CONSTRAINT pago_tipo_chk CHECK (tipo IN ('Anticipo','Cargo','Liquidacion','Reembolso'));
```

**Archivos modificados.** `CORRECCION_DEF04_sp_reserva_cambiar_fechas.sql` (procedimiento corregido, con tres parámetros de entrada y tres de salida nuevos), `ReservaModel.php` y `ReservaController.php`. Todos los cambios llevan el comentario `NUEVO DEF-04`.

**Pruebas definidas y resultados esperados.**

| Escenario | Resultado esperado |
|---|---|
| Reserva con total 1560 (3 días, transporte 500, personal 400) y anticipo 468, extendida a 5 días | Nuevo total **2000.00** (antes del arreglo daba 2600) |
| La misma reserva acortada a 1 día | Nuevo total **1120.00** (antes daba 520) |
| Reserva de una cotización de febrero (10 % de descuento), extendida a 5 días | Nuevo total 1890.00 |
| Extender sin `anticipo_adicional` | 400 con «Falta 132.00» |
| Extender con `"anticipo_adicional": 132` | 200 y una fila nueva de tipo `Anticipo` en `pago` |
| Reserva con anticipo 1500 acortada a 1 día | Pago `Reembolso` de 380 y anticipo en 1120 |
| Reserva sin cotización de origen | Se mantiene el prorrateo anterior |
