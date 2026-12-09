# Evidencia 2 — Frontend (Técnicos y Mis asignaciones)

## Archivos nuevos
- `js/modulos/tecnicos.js`: pantalla del Administrador con 2 pestañas, **Técnicos** (lista, crear, editar, dar de baja) y **Asignaciones** (lista, nueva asignación, reasignar).
- `js/modulos/mis_asignaciones.js`: pantalla del Técnico con totales de pago y botones Confirmar / Rechazar.
- `docs/NOTAS_BACKEND_*.md` y `docs/REGISTRO_*.md` de cada módulo (en `anexos/`).

## Líneas de menú entregadas a Jonatan
```js
{ id: 'tecnicos', titulo: 'Técnicos', icono: 'bi-headset', roles: [1], modulo: './modulos/tecnicos.js' },
{ id: 'mis_asignaciones', titulo: 'Mis asignaciones', icono: 'bi-clipboard-check', roles: [4], modulo: './modulos/mis_asignaciones.js' },
```

## Cumplimiento de la guía del frontend
- Solo se crearon archivos nuevos; no se modificó ningún archivo compartido.
- Sin `innerHTML` con datos de la API; sin `console.log` de tokens.
- Se usan los helpers `api.js`, `ui.js` y `crud.js` del proyecto.

## Verificación
Probado en el navegador contra la API real (PHP + MySQL) en la PC de la autora: carga de listas, crear, editar, asignar, confirmar y rechazar, con los roles Administrador y Técnico. Jonatan respondió "Excelente" al recibir la entrega.
