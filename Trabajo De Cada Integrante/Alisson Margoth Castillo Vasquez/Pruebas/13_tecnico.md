# Evidencia de pruebas — Módulo tecnico (CU-18)

Autora: Alisson Margoth Castillo Vasquez. Probado con el script `pruebas_margoth.php` contra la API real (PHP + MySQL). Columnas: id de prueba, descripción, código esperado (esp), código obtenido (obt) y resultado.

```
== TECNICO (13) ==
TEC-001a     Crear tecnico valido (Admin)                   esp:201     obt:201  OK 
TEC-001b     Listar especialidades                          esp:200     obt:200  OK especialidades=4
TEC-002a     Cuenta con rol Ventas (id_usuario 2)           esp:400     obt:400  OK 
TEC-002b     Cuenta ya enlazada (id_usuario 4)              esp:400     obt:400  OK 
TEC-002c     Especialidad inexistente (99)                  esp:400     obt:400  OK 
TEC-003a     Tecnico1 lista: solo su fila                   esp:200     obt:200  OK filas=1
TEC-003b     Tecnico1 consulta su registro (1)              esp:200     obt:200  OK 
TEC-003c     Tecnico1 consulta el de Ana (2)                esp:403     obt:403  OK 
TEC-003d     Tecnico1 consulta inexistente (999)            esp:403     obt:403  OK 
TEC-005a     Ventas lista tecnicos                          esp:403     obt:403  OK 
TEC-005b     Bodega lista tecnicos                          esp:403     obt:403  OK 
TEC-005c     Ventas pide especialidades                     esp:403     obt:403  OK 
TEC-005d     Tecnico1 intenta crear (POST)                  esp:403     obt:403  OK 
TEC-005e     Tecnico1 intenta editar (PUT)                  esp:403     obt:403  OK 
TEC-005f     Tecnico1 intenta borrar (DELETE)               esp:403     obt:403  OK 
TEC-005g     Sin token                                      esp:400     obt:400  OK 
TEC-006a     DELETE tecnico con asignacion futura (3)       esp:400     obt:400  OK 
TEC-006b     PUT activo=0 con asignacion futura (3)         esp:400     obt:400  OK 
TEC-006c     DELETE tecnico sin asignaciones                esp:200     obt:200  OK 
TEC-006d     DELETE otra vez al mismo tecnico               esp:400     obt:400  OK 
TEC-007a     tarifa_dia = 0                                 esp:400     obt:400  OK 
TEC-007b     tarifa_dia = -1                                esp:400     obt:400  OK 
TEC-007c     tarifa_dia = 100000000                         esp:400     obt:400  OK 
TEC-007d     tarifa_dia = 333.339 (3 decimales)             esp:400     obt:201  INFO 
TEC-007e     nombre como arreglo                            esp:400     obt:400  OK 
TEC-007f     nombre de 105 caracteres                       esp:400     obt:400  OK 
TEC-007g     ID gigante GET tecnico/99999999999999          esp:400     obt:400  OK 
TEC-007h     Texto SQL en la ruta                           esp:400     obt:400  OK 
TEC-007i     JSON roto                                      esp:400     obt:400  OK 
TEC-007j     ID con letras (abc)                            esp:400     obt:400  OK 

```
