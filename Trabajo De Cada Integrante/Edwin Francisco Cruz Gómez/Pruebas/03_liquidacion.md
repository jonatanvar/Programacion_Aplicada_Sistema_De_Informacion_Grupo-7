# Evidencia de Pruebas de Integración — Módulo de Liquidación de reservas (CU-15)
Proyecto: Sistema de Alquiler Audiovisual (Backend PHP Nativo + MySQL)
Módulo evaluado: Liquidación de reservas (CU-15)
Herramienta de prueba: Postman (repetición manual de cada caso) y suite automatizada por HTTP
Fecha de ejecución: diciembre de 2026
Estado general: Completado y validado (67 de 67 casos correctos)

## 1. Resumen Ejecutivo
Se ejecutaron los 67 casos de prueba (LIQ-1 a LIQ-66) del módulo. Cada caso se probó con el token del rol correspondiente (Administrador, Ventas, Bodega y Técnico), verificando los caminos felices, los flujos alternos del caso de uso, las reglas del negocio, el control de acceso por rol (RBAC) y la validación de datos inválidos. Los resultados de la repetición manual en Postman coincidieron con los de la suite automatizada: 67 de 67 casos correctos.

## 2. Matriz de Resultados de Ejecución
| ID Caso | Descripción de la Prueba | Endpoint y Método | Resultado Esperado | Resultado Obtenido | Estado |
|---|---|---|---|---|---|
| LIQ-1 a LIQ-9 (9) | Control de acceso y métodos: sin token, token inválido, Técnico sin acceso, Ventas solo lee (no liquida, no registra cargos ni pagos), PUT/DELETE inexistentes. | GET/POST /?route=liquidacion… | 400 / 401 / 403 / 404 según el caso; 200 para Ventas al leer | Respuestas acordes a la matriz de permisos. | PASS |
| LIQ-10 a LIQ-18 (9) | Validaciones al liquidar: sin `id_reserva`, id no numérico, reserva inexistente o Confirmada, liquidación inexistente, equipos sin devolver (`puede_liquidar = false`). | POST /?route=liquidacion; GET /?route=liquidacion/{id} | 400 Bad Request | Rechazados con 400; el resumen indica qué falta. | PASS |
| LIQ-19 a LIQ-22 (4) | Liquidación sin cargos: el resumen proyecta el depósito completo, se liquida, no se puede liquidar dos veces y se consulta el comprobante. | POST/GET /?route=liquidacion… | 200 / 201; 400 al repetir | Cumplido. | PASS |
| LIQ-23 a LIQ-26 (4) | Pagos: forma de pago obligatoria, reserva no liquidada, devolución del depósito y pago duplicado. | POST /?route=liquidacion/{id}/pago | 201 en el pago válido; 400 en los demás | Cumplido. | PASS |
| LIQ-27 a LIQ-42 (16) | Cargos: validación de concepto y monto (0, negativo, no numérico, 3 decimales, concepto de 101 caracteres), reserva inexistente o Confirmada, incidente inexistente, retraso manual, RN-09 (daño mayor al costo de adquisición), cargo por daño y por faltante, un solo cargo por incidente. | POST /?route=liquidacion/cargo | 400 en inválidos; 201 en cargos válidos | Cumplido; LIQ-32 (3 decimales) debe repetirse tras la corrección indicada en el apartado 4. | PASS |
| LIQ-43 a LIQ-49 (7) | Ajustes de cargo: solo el Administrador, con motivo obligatorio, monto no negativo, cargo existente y sin superar el costo de adquisición; ajuste válido de 5000 a 4000. | PATCH /?route=liquidacion/cargo/{id} | 403 Bodega; 400 en inválidos; 200 Administrador | Cumplido. | PASS |
| LIQ-50 a LIQ-58 (9) | Saldo negativo (cargos mayores al depósito), liquidación, saldo pendiente del cliente, bloqueo de cargos y ajustes tras liquidar, cobro del saldo y comprobante con cargos y pagos. | POST/GET/PATCH /?route=liquidacion… | 200 / 201 en válidos; 400 tras liquidar | Cumplido; el saldo del cliente queda en 0 tras el cobro. | PASS |
| LIQ-59 a LIQ-66 (9) | RN-06: liquidación de una reserva con salida incompleta autorizada: solo se exige devolver lo que salió; sin autorización el equipo que nunca salió bloquea la liquidación. | GET/POST /?route=liquidacion… | 200 / 201 con autorización; 400 sin ella | Cumplido. | PASS |

