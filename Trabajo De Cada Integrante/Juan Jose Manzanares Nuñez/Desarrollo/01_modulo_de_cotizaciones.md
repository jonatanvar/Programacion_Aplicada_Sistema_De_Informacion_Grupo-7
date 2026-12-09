# Desarrollo del módulo de cotizaciones (CU-06, CU-07 y CU-08)

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

Partí de la base del proyecto: los scripts `01` a `07` (tablas, procedimientos y datos), el inicio de sesión con JWT, el CRUD de equipos y la consulta de disponibilidad (`sp_verificar_disponibilidad`). Seguí el orden de trabajo de la guía de patrón de módulos: **SQL, Model, Controller, Routes y pruebas**, un caso de uso a la vez.

### CU-06: elaborar cotización

Crea la cotización con equipos o kits, transporte y descuentos, y la guarda como versión 1. Las decisiones que tomé:

- **La tarifa y los días los calcula el servidor.** El cuerpo de la petición solo trae el cliente, las fechas, las líneas (equipo o kit con su ID) y los costos extra. Así nadie puede enviar una tarifa inventada.
- **La disponibilidad se verifica con `sp_verificar_disponibilidad`** (la misma del CU-05) para cada línea. Si hay choque con una reserva, un mantenimiento o un equipo dado de baja, la petición se rechaza y el mensaje indica el equipo y las fechas.
- **Todo se guarda junto o no se guarda nada.** La cabecera, la versión y las líneas van dentro de una transacción de PDO. Pensé en hacerlo todo dentro de un solo procedimiento, pero a un procedimiento no se le puede pasar una lista de líneas de forma portable en XAMPP, así que el control de la transacción quedó en el Model.
- **Descuentos (RN-10):** 5 % desde 5 líneas, 10 % desde 10 y 10 % adicional en temporada baja. Un descuento mayor al que corresponde solo lo puede aplicar el Administrador.
- **Vigencia (RN-11):** 15 días desde la creación. Las cotizaciones vencidas se marcan automáticamente al consultarlas.
- La cotización **no bloquea fechas** (RN-03). Eso ocurre solo cuando la reserva se confirma con anticipo.

### CU-07: versiones

Crea la versión 2, 3, etc., sin borrar las anteriores. Una cotización ya convertida no admite nuevas versiones (A1), y una vencida tampoco (A2): en ese caso se debe crear una nueva cotización.

### CU-08: convertir en reserva

Toma la versión más reciente (o la indicada con `numero_version`), vuelve a verificar la disponibilidad y crea la reserva en estado **Pendiente** con sus líneas y, si se envía, el evento (nombre, tipo y lugar). La cotización pasa a **Convertida**. Todo ocurre en una sola transacción.

La tabla `detalle_reserva` exige `id_equipo`, es decir, una línea de reserva siempre apunta a un equipo concreto. Por eso **un kit se reparte en una fila por cada equipo que lo compone**, con `id_kit` marcado. La tarifa y el subtotal del kit van en la fila del primer equipo y las demás filas llevan 0, de modo que la suma no cambia.

### Alcance excluido

- **PUT y DELETE:** una cotización cambia creando versiones, y su estado no contempla la opción «anulada».
- **Personal técnico por persona:** ninguna tabla lo guarda dentro de la cotización. Lo resolví con un monto único (`costo_personal`), explicado en la sección 5.

### Archivos del ciclo

| Archivo | Carpeta |
|---|---|
| `10_procedimientos_cotizaciones.sql` (19 procedimientos) | `BaseDatos/` |
| `11_datos_prueba_cotizaciones.sql` | `BaseDatos/` |
| `CotizacionModel.php` | `src/Models/` |
| `CotizacionController.php` | `src/Controllers/` |
| `cotizacion.php` | `src/Routes/` |
| `Temporada.php` | `src/Config/` |

Rutas (todas con `?route=`): `POST cotizacion`, `GET cotizacion`, `GET cotizacion/{id}`, `POST cotizacion/version/{id}` y `POST cotizacion/convertir/{id}`. Solo tienen acceso Administrador y Ventas; Bodega y Técnico reciben 403.

## Limitaciones conocidas

- Un usuario desactivado no puede volver a iniciar sesión, pero el token que ya tenía sigue siendo válido hasta que expire (2 horas), porque la validación del token no consulta si la cuenta sigue activa.
- El inicio de sesión no escribe en la bitácora.
- Los meses de temporada baja son una propuesta configurable en el `.env`.
- Un equipo suelto y el mismo equipo dentro de un kit, en la misma cotización, no se detectan como duplicados.
- El personal técnico se cotiza como un monto único, no por persona ni por especialidad.
