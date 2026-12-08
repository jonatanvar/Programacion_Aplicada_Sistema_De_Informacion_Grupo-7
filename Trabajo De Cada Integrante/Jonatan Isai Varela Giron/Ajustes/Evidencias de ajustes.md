# Ajustes realizados y consolidados — Proyecto 7 (Alquiler de equipo audiovisual)

**Proyecto:** Sistema de gestión de alquiler de equipo audiovisual y producción de eventos  
**Base de datos:** `alquiler_audiovisual` (MySQL 8.0, Workbench)  
**Fecha de referencia:** 6 de diciembre de 2026

Este documento unifica las correcciones, cambios de configuración, validaciones, ajustes de código/SQL/frontend y diagnóstico de defectos a partir de las fuentes revisadas, depurando duplicados y aclarando el estado real de cada punto.

---

## 1. Ajustes en SQL

* **Integración acumulativa y regla de archivos compartidos**
  * Se unificaron los aportes de los ciclos en `02_procedimientos.sql` (145 procedimientos en el corte base de integración; 156 al sumar los 8 de Dashboard CU-21 y 3 adicionales en un corte posterior) y en `04_datos_prueba.sql` (repetible).
  * `01_tablas.sql` y `03_Datos_iniciales.sql` se mantienen como base sin tocar, salvo la excepción documentada en `01_tablas.sql`.
  * Regla de equipo: ningún ciclo debe ejecutar `ALTER TABLE` o `CREATE TABLE` por su cuenta; la edición de archivos compartidos queda centralizada.
* **Error 1175 de MySQL Workbench (`SQL_SAFE_UPDATES`)**
  * Las sentencias `UPDATE` y `DELETE` sin clave primaria o índice en los scripts de datos de prueba fallaban por el modo seguro de Workbench.
  * Se envolvió de forma temporal con desactivación y restauración de `SQL_SAFE_UPDATES` en los bloques de `04_datos_prueba.sql` (incluida la cotización de ejemplo del ciclo 2).
* **Único cambio en `01_tablas.sql` (`costo_personal`)**
  * Los procedimientos de cotizaciones (`sp_cotizacion_nueva_version`, `sp_cotizacion_cerrar_version` y `sp_cotizacion_versiones`) referenciaban `costo_personal` en `version_cotizacion`, columna que no existía (MySQL permite crear el procedimiento, pero falla al ejecutarlo).
  * Con autorización, se añadió `costo_personal` dentro de `CREATE TABLE` después de `costo_transporte` como `DECIMAL(10,2) NOT NULL DEFAULT 0`.
* **Estado `Pendiente` y reemplazo de entrega (Ciclo 3)**
  * Se incorporó la versión corregida de CU-09 a CU-12 (reemplazando la anterior) y se añadió el estado `Pendiente` en `estado_reserva` para soportar reservas previas a confirmación y la conversión desde cotizaciones.
* **Liquidación con salida incompleta (CU-15 / RN-06)**
  * `sp_liquidar_reserva` exigía devolver todos los equipos de la reserva, bloqueando liquidaciones cuando existía una salida incompleta autorizada por el Administrador.
  * Sin alterar el procedimiento base, se incorporó `sp_liquidacion_liquidar` (con la misma firma y llamada actualizada en PHP) y se agregó `equipos_salidos` en `sp_liquidacion_resumen`:
    * Si ningún equipo salió → error.
    * Si hay equipos que nunca salieron sin autorización → error RN-06.
    * Si faltan equipos salidos por devolver → error indicando cuántos equipos faltan por devolver.
    * En caso contrario → liquida la reserva.
* **Política de cancelación e instantánea en bitácora (DEF-17)**
  * La solución provisional basada en fechas de bitácora y filas inactivas fallaba a partir de dos cambios de política.
  * Se implementó guardar en `bitacora.detalle` una instantánea JSON de los tramos de la política activa al confirmar (`sp_reserva_confirmar`), consultándola en cancelación (`sp_reserva_cancelar`) y cambio de fechas (`sp_reserva_cambiar_fechas`), con respaldo a la política activa para reservas antiguas sin instantánea.
