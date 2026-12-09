# Evidencia de Pruebas de Integración — Módulo de Salida de equipos (CU-13)
Proyecto: Sistema de Alquiler Audiovisual (Backend PHP Nativo + MySQL)
Módulo evaluado: Salida de equipos (CU-13)
Herramienta de prueba: Postman (repetición manual de cada caso) y suite automatizada por HTTP
Fecha de ejecución: diciembre de 2026
Estado general: Completado y validado (44 de 44 casos correctos)

## 1. Resumen Ejecutivo
Se ejecutaron los 44 casos de prueba (SAL-1 a SAL-44) del módulo. Cada caso se probó con el token del rol correspondiente (Administrador, Ventas, Bodega y Técnico), verificando los caminos felices, los flujos alternos del caso de uso, las reglas del negocio, el control de acceso por rol (RBAC) y la validación de datos inválidos. Los resultados de la repetición manual en Postman coincidieron con los de la suite automatizada: 44 de 44 casos correctos.

## 2. Matriz de Resultados de Ejecución
| ID Caso | Descripción de la Prueba | Endpoint y Método | Resultado Esperado | Resultado Obtenido | Estado |
|---|---|---|---|---|---|
| SAL-1 a SAL-4 (4) | Control de acceso a la lectura: sin token, token inválido, Ventas y Técnico. | GET /?route=salida | 400 sin token, 401 token inválido, 403 Ventas y Técnico | Respuestas acordes a la matriz de permisos. | PASS |
| SAL-5 a SAL-10 (6) | Permisos de escritura (solo Bodega registra; Administrador solo lee) y métodos no permitidos (PUT/DELETE: el historial es inmutable). | POST /?route=salida; PUT/DELETE /?route=salida/{id} | 403 para Ventas y Administrador; 200 para listar; 404 en PUT y DELETE | Cumplido en todos los casos. | PASS |
| SAL-11 a SAL-19 (9) | Validación del cuerpo: vacío, sin condición, condición de más de 20 caracteres, sin equipo, id no numérico, foto con extensión inválida o ruta peligrosa (..) y salida sin firma del cliente. | POST /?route=salida | 400 Bad Request | Rechazados con 400 y mensaje descriptivo. | PASS |
| SAL-20 a SAL-26 (7) | Identificadores y datos inexistentes: lista, reserva, contrato, código de equipo no encontrado, equipo que no pertenece a la reserva y reserva Cancelada. | GET/POST /?route=salida… | 400 Bad Request | Rechazados con 400 sin errores 500. | PASS |
| SAL-27 a SAL-34 (8) | Flujo feliz: consultar contrato, registrar la salida de OPE-001 con 2 fotos, rechazo de la misma salida repetida, salida del segundo equipo con la reserva ya En curso, consulta de la lista y manejo de fotos adicionales. | GET/POST /?route=salida… | 200 / 201 en los casos válidos; 400 en repetida y lista inexistente; 403 si el Administrador agrega foto | Cumplido; la reserva pasa a En curso con la primera salida. | PASS |
| SAL-35 (1) | RN-01: un equipo en mantenimiento no puede salir. | POST /?route=salida | 400 Bad Request | 400 con aviso a Ventas para ofrecer una alternativa. | PASS |
| SAL-36 a SAL-43 (8) | RN-06: salida incompleta. Sin autorización no sale; solo el Administrador autoriza (con motivo); con la autorización sale el equipo disponible y el que está en mantenimiento sigue bloqueado. | POST /?route=salida/autorizar/{id} | 400 sin autorización; 403 Bodega; 400 sin motivo; 200 Admin; 201 salida autorizada | Cumplido; la autorización queda registrada con el usuario del token. | PASS |
| SAL-44 (1) | Listado general de salidas. | GET /?route=salida | 200 OK | 200 OK. | PASS |

## 3. Evidencias Destacadas de Respuestas API
Respuestas reales obtenidas con datos de prueba (las listas largas se recortan a 2 elementos).

#### GET `salida/reserva/13` — contrato antes de la salida (bodega)
Respuesta: **200**
```json
{
  "status": "200",
  "message": "Consulta exitosa.",
  "description": "La solicitud se procesó correctamente.",
  "data": {
    "id_reserva": 13,
    "estado": "Confirmada",
    "fecha_inicio": "2026-12-15",
    "fecha_fin": "2026-12-17",
    "id_cliente": 10,
    "cliente": "Operaciones de Prueba S.A.",
    "total": "1500.00",
    "anticipo": "450.00",
    "deposito_garantia": "300.00",
    "equipos": [
      {
        "id_equipo": 10,
        "codigo": "OPE-001",
        "nombre": "Microfono inalambrico (prueba operacion)",
        "estado_equipo": "Disponible",
        "salida_registrada": 0
      },
      {
        "id_equipo": 11,
        "codigo": "OPE-002",
        "nombre": "Parlante activo 12 pulgadas (prueba operacion)",
        "estado_equipo": "Disponible",
        "salida_registrada": 0
      }
    ],
    "equipos_sin_salida": 2,
    "equipos_no_disponibles": [],
    "salida_incompleta_autorizada": false
  }
}
```

