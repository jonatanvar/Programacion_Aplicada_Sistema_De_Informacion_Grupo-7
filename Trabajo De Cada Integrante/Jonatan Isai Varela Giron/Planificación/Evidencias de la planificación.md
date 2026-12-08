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

*Nota:* se registró respaldo activo de Jonatan y Juan José en los módulos/ciclos.[cite: 4, 5, 8, 21]

---

## 4. Reglas de Negocio y Pendientes de Cierre / Entrega E3

* **Reglas de negocio relevantes**
  * Disponibilidad considerando reservas, mantenimientos y eventos en el rango; equipos en mantenimiento no reservables; confirmación validando fecha y condiciones/anticipo; políticas de cancelación por tramos con instantánea en bitácora.
  * Reglas identificadas: RN-03 (bloqueo de fechas por reservas confirmadas/en curso), RN-04 (anticipo 30 %), RN-05 (depósito 20 %), RN-06 (salida incompleta con autorización del Administrador), RN-07 (equipo dañado sigue en mantenimiento), RN-08 (retraso), RN-09 (tope de cargo por daño), RN-12 (penalización por cancelación) y RN-15 (JWT y bloqueo por intentos).
* **Pendientes para el cierre y entrega E3**
  * Cargar los scripts SQL en orden (`01_tablas.sql` → `02_procedimientos.sql` → `03_Datos_iniciales.sql` → `04_datos_prueba.sql`) y reejecutar `04_datos_prueba.sql` el día de la presentación por fechas relativas.
  * Restaurar expiración del token JWT a 2 horas antes de la entrega.
  * Preparar el instalador exigido por el docente (creación de BD solicitando usuario root y clave del profesor, sin credenciales fijas en código).
  * Mantener `.env` y `vendor/` excluidos en `.gitignore` y actualizar `README.md`.
  * Completar manual de usuario obligatorio, tablas de módulos y funcionalidades para E3, y alinear diagramas de clases y MER con el sistema programado.[cite: 2, 4, 8, 12, 17, 21, 23]