* **Cambio de fechas y prevención de desborde (`sp_reserva_cambiar_fechas` — CU-11 / DEF-13)**
  * Se agregaron validaciones para `p_nueva_ini` y `p_nueva_fin` (no nulas, `p_nueva_fin >= p_nueva_ini`, rango `1900-01-01` a `2100-12-31`, días mayor a 0), validación de `p_pct_deposito` entre `0` y `1`, y cálculo previo con `DECIMAL(18,4)` para detectar desbordes (`MONTO_EXCEDIDO`) antes de escribir en `DECIMAL(10,2)` (`99999999.99`) en total, depósito y subtotales de `detalle_reserva`.
* **Mejoras en procedimientos y fragmentos descartados**
  * Se incorporaron mejoras en `sp_reserva_confirmar`, `sp_reserva_cambiar_fechas`, `sp_reserva_cancelar`, `sp_contrato_marcar_impresion`, `sp_asignacion_disponibles` y `sp_asignacion_guardar`.
  * Dos fragmentos pegados en conversación no se aplicaron por ser versiones más antiguas que las ya presentes en `02_procedimientos.sql`.[cite: 3, 5, 6, 12, 17, 19, 20, 26]

---

## 2. Ajustes en PHP / Backend

* **Validadores de entrada y tipos (`idEnRango`, `numeroValido`, `porcentajeValido`)**
  * `idEnRango($valor)`: valida enteros positivos en el rango de 32 bits (`1` a `2147483647`), rechazando ceros, negativos, booleanos, cadenas no numéricas o mayores de 10 dígitos.
  * `numeroValido()` / `porcentajeValido()`: rechazan booleanos, valores no escalares o no finitos y notación científica (`e`/`E`), exigiendo hasta 2 decimales en cadenas numéricas y respetando topes (`99999999.99` en montos y `0` a `100` en porcentajes).
* **Ajustes y revisiones en controladores**
  * `AsignacionController.php` (CU-19): validación `idEnRango()` en parámetros de ruta (`id`, `id_evento`, `id_especialidad`) y cuerpo (`id_evento`, `id_tecnico`), comprobación `is_array($this->data)` en `POST`/`PUT` y respuestas `403`/`400` con `exit`.
  * `MisAsignacionesController.php` (CU-20): validación `idEnRango()` en `responder()` (`confirmar`/`rechazar`), restricción al rol Técnico (`4`) leyendo `id_usuario` desde el JWT y respuesta `403` uniforme.
  * `CotizacionController.php` (CU-06 a CU-08): validación `idEnRango()` en `id_cliente`, líneas (`equipo`/`kit`), `numero_version` e `id` de ruta; topes numéricos hasta `99999999.99` y hasta 2 decimales en `costo_transporte`, `costo_personal` y `descuento_pct` (`0` a `100`); validación de fechas `YYYY-MM-DD` (`1900`–`2100`) y longitudes con `mb_strlen(..., 'UTF-8')` en datos de `evento`.
  * `PoliticaController.php` (CU-12 / DEF-17): `PoliticaController::validar($d)` ordena tramos por `dias_min`, exige inicio en día `0`, impide huecos (`minActual !== maxAnterior + 1`) o superposiciones (`minActual <= maxAnterior`), exige `dias_max` nulo o vacío en el último tramo y aplica `permitirRoles()` con `403`.
  * `TecnicoController.php`: se reemplazó porque era copia de `UserController` (provocaba error 500 en especialidades); se escribieron los 6 métodos requeridos por `tecnico.php` y se declaró retorno `never` en helpers de respuesta (`responder()`, `error400()`) para evitar advertencias de análisis estático.
* **Modelos y convenciones**
  * `UserModel.php` (DEF-12): evita `trim()` en arreglos u objetos, normaliza correo, valida límites de longitud de 100 caracteres en nombre y correo, comprueba correo duplicado con `sp_usuario_consultar_correo` (`status400`) y envía `:activo => (int) $d['activo']` en `putUser()`.
  * Convenciones acordadas: centralización de reglas en `Reglas.php`, ID inexistente con código `400` (`404` reservado para catálogo) y revisión de nombres de archivos/clases (`responseHTTP` / `responsehttp.php`, minúsculas en rutas como `kit.php` / `catalogo.php`, DEF-25).[cite: 3, 6, 7, 16, 18, 20, 22, 23]

---

## 3. Ajustes en Frontend / UI

