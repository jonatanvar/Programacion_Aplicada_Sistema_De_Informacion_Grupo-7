# Evidencia de pruebas — Módulo mis_asignaciones (CU-20)

Autora: Alisson Margoth Castillo Vasquez. Probado con el script `pruebas_margoth.php` contra la API real (PHP + MySQL). Columnas: id de prueba, descripción, código esperado (esp), código obtenido (obt) y resultado.

```
== MIS_ASIGNACIONES (15) ==
MIS-001a     Tecnico1 lista sus asignaciones                esp:200     obt:200  OK filas=2
MIS-001b     Tecnico1 consulta pagos                        esp:200     obt:200  OK 
MIS-002a     Confirmar su asignacion (evento 3)             esp:200     obt:200  OK 
MIS-002b     Pagos: confirmado 1200                         esp:200     obt:200  OK total_confirmado=1200.00
MIS-003a     Rechazar su otra asignacion (evento 1)         esp:200     obt:200  OK 
MIS-003b     Estado tras rechazo (CU dice Pendiente) = Rech esp:200     obt:200  FALLA estado=Rechazada
MIS-004a     Confirmar dos veces la misma                   esp:400     obt:400  OK 
MIS-004b     Confirmar una ya rechazada                     esp:400     obt:400  OK 
MIS-005a     Tecnico2 confirma asignacion ajena             esp:403     obt:403  OK 
MIS-005b     Tecnico2 rechaza asignacion ajena              esp:403     obt:403  OK 
MIS-005c     Tecnico2 ve solo sus pagos                     esp:200     obt:200  OK 
MIS-007aa     Admin: GET mis_asignaciones                    esp:403     obt:403  OK 
MIS-007ab     Admin: GET pagos                               esp:403     obt:403  OK 
MIS-007ac     Admin: PATCH confirmar                         esp:403     obt:403  OK 
MIS-007va     Ventas: GET mis_asignaciones                   esp:403     obt:403  OK 
MIS-007vb     Ventas: GET pagos                              esp:403     obt:403  OK 
MIS-007vc     Ventas: PATCH confirmar                        esp:403     obt:403  OK 
MIS-007ba     Bodega: GET mis_asignaciones                   esp:403     obt:403  OK 
MIS-007bb     Bodega: GET pagos                              esp:403     obt:403  OK 
MIS-007bc     Bodega: PATCH confirmar                        esp:403     obt:403  OK 
MIS-007z     Sin token                                      esp:400     obt:400  OK 
MIS-008a     ID con letras (abc)                            esp:400     obt:400  OK 
MIS-008b     ID negativo (-1)                               esp:400     obt:400  OK 
MIS-008c     ID cero (0)                                    esp:400/403 obt:403  OK 
MIS-008d     Texto SQL en el ID                             esp:400     obt:400  OK 
MIS-008e     ID inexistente (999999)                        esp:400/403 obt:403  OK 
MIS-008f     ID gigante (99999999999999)                    esp:400/403 obt:403  OK 

```
