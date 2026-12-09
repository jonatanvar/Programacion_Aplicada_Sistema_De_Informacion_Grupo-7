# Evidencia de pruebas — Módulo asignacion (CU-19)

Autora: Alisson Margoth Castillo Vasquez. Probado con el script `pruebas_margoth.php` contra la API real (PHP + MySQL). Columnas: id de prueba, descripción, código esperado (esp), código obtenido (obt) y resultado.

```
== ASIGNACION (14) ==
ASG-001a     Listar eventos                                 esp:200     obt:200  OK 
ASG-001b     Disponibles evento 1, especialidad 1           esp:200     obt:200  OK 
ASG-001c     Disponibles evento 3 (todas)                   esp:200     obt:200  OK 
ASG-002a     Asignar Carlos (600/dia) al evento 3 (2 dias)  esp:201     obt:201  OK 
ASG-002b     Pago = 600 x 2 dias = 1200                     esp:200     obt:200  OK pago=1200.00
ASG-002c     Tarifa 333.33 x 3 dias (evento 2)              esp:201     obt:201  OK 
ASG-002d     Pago decimal = 999.99                          esp:200     obt:200  OK pago=999.99
ASG-003a     Asignar Ana al evento 1 (12-10..12)            esp:201     obt:201  OK 
ASG-003b     Ana al evento 2 (12-11..13): cruce             esp:400     obt:400  OK 
ASG-004a     Reasignar a tecnico ocupado (Luis)             esp:400     obt:400  OK 
ASG-004b     Reasignar a Carlos (libre en evento 1)         esp:200     obt:200  OK 
ASG-004c     Quedo Pendiente y con pago 1800                esp:200     obt:200  OK revisar estado/pago
ASG-005a     Tecnico inactivo                               esp:400     obt:400  OK 
ASG-005b     Tecnico inexistente (99999)                    esp:400     obt:400  OK 
ASG-005c     Evento inexistente (99999)                     esp:400     obt:400  OK 
ASG-006v     Ventas: GET asignacion                         esp:403     obt:403  OK 
ASG-006v2     Ventas: POST asignacion                        esp:403     obt:403  OK 
ASG-006b     Bodega: GET asignacion                         esp:403     obt:403  OK 
ASG-006b2     Bodega: POST asignacion                        esp:403     obt:403  OK 
ASG-006t     Tecnico: GET asignacion                        esp:403     obt:403  OK 
ASG-006t2     Tecnico: POST asignacion                       esp:403     obt:403  OK 
ASG-006z     Sin token                                      esp:400     obt:400  OK 
ASG-007a     id_evento como arreglo                         esp:400     obt:400  OK 
ASG-007b     ID gigante GET asignacion/99999999999999       esp:400     obt:400  OK 
ASG-007c     Tarifa 99999999 x 2 dias (desborda pago)       esp:400     obt:201  FALLA 
ASG-007d     Mass assignment id_usuario en body             esp:201     obt:201  INFO 

```
