# Pruebas y evidencias — Proyecto 7 (Alquiler de equipo audiovisual)

**Proyecto:** Sistema de gestión de alquiler de equipo audiovisual y producción de eventos  
**Fecha de corte:** 6 de diciembre de 2026

Este documento reúne el entorno, los resultados registrados y los pendientes de validación de las pruebas SQL, API/controladores, frontend y evidencias.

---

## 1. Entornos y Alcance

* **SQL:** integración y pruebas funcionales cargando `01_tablas.sql` → `02_procedimientos.sql` → `03_Datos_iniciales.sql` → `04_datos_prueba.sql` en base desechable (MariaDB) y verificación en MySQL 8.0 con Workbench.
* **API y controladores:** pruebas con Thunder Client por módulo (`AUTH`, `USR`, `COT`, `RES`, `CON`, `LIQ`, `TEC`) y pruebas con arnés simulado en PHP (incluyendo 32 casos en el controlador de Técnicos y entorno simulado de Dashboard).
* **Frontend:** pruebas automatizadas con Playwright (escritorio y celular) contra API simulada y verificaciones visuales reportadas en conversación.[cite: 9, 10, 12, 13, 14]

---

## 2. Resultados Registrados

* **Integración SQL**
  * Carga `01 → 02 → 03 → 04` sin errores; 145 procedimientos en `02_procedimientos.sql` (`SELECT COUNT(*)` en `information_schema.routines` igual a 145); reejecución repetible de `04_datos_prueba.sql` (mensajes `1305` de `DROP PROCEDURE IF EXISTS` en base nueva catalogados como esperados).
* **Pruebas funcionales SQL**
  * *Operación y liquidación (Ciclo 4):* reserva 14 sin autorización rechazada por RN-06; con autorización y equipo pendiente de devolver informa faltantes; tras devolver liquida con saldo `444.00` y estado `Finalizada`; liquidar de nuevo falla por estado; reserva 15 sin incidentes cierra con saldo `280.00`; cargos por daño/retraso incrementan saldo pendiente del cliente; reserva 13 sin salidas falla por estado.
  * *Disponibilidad (CU-05):* `OPE-005` (22–23 dic) bloqueado por `Reserva #15 (Confirmada)` y libre (25–26 dic); `SON-001` (15–17 ene 2027 con reserva Pendiente) disponible bajo RN-03; `OPE-004` en mantenimiento bloqueado por motivo `Mantenimiento`; fechas invertidas rechazadas.
  * *Cotizaciones (CU-06 a CU-08):* versión 1 (2 equipos, 10 % descuento, transporte 100, personal 250) con total `1700.00`; versión 2 creada sin borrar versión 1; conversión idempotente (`Pendiente` / `Convertida`, 0 filas al repetir) y registro de evento/bitácora.
  * *Política de cancelación:* reserva 3 confirmada con contrato `CT-2026-00003` e instantánea; tras dos cambios de política aplica 0 % original; reserva sin instantánea usa política activa (50 % de 198 = 99); fecha de inicio pasada rechazada.
* **API, controladores y frontend automatizado**
  * Thunder Client: pruebas 6 a 9 de flujo (cliente, disponibilidad, cotización a reserva, salida, devolución y liquidación) reportadas como exitosas.
  * Controlador de Técnicos: 32 casos aprobados con clases simuladas (observación menor en mensaje de tarifa negativa).
  * Playwright (API simulada): Base y Usuarios (38 comprobaciones), Equipos y Kits (44), Clientes (19), Catálogo e Identificar (28) y Reservas/disponibilidad (de 15/17 a 17/17 tras ajustar una prueba y corregir desborde en móvil).
  * Dashboard (arnés de prueba): 8 SPs cargados sin errores; respuestas `200` en indicadores, ingresos, calendario y bodega (7 disponibles, 1 en mantenimiento, 1 de baja); ingreso total cruzado = `11310.00`; `403` en rol distinto a Administrador; `400` en fechas inválidas/fuera de rango/vacías; `404` en `POST` a `dashboard/bodega`; y `200` con `"N/A"` en periodo sin datos (2020).[cite: 9, 13, 14]

---

## 3. Pruebas Pendientes y Registro de Evidencias

* **Pendientes de validación**
  * Ejecución completa de módulos contra API y MySQL 8.0 reales.
  * Pruebas `400`/`401` sin token o con token inválido y las 15 pruebas de Thunder Client del Dashboard.
  * Escenarios completos de DEF-05, DEF-07, DEF-10 y DEF-17, además de validación de fotos en salida/devolución si aplica y cierre de la lista de verificación final.
* **Campos estándar para cada evidencia**

| Campo | Contenido |
|---|---|
| `ID` | Identificador de prueba (ej. `RES-XXX`) |
| `Fecha` | Día y hora de ejecución |
| `Endpoint` | Método HTTP y ruta |
| `Datos enviados` | JSON de solicitud (sin credenciales, hashes, JWT ni datos personales) |
| `Resultado esperado` | Código HTTP y comportamiento esperado |
| `Resultado obtenido` | Código y respuesta real |
| `Estado` | `Aprobada` / `Fallida` / `Pendiente` |
| `Captura` | Imagen de Thunder Client o Workbench |[cite: 9, 10, 13]