# Evidencia de pruebas — Módulo catalogo (CU-22, solo lectura)

Autora: Alisson Margoth Castillo Vasquez. Probado con el script `pruebas_margoth.php` contra la API real (PHP + MySQL). Columnas: id de prueba, descripción, código esperado (esp), código obtenido (obt) y resultado.

```
== CATALOGO (17) ==
CAT-001a     Admin: GET catalogo (sin datos sensibles)      esp:200     obt:200  OK sin costo ni serie
CAT-001v     Ventas: GET catalogo (sin datos sensibles)     esp:200     obt:200  OK sin costo ni serie
CAT-001b     Bodega: GET catalogo (sin datos sensibles)     esp:200     obt:200  OK sin costo ni serie
CAT-002a     Sin token                                      esp:400     obt:400  OK 
CAT-002b     Token alterado                                 esp:401     obt:401  OK 
CAT-002c     Tecnico no tiene permiso                       esp:403     obt:403  OK 
CAT-003a     Detalle equipo 1                               esp:200     obt:200  OK 
CAT-003b     Detalle kit 1                                  esp:200     obt:200  OK 
CAT-003c     Equipo 9 (dado de baja)                        esp:404     obt:404  OK 
CAT-003d     Equipo inexistente (999999)                    esp:404     obt:404  OK 
CAT-004a     Disponibles 12-10 a 12-12                      esp:200     obt:200  OK 
CAT-004b     ILU-001 (equipo 4) 12-12 a 12-13               esp:200     obt:200  OK 
CAT-004c     ILU-002 (equipo 5) 12-20 a 12-21               esp:200     obt:200  OK 
CAT-005a     Fecha inicio mayor que fin                     esp:400     obt:400  OK 
CAT-005b     Fecha inexistente 2026-02-30                   esp:400     obt:400  OK 
CAT-005c     Tipo invalido                                  esp:400     obt:400  OK 
CAT-005d     ID con letras (abc)                            esp:400     obt:400  OK 
CAT-005e     ID gigante equipo/99999999999999               esp:400/404 obt:404  OK 
CAT-005f     Texto SQL en la ruta                           esp:400     obt:400  OK 
CAT-005g     POST catalogo (solo lectura)                   esp:404     obt:404  OK 
```
