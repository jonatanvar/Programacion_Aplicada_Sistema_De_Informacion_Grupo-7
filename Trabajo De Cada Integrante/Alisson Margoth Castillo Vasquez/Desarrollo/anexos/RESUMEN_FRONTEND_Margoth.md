# Entrega frontend — Margoth (Técnicos CU-18/19 y Mis asignaciones CU-20)

## Archivos nuevos (copiar a Public/app/)
- js/modulos/tecnicos.js
- js/modulos/mis_asignaciones.js
- docs/NOTAS_BACKEND_tecnicos.md · docs/REGISTRO_tecnicos.md
- docs/NOTAS_BACKEND_mis_asignaciones.md · docs/REGISTRO_mis_asignaciones.md

## Líneas para el menú (shell.js, las pega Jona)
```js
{ id: 'tecnicos', titulo: 'Técnicos', icono: 'bi-headset', roles: [1], modulo: './modulos/tecnicos.js' },
{ id: 'mis_asignaciones', titulo: 'Mis asignaciones', icono: 'bi-clipboard-check', roles: [4], modulo: './modulos/mis_asignaciones.js' },
```

## Qué hace cada pantalla
**Técnicos (Administrador):** pestaña *Técnicos* (lista, buscar, filtrar por especialidad y estado, crear, editar, dar de baja; muestra el aviso de la API si tiene asignaciones futuras, CU-18 A1). Pestaña *Asignaciones* (lista con estado y pago; "Nueva asignación": elegir evento, ver técnicos disponibles con pago estimado y asignar; "Reasignar"; muestra los conflictos de fechas de la API, RN-14).
**Mis asignaciones (Técnico):** totales confirmado/pendiente, lista de eventos con estado y pago, botones Confirmar y Rechazar con confirmación (CU-20).

## Pendiente
- CU-21 Dashboard (módulo `dashboard`).
- Decisión del grupo: al rechazar, ¿"Rechazada" o "Pendiente"? (ver notas).
- Defecto de backend por corregir: pago que no cabe en DECIMAL(10,2) (ver notas).

## Pruebas
Probado en navegador contra una API simulada (misma forma de respuestas que las pruebas reales de Postman): lista, crear con validación, baja con error de la API, asignar, reasignar, confirmar, rol equivocado, celular y error de servidor. **Falta probar con la API real.**