#### POST `salida` — salida normal (bodega)
Cuerpo enviado:
```json
{
  "id_reserva": 13,
  "codigo": "OPE-001",
  "condicion": "Bueno",
  "accesorios": "Cable y estuche",
  "observaciones": "Entrega ok",
  "fotos": [
    "uploads/sal_ope1.jpg"
  ],
  "firma_cliente": true
}
```
Respuesta: **201**
```json
{
  "status": "201",
  "message": "Salida registrada exitosamente. ID de lista: 28",
  "description": "El recurso se creó correctamente.",
  "data": {
    "id_lista": 28,
    "id_reserva": 13,
    "id_equipo": 10,
    "codigo": "OPE-001",
    "estado_equipo": "Alquilado",
    "estado_reserva": "En curso",
    "fotos_guardadas": 1,
    "equipos_pendientes_de_salida": 1
  }
}
```

#### POST `salida` — equipo en mantenimiento (bodega)
Cuerpo enviado:
```json
{
  "id_reserva": 14,
  "codigo": "OPE-004",
  "condicion": "Bueno",
  "firma_cliente": true
}
```
Respuesta: **400**
```json
{
  "status": "400",
  "message": "El equipo OPE-004 está en Mantenimiento y no puede salir. Se dejó aviso a Ventas para ofrecer una alternativa.",
  "description": "La solicitud está mal formada o le faltan datos requeridos.",
  "data": ""
}
```

#### POST `salida/autorizar/14` — autorizar salida incompleta (admin)
Cuerpo enviado:
```json
{
  "motivo": "Cliente acepta evento sin cabeza movil"
}
```
Respuesta: **200**
```json
{
  "status": "200",
  "message": "Salida incompleta autorizada. Bodega ya puede registrar la salida.",
  "description": "La solicitud se procesó correctamente.",
  "data": ""
}
```

## 4. Hallazgos y Observaciones
No se registraron hallazgos nuevos en este módulo. Las rutas de foto absolutas y la cantidad de fotos por `/foto` se reportaron como observación de seguridad (ver `Ajustes`, fila 7).

## 5. Detalle de todos los casos ejecutados
La columna Token indica el perfil con el que se hizo la petición.

