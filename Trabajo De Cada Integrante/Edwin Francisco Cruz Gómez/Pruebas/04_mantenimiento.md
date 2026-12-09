# Evidencia de Pruebas de Integración — Módulo de Mantenimiento preventivo y correctivo (CU-16 y CU-17)
Proyecto: Sistema de Alquiler Audiovisual (Backend PHP Nativo + MySQL)
Módulo evaluado: Mantenimiento preventivo y correctivo (CU-16 y CU-17)
Herramienta de prueba: Postman (repetición manual de cada caso) y suite automatizada por HTTP
Fecha de ejecución: diciembre de 2026
Estado general: Completado y validado (80 de 80 casos correctos)

## 1. Resumen Ejecutivo
Se ejecutaron los 80 casos de prueba (MAN-1 a MAN-79) del módulo. Cada caso se probó con el token del rol correspondiente (Administrador, Ventas, Bodega y Técnico), verificando los caminos felices, los flujos alternos del caso de uso, las reglas del negocio, el control de acceso por rol (RBAC) y la validación de datos inválidos. Los resultados de la repetición manual en Postman coincidieron con los de la suite automatizada: 80 de 80 casos correctos.

## 2. Matriz de Resultados de Ejecución
| ID Caso | Descripción de la Prueba | Endpoint y Método | Resultado Esperado | Resultado Obtenido | Estado |
|---|---|---|---|---|---|
| MAN-1 a MAN-10 (10) | Control de acceso: sin token, token inválido, Ventas y Técnico sin acceso, Bodega puede leer pero no programa preventivos, no cancela, no da de baja y no inicia. | GET/POST/DELETE/PATCH /?route=mantenimiento… | 400 / 401 / 403; 200 Bodega al leer | Respuestas acordes a la matriz de permisos. | PASS |
| MAN-11 a MAN-23 (13) | Validación al programar: cuerpo vacío, tipo, equipo, criterio, criterio por uso sin límite de días, fechas con formato inválido, inexistentes, inicio posterior al fin o en el pasado, proveedor, id no numérico o inexistente. | POST /?route=mantenimiento | 400 Bad Request | Rechazados con 400 y mensajes descriptivos. | PASS |
| MAN-24 a MAN-29 (6) | CU-16: programar preventivo por fecha y por uso; el equipo queda bloqueado en esas fechas; si choca con una reserva el sistema propone otra fecha; no se cruza con otro mantenimiento ni con un equipo ya en mantenimiento. | POST /?route=mantenimiento | 201 en válidos; 400 en choques | Cumplido. | PASS |
| MAN-30 a MAN-35 (7) | Edición (PUT): sin campos, fecha inválida, Bodega no edita preventivos, mover el preventivo a otras fechas y no moverlo sobre una reserva. | PUT /?route=mantenimiento/{id} | 200 / 400 / 403 según el caso | Cumplido. | PASS |
| MAN-36 a MAN-45 (10) | Ciclo del preventivo: iniciar solo en la fecha, finalizar solo si se inició, cancelar (baja lógica), no modificar un cancelado, iniciar deja el equipo en Mantenimiento (RN-01) y finalizar lo deja Disponible; Bodega no finaliza preventivos. | PATCH/DELETE /?route=mantenimiento… | 200 en transiciones válidas; 400 / 403 en las demás | Cumplido. | PASS |
| MAN-46 a MAN-52 (7) | CU-17: correctivo sin falla, con fecha futura, equipo Disponible o con correctivo ya abierto; Bodega registra el correctivo y completa proveedor y falla. | POST/PUT /?route=mantenimiento | 201 / 200 en válidos; 400 en inválidos | Cumplido. | PASS |
| MAN-53 a MAN-61 (9) | Finalizar un correctivo: costo negativo, no numérico, ausente, fecha futura o anterior al ingreso; límite de costo (el costo mayor al de adquisición lo autoriza solo el Administrador); equipo Disponible al finalizar (RN-07); no finalizar dos veces. | PATCH /?route=mantenimiento/finalizar/{id} | 200 en válidos; 400 / 403 en los demás | Cumplido. | PASS |
| MAN-62 a MAN-66 (5) | Baja del equipo desde un correctivo: motivo obligatorio, bloqueada si hay reservas Confirmadas pendientes, no repetible y un equipo dado de baja no admite preventivo. | PATCH /?route=mantenimiento/baja/{id} | 200 en válido; 400 en los demás | Cumplido. | PASS |
| MAN-67 a MAN-69 (3) | Historial del equipo con costo acumulado; equipo inexistente e id no numérico. | GET /?route=mantenimiento/equipo/{id} | 200 / 400 | Cumplido. | PASS |
| MAN-70 a MAN-75 (6) | Proveedores: listar, Ventas sin acceso, registrar, duplicado, sin nombre y correo inválido. | GET/POST /?route=mantenimiento/proveedor | 200 / 201 en válidos; 403 / 400 en los demás | Cumplido. | PASS |
| MAN-76 a MAN-79 (4) | Listado, consulta por id, ruta inexistente e integración: el correctivo abierto por una devolución con daño aparece en la lista y se finaliza. | GET/POST/PATCH /?route=mantenimiento… | 200 / 404 | Cumplido. | PASS |

