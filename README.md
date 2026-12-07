<<<<<<< HEAD
# Sistema de gestión de alquiler de equipo audiovisual (Proyecto 7)

API REST en PHP puro (arquitectura modular) con MySQL y autenticación JWT.
Ejercicio de comprensión: **CRUD del módulo Equipos (CU-03: Gestionar equipos y kits)**,
sobre la base de seguridad ya construida en clase (login, JWT y roles).

- **Autor:** Jonatan Isai Varela Giron
- **Número de cuenta** 20231000159
-**Número de grupo** 7
- **Curso:** Programación Aplicada, UNAH (Informática Administrativa)

---

## 1. Requisitos

- PHP 8.2 o superior
- MySQL 8.0 (servidor corriendo en `127.0.0.1:3306`)
- Composer
- Cliente para probar la API (Thunder Client, Postman o Insomnia)

## 2. Instalación

### 2.1 Base de datos

Ejecutar los scripts de la carpeta `BaseDatos/` **en este orden** (Workbench: abrir el archivo y ejecutar todo con el rayo):

| # | Archivo                          | Contenido |
|---|---------                         |-----------|
| 01 | `01_tablas.sql`                 | Crea la base `alquiler_audiovisual` y las 29 tablas |
| 02 | `02_procedimientos.sql`         | Procedimientos de negocio (disponibilidad, salida, devolución, liquidación) |
| 03 | `03_procedimientos_usuarios.sql`| Procedimientos `sp_usuario_*` (login, registro, CRUD de usuarios) |
| 04 | `04_datos_iniciales.sql`        | Roles, estados, categorías, administrador y un usuario de Ventas |
| 05 | `05_procedimientos_equipos.sql` | Procedimientos `sp_equipo_*` (CRUD de equipos y reglas A1/A2/A3) |
| 06 | `06_datos_prueba_equipos.sql`   | 9 equipos y un kit de prueba |
| 07 | `07_datos_prueba_reservas.sql`  | Cliente y reserva Confirmada (para probar la regla A2) |

> **Advertencia:** `01_tablas.sql` incluye `DROP DATABASE`. Al ejecutarlo se **borra y recrea** la base completa.

### 2.2 Proyecto PHP

1. Copiar `.env.example` como `.env` y completar los valores (usuario y clave de MySQL, `SECRET_KEY`).
2. Instalar dependencias (si no viene la carpeta `vendor`):
   ```
   composer install
   ```
3. Levantar el servidor desde la raíz del proyecto:
   ```
   php -S localhost:8000 -t Public
   ```

Todas las rutas se consumen con el parámetro `route`, por ejemplo: `http://localhost:8000/?route=equipo`.

## 3. Usuarios de prueba

| Rol           | Correo                 |  Clave      | 
|---------------|-------- ---------------|-------      |
| Administrador | `admin@alquiler.local` | `Admin2026` |
| Ventas        | `ventas@alquiler.local`| `Ventas2026`|

Son credenciales **solo de prueba**.

## 4. Autenticación

1. `POST /?route=auth` con el cuerpo:
   ```json
   { "correo": "admin@alquiler.local", "clave": "Admin2026" }
   ```
2. La respuesta incluye `data.token`. Enviarlo en todas las demás rutas:
   ```
   Authorization: Bearer <token>
   ```
3. El token vence a las **6 horas**. Sin token (o con token vencido) la API rechaza la petición.

## 5. Rutas de la API

### Seguridad

| Método | Ruta          | Descripción                     | Permiso |
|--------|-----          |-------------|---------           |
| POST   | `?route=auth` | Iniciar sesión (devuelve JWT)    | Público |

### Usuarios

| Método | Ruta |                     Descripción                            |  Permiso |
|--------|------|-------------           |-----                              |
| POST   | `?route=user`                 | Registrar usuario                 | Token    |
| GET    | `?route=user`                 | Listar usuarios                   | Token   |
| GET    | `?route=user/{id}`            | Consultar un usuario              | Token    |
| PATCH  | `?route=user/password/{id}`   | Cambiar contraseña                | Propio usuario o Administrador |
| PUT    | `?route=user/{id}`            | Actualizar usuario completo       | Administrador |
| DELETE | `?route=user/{id}`            | Desactivar usuario (baja lógica)  | Administrador |

### Equipos (CU-03)

