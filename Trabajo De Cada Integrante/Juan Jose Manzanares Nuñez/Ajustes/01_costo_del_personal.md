# Ajuste 1: personal técnico en la cotización

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

**Problema.** El CU-06 y el RF-08 indican que la cotización incluye personal técnico, pero ninguna de las 29 tablas tenía dónde guardarlo: `version_cotizacion` solo tiene `costo_transporte`.

**Opciones que analicé.**

| Opción | Valoración |
|---|---|
| Sumarlo al transporte | Descartada: el campo cambiaría de significado y se perdería el desglose |
| Incluirlo solo en el total sin guardarlo | Parche: el total ya no se puede reconstruir con los campos de la versión |
| Una línea en `detalle_cotizacion` | Imposible: esa tabla solo acepta equipos o kits |
| Tomarlo de `tecnico.tarifa_dia` | Descartada: esa tarifa es lo que se le paga al técnico (RN-13), no lo que se le cobra al cliente |
| **Columna nueva `costo_personal`** | **Elegida.** Funciona igual que `costo_transporte` |

**Cambios realizados.**

- Tabla: `costo_personal DECIMAL(10,2) NOT NULL DEFAULT 0` en `version_cotizacion`, después de `costo_transporte`.
- Procedimientos: `sp_cotizacion_nueva_version` recibe el monto (parámetro nuevo), `sp_cotizacion_cerrar_version` lo suma al total **sin descuento** (el descuento solo aplica a los equipos) y `sp_cotizacion_versiones` lo muestra.
- PHP: el controlador acepta `costo_personal` como campo opcional (número mayor o igual a 0) y el Model se lo pasa al procedimiento.
- Cada cambio quedó marcado con un comentario `NUEVO costo_personal`.
