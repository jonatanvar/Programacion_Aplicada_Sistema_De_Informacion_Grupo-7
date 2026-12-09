# Pruebas del CU-07 (versiones) y del CU-08 (conversión en reserva)

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

## CU-07: versiones

| Prueba | Respuesta |
|---|---|
| Versión 2 de la cotización 8 (fechas del 20 al 23, transporte 300) | 201. El `GET` mostró **dos versiones**: la 1 intacta (total 1160) y la 2 (4 días: 880 + 300 = 1180) |
| **A1:** versión sobre la 8, que ya estaba convertida | 400 «La cotización ya fue convertida en reserva y no admite nuevas versiones.» |
| **A2:** versión sobre la 9, vencida | 400 «La cotización está vencida. Debe crear una nueva cotización.» |

## CU-08: convertir en reserva

| Prueba | Respuesta |
|---|---|
| Convertir la 8 con el evento «Boda Pérez» | 201 «Reserva creada… Reserva ID: 2, estado Pendiente, total: 1180.00» |
| Revisión en phpMyAdmin | Reserva en estado **Pendiente**, total 1180, 1 línea y 1 evento; la cotización quedó **Convertida** |
| **A3:** convertirla otra vez | 400 «La cotización ya fue convertida en reserva.» y en `reserva` sigue habiendo una sola fila para esa cotización |
| **A1:** convertir la 9, vencida | 400 «…está vencida y no puede convertirse (RN-11)…» |
| Kit: cotización 14 con KIT-001 (950 por día, 2 días) y su conversión | Cotización 201 con total 1900.00; reserva 3 en estado Pendiente |

**Revisión del kit en `detalle_reserva`:** quedaron dos filas, una por cada equipo del kit (el 1 y el 3), ambas con `id_kit` = 1 y 2 días. La del equipo 1 lleva tarifa 950 y subtotal 1900; la del equipo 3 lleva 0 y 0. La suma es 1900, igual a la tarifa del kit por 2 días.