| # | Prueba | Petición | Token | Cuerpo | Esperado | Resultado |
|---|---|---|---|---|---|---|
| SAL-1 | Sin token | `GET ?route=salida` | (ninguno) |  | 400 | ✅ 400 |
| SAL-2 | Token inválido | `GET ?route=salida` | (inválido) |  | 401 | ✅ 401 |
| SAL-3 | Ventas no puede leer | `GET ?route=salida` | Ventas |  | 403 | ✅ 403 |
| SAL-4 | Técnico no puede leer | `GET ?route=salida` | Técnico |  | 403 | ✅ 403 |
| SAL-5 | Ventas no puede crear | `POST ?route=salida` | Ventas | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 403 | ✅ 403 |
| SAL-6 | Admin no puede crear (solo lee) | `POST ?route=salida` | Admin | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 403 | ✅ 403 |
| SAL-7 | Admin puede listar | `GET ?route=salida` | Admin |  | 200 | ✅ 200 |
| SAL-8 | Bodega puede listar | `GET ?route=salida` | Bodega |  | 200 | ✅ 200 |
| SAL-9 | PUT no existe (historial inmutable) | `PUT ?route=salida/1` | Bodega | `{}` | 404 | ✅ 404 |
| SAL-10 | DELETE no existe | `DELETE ?route=salida/1` | Bodega |  | 404 | ✅ 404 |
| SAL-11 | Body vacío | `POST ?route=salida` | Bodega | `{}` | 400 | ✅ 400 |
| SAL-12 | Falta condicion | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-13 | Condición > 20 caracteres | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "xxxxxxxxxxxxxxxxxxxxx", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-14 | Sin equipo (ni código ni id) | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-15 | id_reserva no numérico | `POST ?route=salida` | Bodega | `{"id_reserva": "abc", "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-16 | Foto con extensión inválida | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["virus.exe"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-17 | Foto con ruta peligrosa (..) | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["../../etc/passwd.jpg"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-18 | A4: cliente no firma | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": false}` | 400 | ✅ 400 |
| SAL-19 | A4: sin campo firma | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"]}` | 400 | ✅ 400 |
| SAL-20 | ID de lista no numérico | `GET ?route=salida/abc` | Bodega |  | 400 | ✅ 400 |
| SAL-21 | ID de lista inexistente | `GET ?route=salida/9999` | Bodega |  | 400 | ✅ 400 |
| SAL-22 | Reserva inexistente | `POST ?route=salida` | Bodega | `{"id_reserva": 99999, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-23 | Consultar contrato inexistente | `GET ?route=salida/reserva/99999` | Bodega |  | 400 | ✅ 400 |
| SAL-24 | A2: código no encontrado | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "NOEXISTE-99", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-25 | Equipo que no pertenece a la reserva | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-005", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-26 | Reserva Cancelada no puede salir | `POST ?route=salida` | Bodega | `{"id_reserva": 7, "codigo": "OPE-008", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-27 | Ver contrato con sus equipos | `GET ?route=salida/reserva/2` | Bodega |  | 200 | ✅ 200 |
| SAL-28 | Salida feliz de OPE-001 por código (con 2 fotos) | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 201 | ✅ 201 |
| SAL-29 | Misma salida otra vez | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "codigo": "OPE-001", "condicion": "Bueno", "accesorios": "Cable y estuche", "observaciones": "Sin observaciones", "fotos": ["uploads/prueba/salida_ope001_a.jpg", "uploads/prueba/salida_ope001_b.png"], "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-30 | Salida de OPE-002 por id_equipo (2.º equipo, reserva ya En curso) | `POST ?route=salida` | Bodega | `{"id_reserva": 2, "id_equipo": 11, "condicion": "Nuevo", "firma_cliente": true}` | 201 | ✅ 201 |
| SAL-31 | Consultar lista de salida (con fotos) | `GET ?route=salida/129` | Admin |  | 200 | ✅ 200 |
| SAL-32 | Agregar foto a lista existente | `POST ?route=salida/129/foto` | Bodega | `{"ruta": "uploads/prueba/extra.webp"}` | 201 | ✅ 201 |
| SAL-33 | Agregar foto a lista inexistente | `POST ?route=salida/9999/foto` | Bodega | `{"ruta": "uploads/prueba/extra.webp"}` | 400 | ✅ 400 |
| SAL-34 | Admin no puede agregar foto | `POST ?route=salida/129/foto` | Admin | `{"ruta": "uploads/prueba/extra.webp"}` | 403 | ✅ 403 |
| SAL-35 | A1/RN-01: equipo en mantenimiento no sale | `POST ?route=salida` | Bodega | `{"id_reserva": 3, "codigo": "OPE-004", "condicion": "Bueno", "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-36 | RN-06: contrato incompleto sin autorización | `POST ?route=salida` | Bodega | `{"id_reserva": 3, "codigo": "OPE-003", "condicion": "Bueno", "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-37 | Bodega no puede autorizar | `POST ?route=salida/autorizar/3` | Bodega | `{"motivo": "x"}` | 403 | ✅ 403 |
| SAL-38 | Autorizar sin motivo | `POST ?route=salida/autorizar/3` | Admin | `{}` | 400 | ✅ 400 |
| SAL-39 | Autorizar reserva sin faltantes (R1/R3) | `POST ?route=salida/autorizar/4` | Admin | `{"motivo": "prueba"}` | 400 | ✅ 400 |
| SAL-40 | Autorizar reserva inexistente | `POST ?route=salida/autorizar/99999` | Admin | `{"motivo": "prueba"}` | 400 | ✅ 400 |
| SAL-41 | Admin autoriza salida incompleta (RN-06) | `POST ?route=salida/autorizar/3` | Admin | `{"motivo": "Cliente acepta salir sin la cabeza móvil"}` | 200 | ✅ 200 |
| SAL-42 | Con autorización, OPE-003 sale | `POST ?route=salida` | Bodega | `{"id_reserva": 3, "codigo": "OPE-003", "condicion": "Bueno", "firma_cliente": true}` | 201 | ✅ 201 |
| SAL-43 | OPE-004 sigue sin poder salir | `POST ?route=salida` | Bodega | `{"id_reserva": 3, "codigo": "OPE-004", "condicion": "Bueno", "firma_cliente": true}` | 400 | ✅ 400 |
| SAL-44 | Listar salidas | `GET ?route=salida` | Bodega |  | 200 | ✅ 200 |