| Método | Ruta                                                   | Descripción                           | Permiso |
|--------|------                                                  |-------------                          |---------|
| POST   | `?route=equipo`                                        | Registrar equipo                 | Administrador |
| GET    | `?route=equipo`                                        | Listar equipos                        | Token |
| GET    | `?route=equipo/{id}`                                   | Consultar un equipo (incluye sus kits) | Token |
| PUT    | `?route=equipo/{id}`                                   | Actualizar equipo completo       | Administrador |
| DELETE | `?route=equipo/{id}`                                   | Dar de baja (baja lógica)        | Administrador |
| GET    | `?route=equipo/disponibles/{AAAA-MM-DD}/{AAAA-MM-DD}`       | Equipos libres en un rango         | Token |
| GET    | `?route=equipo/verificar/{equipo\|kit}/{id}/{inicio}/{fin}` | Conflictos de disponibilidad     | Token |

Ejemplo de cuerpo para `POST` y `PUT` de equipo:

```json
{
  "codigo": "SON-010",
  "numero_serie": "SN-90010",
  "nombre": "Parlante activo 12 pulgadas",
  "id_categoria": 1,
  "id_estado_equipo": 1,
  "costo_adquisicion": 4000.00,
  "tarifa_dia": 300.00,
  "fecha_adquisicion": "2026-01-15"
}
```

Categorías: 1 Sonido, 2 Iluminacion, 3 Camaras, 4 Pantallas, 5 Mobiliario.
Estados: 1 Disponible, 2 Alquilado, 3 Mantenimiento, 4 Baja.

## 6. Reglas de negocio del CU-03

- **A1: duplicados.** No se permite repetir `codigo` ni `numero_serie` (en la creación y en la edición, ignorando al propio equipo). Responde 400 con un mensaje claro.
- **A2: baja con reservas.** No se puede dar de baja (por `DELETE` o cambiando el estado a `Baja` con `PUT`) un equipo que tenga reservas **Confirmadas** o **En curso**. Responde 400 explicando el motivo.
- **A3: equipo en un kit.** Al dar de baja un equipo que pertenece a un kit activo, la operación se realiza y la respuesta incluye `data.advertencia` con el nombre de los kits afectados.
- **Eliminar = baja lógica.** El equipo pasa al estado `Baja`; no se borra la fila para conservar el historial de reservas y mantenimientos.
- **Permisos.** Solo el Administrador crea, edita y da de baja equipos (otros roles reciben 403). Cualquier usuario con token puede consultarlos.

## 7. Códigos de respuesta

| Código  | Significado |
|---------|-------------|
| 200     | Operación exitosa |
| 201     | Recurso creado |
| 400     | Datos inválidos, regla de negocio incumplida o token ausente |
| 401     | Credenciales incorrectas o token inválido/vencido |
| 403     | Sin permisos para la acción |
| 404     | Ruta no encontrada |
| 500     | Error interno (el detalle queda en `SRC/Logs/php-error.log`) |

## 8. Procedimientos almacenados agregados

Se agregaron, sin modificar el modelo de datos ni los scripts ya revisados:

- **Usuarios (`03`):** `sp_usuario_obtener_login`, `sp_usuario_consultar_correo`, `sp_usuario_registrar`, `sp_usuario_listar`, `sp_usuario_obtener_por_id`, `sp_usuario_actualizar_clave`, `sp_usuario_actualizar`, `sp_usuario_desactivar`.
- **Equipos (`05`):** `sp_equipo_listar`, `sp_equipo_obtener_por_id`, `sp_equipo_duplicado`, `sp_equipo_estado_nombre`, `sp_equipo_reservas_activas`, `sp_equipo_kits`, `sp_equipo_registrar`, `sp_equipo_actualizar`, `sp_equipo_baja`.

## 9. Pruebas sugeridas

1. Login con el administrador y con Ventas.
2. `POST equipo` con el token de Ventas: debe responder **403**.
3. `POST equipo` repetido: debe responder **400** (A1).
4. `DELETE equipo/4` (`ILU-001`, con reserva Confirmada): debe responder **400** (A2).
5. `DELETE equipo/1` (`SON-001`, dentro de `KIT-001`): debe responder **200** con `advertencia` (A3).
6. `GET equipo/verificar/equipo/4/2026-12-11/2026-12-11`: `disponible: false`.

## 10. Si se borran los datos de prueba

Con las tablas intactas, volver a ejecutar en orden `04`, `06` y `07` (se pueden repetir sin duplicar datos). Si se borró toda la base, ejecutar de nuevo `01` a `07`.

## 11. Estructura del proyecto

