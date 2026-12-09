# Evidencia de Pruebas de Integración — Módulo de Devolución de equipos (CU-14)
Proyecto: Sistema de Alquiler Audiovisual (Backend PHP Nativo + MySQL)
Módulo evaluado: Devolución de equipos (CU-14)
Herramienta de prueba: Postman (repetición manual de cada caso) y suite automatizada por HTTP
Fecha de ejecución: diciembre de 2026
Estado general: Completado y validado (34 de 34 casos correctos)

## 1. Resumen Ejecutivo
Se ejecutaron los 34 casos de prueba (DEV-1 a DEV-34) del módulo. Cada caso se probó con el token del rol correspondiente (Administrador, Ventas, Bodega y Técnico), verificando los caminos felices, los flujos alternos del caso de uso, las reglas del negocio, el control de acceso por rol (RBAC) y la validación de datos inválidos. Los resultados de la repetición manual en Postman coincidieron con los de la suite automatizada: 34 de 34 casos correctos.

## 2. Matriz de Resultados de Ejecución
| ID Caso | Descripción de la Prueba | Endpoint y Método | Resultado Esperado | Resultado Obtenido | Estado |
|---|---|---|---|---|---|
| DEV-1 a DEV-9 (9) | Control de acceso y métodos: sin token, token inválido, Ventas y Técnico sin acceso, Ventas y Administrador no registran, PUT/DELETE inexistentes. | GET/POST /?route=devolucion | 400 / 401 / 403 / 404 según el caso; 200 para Administrador al listar | Respuestas acordes a la matriz de permisos. | PASS |
| DEV-10 a DEV-15 (6) | Validación del cuerpo: vacío, sin condición, `hay_dano` inválido, daño sin descripción, daño sin fotos y faltante sin descripción. | POST /?route=devolucion | 400 Bad Request | Rechazados con 400 y mensajes descriptivos. | PASS |
| DEV-16 a DEV-24 (9) | Identificadores, reserva (inexistente o Confirmada sin salida), contrato inexistente, código no encontrado y equipo de otra reserva. | GET/POST /?route=devolucion… | 400 Bad Request; 200 al ver el contrato con la salida de cada equipo | Cumplido. | PASS |
| DEV-25 a DEV-31 (7) | Flujo feliz: devolución sin incidentes, devolución repetida rechazada, consulta de la lista, fotos adicionales, devolución con condición distinta a la de salida y reserva lista para liquidar. | POST/GET /?route=devolucion… | 201 / 200 en los casos válidos; 400 en repetidas y foto a lista de salida | Cumplido; al devolver el último equipo la reserva queda lista para liquidar. | PASS |
| DEV-32 a DEV-33 (2) | Devolución con daño y retraso (con fotos) y con faltante y retraso: se generan los incidentes y el cargo por retraso (RN-08); el equipo dañado pasa a mantenimiento correctivo. | POST /?route=devolucion | 201 Created con incidentes | Cumplido. | PASS |
| DEV-34 (1) | Listado general de devoluciones. | GET /?route=devolucion | 200 OK | 200 OK. | PASS |

## 3. Evidencias Destacadas de Respuestas API
Respuestas reales obtenidas con datos de prueba (las listas largas se recortan a 2 elementos).

#### POST `devolucion` — devolución con daño (bodega)
Cuerpo enviado:
```json
{
  "id_reserva": 13,
  "codigo": "OPE-002",
  "condicion": "Danado",
  "accesorios": "Completos",
  "hay_dano": true,
  "descripcion": "Cono roto",
  "fotos": [
    "uploads/dano_ope2.png"
  ]
}
```
Respuesta: **201**
```json
{
  "status": "201",
  "message": "Devolución registrada exitosamente. ID de lista: 30",
  "description": "El recurso se creó correctamente.",
  "data": {
    "id_lista": 30,
    "id_reserva": 13,
    "id_equipo": 11,
    "codigo": "OPE-002",
    "estado_equipo": "Mantenimiento",
    "dias_retraso": 0,
    "incidentes": [
      {
        "id_incidente": 11,
        "tipo": "Dano",
        "descripcion": "Cono roto",
        "dias_retraso": 0,
        "id_cargo": null,
        "cargo_concepto": null,
        "cargo_monto": null
      }
    ],
    "comparacion": {
      "condicion_salida": "Bueno",
      "condicion_devolucion": "Danado",
      "cambio_condicion": true,
      "accesorios_salida": null,
      "accesorios_devolucion": "Completos"
    },
    "fotos_guardadas": 1,
    "equipos_pendientes_de_devolucion": 1,
    "listo_para_liquidar": false,
    "mantenimiento": "El equipo pasó a Mantenimiento y se abrió un correctivo (CU-17)."
  }
}
```

