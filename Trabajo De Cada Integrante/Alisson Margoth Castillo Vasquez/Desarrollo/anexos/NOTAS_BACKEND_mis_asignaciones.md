# NOTAS_BACKEND_mis_asignaciones.md — módulo `mis_asignaciones` (CU-20) — Margoth — 05/12/2026

### mis_asignaciones/rechazar/{id} — PATCH — Estado tras rechazar
- Respuesta real: 200 y la asignación queda **"Rechazada"** (CU-20 A1 dice "vuelve a pendiente"). Pendiente de decisión del grupo.
- Frontend: el técnico ve "Rechazada" y la asignación no suma a sus pagos (el backend la excluye de `mis_asignaciones/pagos`).

### mis_asignaciones — GET — Cuenta sin ficha de técnico
- Un usuario con rol 4 que no esté enlazado a un técnico recibe **400** "Su cuenta no está enlazada a ningún técnico." (no 403 ni 404).
- Frontend: muestra ese mensaje con el botón "Reintentar".

### mis_asignaciones y mis_asignaciones/pagos — dos llamadas
- La lista (`GET mis_asignaciones`) incluye las Rechazadas y `GET mis_asignaciones/pagos` trae los totales; el frontend usa las dos a la vez.

### mis_asignaciones/confirmar y rechazar — PATCH — Evento ya terminado
- Para una asignación Pendiente cuyo evento ya terminó la API responde 400 "El evento ya terminó.". El frontend oculta los botones y muestra "El evento ya terminó".

## Observaciones al frontend base
Ninguna nueva (ver `NOTAS_BACKEND_tecnicos.md`, que cubre el botón "Nuevo" de `crud.js`).