## 3. Evidencias Destacadas de Respuestas API
Respuestas reales obtenidas con datos de prueba (las listas largas se recortan a 2 elementos).

#### GET `mantenimiento` — listar mantenimientos (admin)
Respuesta: **200**
```json
{
  "status": "200",
  "message": "Consulta exitosa.",
  "description": "La solicitud se procesó correctamente.",
  "data": [
    {
      "id_mantenimiento": 66,
      "id_equipo": 11,
      "codigo": "OPE-002",
      "equipo": "Parlante activo 12 pulgadas (prueba operacion)",
      "tipo": "Correctivo",
      "criterio": null,
      "dias_uso_limite": null,
      "fecha_inicio": "2026-12-05",
      "fecha_fin": null,
      "costo": "0.00",
      "estado": "En proceso",
      "id_proveedor": null,
      "proveedor": null
    },
    {
      "id_mantenimiento": 62,
      "id_equipo": 20,
      "codigo": "OPE-011",
      "equipo": "Subwoofer 18 pulgadas (prueba operacion)",
      "tipo": "Correctivo",
      "criterio": null,
      "dias_uso_limite": null,
      "fecha_inicio": "2026-11-20",
      "fecha_fin": null,
      "costo": "0.00",
      "estado": "En proceso",
      "id_proveedor": null,
      "proveedor": null
    }
  ]
}
```

#### GET `mantenimiento/equipo/18` — historial del equipo (admin)
Respuesta: **200**
```json
{
  "status": "200",
  "message": "Consulta exitosa.",
  "description": "La solicitud se procesó correctamente.",
  "data": {
    "id_equipo": 18,
    "codigo": "OPE-009",
    "nombre": "Consola de audio pequena (prueba operacion)",
    "estado": "Mantenimiento",
    "costo_adquisicion": "500.00",
    "dias_uso_acumulados": 0,
    "costo_acumulado": "0.00",
    "total_mantenimientos": 1,
    "mantenimientos": [
      {
        "id_mantenimiento": 60,
        "tipo": "Correctivo",
        "criterio": null,
        "dias_uso_limite": null,
        "fecha_inicio": "2026-11-20",
        "fecha_fin": null,
        "falla": "[PRUEBA-OP] Canal 3 sin senal",
        "costo": "0.00",
        "estado": "En proceso",
        "id_proveedor": null,
        "proveedor": null
      }
    ]
  }
}
```

