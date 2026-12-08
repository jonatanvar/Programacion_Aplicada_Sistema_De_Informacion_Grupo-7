# Planificación — Proyecto 7 (Alquiler de equipo audiovisual)

**Proyecto:** Sistema de gestión de alquiler de equipo audiovisual y producción de eventos  
**Asignatura:** Programación Aplicada — UNAH (Grupo 7)  
**Fecha de corte:** 6 de diciembre de 2026 · **Entrega:** lunes 7 de diciembre de 2026, medianoche

---

## 1. Propósito, Problema y Alcance

* **Problema operativo**
  * La administración manual de alquiler de equipos audiovisuales y producción de eventos expone a reservas duplicadas, pérdida de trazabilidad sobre equipos dañados y falta de información consolidada sobre ocupación, utilización y rentabilidad.
* **Alcance funcional**
  * Catálogo y kits, consulta de disponibilidad por rango de fechas, cotizaciones con versiones y conversión a reserva, reservas/anticipos/contratos/políticas de cancelación, salida/devolución/incidencias/liquidación, mantenimiento preventivo y correctivo, técnicos y asignaciones, clientes, autenticación JWT y roles, y dashboard de indicadores.
* **Criterios de alcance**
  * Las etiquetas físicas de código de barras quedan fuera de alcance (solo se identifica por código existente).
  * Las fotos son ilustrativas por categoría sin almacenamiento individual en el backend.[cite: 2, 4, 18, 21]

---

## 2. Módulos, Actores y Procesos BPM

* **Módulos del sistema**
  * Catálogo y kits, Disponibilidad, Cotizaciones, Reservas y contratos, Salida y devolución, Depósitos y cargos, Mantenimiento, Personal técnico, Clientes, API y seguridad, y Dashboard.
* **Roles**
  * Administrador (1), Ventas (2), Bodega (3) y Técnico (4).
* **Procesos BPM (8 procesos, AS-IS y TO-BE)**
  * Estratégico: `P8`.
  * Misionales: `P2`, `P3`, `P4`, `P5` y `P7`.
  * Apoyo: `P1` y `P6`.[cite: 4, 21]

---

## 3. Casos de Uso (23), Orden de Análisis y Reparto por Ciclos

* **Relaciones UML clave**
  * `CU-06` incluye `CU-05`; `CU-09` incluye `CU-10`; `CU-13` incluye `CU-23`; `CU-14` incluye `CU-23` y `CU-15`; daños y retrasos extienden `CU-15`.
  * Asociaciones de actores individuales y sin flechas de secuencia entre casos de uso.
* **Orden priorizado del análisis**
  * (1) Requisitos funcionales y no funcionales → (2) modelo y especificación de casos de uso → (3) realización de casos de uso → (4) modelo entidad-relación y diagramas de clases → (5) procedimientos almacenados → (6) diccionario de datos → (7) prototipos e interfaces.
* **Reparto por ciclos**

| Ciclo | Responsable | Alcance |
|---|---|---|
| 1 | Jonatan | Catálogo, clientes, seguridad/usuarios + integración y entrega |
| 2 | Juan José | Cotizaciones (CU-06 a CU-08) |
| 3 | Cesar | Reservas y contratos (CU-09 a CU-12) |
| 4 | Edwin | Operación y mantenimiento (CU-13 a CU-17) |
| 5 | Margoth | Personal técnico e indicadores (CU-18 a CU-21) |

---