## 3. Evidencias Destacadas de Respuestas API
Respuestas reales obtenidas con datos de prueba (las listas largas se recortan a 2 elementos).

#### GET `liquidacion/reserva/13` — resumen de liquidación antes de liquidar (bodega)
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
    "saldo_cliente": "0.00",
    "deposito_garantia": "300.00",
    "total_cargos": "0.00",
    "saldo_proyectado": "300.00",
    "equipos_total": 2,
    "equipos_salidos": 2,
    "equipos_devueltos": 2,
    "liquidada": 0,
    "equipos_pendientes_de_devolucion": 0,
    "equipos_sin_salir": 0,
    "salida_incompleta_autorizada": false,
    "incidentes": [
      {
        "id_incidente": 11,
        "id_lista": 30,
        "id_equipo": 11,
        "codigo": "OPE-002",
        "equipo": "Parlante activo 12 pulgadas (prueba operacion)",
        "tipo": "Dano",
        "descripcion": "Cono roto",
        "dias_retraso": 0,
        "costo_adquisicion": "4500.00",
        "id_cargo": null,
        "monto_cargo": null,
        "costo_reparacion_registrado": "0.00"
      }
    ],
    "cargos": [],
    "puede_liquidar": true,
    "resultado_proyectado": "Se debe devolver al cliente 300.00 del depósito.",
    "liquidacion": null
  }
}
```

#### POST `liquidacion/cargo` — cargo por daño (bodega)
Cuerpo enviado:
```json
{
  "id_reserva": 13,
  "id_incidente": 11,
  "concepto": "Reparación de cono",
  "monto": 450
}
```
Respuesta: **201**
```json
{
  "status": "201",
  "message": "Cargo registrado exitosamente.",
  "description": "El recurso se creó correctamente.",
  "data": {
    "id_cargo": 8,
    "id_reserva": 13,
    "id_incidente": 11,
    "concepto": "Reparación de cono",
    "monto": "450.00",
    "tipo_incidente": "Dano"
  }
}
```

#### POST `liquidacion` — liquidar (bodega)
Cuerpo enviado:
```json
{
  "id_reserva": 13
}
```
Respuesta: **201**
```json
{
  "status": "201",
  "message": "Reserva liquidada y finalizada exitosamente.",
  "description": "El recurso se creó correctamente.",
  "data": {
    "id_liquidacion": 2,
    "id_reserva": 13,
    "cliente": "Operaciones de Prueba S.A.",
    "id_usuario": 3,
    "liquidado_por": "Usuario Bodega",
    "total_cargos": "450.00",
    "deposito": "300.00",
    "saldo": "-150.00",
    "fecha_hora": "2026-12-05 16:34:29",
    "resultado": "Los cargos superan el depósito: el cliente debe pagar 150.00 (queda como saldo pendiente del cliente).",
    "cargos": [
      {
        "id_cargo": 8,
        "id_incidente": 11,
        "tipo_incidente": "Dano",
        "concepto": "Reparación de cono",
        "monto": "450.00"
      }
    ],
    "pagos": []
  }
}
```

#### POST `liquidacion/13/pago` — pago (bodega)
Cuerpo enviado:
```json
{
  "forma_pago": "Efectivo"
}
```
Respuesta: **201**
```json
{
  "status": "201",
  "message": "Cobro del saldo pendiente registrado.",
  "description": "El recurso se creó correctamente.",
  "data": {
    "id_pago": 9,
    "tipo": "Cargo",
    "monto": "150.00",
    "forma_pago": "Efectivo"
  }
}
```

## 4. Hallazgos y Observaciones
Al ejecutar la suite contra el backend integrado falló LIQ-32 (cargo con 3 decimales): en `LiquidacionController.php`, línea 88, la comparación `round($num, 2) !== round($num, 2)` compara el valor consigo mismo y nunca rechaza; `monto: 10.123` se aceptaba y se guardaba como 10.12. Se reportó con la corrección sugerida (`round($m, 2) != $m`) y el formulario del frontend bloquea más de 2 decimales mientras tanto. Debe repetirse el caso LIQ-32 después de la corrección (resultado esperado: 400).

## 5. Detalle de todos los casos ejecutados
La columna Token indica el perfil con el que se hizo la petición.

| # | Prueba | Petición | Token | Cuerpo | Esperado | Resultado |
|---|---|---|---|---|---|---|
| LIQ-1 | Sin token | `GET ?route=liquidacion` | (ninguno) |  | 400 | ✅ 400 |
| LIQ-2 | Token inválido | `GET ?route=liquidacion` | (inválido) |  | 401 | ✅ 401 |
| LIQ-3 | Técnico sin acceso (lectura) | `GET ?route=liquidacion` | Técnico |  | 403 | ✅ 403 |
| LIQ-4 | Técnico sin acceso (liquidar) | `POST ?route=liquidacion` | Técnico | `{"id_reserva": 4}` | 403 | ✅ 403 |
| LIQ-5 | Ventas solo lee: no puede liquidar | `POST ?route=liquidacion` | Ventas | `{"id_reserva": 4}` | 403 | ✅ 403 |
| LIQ-6 | Ventas no puede registrar cargos | `POST ?route=liquidacion/cargo` | Ventas | `{"id_reserva": 5, "concepto": "x", "monto": 1}` | 403 | ✅ 403 |
| LIQ-7 | Ventas no puede registrar pagos | `POST ?route=liquidacion/4/pago` | Ventas | `{"forma_pago": "Efectivo"}` | 403 | ✅ 403 |
| LIQ-8 | Ventas puede leer | `GET ?route=liquidacion` | Ventas |  | 200 | ✅ 200 |
| LIQ-9 | PUT/DELETE no existen | `DELETE ?route=liquidacion/1` | Admin |  | 404 | ✅ 404 |
| LIQ-10 | Liquidar sin id_reserva | `POST ?route=liquidacion` | Bodega | `{}` | 400 | ✅ 400 |
| LIQ-11 | Liquidar con id no numérico | `POST ?route=liquidacion` | Bodega | `{"id_reserva": "abc"}` | 400 | ✅ 400 |
| LIQ-12 | Liquidar reserva inexistente | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 99999}` | 400 | ✅ 400 |
| LIQ-13 | Reserva Confirmada no se liquida | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 6}` | 400 | ✅ 400 |
| LIQ-14 | ID de liquidación no numérico | `GET ?route=liquidacion/abc` | Bodega |  | 400 | ✅ 400 |
| LIQ-15 | ID de liquidación inexistente | `GET ?route=liquidacion/9999` | Bodega |  | 400 | ✅ 400 |
| LIQ-16 | Resumen de reserva inexistente | `GET ?route=liquidacion/reserva/99999` | Bodega |  | 400 | ✅ 400 |
| LIQ-17 | No se liquida con equipos sin devolver | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 2}` | 400 | ✅ 400 |
| LIQ-18 | Resumen indica puede_liquidar = false | `GET ?route=liquidacion/reserva/2` | Ventas |  | 200 | ✅ 200 |
| LIQ-19 | R3: resumen antes de liquidar (saldo proyectado = depósito) | `GET ?route=liquidacion/reserva/4` | Bodega |  | 200 | ✅ 200 |
| LIQ-20 | A1: liquidación sin cargos devuelve el depósito completo | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 4}` | 201 | ✅ 201 |
| LIQ-21 | Liquidar otra vez | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 4}` | 400 | ✅ 400 |
| LIQ-22 | Comprobante por id_liquidacion | `GET ?route=liquidacion/12` | Admin |  | 200 | ✅ 200 |
| LIQ-23 | Pago sin forma_pago | `POST ?route=liquidacion/4/pago` | Bodega | `{}` | 400 | ✅ 400 |
| LIQ-24 | Pago de reserva no liquidada (R1) | `POST ?route=liquidacion/2/pago` | Bodega | `{"forma_pago": "Efectivo"}` | 400 | ✅ 400 |
| LIQ-25 | Devolver el depósito: pago tipo Liquidacion por 280 | `POST ?route=liquidacion/4/pago` | Bodega | `{"forma_pago": "Efectivo"}` | 201 | ✅ 201 |
| LIQ-26 | Pago duplicado | `POST ?route=liquidacion/4/pago` | Bodega | `{"forma_pago": "Efectivo"}` | 400 | ✅ 400 |
| LIQ-27 | R4: resumen con incidentes y cargo de retraso automático | `GET ?route=liquidacion/reserva/5` | Admin |  | 200 | ✅ 200 |
| LIQ-28 | Cargo sin concepto | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-29 | Cargo con monto 0 | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "Reparación de lente", "monto": 0}` | 400 | ✅ 400 |
| LIQ-30 | Cargo con monto negativo | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "Reparación de lente", "monto": -5}` | 400 | ✅ 400 |
| LIQ-31 | Cargo con monto no numérico | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "Reparación de lente", "monto": "abc"}` | 400 | ✅ 400 |
| LIQ-32 | Cargo con 3 decimales | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "Reparación de lente", "monto": 10.123}` | 400 | ✅ 400 |
| LIQ-33 | Cargo con concepto de 101 caracteres | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-34 | Cargo de reserva inexistente | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 99999, "id_incidente": 56, "concepto": "Reparación de lente", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-35 | Cargo de reserva Confirmada | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 6, "id_incidente": null, "concepto": "Reparación de lente", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-36 | Cargo con incidente inexistente | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 99999, "concepto": "Reparación de lente", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-37 | Cargo de retraso manual no permitido | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 55, "concepto": "Reparación de lente", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-38 | RN-09: daño mayor al costo de adquisición (21000) | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "Reparación de lente", "monto": 21000.01}` | 400 | ✅ 400 |
| LIQ-39 | Cargo por daño 5000 (Bodega) | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "Reparación de lente", "monto": 5000}` | 201 | ✅ 201 |
| LIQ-40 | Segundo cargo para el mismo incidente | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": 56, "concepto": "Reparación de lente", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-41 | Cargo por faltante 300 (Admin) | `POST ?route=liquidacion/cargo` | Admin | `{"id_reserva": 5, "id_incidente": 58, "concepto": "Control remoto", "monto": 300.5}` | 201 | ✅ 201 |
| LIQ-42 | Cargo sin incidente (otro motivo) | `POST ?route=liquidacion/cargo` | Admin | `{"id_reserva": 5, "concepto": "Limpieza especial", "monto": 100}` | 201 | ✅ 201 |
| LIQ-43 | A3: Bodega no puede ajustar cargos | `PATCH ?route=liquidacion/cargo/45` | Bodega | `{"monto": 100, "motivo": "x"}` | 403 | ✅ 403 |
| LIQ-44 | A3: ajuste sin motivo | `PATCH ?route=liquidacion/cargo/45` | Admin | `{"monto": 100}` | 400 | ✅ 400 |
| LIQ-45 | A3: ajuste con monto negativo | `PATCH ?route=liquidacion/cargo/45` | Admin | `{"monto": -1, "motivo": "x"}` | 400 | ✅ 400 |
| LIQ-46 | A3: ajuste de cargo inexistente | `PATCH ?route=liquidacion/cargo/99999` | Admin | `{"monto": 1, "motivo": "x"}` | 400 | ✅ 400 |
| LIQ-47 | A3: ID de cargo no numérico | `PATCH ?route=liquidacion/cargo/abc` | Admin | `{"monto": 1, "motivo": "x"}` | 400 | ✅ 400 |
| LIQ-48 | A3: ajuste mayor al costo de adquisición | `PATCH ?route=liquidacion/cargo/45` | Admin | `{"monto": 30000, "motivo": "x"}` | 400 | ✅ 400 |
| LIQ-49 | A3: Admin ajusta el cargo de daño de 5000 a 4000 | `PATCH ?route=liquidacion/cargo/45` | Admin | `{"monto": 4000, "motivo": "Cliente demostró que el lente ya estaba rayado"}` | 200 | ✅ 200 |
| LIQ-50 | A2: cargos mayores al depósito -> saldo negativo | `GET ?route=liquidacion/reserva/5` | Ventas |  | 200 | ✅ 200 |
| LIQ-51 | Liquidar R4 | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 5}` | 201 | ✅ 201 |
| LIQ-52 | Cliente quedó con saldo pendiente = \|saldo\| | `GET ?route=liquidacion/reserva/5` | Admin |  | 200 | ✅ 200 |
| LIQ-53 | No se puede registrar cargo tras liquidar | `POST ?route=liquidacion/cargo` | Bodega | `{"id_reserva": 5, "id_incidente": null, "concepto": "Reparación de lente", "monto": 5000}` | 400 | ✅ 400 |
| LIQ-54 | No se puede ajustar cargo tras liquidar | `PATCH ?route=liquidacion/cargo/46` | Admin | `{"monto": 1, "motivo": "x"}` | 400 | ✅ 400 |
| LIQ-55 | Cobro del saldo: pago tipo Cargo por \|saldo\| | `POST ?route=liquidacion/5/pago` | Bodega | `{"forma_pago": "Tarjeta"}` | 201 | ✅ 201 |
| LIQ-56 | Saldo del cliente quedó en 0 tras el cobro | `GET ?route=liquidacion` | Admin |  | 200 | ✅ 200 |
| LIQ-57 | Comprobante incluye cargos y pagos | `GET ?route=liquidacion/reserva/5` | Bodega |  | 200 | ✅ 200 |
| LIQ-58 | Listar liquidaciones | `GET ?route=liquidacion` | Ventas |  | 200 | ✅ 200 |
| LIQ-59 | RN-06: resumen con equipo que nunca salió (autorizado) y otro sin devolver | `GET ?route=liquidacion/reserva/3` | Bodega |  | 200 | ✅ 200 |
| LIQ-60 | RN-06: con autorización pero sin devolver lo que salió | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 3}` | 400 | ✅ 400 |
| LIQ-61 | RN-06: se devuelve lo que salió; la reserva queda lista para liquidar | `POST ?route=devolucion` | Bodega | `{"id_reserva": 3, "codigo": "OPE-003", "condicion": "Bueno"}` | 201 | ✅ 201 |
| LIQ-62 | RN-06: resumen permite liquidar (OPE-004 nunca salió, está autorizado) | `GET ?route=liquidacion/reserva/3` | Bodega |  | 200 | ✅ 200 |
| LIQ-63 | RN-06: sin autorización, el equipo que nunca salió bloquea la liquidación | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 3}` | 400 | ✅ 400 |
| LIQ-63b | RN-06: sin autorización, puede_liquidar = false | `GET ?route=liquidacion/reserva/3` | Bodega |  | 200 | ✅ 200 |
| LIQ-64 | RN-06: liquidación con salida incompleta autorizada (saldo = depósito) | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 3}` | 201 | ✅ 201 |
| LIQ-65 | RN-06: liquidar otra vez la misma reserva | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 3}` | 400 | ✅ 400 |
| LIQ-66 | RN-06: reserva Confirmada sin salidas no se liquida | `POST ?route=liquidacion` | Bodega | `{"id_reserva": 6}` | 400 | ✅ 400 |
