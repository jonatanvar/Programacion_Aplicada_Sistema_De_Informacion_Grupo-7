# Evidencia 1 — Desarrollo del backend del módulo de Operación y mantenimiento (Grupo 7)

**Módulo:** 4. Operación y mantenimiento — CU-13 Salida, CU-14 Devolución, CU-15 Liquidación, CU-16 Mantenimiento preventivo, CU-17 Mantenimiento correctivo.

## 1. Qué se construyó
- Arquitectura de 3 capas (Rutas → Controlador → Modelo) con PDO y procedimientos almacenados. El usuario que realiza cada operación se identifica con el JWT: el `id_usuario` sale del token, nunca del cuerpo de la petición.
- 45 procedimientos almacenados (`30_procedimientos_operacion.sql`) y datos de prueba propios (`31_datos_prueba_operacion.sql`, equipos y reservas `OPE-…`).
- Rutas, controladores y modelos de `salida`, `devolucion`, `liquidacion` y `mantenimiento`.
- Reglas del negocio implementadas dentro de los procedimientos y modelos:
  - RN-01 y RN-03: un equipo en mantenimiento o no disponible no puede salir.
  - RN-05: depósito de garantía del 20 %.
  - RN-06: la salida incompleta requiere autorización del Administrador, que queda guardada en bitácora.
  - RN-07: al finalizar un mantenimiento el equipo vuelve a Disponible.
  - RN-08: cargo por retraso en la devolución.
  - RN-09: el cargo por daño no puede superar el costo de adquisición del equipo.
  - RN-16: permisos por rol (Administrador, Ventas, Bodega, Técnico).

## 2. Cómo se probó
1. **Pruebas automatizadas(IA):** 225 casos por HTTP contra un servidor PHP y una base MariaDB propios: caminos felices, flujos alternos, permisos por rol, datos inválidos, identificadores enormes, inyección SQL/XSS, asignación masiva y estados inválidos. Resultado final: 225 de 225 correctos.
2. **Pruebas manuales en Postman:** los mismos casos se repitieron manualmente siguiendo la guía paso a paso de CU-13 a CU-17, con un token por rol. Todos los resultados coincidieron con los esperados.

El detalle de los casos y sus resultados está en la carpeta `Pruebas`; los problemas encontrados y su corrección, en `Ajustes`.
