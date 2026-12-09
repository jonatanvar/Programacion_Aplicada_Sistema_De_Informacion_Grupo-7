# Alcance y plan de trabajo del ciclo 2: Cotizaciones

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

## Alcance

| Elemento | Detalle |
|---|---|
| Casos de uso | CU-06 Elaborar cotización, CU-07 Gestionar versiones de cotización, CU-08 Convertir cotización en reserva |
| Ruta de la API | `cotizacion` |
| Tablas principales | `cotizacion`, `version_cotizacion`, `detalle_cotizacion` y, al convertir, `reserva`, `detalle_reserva` y `evento` |
| Permisos (matriz de roles) | Administrador y Ventas crean, consultan y editan. Bodega y Técnico no tienen acceso |
| Responsable | Juan José Manzanares Nuñez |

## Reglas de negocio aplicables

| Regla | Qué exige | Dónde se aplica |
|---|---|---|
| RN-01 | Un equipo en mantenimiento no puede reservarse | Verificación de disponibilidad al cotizar y al convertir |
| RN-02 | El día de devolución cuenta como ocupado (rango cerrado) | Cálculo de los días de la cotización |
| RN-03 | Solo las reservas Confirmada o En curso bloquean fechas; las cotizaciones no | La cotización no bloquea fechas |
| RN-10 | Descuento de 5 % desde 5 equipos, 10 % desde 10, y 10 % adicional en temporada baja; los mayores requieren al Administrador | CU-06 y CU-07 |
| RN-11 | Vigencia de 15 días; una cotización vencida no se convierte | CU-06, CU-07 y CU-08 |
| RN-16 | Cada función se accede según la matriz de permisos por rol | Todas las rutas |

## Dependencias y datos de simulación

Para no depender de otros ciclos, trabajé con los datos de los scripts base: un cliente, los equipos y el kit de los scripts `06` y `07`, y el usuario de Ventas. Mi cotización de ejemplo usa el primer cliente y el primer equipo que existan.

## Política de base de datos

- Las tablas del modelo entregado se consideran cerradas: los cambios deben ser aditivos y justificados (por ejemplo, la columna `costo_personal`, ver la carpeta Ajustes).
- Los procedimientos nuevos llevan el prefijo `sp_cotizacion_*` y los scripts se numeran desde el 10.
- Todos los scripts deben poder ejecutarse varias veces sin error (`DROP ... IF EXISTS`, `INSERT ... WHERE NOT EXISTS`).
- Se entregan como máximo **2 archivos SQL por ciclo**: uno con todos los procedimientos y otro con los datos de prueba.

## Orden de trabajo

SQL, Model, Controller, Routes y pruebas, un caso de uso a la vez: CU-06, luego CU-07 y al final CU-08, porque cada uno depende del anterior.

## Plan de pruebas

Definí una tabla de pruebas por caso de uso (34 pruebas para el CU-06 y el CU-07, y 18 para el CU-08) con estas categorías:

1. Funcionamiento principal de cada caso de uso.
2. Control de acceso por rol (403 para Bodega y Técnico, 400 sin token y 401 con token inválido).
3. Validaciones de datos y flujos alternos (A1, A2, A3 de cada ficha).
4. Reglas de negocio (RN-10 y RN-11) con valores límite.
5. Integridad: lo rechazado no deja datos guardados y la transacción es todo o nada.
6. Scripts SQL repetibles (ejecutados dos veces seguidas).

## Criterio para dar un caso de uso por terminado

El SQL se ejecuta sin errores, pasan las pruebas (funcionamiento principal, permisos, validaciones, flujos alternos y reglas de negocio) y el módulo funciona de punta a punta, desde la cotización hasta la reserva.

## Fechas de referencia

| Fecha | Trabajo |
|---|---|
| 26 de noviembre | Carga de los scripts, primeras pruebas del CU-06 y corrección del bloqueo de transacciones |
| 27 de noviembre | Pruebas de vigencia (RN-11) |
| 28 de noviembre | Revisión del CU-02 y bitácora de usuarios |
| 30 de noviembre | Consolidación de los scripts en dos archivos SQL |
| 2 de diciembre | Costo del personal técnico y temporada baja calculada desde el `.env` |
