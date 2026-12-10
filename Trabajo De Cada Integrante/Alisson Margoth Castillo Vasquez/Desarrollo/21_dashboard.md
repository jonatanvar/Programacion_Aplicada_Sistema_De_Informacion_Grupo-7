# Evidencia de pruebas finales — Dashboard e indicadores (CU-21), módulo de Jonatan probado por Margoth

Probado el 09/12/2026 por Margoth con la última versión del proyecto (GitHub, rama main), base de datos recargada desde cero. Columnas: id, descripción, código esperado (esp), obtenido (obt) y resultado.

```
== SEGURIDAD (token y roles) ==
DASH-001a     Sin token: dashboard/indicadores               esp:400     obt:400  OK
DASH-001b     Token alterado: dashboard/indicadores          esp:401     obt:401  OK
DASH-001c     Ventas no puede: dashboard/indicadores         esp:403     obt:403  OK
DASH-001d     Bodega no puede: dashboard/indicadores         esp:403     obt:403  OK
DASH-001e     Tecnico no puede: dashboard/indicadores        esp:403     obt:403  OK
DASH-002a     Sin token: dashboard/ingresos                  esp:400     obt:400  OK
DASH-002b     Token alterado: dashboard/ingresos             esp:401     obt:401  OK
DASH-002c     Ventas no puede: dashboard/ingresos            esp:403     obt:403  OK
DASH-002d     Bodega no puede: dashboard/ingresos            esp:403     obt:403  OK
DASH-002e     Tecnico no puede: dashboard/ingresos           esp:403     obt:403  OK
DASH-003a     Sin token: dashboard/calendario                esp:400     obt:400  OK
DASH-003b     Token alterado: dashboard/calendario           esp:401     obt:401  OK
DASH-003c     Ventas no puede: dashboard/calendario          esp:403     obt:403  OK
DASH-003d     Bodega no puede: dashboard/calendario          esp:403     obt:403  OK
DASH-003e     Tecnico no puede: dashboard/calendario         esp:403     obt:403  OK
DASH-004a     Sin token: dashboard/bodega                    esp:400     obt:400  OK
DASH-004b     Token alterado: dashboard/bodega               esp:401     obt:401  OK
DASH-004c     Ventas no puede: dashboard/bodega              esp:403     obt:403  OK
DASH-004d     Bodega no puede: dashboard/bodega              esp:403     obt:403  OK
DASH-004e     Tecnico no puede: dashboard/bodega             esp:403     obt:403  OK

== ADMINISTRADOR: datos ==
DASH-010     Indicadores dic-2026                           esp:200     obt:200  OK tiene generales y equipos
DASH-011     Ingresos dic-2026                              esp:200     obt:200  OK data=periodo,ingreso_total,por_categoria,por_mes,por_trimestre,por_temporada,criterios
DASH-012     Calendario dic-2026                            esp:200     obt:200  OK ok
DASH-013     Estado de bodega                               esp:200     obt:200  OK ok

== PERIODO SIN DATOS (A1) y division entre cero (A2) ==
DASH-020     Indicadores sin datos: mensaje informativo     esp:200     obt:200  OK No hay datos de alquileres en el periodo seleccionado.
DASH-021     Sin datos: conversion es N/A                   esp:200     obt:200  OK conversion="N\/A"
DASH-022     Ingresos sin datos                             esp:200     obt:200  OK
DASH-023     Calendario sin datos                           esp:200     obt:200  OK

== PERIODOS INVALIDOS ==
DASH-030     Desde mayor que hasta                          esp:400     obt:400  OK
DASH-031     Fecha inexistente 2026-02-30                   esp:400     obt:400  OK
DASH-032     Fecha con letras (abc)                         esp:400     obt:400  OK
DASH-033     Fecha en blanco                                esp:400     obt:400  OK
DASH-034     Anio 1999 (fuera de rango)                     esp:400     obt:400  OK
DASH-035     Anio 2101 (fuera de rango)                     esp:400     obt:400  OK
DASH-036     Periodo mayor a 3 anios                        esp:400     obt:400  OK
DASH-037     Texto SQL en la fecha                          esp:400     obt:400  OK
DASH-038     Formato dd-mm-aaaa                             esp:400     obt:400  OK
DASH-039     Un solo dia (limite valido)                    esp:200     obt:200  OK

== SOLO LECTURA ==
DASH-040     POST dashboard/indicadores no existe           esp:404     obt:404  OK
DASH-041     DELETE dashboard/bodega no existe              esp:404     obt:404  OK
DASH-042     Ruta inexistente dashboard/otra                esp:404     obt:404  OK
```

## Capturas del Dashboard (probado por Margoth)
Periodo 01-12-2026 a 31-12-2026, con el rol Administrador.

**Vista general**
![Dashboard general](capturas/dashboard_1_general.png)

**Ingresos por categoría y por mes**
![Ingresos](capturas/dashboard_2_ingresos.png)

**Calendario de ocupación**
![Calendario](capturas/dashboard_3_calendario.png)

**Estado de la bodega**
![Bodega](capturas/dashboard_4_bodega.png)

**Rendimiento por equipo (utilización, ROI y mantenimiento relativo)**
![Rendimiento por equipo](capturas/dashboard_5_rendimiento.png)

**Periodo sin datos (aviso informativo y N/A)**
![Sin datos](capturas/dashboard_sindatos.png)
