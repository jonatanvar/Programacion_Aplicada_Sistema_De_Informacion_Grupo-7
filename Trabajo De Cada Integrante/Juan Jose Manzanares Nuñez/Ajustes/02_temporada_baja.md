# Ajuste 2: temporada baja (RN-10)

**Proyecto 7:** sistema de gestión de alquiler de equipo audiovisual  
**Autor:** Juan José Manzanares Nuñez  
**Ciclo:** 2, Cotizaciones (CU-06, CU-07 y CU-08)

**Problema.** La regla otorga un 10 % adicional en temporada baja pero no indica qué meses lo son, y mi código recibía `temporada_baja: true` en el cuerpo de la petición. Eso tenía un hueco de seguridad: cualquier usuario de Ventas podía activarlo y darse ese descuento sin pasar por el Administrador.

**Criterio.** Consideré temporada baja los meses en que hay menos dinero para gastar (la alta corresponde a cuando llegan el catorceavo, el aguinaldo y las fiestas). Eso encaja con la intención de la regla: ofrecer un descuento adicional cuando hay menos demanda.

**Solución.**

- Los meses de temporada baja salen de una línea del archivo `.env`: `TEMPORADA_BAJA_MESES=1,2,8,9,10` (enero, febrero y agosto a octubre). Si el criterio cambia, se edita esa línea sin tocar el código. Sin la línea, el código usa esos mismos meses.
- El servidor toma el mes de `fecha_inicio` y decide. El campo `temporada_baja` del cuerpo ya se ignora.
- La lógica quedó en una clase aparte, `src/Config/Temporada.php`, para que otros módulos (por ejemplo, el dashboard) usen la misma definición.

**Pruebas.** Enero de 2027 dio 10 % y diciembre enviando `temporada_baja: true` dio 0 % (sección 3.4). En el flujo de febrero de 2027 también dio 10 %, lo que confirma que se lee el `.env`.