#### POST `devolucion` — devolución sin novedad (bodega)
Cuerpo enviado:
```json
{
  "id_reserva": 13,
  "codigo": "OPE-001",
  "condicion": "Bueno",
  "accesorios": "Completos"
}
```
Respuesta: **201**
```json
{
  "status": "201",
  "message": "Devolución registrada exitosamente. ID de lista: 31",
  "description": "El recurso se creó correctamente.",
  "data": {
    "id_lista": 31,
    "id_reserva": 13,
    "id_equipo": 10,
    "codigo": "OPE-001",
    "estado_equipo": "Disponible",
    "dias_retraso": 0,
    "incidentes": [],
    "comparacion": {
      "condicion_salida": "Bueno",
      "condicion_devolucion": "Bueno",
      "cambio_condicion": false,
      "accesorios_salida": "Cable y estuche",
      "accesorios_devolucion": "Completos"
    },
    "fotos_guardadas": 0,
    "equipos_pendientes_de_devolucion": 0,
    "listo_para_liquidar": true
  }
}
```

#### GET `devolucion/reserva/13` — contrato de devolución (bodega)
Respuesta: **200**
```json
{
  "status": "200",
  "message": "Consulta exitosa.",
  "description": "La solicitud se procesó correctamente.",
  "data": {
    "id_reserva": 13,
    "estado": "En curso",
    "fecha_inicio": "2026-12-15",
    "fecha_fin": "2026-12-17",
    "id_cliente": 10,
    "cliente": "Operaciones de Prueba S.A.",
    "total": "1500.00",
    "anticipo": "450.00",
    "deposito_garantia": "300.00",
    "dias_retraso_hoy": 0,
    "equipos": [
      {
        "id_equipo": 10,
        "codigo": "OPE-001",
        "nombre": "Microfono inalambrico (prueba operacion)",
        "estado_equipo": "Disponible",
        "salida_registrada": 1,
        "devolucion_registrada": 1,
        "condicion_salida": "Bueno",
        "accesorios_salida": "Cable y estuche"
      },
      {
        "id_equipo": 11,
        "codigo": "OPE-002",
        "nombre": "Parlante activo 12 pulgadas (prueba operacion)",
        "estado_equipo": "Mantenimiento",
        "salida_registrada": 1,
        "devolucion_registrada": 1,
        "condicion_salida": "Bueno",
        "accesorios_salida": null
      }
    ],
    "equipos_pendientes_de_devolucion": 0
  }
}
```

## 4. Hallazgos y Observaciones
El frontend exige al menos una foto cuando se marca daño, porque el backend rechaza la devolución sin ella (ver `Ajustes`, fila 11).

## 5. Detalle de todos los casos ejecutados
La columna Token indica el perfil con el que se hizo la petición.

