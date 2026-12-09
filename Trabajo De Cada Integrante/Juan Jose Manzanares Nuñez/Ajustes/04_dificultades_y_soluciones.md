# Dificultades encontradas y cómo se resolvieron

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

**1. «404 Not Found» en Thunder Client.** El POST a `.../public/cotizacion` devolvía una página de Apache. A la URL le faltaba `?route=`: todas las rutas del proyecto se llaman como `.../public/?route=cotizacion`. Solución: escribir la URL completa.

**2. «Invalid URL».** Había escrito la palabra `GET` dentro del campo de la dirección, cuando el método ya estaba seleccionado aparte. Solución: borrarla.

**3. Respuesta 400 genérica «Solicitud incorrecta».** Las causas que revisé fueron la falta del token y que la ruta `cotizacion` no estuviera registrada en la lista `$lista` de `Public/index.php`. Ambas se verifican siempre antes de probar.

**4. Formato del inicio de sesión.** Probé el login con el formato del manual de clase (correo y clave dentro de la URL). En este proyecto el login es un **POST con el correo y la clave en el cuerpo**, en JSON.

**5. Error 500: «PROCEDURE sp_usuario_obtener_login does not exist».** En mi base no estaban cargados todos los scripts base: una consulta a `information_schema.ROUTINES` mostró solo los procedimientos de cotizaciones y de usuarios, sin ningún `sp_equipo_*` ni los del script `02`. Importé lo que faltaba (el `02` y el `05`) y confirmé que los procedimientos de usuarios incluyeran `sp_usuario_obtener_login`. También revisé que `p_tipo` estuviera en `VARCHAR(6)`, porque con 5 letras `'equipo'` produce el error «Data too long».

**6. «Lock wait timeout exceeded» al guardar una cotización (26 de noviembre).** La petición se quedaba cargando y el log decía `1205 Lock wait timeout exceeded`. `getConnection()` abre una conexión nueva en cada llamada: yo abría la transacción en una conexión y los procedimientos corrían en otras. La versión necesitaba leer la cotización recién insertada, que seguía sin confirmar en la primera conexión, y esperaba hasta el timeout. Solución: usar **la misma conexión** en toda la transacción (la paso como parámetro a los métodos que guardan y registro cuál es la conexión de la transacción para hacer el rollback en la correcta). Comprobé que no quedó basura: `SELECT COUNT(*) FROM cotizacion` dio 1 (solo la de ejemplo) y después el POST respondió 201.

**7. No había clientes en la base.** `SELECT COUNT(*) FROM cliente` dio 0 y el script de datos no insertaba la cotización de ejemplo. Creé un cliente de prueba a mano. Después, por la regla de que los datos de prueba no repitan clientes, lo quité del script: la cotización de ejemplo usa el primer cliente que exista.

**8. Una prueba mal armada.** El JSON de la prueba de 10 líneas no era válido (faltaban comas) y, además, con los equipos libres más el kit solo llegaba a 8 líneas, que da 5 % y no 10 %. Creé 3 equipos de prueba (`TST-001` a `TST-003`) para llegar a 10 líneas.

**9. Regla de máximo 2 archivos SQL por ciclo.** Tenía `10`, `11`, `12` y un `14` aparte con la bitácora. Uní todos los procedimientos en `10_procedimientos_cotizaciones.sql` (19 procedimientos, con todos los `DROP` juntos al inicio y un solo bloque `DELIMITER //`) y dejé los datos en `11_datos_prueba_cotizaciones.sql`. Quité el `INSERT` del estado `Pendiente` (ya viene en los datos iniciales) y el cliente de prueba. Revisé la estructura con un script (19 `DROP`, 19 `CREATE`, 19 `END //` y un solo `USE`) y luego importé cada archivo dos veces seguidas.

**10. Archivos con nombres antiguos.** En mi carpeta `BaseDatos/` tenía archivos renombrados como `08`, `09` y `10`. Los dejé como `10_procedimientos_cotizaciones.sql` y `11_datos_prueba_cotizaciones.sql` para evitar duplicados.

**11. Error «expected 5, got 6» al agregar el costo del personal (2 de diciembre).** Después de actualizar el Model, el POST daba 500 y el log decía `1318 Incorrect number of arguments for PROCEDURE sp_cotizacion_nueva_version; expected 5, got 6`. El Model nuevo enviaba 6 parámetros, pero en la base seguía el procedimiento antiguo, de 5. Ejecuté los tres procedimientos modificados (`DROP` y `CREATE`) y verifiqué con `information_schema.PARAMETERS` que `sp_cotizacion_nueva_version` tuviera 6 parámetros. El orden correcto es: primero la columna (`ALTER TABLE`), después el procedimiento y al final los archivos PHP.
