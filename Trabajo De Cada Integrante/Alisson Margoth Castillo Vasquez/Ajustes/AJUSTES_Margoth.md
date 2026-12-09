# Ajustes y correcciones — Margoth

| # | Ajuste | Detalle |
|---|---|---|
| 1 | Límite monetario | Con el código nuevo de Jonatan, `sp_asignacion_guardar` valida el pago máximo de 99,999,999.99 (mensaje "El pago calculado supera el límite monetario permitido.") y `sp_asignacion_disponibles` devuelve `pago_estimado` NULL si lo supera |
| 2 | ID fuera de rango | Se agregó `idEnRango` en AsignacionController y MisAsignacionesController para responder 400 y no 500 con IDs gigantes |
| 3 | Ruta de CU-20 separada | Las rutas de mis_asignaciones pasaron a su propio archivo `mis_asignaciones.php` |
| 4 | Archivo SQL equivocado | Se cambió `40_procedimientos_tecnicos` (viejo) por `40_procedimientos_personal_tecnico` |
| 5 | Pantalla "Nueva asignación" | El botón del módulo salía como "Nuevo asignación"; se hizo un botón propio con el texto correcto |

## Observaciones reportadas a Jonatan (no se modificaron sus archivos)
- `TecnicoController.php` del PROYECTO tenía `class UserController`.
- `Security.php`: el vencimiento del token está en `60*60*1000` segundos (1000 horas) y la regla RN-15 dice 2 horas.
- Al rechazar una asignación el estado es "Rechazada" y el caso de uso dice "Pendiente": falta decisión del grupo.
