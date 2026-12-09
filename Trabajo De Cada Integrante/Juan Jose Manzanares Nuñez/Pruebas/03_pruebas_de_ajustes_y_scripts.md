# Pruebas tras los ajustes, flujo completo y scripts SQL

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

## Pruebas después de agregar el costo del personal

| Prueba | Resultado |
|---|---|
| `costo_personal` 400, transporte 500, equipo 4 por 3 días | 201, cotización 17, total **1560.00** (660 + 500 + 400) |
| `GET` de esa cotización | La versión muestra `costo_personal` 400.00 |
| Sin enviar `costo_personal` | 201, cotización 18, total 1160.00 y `costo_personal` 0.00 |
| `costo_personal` negativo y `"abc"` | 400 «El costo del personal debe ser un número mayor o igual a 0.» |
| Fechas de enero de 2027 (temporada baja) | 201, cotización 19, descuento **10 %**, total **1494.00** (594 + 500 + 400) |
| Fechas de diciembre enviando `temporada_baja: true` | 201, cotización 20, descuento **0 %**: el servidor ignora el campo |

## Flujo completo con todo importado

Cotización en febrero de 2027 (temporada baja), nueva versión con personal de 600 y conversión:

| Paso | Resultado |
|---|---|
| Cotizar | 201, cotización 21, versión 1, descuento 10 %, total 1494.00 |
| Nueva versión con `costo_personal` 600 | 201, versión 2, total 1694.00 |
| Convertir | 201, **reserva 4**, estado Pendiente, total 1694.00 (tomó la versión 2, no la 1) |

## Scripts SQL

- Importé `10_procedimientos_cotizaciones.sql` dos veces seguidas y la segunda vez no dio error. Verificación: **19 procedimientos** (`COUNT(*)` = 19).
- Importé `11_datos_prueba_cotizaciones.sql` dos veces seguidas, sin errores. Como ya existían cotizaciones, no insertó nada y el conteo se mantuvo en 12, que es el comportamiento esperado.

## Otras pruebas realizadas

Además de las anteriores, realicé el resto de las pruebas definidas para el módulo: kit parcialmente ocupado, cliente con saldo pendiente, verificación de que una transacción fallida no deja datos guardados, conversión indicando `numero_version`, conversión con fechas pasadas y con un evento incompleto. También realicé las pruebas del CU-02 (edición, desactivación y reactivación de usuarios, inicio de sesión de un usuario desactivado, cambio de clave, validaciones y permisos por rol, y el registro de esas acciones en la bitácora).