#### POST `mantenimiento` — programar preventivo (admin)
Cuerpo enviado:
```json
{
  "tipo": "Preventivo",
  "id_equipo": 17,
  "criterio": "Fecha",
  "fecha_inicio": "2026-12-20",
  "fecha_fin": "2026-12-21",
  "observaciones": "Revision general"
}
```
Respuesta: **201**
```json
{
  "status": "201",
  "message": "Mantenimiento preventivo programado exitosamente. El equipo queda bloqueado en esas fechas.",
  "description": "El recurso se creó correctamente.",
  "data": {
    "id_mantenimiento": 67,
    "id_equipo": 17,
    "codigo": "OPE-008",
    "equipo": "Tarima modular 2x2 m (prueba operacion)",
    "estado_equipo": "Disponible",
    "costo_adquisicion": "1800.00",
    "dias_uso_acumulados": 0,
    "tipo": "Preventivo",
    "criterio": "Fecha",
    "dias_uso_limite": null,
    "fecha_inicio": "2026-12-20",
    "fecha_fin": "2026-12-21",
    "falla": "Revision general",
    "costo": "0.00",
    "estado": "Programado",
    "id_proveedor": null,
    "proveedor": null
  }
}
```

#### PATCH `mantenimiento/finalizar/60` — finalizar correctivo (bodega)
Cuerpo enviado:
```json
{
  "costo": 400
}
```
Respuesta: **200**
```json
{
  "status": "200",
  "message": "Mantenimiento finalizado; el equipo quedo Disponible.",
  "description": "La solicitud se procesó correctamente.",
  "data": {
    "id_mantenimiento": 60,
    "id_equipo": 18,
    "codigo": "OPE-009",
    "equipo": "Consola de audio pequena (prueba operacion)",
    "estado_equipo": "Disponible",
    "costo_adquisicion": "500.00",
    "dias_uso_acumulados": 0,
    "tipo": "Correctivo",
    "criterio": null,
    "dias_uso_limite": null,
    "fecha_inicio": "2026-11-20",
    "fecha_fin": "2026-12-05",
    "falla": "[PRUEBA-OP] Canal 3 sin senal",
    "costo": "400.00",
    "estado": "Finalizado",
    "id_proveedor": null,
    "proveedor": null
  }
}
```

## 4. Hallazgos y Observaciones
Las fechas límite extremas (por ejemplo `9999-12-31`) se reportaron como observación de validación (ver `Ajustes`, fila 7). Los identificadores mayores al máximo entero, que producían error 500, se corrigieron con `idEnRango()` (fila 6).

## 5. Detalle de todos los casos ejecutados
La columna Token indica el perfil con el que se hizo la petición.

