<div align="center">

# 🎬 AudioVisual Pro — Sistema de Gestión de Alquiler de Equipo Audiovisual y Producción de Eventos

### Proyecto 7 · Análisis y Diseño del Sistema de Información

[![UNAH](https://img.shields.io/badge/UNAH-Facultad_de_Ciencias_Econ%C3%B3micas-003366?style=for-the-badge)](https://www.unah.edu.hn/)
[![Asignatura](https://img.shields.io/badge/Programaci%C3%B3n_Aplicada-Secci%C3%B3n_0800-1E6091?style=for-the-badge)](#)
[![PHP](https://img.shields.io/badge/PHP-8.0%2F8.2_API_REST-777BB4?style=for-the-badge&logo=php&logoColor=white)](#)
[![MySQL](https://img.shields.io/badge/MySQL-8.0_(29_Tablas_%7C_145%2B_SP)-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](#)
[![Frontend](https://img.shields.io/badge/Frontend-SPA_ES_Modules_%2B_Bootstrap_5-7952B3?style=for-the-badge&logo=bootstrap&logoColor=white)](#)

> **📌 Nota importante de visualización:**  
> Para apreciar correctamente las tablas, los diagramas de flujo, los árboles de directorios y el formato visual de esta documentación, **se recomienda encarecidamente leer este `README.md` directamente desde el repositorio oficial en GitHub** o abrirlo en **Obsidian** (modo vista previa / lectura). Evite abrirlo en editores de texto plano como el Bloc de notas, ya que no renderizan Markdown.  
> 🔗 **Repositorio oficial en GitHub:** [https://github.com/jonatanvar/Programacion_Aplicada_Sistema_De_Informacion_Grupo-7](https://github.com/jonatanvar/Programacion_Aplicada_Sistema_De_Informacion_Grupo-7)

</div>

---

## 🏛️ 1. Información Institucional y Equipo de Desarrollo (Grupo 7)

| Campo | Detalle |
| :--- | :--- |
| **Universidad** | Universidad Nacional Autónoma de Honduras (UNAH) |
| **Facultad** | Facultad de Ciencias Económicas, Administrativas y Contables |
| **Asignatura** | Programación Aplicada — Teledocencia |
| **Sección** | `0800` |
| **Nombre del Trabajo** | Análisis y Diseño del Sistema de Información (Proyecto 7) |
| **Catedrático** | **Obed Humberto Martínez Reyes** |
| **Repositorio GitHub** | [https://github.com/jonatanvar/Programacion_Aplicada_Sistema_De_Informacion_Grupo-7.git](https://github.com/jonatanvar/Programacion_Aplicada_Sistema_De_Informacion_Grupo-7.git) |

### 👥 Integrantes del Grupo 7

| N.º | Nombre Completo del Integrante | Número de Cuenta |
| :---: | :--- | :---: |
| **1** | **Jonatan Isai Varela Giron** | `20231000159` |
| **2** | **Juan Jose Manzanares Nuñez** | `20191032065` |
| **3** | **Cesar Josue Martinez Sosa** | `20222530015` |
| **4** | **Edwin Francisco Cruz Gomez** | `20231000745` |
| **5** | **Alisson Margoth Castillo Vasquez** | `20222500103` |

---

## 📖 2. Descripción General del Sistema

**AudioVisual Pro** es un sistema de información web integral diseñado para administrar la operación completa de una empresa dedicada al **alquiler de equipo audiovisual** (sonido, iluminación, cámaras, pantallas y mobiliario) y a la **producción de eventos** (bodas, conciertos, conferencias y eventos corporativos), incluyendo la asignación del personal técnico especializado que opera los equipos.

### 🎯 Problemática que resuelve
Anteriormente, el control de inventario (superior a **300 equipos**, individuales y agrupados en *kits*) y las fechas de alquiler se gestionaban de forma manual o en calendarios compartidos, generando:
* **Reservas duplicadas** del mismo equipo o *kit* en fechas superpuestas.
* **Falta de trazabilidad** sobre qué cliente o responsable utilizó un equipo que regresó dañado o incompleto.
* **Desconocimiento de rentabilidad real**, sin métricas claras sobre utilización, retorno de inversión (ROI) o gastos de mantenimiento por equipo.

### ✨ Alcance y Capacidades Principales
1. **Catálogo y Kits:** Gestión de más de 300 equipos con código único, número de serie, categoría, costo de adquisición, tarifa diaria y estado, además de paquetes (*kits*) con tarifa propia.
2. **Disponibilidad por Fechas en Tiempo Real:** Verificación automática mediante procedimientos almacenados en MySQL y peticiones asíncronas (`fetch` / AJAX) que detectan solapamientos con reservas activas, mantenimientos y eventos.
3. **Ciclo Comercial Completo:** Cotizaciones con versionado, descuentos automáticos (por volumen y temporada baja), cálculo de transporte y personal técnico, y conversión directa a reserva.
4. **Reservas y Contratos:** Confirmación mediante anticipo mínimo, generación de contrato imprimible con control de copias (`ORIGINAL` / `COPIA`), reprogramación de fechas y cancelación bajo políticas configurables.
5. **Control de Bodega (Salida, Devolución y Liquidación):** Listas de verificación equipo por equipo con condición, accesorios y evidencia fotográfica; cálculo automático de depósitos de garantía, cargos por retraso o daño y liquidación final.
6. **Mantenimiento Preventivo y Correctivo:** Bloqueo automático de equipos en mantenimiento para evitar reservas mientras dure la reparación.
7. **Gestión de Personal Técnico:** Registro por especialidad, validación de cruces de horario, asignación a eventos y cálculo automático de pago.
8. **Dashboard Ejecutivo e Indicadores:** Panel de control con métricas de utilización, ingresos por categoría/temporada, ROI, tasa de incidentes, clientes recurrentes y estado de bodega.
9. **API REST Segura con JWT y Roles:** Control de acceso basado en cuatro perfiles operativos (**Administrador**, **Ventas**, **Bodega** y **Técnico**).

---

## 🛠️ 3. Requisitos Técnicos del Entorno

Antes de instalar o ejecutar el sistema, verifique que su equipo cumpla con los siguientes componentes:

| Componente | Versión / Especificación | Notas Importantes |
| :--- | :--- | :--- |
| **PHP** | **PHP 8.0 / 8.2** o superior | Con extensiones `pdo_mysql`, `json` y `mbstring` habilitadas. |
| **Composer** | Última versión estable | Necesario para instalar las dependencias (`vlucas/phpdotenv` y `firebase/php-jwt`). |
| **Motor de Base de Datos** | **MySQL 8.0** | **Obligatorio MySQL 8.0.** No usar versiones antiguas de MariaDB (ver advertencia abajo). |
| **Cliente SQL** | MySQL Workbench o CLI `mysql` | También compatible con phpMyAdmin configurado sobre MySQL 8.0. |
| **Navegador Web** | Chrome, Edge, Firefox o Brave | Todas las librerías frontend (Bootstrap 5, Icons, Chart.js) son locales; **funciona sin internet**. |

> ⚠️ **Advertencia crítica sobre el motor de base de datos (MySQL 8.0 vs. MariaDB):**  
> Varios procedimientos almacenados de reservas utilizan funciones nativas de MySQL 8.0 como `JSON_TABLE` y `JSON_ARRAYAGG`, las cuales **no existen en MariaDB anterior a la versión 10.6**. El servidor incluido por defecto en instalaciones antiguas de XAMPP suele ser MariaDB 10.4.  
> * Para comprobar su versión ejecute: `SELECT VERSION();`  
> * Si tiene dos servicios instalados (por ejemplo, XAMPP y MySQL Server 8.0), asegúrese de que **únicamente MySQL 8.0** esté activo en el puerto `3306`.

---

## 🚀 4. Guía de Instalación y Orden de Ejecución (Paso a Paso)

Siga estrictamente este orden para dejar el sistema operativo desde cero.

### Paso 1: Clonar o descargar el repositorio e instalar dependencias PHP

1. Ubíquese en la carpeta raíz del proyecto (`Proyecto/`).
2. **Instalación de dependencias (`vendor/`):**  
   > **Si falta la carpeta `vendor/`, ejecutar `composer install` en la raíz del proyecto.**
   ```bash
   composer install
   ```

---

### Paso 2: Preparar la Base de Datos (`alquiler_audiovisual`)

#### 🛡️ Antes de empezar: Respaldo preventivo (opcional pero recomendado)
El script `01 tablas.sql` inicia con `DROP DATABASE IF EXISTS alquiler_audiovisual;`, lo que elimina cualquier base de datos previa con ese nombre para reconstruirla limpia. Las demás bases de datos del servidor **no se tocan**.

* Para verificar si ya existe una base previa:
  ```sql
  SHOW DATABASES LIKE 'alquiler_audiovisual';
  ```
* Si existe y desea conservarla antes de reinstalar, genere un respaldo:
  ```bash
  mysqldump -u root -p alquiler_audiovisual > respaldo_alquiler_audiovisual.sql
  ```

#### 📋 Orden obligatorio de ejecución de los 4 scripts SQL (`SRC/DB/`)

No es necesario crear la base de datos manualmente; el primer script la crea automáticamente. **El orden es estricto: `01 → 02 → 03 → 04`.**

```text
01 tablas.sql ──► 02 procedimientos.sql ──► 03 Datos iniciales.sql ──► 04 datos prueba.sql
(29 tablas)         (145+ procedimientos)       (catálogos y usuarios)     (datos y 300 equipos)
```

| Orden | Archivo en `SRC/DB/` | Descripción de lo que ejecuta | ¿Se puede reejecutar? |
| :---: | :--- | :--- | :--- |
| **1** | `01 tablas.sql` | Borra y crea desde cero la base `alquiler_audiovisual` con sus **29 tablas**, llaves foráneas, restricciones e índices base. | Sí, pero **borra todos los datos** existentes. |
| **2** | `02 procedimientos.sql` | Crea los **145+ procedimientos almacenados (`sp_*`)** que encapsulan la lógica de negocio, disponibilidad, transacciones y dashboard. | Sí (incluye `DROP PROCEDURE IF EXISTS`). |
| **3** | `03 Datos iniciales.sql` | Inserta los catálogos esenciales (roles, estados, categorías, especialidades, políticas de cancelación), los **5 usuarios del sistema** y el personal técnico base. | Sí, no duplica registros. |
| **4** | `04 datos prueba.sql` | Carga clientes, **300 equipos** distribuidos por categoría, *kits*, reservas, cotizaciones, mantenimientos y escenarios listos para probar. | Sí, restaura el estado inicial de pruebas. |

#### 💻 Cómo cargar los scripts SQL

* **Opción A — MySQL Workbench (Windows, macOS o Linux):**
  1. Conéctese a su servidor **MySQL 8.0** (`127.0.0.1`, puerto `3306`).
  2. Vaya a `File → Open SQL Script…` y seleccione `SRC/DB/01 tablas.sql`.
  3. Presione el icono del **rayo completo (⚡ Execute)** para ejecutar todo el archivo (*evite el rayo con cursor, ya que solo corre una sentencia*).
  4. Repita exactamente el mismo proceso con `02 procedimientos.sql`, `03 Datos iniciales.sql` y `04 datos prueba.sql` en ese orden.

* **Opción B — Línea de comandos (`mysql` CLI):**
  Abra una terminal dentro de la carpeta `SRC/DB/` y ejecute:
  ```sql
  mysql -u root -p --default-character-set=utf8mb4
  source 01 tablas.sql;
  source 02 procedimientos.sql;
  source 03 Datos iniciales.sql;
  source 04 datos prueba.sql;
  ```
  *(Nota: En PowerShell de Windows el operador `<` no funciona para redirección de archivos; utilice siempre el comando `source` dentro del cliente `mysql`).*

#### ✅ Verificación de integridad de la base de datos
Ejecute estas consultas para confirmar que la carga finalizó correctamente:

```sql
USE alquiler_audiovisual;

SELECT COUNT(*) AS tablas
  FROM information_schema.tables
 WHERE table_schema = 'alquiler_audiovisual' AND table_type = 'BASE TABLE';

SELECT COUNT(*) AS procedimientos
  FROM information_schema.routines
 WHERE routine_schema = 'alquiler_audiovisual';

SELECT COUNT(*) AS usuarios FROM usuario;
SELECT COUNT(*) AS equipos  FROM equipo;
```

| Objeto Verificado | Valor Esperado |
| :--- | :---: |
| **Tablas base** | `29` |
| **Procedimientos almacenados** | `145+` (incluyendo procedimientos de dashboard/indicadores) |
| **Usuarios iniciales** | `5` (cubriendo los 4 roles del sistema) |
| **Equipos en inventario** | `300` (ampliados para pruebas reales de volumen) |

---

### Paso 3: Configurar variables de entorno (`.env`)

Cree un archivo llamado `.env` en la raíz del proyecto (puede tomar como base `.env.example`) con las credenciales de su servidor MySQL local:

```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=alquiler_audiovisual
DB_USER=root
DB_PASSWORD=
SECRET_KEY=una_clave_larga_y_secreta_para_firmar_tokens_jwt_2026
```

> *Ajuste `DB_USER`, `DB_PASSWORD` y `DB_PORT` según su instalación local. En instalaciones estándar de XAMPP o desarrollo local, `DB_USER` suele ser `root` y `DB_PASSWORD` vacío o la clave definida al instalar MySQL 8.0.*

---

### Paso 4: Levantar el servidor y abrir la aplicación

El sistema utiliza el servidor web embebido de PHP apuntando directamente a la carpeta `Public/`, lo que evita problemas de rutas relativas en Apache.

#### 🔹 Opción 1: Usando XAMPP (solo para el motor de base de datos)
1. Abra el **Panel de Control de XAMPP** y presione **Start** únicamente en **MySQL** (*Apache no es necesario*).
2. Abra una terminal en la raíz del proyecto y ejecute:
   ```bash
   php -S localhost:8000 -t Public
   ```
3. Abra su navegador en: **[http://localhost:8000/app/index.html](http://localhost:8000/app/index.html)**

#### 🔹 Opción 2: Usando MySQL instalado como servicio de Windows (`MySQL80`)
1. Verifique en **Servicios de Windows** (`services.msc`) que el servicio **`MySQL80`** esté en estado *En ejecución*.
2. Abra una terminal en la raíz del proyecto y ejecute:
   ```bash
   php -S localhost:8000 -t Public
   ```
3. Abra su navegador en: **[http://localhost:8000/app/index.html](http://localhost:8000/app/index.html)**

#### 📝 Notas operativas de arranque
* **Puerto único:** No deje dos terminales o servidores ocupando el puerto `8000` simultáneamente.
* **Diagnóstico rápido:** Si el inicio de sesión falla, confirme que MySQL esté encendido, que los datos de `.env` sean correctos y revise el archivo de registro `SRC/Logs/php-error.log`.
* **Actualización de SQL:** Si modifica algún procedimiento almacenado, vuelva a ejecutar `SRC/DB/02 procedimientos.sql`.

---

## 🔑 5. Credenciales y Usuarios de Prueba

Tras ejecutar `03 Datos iniciales.sql`, el sistema cuenta con **5 usuarios preconfigurados** para probar cada uno de los roles y flujos operativos:

| Perfil / Rol | Correo Electrónico | Contraseña | ¿Tiene fila en `tecnico`? | Permisos y Alcance Principal |
| :--- | :--- | :--- | :---: | :--- |
| **Administrador** | `admin@alquiler.local` | `Admin2026` | No | Acceso total: Dashboard e indicadores, catálogo, equipos/kits, clientes, cotizaciones, reservas, contratos, políticas, bodega, mantenimiento, técnicos y usuarios. |
| **Ventas** | `ventas@alquiler.local` | `Ventas2026` | No | Consulta de equipos/kits y catálogo, verificación de disponibilidad, gestión de clientes, creación/versionado de cotizaciones y gestión de reservas/contratos. |
| **Bodega** | `bodega@alquiler.local` | `Bodega2026` | No | Consulta de catálogo/equipos/clientes, identificación por código de barras, entregas/salidas, devoluciones, liquidaciones, indicadores operativos y mantenimiento. |
| **Técnico (Sonido)** | `tecnico1@alquiler.local` | `Tecnico1-2026` | **Sí** (`Sonido`) | Vista enfocada en **Mis asignaciones**: consulta de eventos asignados, aceptación o rechazo de asignaciones y seguimiento operativo. |
| **Técnico (Iluminación)** | `tecnico2@alquiler.local` | `Tecnico2-2026` | **Sí** (`Iluminacion`) | Vista enfocada en **Mis asignaciones**: consulta de eventos asignados, aceptación o rechazo de asignaciones y seguimiento operativo. |

---

## 🏗️ 6. Arquitectura y Estructura de Directorios del Proyecto

El sistema sigue una arquitectura desacoplada **Cliente-Servidor**:
* **Backend:** API REST en **PHP puro (8.0+)** bajo patrón **MVC + Procedimientos Almacenados**, con punto de entrada único (`Public/index.php`) y autenticación sin estado mediante **JWT (HS256)**.
* **Frontend:** Aplicación de una sola página (**SPA**) construida con **HTML5, CSS3, JavaScript nativo (ES Modules)** y **Bootstrap 5** 100 % local (sin dependencias externas por CDN).

### 🌳 Árbol General del Proyecto

```text
Proyecto/
├── .env                               # Variables de entorno (credenciales MySQL y SECRET_KEY) — ignorado por Git
├── .gitignore                         # Exclusiones de repositorio (vendor/, .env, Logs/*.log)
├── .htaccess                          # Reglas de seguridad y reescritura de URLs para Apache
├── composer.json                      # Definición de dependencias PHP (phpdotenv, firebase/php-jwt) y autoload PSR-4
├── composer.lock                      # Versiones exactas bloqueadas de dependencias
├── README.md                          # Documentación principal del sistema
├── Trabajo De Cada Integrante/        # Evidencias individuales y aportes por miembro del Grupo 7
│
├── Public/                            # Raíz pública expuesta por el servidor web (php -S localhost:8000 -t Public)
│   ├── index.php                      # Punto de entrada único de la API REST (?route=modulo/accion/...)
│   └── app/                           # Frontend SPA completo (funciona sin conexión a internet)
│       ├── index.html                 # Pantalla de inicio de sesión (Login)
│       ├── app.html                   # Contenedor principal (Application Shell): barra superior, menú lateral y vista dinámica
│       ├── assets/
│       │   └── img/                   # Logotipo de AudioVisual Pro y fotografías de equipos/categorías
│       ├── css/
│       │   ├── app.css                # Estilos globales, paleta de colores, tarjetas y layout responsivo
│       │   └── modulos/               # Hojas de estilo específicas por pantalla (dashboard.css, reservas.css, etc.)
│       ├── docs/                      # Guías internas de desarrollo frontend (PLANTILLA_MODULO.md, notas de integración)
│       ├── js/                        # Lógica JavaScript modular (ES6 Modules)
│       │   ├── config.js              # Constantes globales: URL base de API, catálogo de roles y rutas de recursos
│       │   ├── api.js                 # Cliente HTTP centralizado (fetch): adjunta JWT y normaliza {ok, codigo, mensaje, data}
│       │   ├── auth.js                # Gestión de sesión en sessionStorage, validación de token y cierre de sesión
│       │   ├── ui.js                  # Componentes reutilizables: alertas, modales, toasts, formato moneda/fecha y validaciones
│       │   ├── crud.js                # Motor genérico de tablas, búsqueda, filtros y formularios para módulos CRUD
│       │   ├── fotos.js               # Resolución inteligente de imágenes de equipos con respaldo automático por categoría
│       │   ├── login.js               # Controlador de la vista de inicio de sesión
│       │   ├── inicio.js              # Lógica de arranque inicial
│       │   ├── shell.js               # Orquestador SPA: renderiza menú por rol, escucha hashchange y carga módulos dinámicamente
│       │   └── modulos/               # Pantallas funcionales independientes del sistema
│       │       ├── dashboard.js       # Panel gerencial: KPIs, gráficos Chart.js y calendario mensual
│       │       ├── equipos.js         # Gestión de inventario de equipos (pestaña Equipos)
│       │       ├── kits.js            # Gestión de paquetes y composición de equipos (pestaña Kits)
│       │       ├── catalogo.js        # Catálogo visual y verificador de disponibilidad por rango de fechas
│       │       ├── identificar.js     # Lectura e identificación rápida de equipos por código / escáner
│       │       ├── clientes.js        # Directorio, historial y calificación de clientes
│       │       ├── cotizaciones.js    # Creación, cálculo de descuentos, versionado y conversión de cotizaciones
│       │       ├── reservas.js        # Gestión de reservas, anticipos, reprogramación y cancelaciones
│       │       ├── contratos.js       # Generación e impresión controlada de contratos
│       │       ├── politica.js        # Configuración de tramos de penalización por cancelación
│       │       ├── bodega.js          # Contenedor operativo de movimientos de bodega
│       │       ├── bodega_salida.js   # Lista de verificación y despacho de equipos
│       │       ├── bodega_devolucion.js # Recepción, inspección y registro de incidentes/retrasos
│       │       ├── bodega_liquidacion.js # Cálculo de cargos, retención/devolución de depósito y cierre
│       │       ├── bodega_comun.js    # Utilidades compartidas entre pantallas de bodega
│       │       ├── indicadores_operacion.js # Indicadores operativos para bodega y administración
│       │       ├── mantenimiento.js   # Programación y cierre de mantenimientos preventivos y correctivos
│       │       ├── tecnicos.js        # Administración de personal técnico y especialidades
│       │       ├── mis_asignaciones.js # Portal del técnico para aceptar/rechazar asignaciones a eventos
│       │       └── user.js            # Administración de cuentas de usuario y bloqueo/desbloqueo
│       └── lib/                       # Librerías de terceros alojadas localmente (sin CDN)
│           ├── bootstrap/             # Bootstrap 5 CSS y JS Bundle
│           ├── bootstrap-icons/       # Iconografía oficial Bootstrap Icons
│           ├── chart.js               # Librería de gráficos para el Dashboard
│           └── fonts/                 # Tipografía local Inter
│
├── SRC/                               # Código fuente privado del Backend (no accesible directamente vía web)
│   ├── Config/                        # Núcleo transversal de configuración, seguridad y reglas
│   │   ├── Security.php               # Generación y validación de tokens JWT (HS256) y control de roles
│   │   ├── Reglas.php                 # Parámetros centralizados de negocio (anticipos, depósitos, descuentos, temporadas)
│   │   ├── Temporada.php              # Configuración auxiliar de temporadas alta y baja
│   │   ├── responsehttp.php           # Estandarización de respuestas JSON y códigos HTTP (200..500)
│   │   └── errorlogs.php              # Manejo silencioso de errores PHP hacia Logs/ y zona horaria America/Tegucigalpa
│   ├── Controllers/                   # Validación de entradas, permisos por rol y orquestación HTTP
│   ├── Models/                        # Capa de acceso a datos mediante PDO y llamadas a procedimientos almacenados
│   ├── Routes/                        # Definición de endpoints REST por recurso y método HTTP
│   ├── DB/                            # Conexión PDO y scripts SQL oficiales del sistema
│   │   ├── connectionDB.php           # Instancia de conexión segura PDO
│   │   ├── dataDB.php                 # Lectura de parámetros desde .env
│   │   ├── sql.php                    # Utilidades auxiliares de consulta
│   │   ├── 01 tablas.sql              # DDL: 29 tablas e integridad referencial
│   │   ├── 02 procedimientos.sql      # Lógica SQL: 145+ procedimientos almacenados sp_*
│   │   ├── 03 Datos iniciales.sql     # Catálogos base, usuarios y técnicos iniciales
│   │   └── 04 datos prueba.sql        # Escenarios de prueba y 300 equipos cargados
│   └── Logs/                          # Registros de auditoría de errores del servidor (php-error.log)
│
└── vendor/                            # Librerías instaladas por Composer (ignorado en Git)
```

---

## 🔄 7. Flujo Interno de Ejecución (Backend y Frontend)

### ⚙️ Ciclo de una Petición en el Backend (`API REST`)

```text
  Cliente (SPA / Thunder Client)
                │
                ▼  HTTP Request + Header: Authorization: Bearer <JWT>
      ┌───────────────────┐
      │ Public/index.php  │ ──► Verifica lista blanca de rutas (?route=modulo/...)
      └─────────┬─────────┘
                ▼
      ┌───────────────────┐
      │   SRC/Routes/     │ ──► Identifica método HTTP (GET, POST, PUT, PATCH, DELETE) y parámetros
      └─────────┬─────────┘
                ▼
      ┌───────────────────┐
      │ SRC/Controllers/  │ ──► Valida JWT (Security.php), verifica rol permitido y sanea entradas
      └─────────┬─────────┘
                ▼
      ┌───────────────────┐
      │   SRC/Models/     │ ──► Ejecuta consultas preparadas PDO: CALL sp_nombre(...)
      └─────────┬─────────┘
                ▼
      ┌───────────────────┐
      │    MySQL 8.0      │ ──► Ejecuta transacción / reglas SQL y devuelve conjunto de resultados
      └─────────┬─────────┘
                ▼
      ┌───────────────────┐
      │ responsehttp.php  │ ──► Devuelve JSON uniforme: { status, message, description, data }
      └───────────────────┘
```

### 🖥️ Ciclo de Navegación en el Frontend (`Public/app/js/shell.js`)

```text
  app.html ──► shell.js (arrancar())
                  │
                  ├── 1. protegerPagina() ──► Lee sesión y JWT en sessionStorage (si no existe, redirige a index.html)
                  ├── 2. MENU.filter()    ──► Filtra opciones laterales según sesion.idRol (comodidad visual)
                  ├── 3. Barra superior   ──► Pinta avatar con iniciales, nombre, rol y botón Salir
                  └── 4. hashchange       ──► Escucha cambios en URL (#catalogo, #reservas, #dashboard...)
                           │
                           ├── Verifica permiso del rol para el módulo solicitado
                           ├── Importa dinámicamente: await import('./modulos/<nombre>.js')
                           └── Ejecuta mod.montar(contenido, sesion) o iniciarCrud(...)
```

---

## ⚖️ 8. Reglas de Negocio Implementadas (`RN-01` a `RN-16`)

El sistema aplica y valida tanto en `SRC/Config/Reglas.php` como en los procedimientos almacenados de MySQL las siguientes reglas de negocio:

| ID | Regla de Negocio | Parámetro / Comportamiento | Módulos donde aplica |
| :---: | :--- | :--- | :--- |
| **RN-01** | **Bloqueo por mantenimiento** | Un equipo en estado `Mantenimiento` no puede reservarse ni despacharse en salida. | Disponibilidad, Cotizaciones, Salida |
| **RN-02** | **Día de devolución ocupado** | Rango cerrado de fechas: el día de devolución cuenta como ocupado; la siguiente reserva inicia al día siguiente. | Disponibilidad, Reservas, Devolución |
| **RN-03** | **Estados que bloquean fechas** | Solo reservas `Confirmada` o `En curso` bloquean calendario. `Pendiente`, `Finalizada`, `Cancelada` y cotizaciones no bloquean. | Disponibilidad, Cotizaciones, Reservas |
| **RN-04** | **Anticipo mínimo** | Para confirmar una reserva se exige al menos el **30 %** del total. | Reservas |
| **RN-05** | **Depósito de garantía** | Equivalente al **20 %** del valor del alquiler para cubrir posibles daños, faltantes o retrasos. | Reservas, Liquidación |
| **RN-06** | **Salida incompleta autorizada** | Ningún contrato puede salir con equipos faltantes sin autorización explícita del **Administrador**. | Salida de Bodega, Liquidación |
| **RN-07** | **Retorno tras daño** | Un equipo devuelto con daño pasa a `Mantenimiento` y no vuelve a `Disponible` hasta cerrar su mantenimiento. | Devolución, Mantenimiento |
| **RN-08** | **Cargo por retraso** | Se cobra **1 día adicional** de tarifa por cada día de retraso en la entrega. | Devolución, Liquidación |
| **RN-09** | **Cargo por daño o faltante** | Se cobra el costo real de reparación/reposición con tope máximo en el **costo de adquisición** del equipo. | Liquidación |
| **RN-10** | **Descuentos automáticos** | **5 %** desde 5 equipos, **10 %** desde 10 equipos, y **10 % adicional** en temporada baja (descuentos mayores requieren Administrador). | Cotizaciones |
| **RN-11** | **Vigencia de cotización** | Toda cotización tiene una vigencia de **15 días**; una vez vencida no puede convertirse en reserva. | Cotizaciones, Reservas |
| **RN-12** | **Penalización por cancelación** | Más de 15 días de anticipación: **0 %**; entre 7 y 15 días: **25 %**; menos de 7 días: **50 %** del anticipo. | Cancelación de Reservas, Políticas |
| **RN-13** | **Pago a personal técnico** | Calculado por tarifa diaria de acuerdo con la especialidad del técnico y duración del evento. | Asignación de Técnicos |
| **RN-14** | **No cruce de horarios técnicos** | Validación automática impide asignar un mismo técnico a dos eventos con fechas superpuestas. | Asignación de Técnicos |
| **RN-15** | **Seguridad de sesión (JWT)** | Token JWT con expiración controlada y bloqueo de cuenta tras **5 intentos fallidos** de inicio de sesión. | Autenticación (`auth`) |
| **RN-16** | **Control de acceso por rol** | Cada endpoint de la API valida el token y el rol autorizado antes de ejecutar cualquier operación. | Todos los módulos |

---

## 🧩 9. Módulos del Sistema y Matriz de Acceso por Rol

| Módulo | Pantalla Frontend (`Public/app/js/modulos/`) | Endpoints API (`SRC/Routes/`) | Admin (1) | Ventas (2) | Bodega (3) | Técnico (4) |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **Autenticación** | `login.js` | `auth` | ✅ | ✅ | ✅ | ✅ |
| **Dashboard e Indicadores** | `dashboard.js` | `dashboard/*` | ✅ | ❌ | ❌ | ❌ |
| **Equipos y Kits** | `equipos.js`, `kits.js` | `equipo/*`, `kit/*` | ✅ *(CRUD)* | 👁️ *(Consulta)* | 👁️ *(Consulta)* | ❌ |
| **Catálogo y Disponibilidad** | `catalogo.js` | `catalogo/*` | ✅ | ✅ | ✅ | ❌ |
| **Identificar Equipo** | `identificar.js` | `equipo/codigo/*` | ✅ | ❌ | ✅ | ❌ |
| **Clientes** | `clientes.js` | `cliente/*` | ✅ | ✅ | 👁️ *(Consulta)* | ❌ |
| **Cotizaciones** | `cotizaciones.js` | `cotizacion/*` | ✅ | ✅ | ❌ | ❌ |
| **Reservas y Contratos** | `reservas.js`, `contratos.js` | `reserva/*`, `contrato/*` | ✅ | ✅ | 👁️ *(Consulta)* | ❌ |
| **Políticas de Cancelación** | `politica.js` | `politica/*` | ✅ *(Edita)* | 👁️ *(Consulta)* | ❌ | ❌ |
| **Bodega (Salida / Devolución / Liquidación)** | `bodega*.js` | `salida/*`, `devolucion/*`, `liquidacion/*` | ✅ | ❌ | ✅ | ❌ |
| **Indicadores Operativos** | `indicadores_operacion.js` | `indicador/*` | ✅ | ❌ | ✅ | ❌ |
| **Mantenimiento** | `mantenimiento.js` | `mantenimiento/*` | ✅ | ❌ | ✅ | ❌ |
| **Personal Técnico y Asignaciones** | `tecnicos.js` | `tecnico/*`, `asignacion/*` | ✅ | ❌ | ❌ | ❌ |
| **Mis Asignaciones (Portal Técnico)** | `mis_asignaciones.js` | `mis_asignaciones/*` | ❌ | ❌ | ❌ | ✅ |
| **Usuarios y Seguridad** | `user.js` | `user/*` | ✅ | ❌ | ❌ | ❌ |

---

## 🔐 10. Medidas de Seguridad Implementadas

* **Autenticación JWT (`HS256`):** Cada petición protegida exige la cabecera `Authorization: Bearer <token>`, validada en el servidor por `Security.php`.
* **Almacenamiento volátil en cliente:** El token se almacena en `sessionStorage`, eliminándose automáticamente al cerrar la pestaña o navegador.
* **Prevención de Inyección SQL (SQLi):** El 100 % de las consultas en los modelos PHP utilizan **consultas preparadas (`PDO`)** invocando procedimientos almacenados tipados.
* **Prevención de Cross-Site Scripting (XSS):** En el frontend ningún dato proveniente de la API se inyecta mediante `innerHTML`; todos los nodos DOM se construyen con `document.createElement` y `textContent` a través de `ui.js`.
* **Doble capa de autorización:** Ocultar opciones en el menú lateral (`shell.js`) mejora la experiencia de usuario, pero **cada controlador en PHP valida nuevamente el token y el rol** en cada petición HTTP.
* **Ocultamiento de errores internos:** `errorlogs.php` desactiva la salida de errores en pantalla y los registra en `SRC/Logs/php-error.log` con zona horaria `America/Tegucigalpa`.

---

## 🧪 11. Metodología de Trabajo, Pruebas y Problemas Resueltos

### 🔄 Organización en 5 Ciclos de Desarrollo
El equipo dividió la construcción del sistema en **5 ciclos incrementales**:
1. **Ciclo 1:** Seguridad, usuarios, roles, catálogo de equipos, *kits* y clientes.
2. **Ciclo 2:** Consulta de disponibilidad por rango de fechas y módulo de cotizaciones con versionado.
3. **Ciclo 3:** Reservas, anticipos, contratos imprimibles, cambios de fecha y políticas de cancelación.
4. **Ciclo 4:** Operación de bodega (listas de verificación de salida, devolución, fotos, liquidación y mantenimiento).
5. **Ciclo 5:** Personal técnico, asignaciones a eventos y dashboard gerencial con indicadores y gráficos.

Para cada módulo se siguió un flujo estandarizado: **Procedimiento Almacenado (SQL) → Modelo (PDO) → Controlador (Validaciones/Roles) → Ruta (`SRC/Routes/`) → Pruebas de API con Thunder Client** (validando respuestas `200`, `201`, `400`, `401`, `403` y `404`).

### 🛠️ Incidencias Detectadas y Resueltas durante el Desarrollo

| Incidencia / Hallazgo | Causa Raíz | Solución Aplicada |
| :--- | :--- | :--- |
| **Imágenes rotas al ampliar inventario a 300 equipos** | No existían archivos `.jpg` individuales para los 280 equipos nuevos ni archivos genéricos por nombre de categoría. | Se actualizó `fotos.js`, `catalogo.js` y `equipos.js` con respaldo escalonado hacia fotos reales de cada categoría y SVG genérico. |
| **Total en `0.00` en listado de cotizaciones** | Diferencia entre el nombre del campo calculado en la consulta SQL y el esperado por la vista. | Se alineó el procedimiento almacenado y se agregó respaldo de lectura de importes en `cotizaciones.js`. |
| **Menú "Técnicos" duplicado y Error 500 en Técnicos** | Existía una entrada residual con `modulo: null` en `shell.js` y `TecnicoController.php` conservaba lógica de usuarios. | Se limpió el arreglo `MENU` en `shell.js` y se reescribió `TecnicoController.php` con sus validaciones propias. |
| **Desfase de un día en fechas del navegador** | Conversión automática a UTC mediante `toISOString()`. | Se reemplazó el formateo por manejo explícito de fecha local (`AAAA-MM-DD`). |
| **Desborde horizontal en móvil en Reservas** | La tabla/cuadrícula excedía el ancho del viewport en pantallas pequeñas. | Se encapsuló en contenedor responsivo con desplazamiento controlado en `reservas.css`. |
| **Concurrencia en impresión de contratos** | Dos solicitudes simultáneas podían marcar un contrato como `ORIGINAL`. | Se envolvió `sp_contrato_marcar_impresion` en transacción con bloqueo de fila (`FOR UPDATE`). |

---

## 🩺 12. Solución de Problemas Frecuentes (Troubleshooting)

| Síntoma / Mensaje | Causa Probable | Solución |
| :--- | :--- | :--- |
| **`Error 1046: No database selected`** | Se ejecutó `02`, `03` o `04` sin haber ejecutado previamente `01 tablas.sql`. | Ejecute los scripts en orden estricto comenzando desde `01 tablas.sql`. |
| **`Error 1064` cerca de `JSON_TABLE` o `JSON_ARRAYAGG`** | El servidor activo es MariaDB antigua (ej. XAMPP por defecto) en lugar de MySQL 8.0. | Detenga MariaDB y deje encendido únicamente el servicio **MySQL 8.0** en el puerto `3306`. |
| **`1305 PROCEDURE ... does not exist` (Warning)** | Aviso normal al ejecutar `02 procedimientos.sql` en una base nueva por los `DROP PROCEDURE IF EXISTS`. | No requiere acción; no es un error (los errores reales muestran `Error Code` y detienen la ejecución). |
| **`Error 1175` (Safe Update Mode en Workbench)** | Ejecución parcial de sentencias sin desactivar el modo seguro. | Ejecute el script completo usando el rayo general (⚡) en Workbench. |
| **Error de conexión en Login (`codigo === 0`)** | El servidor PHP embebido no está corriendo en `localhost:8000` o MySQL está detenido. | Inicie MySQL 8.0 y ejecute `php -S localhost:8000 -t Public` en la raíz del proyecto. |
| **Fechas vencidas en escenarios de prueba** | Algunos registros de `04 datos prueba.sql` se calculan relativos a la fecha actual. | Reejecute `SRC/DB/04 datos prueba.sql` para refrescar los escenarios. |

---

## 📌 13. Notas Finales y Decisiones de Diseño Conocidas

* **Cotizaciones con personal técnico:** Se incorporó la columna `costo_personal` en `version_cotizacion` (`01 tablas.sql`) para desglosar el costo operativo de técnicos asignados.
* **Estado `Pendiente` en reservas:** Además de los 4 estados operativos principales (`Confirmada`, `En curso`, `Finalizada`, `Cancelada`), existe el estado `Pendiente` para reservas recién generadas desde una cotización antes de registrar su anticipo.
* **Cálculo de total en reservas desde cotización:** El monto total de una reserva convertida desde cotización incluye descuentos aplicables, transporte y personal técnico, por lo que puede diferir de la suma simple de líneas de equipos.
* **Liquidación con salida incompleta (`RN-06`):** El flujo de liquidación utiliza `sp_liquidacion_liquidar`, permitiendo cerrar correctamente reservas cuya salida incompleta fue autorizada por un Administrador.
* **Restauración de `04 datos prueba.sql`:** Si tras realizar pruebas destructivas (como devolución con daño en la reserva de prueba 12) aparece un conflicto de llave foránea al reejecutar únicamente `04`, ejecute la secuencia completa `01 → 02 → 03 → 04`.

---

<div align="center">

**Desarrollado por el Grupo 7 · Programación Aplicada (Sección 0800)**  
**Universidad Nacional Autónoma de Honduras (UNAH)**

</div>