* **Menú y carga de módulos (`shell.js` / `MENU`)**
  * Se corrigió la entrada de **Reservas** (`modulo: './modulos/reservas.js'` en lugar de `null`).
  * Se eliminó la entrada duplicada de **Técnicos** con `modulo: null` para que cada `id` aparezca una sola vez.
  * Se actualizaron las rutas de **Bodega** (`./modulos/bodega.js`) y **Mantenimiento** (`./modulos/mantenimiento.js`).
* **Validación en formularios (`crud.js`)**
  * Se incorporó `validarVacio` para ejecutar validaciones entre campos (como teléfono o correo obligatorio) cuando el campo está vacío.
* **Pantalla «Consultar disponibilidad» en Reservas**
  * Se ajustó para mostrar motivo de conflicto con fechas, insignia/pastilla «No disponible», paginación de 6 registros por página y calendario mensual con barras, conservando saltos de línea CRLF en `reservas.js`.
* **Diseño adaptable en móvil**
  * Se corrigió el desborde horizontal en celular en la página de Reservas (`grid-template-columns: minmax(0, 1fr)` y `min-width: 0`).
* **Imágenes ilustrativas por categoría**
  * Dado que el backend no almacena fotos por equipo, se definieron imágenes por categoría en `assets/img/equipos/` con respaldo genérico (`generico.svg` / `fotos.js`).[cite: 11, 16, 18, 20]

---

## 4. Defectos, Decisiones, Limitaciones y Pendientes

| ID / Tema | Área | Hallazgo / Ajuste | Estado documental |
|---|---|---|---|
| **DEF-01** | Seguridad / JWT | Expiración del token en 1000 h era temporal para pruebas; volver a 2 h (`Reglas::TOKEN_HORAS`) | Pendiente de restaurar antes de entregar |
| **DEF-02** | Temporada | `Temporada.php` (meses 1, 2, 8, 9, 10) contradice `Reglas.php` (meses 6–9); unificar en `Reglas::esTemporadaBaja` | Diagnosticado / ajuste en revisión |
| **DEF-05** | Reservas | Rechazar confirmación de reservas con `fecha_inicio < CURDATE()` en `sp_reserva_confirmar` | Sintaxis confirmada; prueba funcional pendiente |
| **DEF-07** | Contratos | Validar estado de reserva y serializar/controlar impresiones (`ORIGINAL` / `COPIA`) | Solución propuesta; pruebas pendientes |
| **DEF-10** | Autenticación | Evitar enumeración de correos (`401` vs `403`) y bloqueo temporal sin agregar `bloqueado_hasta` en `usuario` | Pendiente; sin modificar la tabla |
| **DEF-12** | Usuarios | Tipos y longitudes `VARCHAR(100)` en `UserModel.php` | Aplicado en el modelo revisado |
| **DEF-17** | Políticas / reservas | Instantánea JSON en `bitacora.detalle` al confirmar y consulta en cancelación/cambio de fechas | Incorporado en procedimiento/controlador; pruebas pendientes |
| **DEF-25** | Rutas / archivos | Renombrar archivos en minúsculas (`kit.php`, `catalogo.php`) y revisar consistencia de nombres | Diagnosticado / pendiente de verificar |
| **Fórmulas E3** | Indicadores | Enunciado con `+` donde corresponde división (`÷`) | Aclarado para redacción |
| **Guía compañeros** | Proceso frontend | Actualizada a v2: solo archivos nuevos, sin modificar ajenos y registro obligatorio de excepciones | Aplicado |

* **Limitaciones conocidas aceptadas**
  * `Pendiente` es un 5.º estado de reserva frente a los 4 mencionados en RN-03.
  * Al volver a ejecutar `04_datos_prueba.sql` puede fallar una clave foránea en un caso puntual tras una devolución con daño en la reserva 12 al borrar la lista de verificación.
  * El `total` de una reserva creada desde una cotización incluye descuento, transporte y personal, por lo que no coincide con la suma simple de sus líneas.
  * Las pruebas de integración se ejecutaron primero en MariaDB y luego se confirmó la carga en MySQL 8.0.
* **Decisiones de negocio abiertas registradas:** DEF-03, DEF-04, DEF-06, DEF-15, DEF-18, DEF-19, DEF-20 y DEF-24.[cite: 3, 6, 7, 8, 9, 14, 16, 17, 19, 20, 21]