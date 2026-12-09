# Evidencia 1 — Backend (Ciclo 5: Personal técnico)
Autora: Alisson Margoth Castillo Vásquez — Grupo #7 — DIA 117

## Casos de uso hechos
- CU-18 Gestionar técnicos
- CU-19 Asignar técnicos a eventos
- CU-20 Mis asignaciones y pagos

## Archivos creados (nuevos)
| Capa | Archivos |
|---|---|
| Base de datos | `40_procedimientos_personal_tecnico.sql` (17 procedimientos), `41_datos_prueba_personal_tecnico.sql` |
| Modelos | TecnicoModel, AsignacionModel, MisAsignacionesModel |
| Controladores | TecnicoController, AsignacionController, MisAsignacionesController |
| Rutas | tecnico.php (CU-18), asignacion.php (CU-19), mis_asignaciones.php (CU-20) |

## Procedimientos almacenados (17)
sp_tecnico_listar, sp_tecnico_obtener_por_id, sp_tecnico_especialidades, sp_tecnico_especialidad_existe, sp_tecnico_usuario_validar, sp_tecnico_asignaciones_futuras, sp_tecnico_registrar, sp_tecnico_actualizar, sp_tecnico_baja, sp_asignacion_eventos, sp_asignacion_evento_obtener, sp_asignacion_disponibles, sp_asignacion_listar, sp_asignacion_guardar, sp_asignacion_mi_tecnico, sp_asignacion_mis_listar, sp_asignacion_responder.

## Reglas del negocio aplicadas
- RN-14: un técnico no puede tener dos eventos con fechas que se cruzan.
- Pago = tarifa por día × días del evento, con límite monetario máximo.
- Solo el Administrador gestiona técnicos y asignaciones; el Técnico solo ve y responde las suyas.
- Baja lógica del técnico; no se puede dar de baja con asignaciones futuras.

## Entrega
Los archivos se entregaron a Jonatan, quien los integró al proyecto. Los scripts SQL se corrieron dos veces seguidas sin errores. Detalle completo en `anexos/RESUMEN_Margoth.txt`.

## Observaciones reportadas al grupo
- Al rechazar una asignación queda "Rechazada"; el caso de uso dice "vuelve a pendiente". Pendiente de decisión del grupo.
- En el PROYECTO integrado, `TecnicoController.php` tenía el nombre de clase `UserController` (error de integración reportado a Jonatan).
