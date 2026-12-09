# Pruebas del CU-06: elaborar cotización

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

Herramientas: Thunder Client y phpMyAdmin. Token de Ventas, salvo que se indique otro usuario.

**Prueba de funcionamiento principal.** Envié cliente 1, fechas del 2026-12-20 al 2026-12-22, transporte 500 y el equipo 4 (ILU-001, Reflector LED 200W).

- Respuesta: 201, «Cotización registrada exitosamente. ID: 8 (versión 1, descuento 0 %, total: 1160.00)».
- En phpMyAdmin: la versión quedó con transporte 500 y total 1160; el detalle con el equipo 4, 3 días, tarifa 220 y subtotal 660 (660 + 500 = 1160).
- `GET cotizacion/8`: 200, estado Vigente, vigencia 2026-12-11 (15 días después de crearla) y vendedor «Usuario Ventas» con `id_usuario` 4, que sale del token y no del cuerpo de la petición.

**Control de acceso por rol.**

| Usuario | Petición | Respuesta |
|---|---|---|
| Bodega | `GET cotizacion`, `POST cotizacion`, `POST cotizacion/convertir/8` | 403 «No tiene permisos para esta acción.» |
| Técnico | `GET cotizacion`, `POST cotizacion/version/8`, `POST cotizacion/convertir/8` | 403, el mismo mensaje |

**Validaciones y flujos alternos.**

| Prueba | Respuesta |
|---|---|
| Cuerpo solo con `id_cliente` | 400 «El campo fecha_inicio es requerido…» |
| **A2:** cliente 9999 | 400 «El cliente no está registrado. Regístrelo primero (CU-04).» |
| Fechas invertidas | 400 «La fecha de inicio no puede ser mayor a la fecha de fin.» |
| Línea vacía `{ }` | 400 «La línea 1 debe tener tipo 'equipo' o 'kit'.» |
| `"lineas": []` | 400 «Debe agregar al menos un equipo o kit en "lineas".» |
| **A1:** equipo 4 el 2026-12-11 | 400 «Sin disponibilidad en el rango indicado. ILU-001 Reflector LED 200W: Reserva - Reserva #1 (Confirmada) (2026-12-10 a 2026-12-12)» |
| Equipo 9999 | 400 «No existe el equipo con ID 9999 (o el kit está inactivo).» |
| Sin token | 400 «El token de acceso es requerido.» |
| Token alterado | 401 «Token inválido o ha expirado.» |

Tras las pruebas rechazadas, en phpMyAdmin no apareció ninguna cotización nueva: lo que se rechaza no deja datos guardados.

**Descuentos (RN-10).**

| Prueba | Resultado |
|---|---|
| 5 equipos (1, 2, 3, 4 y 6) | 201, cotización 11, **descuento 5 %**, total 7467.00. Cuenta: (350 + 700 + 150 + 220 + 1200) × 3 días = 7860, menos 5 % = 7467 |
| 10 líneas (los 7 equipos libres más 3 equipos de prueba) | 201, cotización 12, **descuento 10 %**, total 10368.00 |
| Descuento manual de 30 % con Ventas | 403 «Un descuento mayor al que corresponde por política requiere al Administrador.» |
| El mismo descuento con el Administrador | 201, cotización 10, descuento 30 %, total 962.00 (660 menos 30 % = 462, más 500) |

En la prueba de 10 líneas, mi cálculo a mano dio 10503.00 y el sistema respondió 10368.00. Revisé la cuenta y el error era mío: el día cuesta 3840, por 3 días son 11520, y con el 10 % da 10368.

**Vigencia (RN-11).** En phpMyAdmin le puse a la cotización 9 una vigencia de ayer. Al consultarla con `GET cotizacion/9`, el estado apareció como **Vencida** sin intervención manual: se vence sola al consultarla.
