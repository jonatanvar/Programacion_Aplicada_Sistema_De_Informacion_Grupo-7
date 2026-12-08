# Desarrollo — Proyecto 7 (Alquiler de equipo audiovisual)

**Proyecto:** Sistema de gestión de alquiler de equipo audiovisual y producción de eventos  
**Entorno:** PHP 8.0 CE, MySQL 8.0 CE, PDO, JWT, HTML/CSS/JS (ES Modules + Bootstrap 5 local)

Este documento consolida la arquitectura, módulos, procedimientos almacenados, componentes frontend y recursos documentales del proyecto.

---

## 1. División SQL (`alquiler_audiovisual`)

* **Archivos base de base de datos**
  * `01_tablas.sql`: esquema relacional (29 tablas: usuarios, roles, equipos, categorías, kits, reservas, detalles, cotizaciones, contratos, pagos, políticas, mantenimientos, técnicos, asignaciones, cargos y bitácora, más la columna `costo_personal` en `version_cotizacion`).
  * `02_procedimientos.sql`: procedimientos almacenados (`sp_*`) acumulativos, con `DROP PROCEDURE IF EXISTS` para reejecución segura y delimitadores (`DELIMITER //` / `DELIMITER ;`) en Workbench; alcanza 145 procedimientos en el corte de integración por ciclos y 156 tras incorporar el bloque del Dashboard y procedimientos adicionales.
  * `03_Datos_iniciales.sql`: catálogos base (roles, estados, categorías, especialidades, política de cancelación) y usuarios iniciales de los 4 perfiles.
  * `04_datos_prueba.sql`: datos de prueba acumulativos y repetibles de los ciclos.
* **Distribución de los 145 procedimientos en la integración por ciclos**

| Ciclo / Bloque | Alcance / Casos de uso | Procedimientos |
|---|---|---|
| Base | CU-03, CU-04, CU-22, CU-23 y procedimientos base (disponibilidad, salida, devolución, liquidación) | 49 |
| Ciclo 2 | CU-06, CU-07, CU-08 (cotizaciones y `sp_bitacora_registrar`) | 19 |
| Ciclo 3 | CU-09 a CU-12 (reservas y contratos) | 15 |
| Ciclo 4 | CU-13 a CU-17 (operación, salida, devolución, liquidación y mantenimiento) | 45 |
| Ciclo 5 | CU-18, CU-19, CU-20 (personal técnico y asignaciones) | 17 |
| **Total** | | **145** |

* **Procedimientos del Dashboard (CU-21)**
  * Incluye 8 procedimientos (`sp_dashboard_equipos`, `sp_dashboard_resumen`, `sp_dashboard_ingresos_categoria`, `sp_dashboard_ingresos_mes`, `sp_dashboard_calendario_equipos`, `sp_dashboard_calendario_eventos`, `sp_dashboard_bodega` y `sp_dashboard_bodega_alertas`), con cálculo de solapamiento de fechas, tablas derivadas para evitar doble conteo y temporada calculada según `Reglas::esTemporadaBaja`.
* **Piezas clave de lógica en SQL**
  * Disponibilidad (`sp_verificar_disponibilidad`, CU-05): evalúa conflictos con reservas y mantenimientos en el rango consultado.
  * Cotizaciones: conservan historial de versiones; el total aplica descuento sobre subtotales más transporte y personal; la conversión pasa de `Vigente` a `Convertida` evitando duplicados al reintentar.
  * Reservas, contratos y políticas: confirmación con generación de contrato e instantánea JSON de política en bitácora, usada por cancelación y cambio de fechas.
  * Operación y liquidación: control de salidas, devoluciones, incidencias/daños/retrasos y liquidación respetando RN-06.[cite: 3, 5, 6, 9, 12, 17, 19, 20, 23, 26]

---

## 2. División Backend PHP

* **Flujo y capas**
  * Entrada por `Public/index.php` (lista blanca `$lista`, salida JSON) → rutas en `SRC/Routes/*.php` → controladores en `SRC/Controllers/*.php` (autenticación JWT, permisos por rol, validaciones, `responseHTTP`) → modelos en `SRC/Models/*.php` (PDO y `CALL sp_*`) → MySQL 8.0.
