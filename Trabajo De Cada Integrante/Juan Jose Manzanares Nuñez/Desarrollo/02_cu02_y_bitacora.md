# Revisión del CU-02 (usuarios y roles) y bitácora

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

Quise crear el CU-02 desde cero porque el que había hecho antes usaba nombres distintos. Empecé con un módulo paralelo (`Usuario*`, ruta `usuario`, procedimientos `sp_gestion_usuario_*`), pero después comprobé que **la base del proyecto ya incluye el CU-02**: `UserController`, `UserModel`, la ruta `user` y los 10 procedimientos `sp_usuario_*`. Duplicarlo habría dejado dos rutas y dos controladores para lo mismo, así que **descarté el módulo paralelo** y eliminé esos archivos.

**Revisión de lo que ya existía.**

| Requisito del CU-02 | ¿Estaba? |
|---|---|
| Crear usuario con rol (solo Administrador) | Sí |
| Clave guardada cifrada | Sí, con `Security::createPassword` |
| A1: correo duplicado se rechaza | Sí |
| Editar usuario y rol | Sí, con `PUT user/{id}` |
| Activar y desactivar | Sí (el `PUT` con `activo` y el `DELETE`) |
| A2: usuario desactivado no inicia sesión | Sí, en el login |
| Solo Administrador (RN-16) | Sí |
| Un administrador no puede desactivar su propia cuenta | Sí |
| **Bitácora de las acciones (RF-36)** | **No** |

Lo único que faltaba era la bitácora: ningún procedimiento del script `03` escribía en la tabla `bitacora`.

**Lo que agregué.**

- Un procedimiento nuevo, `sp_bitacora_registrar` (incluido en `10_procedimientos_cotizaciones.sql`).
- En `UserModel.php`, un método `bitacora()` y 4 llamadas: crear usuario, editar, desactivar y cambiar clave. El ID de quien realiza la acción sale del token. Cada llamada lleva un comentario `NUEVO RF-36`.
- El controlador y las rutas no se modificaron.

**Pruebas (28 de noviembre).**

| Prueba | Resultado |
|---|---|
| Crear el usuario `prueba.cu02@alquiler.local` (rol 2) con el Administrador | 201 «Usuario registrado exitosamente.» |
| Inicio de sesión con ese usuario | 200 con token y `id_rol` 2 (confirma que la clave quedó cifrada de forma compatible con el login) |
| **A1:** repetir el mismo POST | 400 «El correo ya está registrado en la BD.» |
| Revisión de la bitácora en phpMyAdmin | Una sola fila nueva: «Crear usuario», `id_usuario` 3 (el Administrador), «Correo prueba.cu02@alquiler.local, rol 2». La petición rechazada no dejó fila |