```
Proyecto/
├── Public/            index.php, .htaccess
├── SRC/
│   ├── Config/        errorlogs, responseHTTP, Security
│   ├── Controllers/   UserController, EquipoController
│   ├── DB/            connectionDB, dataDB, sql
│   ├── Logs/          php-error.log
│   ├── Models/        UserModel, EquipoModel
│   └── Routes/        auth, user, equipo
├── BaseDatos/         scripts 01 a 07
├── .env.example
└── composer.json
=======
# Sistema de gestión de alquiler de equipo audiovisual (Proyecto 7)

API REST en PHP puro (arquitectura modular) con MySQL y autenticación JWT.
Ejercicio de comprensión: **CRUD del módulo Equipos (CU-03: Gestionar equipos y kits)**,
sobre la base de seguridad ya construida en clase (login, JWT y roles).

- **Autor:** Jonatan Isai Varela Giron
- **Número de cuenta** 20231000159
-**Número de grupo** 7
- **Curso:** Programación Aplicada, UNAH (Informática Administrativa)

---

## 1. Requisitos

- PHP 8.2 o superior
- MySQL 8.0 (servidor corriendo en `127.0.0.1:3306`)
- Composer
- Cliente para probar la API (Thunder Client, Postman o Insomnia)

## 2. Instalación

### 2.1 Base de datos

Ejecutar los scripts de la carpeta `BaseDatos/` **en este orden** (Workbench: abrir el archivo y ejecutar todo con el rayo):

| # | Archivo                          | Contenido |
|---|---------                         |-----------|
| 01 | `01_tablas.sql`                 | Crea la base `alquiler_audiovisual` y las 29 tablas |
| 02 | `02_procedimientos.sql`         | Procedimientos de negocio (disponibilidad, salida, devolución, liquidación) |
| 03 | `03_procedimientos_usuarios.sql`| Procedimientos `sp_usuario_*` (login, registro, CRUD de usuarios) |
| 04 | `04_datos_iniciales.sql`        | Roles, estados, categorías, administrador y un usuario de Ventas |
| 05 | `05_procedimientos_equipos.sql` | Procedimientos `sp_equipo_*` (CRUD de equipos y reglas A1/A2/A3) |
| 06 | `06_datos_prueba_equipos.sql`   | 9 equipos y un kit de prueba |
| 07 | `07_datos_prueba_reservas.sql`  | Cliente y reserva Confirmada (para probar la regla A2) |

> **Advertencia:** `01_tablas.sql` incluye `DROP DATABASE`. Al ejecutarlo se **borra y recrea** la base completa.

### 2.2 Proyecto PHP

1. Copiar `.env.example` como `.env` y completar los valores (usuario y clave de MySQL, `SECRET_KEY`).
2. Instalar dependencias (si no viene la carpeta `vendor`):
   ```
   composer install
   ```
3. Levantar el servidor desde la raíz del proyecto:
   ```
   php -S localhost:8000 -t Public
   ```

Todas las rutas se consumen con el parámetro `route`, por ejemplo: `http://localhost:8000/?route=equipo`.

## 3. Usuarios de prueba

| Rol           | Correo                 |  Clave      | 
|---------------|-------- ---------------|-------      |
| Administrador | `admin@alquiler.local` | `Admin2026` |
| Ventas        | `ventas@alquiler.local`| `Ventas2026`|

Son credenciales **solo de prueba**.

## 4. Autenticación

1. `POST /?route=auth` con el cuerpo:
   ```json
   { "correo": "admin@alquiler.local", "clave": "Admin2026" }
   ```
2. La respuesta incluye `data.token`. Enviarlo en todas las demás rutas:
   ```
   Authorization: Bearer <token>
   ```
3. El token vence a las **6 horas**. Sin token (o con token vencido) la API rechaza la petición.

## 5. Rutas de la API

### Seguridad

| Método | Ruta          | Descripción                     | Permiso |
|--------|-----          |-------------|---------           |
| POST   | `?route=auth` | Iniciar sesión (devuelve JWT)    | Público |

### Usuarios

| Método | Ruta |                     Descripción                            |  Permiso |
|--------|------|-------------           |-----                              |
| POST   | `?route=user`                 | Registrar usuario                 | Token    |
| GET    | `?route=user`                 | Listar usuarios                   | Token   |
| GET    | `?route=user/{id}`            | Consultar un usuario              | Token    |
| PATCH  | `?route=user/password/{id}`   | Cambiar contraseña                | Propio usuario o Administrador |
| PUT    | `?route=user/{id}`            | Actualizar usuario completo       | Administrador |
| DELETE | `?route=user/{id}`            | Desactivar usuario (baja lógica)  | Administrador |

### Equipos (CU-03)

| Método | Ruta                                                   | Descripción                           | Permiso |
|--------|------                                                  |-------------                          |---------|
| POST   | `?route=equipo`                                        | Registrar equipo                 | Administrador |
| GET    | `?route=equipo`                                        | Listar equipos                        | Token |
| GET    | `?route=equipo/{id}`                                   | Consultar un equipo (incluye sus kits) | Token |
| PUT    | `?route=equipo/{id}`                                   | Actualizar equipo completo       | Administrador |
| DELETE | `?route=equipo/{id}`                                   | Dar de baja (baja lógica)        | Administrador |
| GET    | `?route=equipo/disponibles/{AAAA-MM-DD}/{AAAA-MM-DD}`       | Equipos libres en un rango         | Token |
| GET    | `?route=equipo/verificar/{equipo\|kit}/{id}/{inicio}/{fin}` | Conflictos de disponibilidad     | Token |