| # | Prueba | Petición | Token | Cuerpo | Esperado | Resultado |
|---|---|---|---|---|---|---|
| MAN-1 | Sin token | `GET ?route=mantenimiento` | (ninguno) |  | 400 | ✅ 400 |
| MAN-2 | Token inválido | `GET ?route=mantenimiento` | (inválido) |  | 401 | ✅ 401 |
| MAN-3 | Ventas sin acceso (leer) | `GET ?route=mantenimiento` | Ventas |  | 403 | ✅ 403 |
| MAN-4 | Ventas sin acceso (crear) | `POST ?route=mantenimiento` | Ventas | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 403 | ✅ 403 |
| MAN-5 | Técnico sin acceso | `GET ?route=mantenimiento` | Técnico |  | 403 | ✅ 403 |
| MAN-6 | Bodega puede leer | `GET ?route=mantenimiento` | Bodega |  | 200 | ✅ 200 |
| MAN-7 | CU-16: Bodega no programa preventivos | `POST ?route=mantenimiento` | Bodega | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 403 | ✅ 403 |
| MAN-8 | Bodega no cancela (DELETE) | `DELETE ?route=mantenimiento/1` | Bodega |  | 403 | ✅ 403 |
| MAN-9 | Bodega no da de baja | `PATCH ?route=mantenimiento/baja/1` | Bodega | `{"motivo": "x"}` | 403 | ✅ 403 |
| MAN-10 | Bodega no inicia | `PATCH ?route=mantenimiento/iniciar/1` | Bodega |  | 403 | ✅ 403 |
| MAN-11 | Body vacío | `POST ?route=mantenimiento` | Admin | `{}` | 400 | ✅ 400 |
| MAN-12 | Tipo inválido | `POST ?route=mantenimiento` | Admin | `{"tipo": "Otro", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-13 | Falta id_equipo | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-14 | Equipo inexistente | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 99999, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-15 | Criterio inválido | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Mensual", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-16 | Criterio Uso sin dias_uso_limite | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Uso", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-17 | Fecha con formato inválido | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "05/12/2026", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-18 | Fecha inexistente (31 de nov) | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-11-31", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-19 | Inicio posterior al fin | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-09", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-20 | Inicio en el pasado | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-01-01", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-21 | Proveedor inexistente | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general", "id_proveedor": 99999}` | 400 | ✅ 400 |
| MAN-22 | ID no numérico | `GET ?route=mantenimiento/abc` | Admin |  | 400 | ✅ 400 |
| MAN-23 | ID inexistente | `GET ?route=mantenimiento/99999` | Admin |  | 400 | ✅ 400 |
| MAN-24 | CU-16: programar preventivo por fecha | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 201 | ✅ 201 |
| MAN-25 | El equipo queda bloqueado en esas fechas (CU-05 verificar) | `GET ?route=equipo/verificar/equipo/17/2026-12-06/2026-12-06` | Admin |  | 200 | ✅ 200 |
| MAN-26 | A1: choca con reserva -> propone otra fecha | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 10, "criterio": "Fecha", "fecha_inicio": "2026-12-16", "fecha_fin": "2026-12-16", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-27 | Se cruza con otro mantenimiento del mismo equipo | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-06", "fecha_fin": "2026-12-09", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-28 | A2: equipo ya en mantenimiento | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 18, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-29 | Preventivo por uso (30 días de uso) | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Uso", "fecha_inicio": "2027-03-01", "fecha_fin": "2027-03-02", "observaciones": "Revisión general", "dias_uso_limite": 30}` | 201 | ✅ 201 |
| MAN-30 | PUT sin campos | `PUT ?route=mantenimiento/286` | Admin | `{}` | 400 | ✅ 400 |
| MAN-31 | PUT con fecha inválida | `PUT ?route=mantenimiento/286` | Admin | `{"fecha_inicio": "mañana"}` | 400 | ✅ 400 |
| MAN-32 | Bodega no edita preventivo | `PUT ?route=mantenimiento/286` | Bodega | `{"falla": "x"}` | 403 | ✅ 403 |
| MAN-33 | PUT: mover el preventivo a otras fechas | `PUT ?route=mantenimiento/286` | Admin | `{"fecha_inicio": "2026-12-10", "fecha_fin": "2026-12-11"}` | 200 | ✅ 200 |
| MAN-34 | Preventivo de OPE-001 en fechas libres | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 10, "criterio": "Fecha", "fecha_inicio": "2026-12-25", "fecha_fin": "2026-12-26", "observaciones": "Revisión general"}` | 201 | ✅ 201 |
| MAN-34b | PUT que mueve el preventivo sobre una reserva | `PUT ?route=mantenimiento/288` | Admin | `{"fecha_inicio": "2026-12-16", "fecha_fin": "2026-12-16"}` | 400 | ✅ 400 |
| MAN-35 | PUT de mantenimiento inexistente | `PUT ?route=mantenimiento/99999` | Admin | `{"falla": "x"}` | 400 | ✅ 400 |
| MAN-36 | Iniciar antes de la fecha programada | `PATCH ?route=mantenimiento/iniciar/286` | Admin |  | 400 | ✅ 400 |
| MAN-37 | Finalizar sin haber iniciado | `PATCH ?route=mantenimiento/finalizar/286` | Admin | `{"costo": 10}` | 400 | ✅ 400 |
| MAN-38 | DELETE = baja lógica: Admin cancela el preventivo programado | `DELETE ?route=mantenimiento/286` | Admin |  | 200 | ✅ 200 |
| MAN-39 | Cancelar otra vez | `DELETE ?route=mantenimiento/286` | Admin |  | 400 | ✅ 400 |
| MAN-40 | No se puede modificar un mantenimiento cancelado | `PUT ?route=mantenimiento/286` | Admin | `{"falla": "x"}` | 400 | ✅ 400 |
| MAN-41 | Preventivo que empieza hoy | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 17, "criterio": "Fecha", "fecha_inicio": "2026-12-02", "fecha_fin": "2026-12-04", "observaciones": "Revisión general"}` | 201 | ✅ 201 |
| MAN-42 | Iniciar: el equipo pasa a Mantenimiento (RN-01) | `PATCH ?route=mantenimiento/iniciar/289` | Admin |  | 200 | ✅ 200 |
| MAN-43 | Iniciar otra vez | `PATCH ?route=mantenimiento/iniciar/289` | Admin |  | 400 | ✅ 400 |
| MAN-44 | Bodega no finaliza un preventivo | `PATCH ?route=mantenimiento/finalizar/289` | Bodega | `{"costo": 150}` | 403 | ✅ 403 |
| MAN-45 | Admin finaliza el preventivo: equipo Disponible | `PATCH ?route=mantenimiento/finalizar/289` | Admin | `{"costo": 150}` | 200 | ✅ 200 |
| MAN-46 | CU-17 precondición: equipo Disponible no admite correctivo | `POST ?route=mantenimiento` | Bodega | `{"tipo": "Correctivo", "id_equipo": 12, "falla": "No enciende"}` | 400 | ✅ 400 |
| MAN-47 | Correctivo sin falla | `POST ?route=mantenimiento` | Bodega | `{"tipo": "Correctivo", "id_equipo": 12, "falla": ""}` | 400 | ✅ 400 |
| MAN-48 | Correctivo con fecha futura | `POST ?route=mantenimiento` | Bodega | `{"tipo": "Correctivo", "id_equipo": 12, "falla": "No enciende", "fecha_inicio": "2030-01-01"}` | 400 | ✅ 400 |
| MAN-49 | Equipo con correctivo ya abierto | `POST ?route=mantenimiento` | Bodega | `{"tipo": "Correctivo", "id_equipo": 18, "falla": "No enciende"}` | 400 | ✅ 400 |
| MAN-50 | Bodega registra correctivo (equipo en Mantenimiento sin correctivo abierto) | `POST ?route=mantenimiento` | Bodega | `{"tipo": "Correctivo", "id_equipo": 12, "falla": "No enciende", "id_proveedor": 1}` | 201 | ✅ 201 |
| MAN-51 | Bodega completa proveedor y falla del correctivo abierto (PUT) | `PUT ?route=mantenimiento/280` | Bodega | `{"id_proveedor": 1, "falla": "Canal 3 sin señal; se envía al taller"}` | 200 | ✅ 200 |
| MAN-52 | PUT con proveedor inexistente | `PUT ?route=mantenimiento/280` | Bodega | `{"id_proveedor": 99999}` | 400 | ✅ 400 |
| MAN-53 | Finalizar con costo negativo | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{"costo": -1}` | 400 | ✅ 400 |
| MAN-54 | Finalizar con costo no numérico | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{"costo": "abc"}` | 400 | ✅ 400 |
| MAN-55 | Finalizar sin costo | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{}` | 400 | ✅ 400 |
| MAN-56 | Finalizar con fecha futura | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{"costo": 10, "fecha_fin": "2030-01-01"}` | 400 | ✅ 400 |
| MAN-57 | Finalizar con salida anterior al ingreso | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{"costo": 10, "fecha_fin": "2026-11-01"}` | 400 | ✅ 400 |
| MAN-58 | A2: costo 600 > límite 500 (Bodega) requiere Administrador | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{"costo": 600}` | 403 | ✅ 403 |
| MAN-59 | Bodega finaliza con costo 400: equipo Disponible (RN-07) | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{"costo": 400}` | 200 | ✅ 200 |
| MAN-60 | Finalizar un mantenimiento ya finalizado | `PATCH ?route=mantenimiento/finalizar/280` | Bodega | `{"costo": 400}` | 400 | ✅ 400 |
| MAN-61 | A2: el Administrador autoriza costo 8000 > límite 7500 | `PATCH ?route=mantenimiento/finalizar/279` | Admin | `{"costo": 8000, "fecha_fin": "2026-11-27"}` | 200 | ✅ 200 |
| MAN-62 | Baja sin motivo | `PATCH ?route=mantenimiento/baja/281` | Admin | `{}` | 400 | ✅ 400 |
| MAN-63 | A1: baja bloqueada por reserva Confirmada pendiente | `PATCH ?route=mantenimiento/baja/282` | Admin | `{"motivo": "No se puede reparar"}` | 400 | ✅ 400 |
| MAN-64 | A1: Administrador da de baja el equipo (reparación no viable) | `PATCH ?route=mantenimiento/baja/281` | Admin | `{"motivo": "Costo de reparación mayor al valor del equipo"}` | 200 | ✅ 200 |
| MAN-65 | Baja otra vez | `PATCH ?route=mantenimiento/baja/281` | Admin | `{"motivo": "x"}` | 400 | ✅ 400 |
| MAN-66 | Equipo dado de baja no admite preventivo | `POST ?route=mantenimiento` | Admin | `{"tipo": "Preventivo", "id_equipo": 19, "criterio": "Fecha", "fecha_inicio": "2026-12-05", "fecha_fin": "2026-12-07", "observaciones": "Revisión general"}` | 400 | ✅ 400 |
| MAN-67 | Historial del equipo con costo acumulado | `GET ?route=mantenimiento/equipo/18` | Bodega |  | 200 | ✅ 200 |
| MAN-68 | Historial: equipo inexistente | `GET ?route=mantenimiento/equipo/99999` | Bodega |  | 400 | ✅ 400 |
| MAN-69 | Historial: ID no numérico | `GET ?route=mantenimiento/equipo/abc` | Bodega |  | 400 | ✅ 400 |
| MAN-70 | Listar proveedores | `GET ?route=mantenimiento/proveedor` | Bodega |  | 200 | ✅ 200 |
| MAN-71 | Ventas no ve proveedores | `GET ?route=mantenimiento/proveedor` | Ventas |  | 403 | ✅ 403 |
| MAN-72 | Registrar proveedor | `POST ?route=mantenimiento/proveedor` | Bodega | `{"nombre": "Reparaciones Express", "telefono": "2233-4455", "correo": "info@prueba.test"}` | 201 | ✅ 201 |
| MAN-73 | Proveedor duplicado | `POST ?route=mantenimiento/proveedor` | Bodega | `{"nombre": "Reparaciones Express"}` | 400 | ✅ 400 |
| MAN-74 | Proveedor sin nombre | `POST ?route=mantenimiento/proveedor` | Bodega | `{"telefono": "1"}` | 400 | ✅ 400 |
| MAN-75 | Proveedor con correo inválido | `POST ?route=mantenimiento/proveedor` | Bodega | `{"nombre": "Otro", "correo": "no-es-correo"}` | 400 | ✅ 400 |
| MAN-76 | Listar mantenimientos | `GET ?route=mantenimiento` | Admin |  | 200 | ✅ 200 |
| MAN-77 | Consultar uno | `GET ?route=mantenimiento/280` | Admin |  | 200 | ✅ 200 |
| MAN-78 | Ruta inexistente | `POST ?route=mantenimiento/280` | Admin | `{}` | 404 | ✅ 404 |
| MAN-79 | Integración: el correctivo abierto por la devolución aparece y se finaliza | `PATCH ?route=mantenimiento/finalizar/298` | Bodega | `{"costo": 2500, "id_proveedor": 2}` | 200 | ✅ 200 |