| # | Prueba | Petición | Token | Cuerpo | Esperado | Resultado |
|---|---|---|---|---|---|---|
| DEV-1 | Sin token | `GET ?route=devolucion` | (ninguno) |  | 400 | ✅ 400 |
| DEV-2 | Token inválido | `GET ?route=devolucion` | (inválido) |  | 401 | ✅ 401 |
| DEV-3 | Ventas no puede leer | `GET ?route=devolucion` | Ventas |  | 403 | ✅ 403 |
| DEV-4 | Técnico no puede leer | `GET ?route=devolucion` | Técnico |  | 403 | ✅ 403 |
| DEV-5 | Ventas no puede crear | `POST ?route=devolucion` | Ventas | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 403 | ✅ 403 |
| DEV-6 | Admin no puede crear (solo lee) | `POST ?route=devolucion` | Admin | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 403 | ✅ 403 |
| DEV-7 | Admin puede listar | `GET ?route=devolucion` | Admin |  | 200 | ✅ 200 |
| DEV-8 | PUT no existe | `PUT ?route=devolucion/1` | Bodega | `{}` | 404 | ✅ 404 |
| DEV-9 | DELETE no existe | `DELETE ?route=devolucion/1` | Bodega |  | 404 | ✅ 404 |
| DEV-10 | Body vacío | `POST ?route=devolucion` | Bodega | `{}` | 400 | ✅ 400 |
| DEV-11 | Falta condicion | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001"}` | 400 | ✅ 400 |
| DEV-12 | hay_dano inválido | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable", "hay_dano": "si"}` | 400 | ✅ 400 |
| DEV-13 | Daño sin descripción | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable", "hay_dano": true, "fotos": ["uploads/prueba/a.jpg"]}` | 400 | ✅ 400 |
| DEV-14 | A1: daño sin fotos | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable", "hay_dano": true, "descripcion": "Golpe"}` | 400 | ✅ 400 |
| DEV-15 | Faltante sin descripción | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable", "hay_faltante": true}` | 400 | ✅ 400 |
| DEV-16 | ID de lista no numérico | `GET ?route=devolucion/abc` | Bodega |  | 400 | ✅ 400 |
| DEV-17 | ID de lista inexistente | `GET ?route=devolucion/9999` | Bodega |  | 400 | ✅ 400 |
| DEV-18 | Reserva inexistente | `POST ?route=devolucion` | Bodega | `{"id_reserva": 99999, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 400 | ✅ 400 |
| DEV-19 | Reserva Confirmada (aún sin salida) | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 400 | ✅ 400 |
| DEV-20 | Contrato inexistente | `GET ?route=devolucion/reserva/99999` | Bodega |  | 400 | ✅ 400 |
| DEV-21 | Ver contrato con la lista de salida de cada equipo | `GET ?route=devolucion/reserva/2` | Bodega |  | 200 | ✅ 200 |
| DEV-22 | A2: código no encontrado | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "ZZZ-000", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 400 | ✅ 400 |
| DEV-23 | Equipo de otra reserva | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-005", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 400 | ✅ 400 |
| DEV-24 | Reserva Confirmada sin salida registrada (R2) | `POST ?route=devolucion` | Bodega | `{"id_reserva": 3, "codigo": "OPE-003", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 400 | ✅ 400 |
| DEV-25 | Devolución feliz de OPE-001 (sin incidentes) | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable", "fotos": ["uploads/prueba/dev_ope001.jpg"]}` | 201 | ✅ 201 |
| DEV-26 | A4: reserva sigue En curso por equipo pendiente (no se puede devolver 2 veces) | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 400 | ✅ 400 |
| DEV-27 | Consultar lista de devolución | `GET ?route=devolucion/138` | Admin |  | 200 | ✅ 200 |
| DEV-28 | Foto extra a la devolución | `POST ?route=devolucion/138/foto` | Bodega | `{"ruta": "uploads/prueba/dev_extra.png"}` | 201 | ✅ 201 |
| DEV-29 | Foto a una lista de SALIDA usando la ruta de devolución | `POST ?route=devolucion/133/foto` | Bodega | `{"ruta": "uploads/prueba/x.png"}` | 400 | ✅ 400 |
| DEV-30 | Devolución de OPE-002 con condición distinta a la de salida | `POST ?route=devolucion` | Bodega | `{"id_reserva": 2, "codigo": "OPE-002", "condicion": "Usado", "accesorios": "Solo estuche"}` | 201 | ✅ 201 |
| DEV-31 | R3: devolución feliz y lista para liquidar | `POST ?route=devolucion` | Bodega | `{"id_reserva": 4, "codigo": "OPE-005", "condicion": "Bueno", "accesorios": "Estuche y cable"}` | 201 | ✅ 201 |
| DEV-32 | A1+A3: OPE-006 con daño y retraso (fotos incluidas) | `POST ?route=devolucion` | Bodega | `{"id_reserva": 5, "codigo": "OPE-006", "condicion": "Danado", "accesorios": "Estuche y cable", "hay_dano": true, "descripcion": "Lente rayado y carcasa rota", "fotos": ["uploads/prueba/dano1.jpg", "uploads/prueba/dano2.jpg"]}` | 201 | ✅ 201 |
| DEV-33 | A2: OPE-007 con faltante y retraso | `POST ?route=devolucion` | Bodega | `{"id_reserva": 5, "codigo": "OPE-007", "condicion": "Bueno", "accesorios": "Estuche y cable", "hay_faltante": true, "descripcion": "Falta el control remoto"}` | 201 | ✅ 201 |
| DEV-34 | Listar devoluciones | `GET ?route=devolucion` | Bodega |  | 200 | ✅ 200 |