Ejemplo de cuerpo para `POST` y `PUT` de equipo:

```json
{
  "codigo": "SON-010",
  "numero_serie": "SN-90010",
  "nombre": "Parlante activo 12 pulgadas",
  "id_categoria": 1,
  "id_estado_equipo": 1,
  "costo_adquisicion": 4000.00,
  "tarifa_dia": 300.00,
  "fecha_adquisicion": "2026-01-15"
}
```

Categorías: 1 Sonido, 2 Iluminacion, 3 Camaras, 4 Pantallas, 5 Mobiliario.
Estados: 1 Disponible, 2 Alquilado, 3 Mantenimiento, 4 Baja.

## 6. Reglas de negocio del CU-03

- **A1: duplicados.** No se permite repetir `codigo` ni `numero_serie` (en la creación y en la edición, ignorando al propio equipo). Responde 400 con un mensaje claro.
- **A2: baja con reservas.** No se puede dar de baja (por `DELETE` o cambiando el estado a `Baja` con `PUT`) un equipo que tenga reservas **Confirmadas** o **En curso**. Responde 400 explicando el motivo.
- **A3: equipo en un kit.** Al dar de baja un equipo que pertenece a un kit activo, la operación se realiza y la respuesta incluye `data.advertencia` con el nombre de los kits afectados.
- **Eliminar = baja lógica.** El equipo pasa al estado `Baja`; no se borra la fila para conservar el historial de reservas y mantenimientos.
- **Permisos.** Solo el Administrador crea, edita y da de baja equipos (otros roles reciben 403). Cualquier usuario con token puede consultarlos.

## 7. Códigos de respuesta

| Código  | Significado |
|---------|-------------|
| 200     | Operación exitosa |
| 201     | Recurso creado |
| 400     | Datos inválidos, regla de negocio incumplida o token ausente |
| 401     | Credenciales incorrectas o token inválido/vencido |
| 403     | Sin permisos para la acción |
| 404     | Ruta no encontrada |
| 500     | Error interno (el detalle queda en `SRC/Logs/php-error.log`) |

## 8. Procedimientos almacenados agregados

Se agregaron, sin modificar el modelo de datos ni los scripts ya revisados:

- **Usuarios (`03`):** `sp_usuario_obtener_login`, `sp_usuario_consultar_correo`, `sp_usuario_registrar`, `sp_usuario_listar`, `sp_usuario_obtener_por_id`, `sp_usuario_actualizar_clave`, `sp_usuario_actualizar`, `sp_usuario_desactivar`.
- **Equipos (`05`):** `sp_equipo_listar`, `sp_equipo_obtener_por_id`, `sp_equipo_duplicado`, `sp_equipo_estado_nombre`, `sp_equipo_reservas_activas`, `sp_equipo_kits`, `sp_equipo_registrar`, `sp_equipo_actualizar`, `sp_equipo_baja`.

## 9. Pruebas sugeridas

1. Login con el administrador y con Ventas.
2. `POST equipo` con el token de Ventas: debe responder **403**.
3. `POST equipo` repetido: debe responder **400** (A1).
4. `DELETE equipo/4` (`ILU-001`, con reserva Confirmada): debe responder **400** (A2).
5. `DELETE equipo/1` (`SON-001`, dentro de `KIT-001`): debe responder **200** con `advertencia` (A3).
6. `GET equipo/verificar/equipo/4/2026-12-11/2026-12-11`: `disponible: false`.

## 10. Si se borran los datos de prueba

Con las tablas intactas, volver a ejecutar en orden `04`, `06` y `07` (se pueden repetir sin duplicar datos). Si se borró toda la base, ejecutar de nuevo `01` a `07`.

## 11. Estructura del proyecto

```
Proyecto/
├── Public/            index.php, .htaccess
├── SRC/
│   ├── Config/        errorlogs, responseHTTP, Security
│   ├── Controllers/   UserController, EquipoController
│   ├── DB/            connectionDB, dataDB, sql
│   ├── Logs/          php-error.log
│   ├── Models/        UserModel, EquipoModel
│   └── Routes/        auth, user, equipo
├── BaseDatos/         scripts 01 a 07
├── .env.example
└── composer.json
>>>>>>> 8a9eabe15d60a66a3999c0677a74fa03f8b1935b
``