* **Configuración, seguridad y conexión**
  * `SRC/Config/errorlogs.php` (sin mostrar errores en pantalla, log en `SRC/Logs/php-error.log`, zona horaria `America/Tegucigalpa`), `Reglas.php`, `Temporada.php`, `responsehttp.php` (`status`, `message`, `description`, `data`) y `Security.php` (`SECRET_KEY`, contraseñas, JWT, `Authorization: Bearer`).
  * `SRC/DB/connectionDB.php`, `SRC/DB/dataDB.php` (lee `.env`: `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) y `SRC/DB/sql.php`.
* **Módulos cubiertos**
  * `Auth`, `User`, `Equipo`, `Kit`, `Cliente`, `Catalogo`, `Cotizacion`, `Reserva`, `Contrato`, `Politica`, `Salida`, `Devolucion`, `Liquidacion`, `Mantenimiento`, `Tecnico`, `Asignacion`, `MisAsignaciones` y `Dashboard` (`DashboardController.php`, `DashboardModel.php`, `dashboard.php` con rutas `dashboard/indicadores`, `ingresos`, `calendario/{desde}/{hasta}` y `dashboard/bodega`, restringido a Administrador, con validación de fechas 2000–2100 y rango máximo de 1096 días).[cite: 5, 6, 18, 20, 23, 24]

---

## 3. División Frontend

* **Base en `Public/app/js/`**
  * `api.js` (único punto de `fetch` con respuesta `{ok, codigo, mensaje, data}`), `auth.js` (sesión en `sessionStorage`), `ui.js` (componentes sin `innerHTML`), `crud.js` (CRUD reutilizable + `validarVacio`), `shell.js` (menú por rol y navegación por hash `#<id>`), `login.js` y `fotos.js`.
  * Bootstrap 5 en copia local (sin CDN) sirviéndose desde el mismo origen (`/?route=...`).
* **Módulos y criterios**
  * Módulos en `js/modulos/`: `user.js` (CU-02), `equipos.js` y `kits.js` (CU-03, mínimo 2 equipos por kit, catálogos fijos de categorías 1–5 y estados 1–4), `clientes.js` (CU-04), `catalogo.js` (CU-22), `identificar.js` (CU-23), junto con integración de `reservas.js`, `contratos.js`, `politica.js` y `tecnicos.js`, y unificación de `cotizaciones.js` (CU-06 a CU-08).
  * Seguridad en cliente: uso de `textContent` en vez de `innerHTML`, sin almacenar JWT en `localStorage` y validación real de permisos en backend.[cite: 18, 19, 21, 25]

---

## 4. División Recursos y Documentación

* **Guías y documentos técnicos**
  * `CONTEXTO_FRONTEND.md`, `PLANTILLA_MODULO.md`, `FRONTEND_NOTAS_BACKEND.md`, `GUIA_FRONTEND_COMPANEROS_v2.md`, `97_defectos_probables.md`, manual de usuario (12 secciones + anexo de 29 capturas) y tablas de módulos/funcionalidades para E3.
* **Recursos visuales y datos de referencia**
  * Imágenes por categoría (`sonido.jpg`, `iluminacion.jpg`, `camaras.jpg`, `pantallas.jpg`, `mobiliario.jpg`, `kits.jpg` + `generico.svg`).
  * Ejemplos de catálogo/inventario: parlante activo, mezcladora de 16 canales, micrófono inalámbrico, reflector LED, cabeza móvil en mantenimiento, cámara 4K, pantalla LED, tarima, kit de sonido básico y kit de conferencia.[cite: 5, 10, 11, 16, 18, 21]
 
  * Los documentos mencionados (CONTEXTO_FRONTEND.md`, `PLANTILLA_MODULO.md`, `FRONTEND_NOTAS_BACKEND.md`, `GUIA_FRONTEND_COMPANEROS_v2.md`, `97_defectos_probables.md`)
  Se desarrollaron unicamente para hacer pruebas y dar una guía en el desarrollo, no quise agregarlos para no llenar de contenido este .md de archivos.
