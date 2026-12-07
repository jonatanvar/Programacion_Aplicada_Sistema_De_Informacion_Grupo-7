# **Evidencia de Pruebas de Integración — Módulo de Kits (04\_kit.md / CU-03)**

> * **Proyecto:** Sistema de Alquiler Audiovisual (Backend PHP Nativo \+ MySQL)  
> * **Módulo evaluado:** Gestión de Kits y sus Equipos (/?route=kit, /?route=kit/{id}, /?route=kit/{id}/equipo, /?route=kit/{id}/equipo/{id\_equipo})  
> * **Herramienta de prueba:** Thunder Client  
> * **Fecha de ejecución:** 04 de diciembre de 2026  
> * **Estado general:** Completado y validado (con corrección preventiva de desbordamiento numérico y validación de tipos en KitController.php)

## **1\. Resumen Ejecutivo**

Se ejecutaron los **12 casos de prueba** (KIT-001 a KIT-012) definidos en la suite 04\_kit.md para verificar el ciclo completo de administración de kits audiovisuales: creación con múltiples equipos, detección y advertencia de equipos compartidos o en mantenimiento, bloqueo de equipos dados de baja o inexistentes, edición de datos maestros, consultas por listado y detalle, incorporación/retiro de equipos respetando la regla de negocio de mínimo 2 equipos activos, baja lógica y control de acceso basado en roles (RBAC).  
Durante la ejecución se detectó un error interno HTTP 500 (SQLSTATE\[22003\]: Numeric value out of range: 1264\) al enviar identificadores fuera del rango INT de MySQL (99999999999999) o tarifas por encima del límite DECIMAL(10,2). Se aplicó el endurecimiento correspondiente en SRC/Controllers/KitController.php y se re-verificaron los casos afectados, confirmando respuestas HTTP 400 Bad Request limpias sin excepciones en base de datos.

## **2\. Matriz de Resultados de Ejecución (KIT-001 a KIT-012)**

| ID Caso | Descripción de la Prueba | Endpoint y Método | Resultado Esperado | Resultado Obtenido | Estado |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **KIT-001** | Creación de kit válido con ![][image1] equipos (KIT-099, equipos: \[1, 2\]) y advertencia de equipos ya asignados a otros kits. | POST /?route=kit | 201 Created \+ ID generado \+ data.advertencias | 201 Created (ID: 3). Advirtió que los equipos 1 y 2 ya pertenecen a otros kits. | **PASS** |
| **KIT-002** | Validación de cantidad mínima de equipos en creación (consistencia controlador/modelo). | POST /?route=kit | 400 Bad Request al enviar ![][image2] equipos ("El kit necesita al menos 2 equipos."). | Rechazo controlado (400) con ![][image2] equipos; creación exitosa (201) al enviar ![][image1] equipos (\[2, 5\]). | **PASS** |
| **KIT-003** | Validación de estado y existencia de equipos: Baja (9), inexistente (9999) y Mantenimiento (5). | POST /?route=kit | 400 para Baja e inexistente; 201 con advertencia para Mantenimiento. | 400 para equipo de Baja e inexistente; 201 (ID: 4, KIT-098) con advertencia: *"El equipo ILU-002 está en Mantenimiento."* | **PASS** |
| **KIT-004** | Control de seguridad y permisos RBAC en creación (sin token, token inválido, roles 2, 3 y 4). | POST /?route=kit | 400 sin token, 401 token inválido, 403 para Ventas, Bodega y Técnico. | Respuestas HTTP acordes a la matriz de permisos; solo Administrador (rol \= 1\) autorizado. | **PASS** |
| **KIT-005** | Validación de código duplicado (KIT-001) y entradas malformadas (equipos: \[\], strings, tarifas inválidas, tipos no escalares). | POST /?route=kit | 400 Bad Request sin errores 500\. | Rechazados con 400 Bad Request y mensajes descriptivos. | **PASS** |
| **KIT-006** | Actualización de kit existente (ID: 3\) como Administrador y restricción RBAC para otros roles. | PUT /?route=kit/3 | 200 OK para Admin (rol \= 1); 403 Forbidden para roles 2, 3 y 4\. | 200 OK (*"Kit actualizado exitosamente."*) para Admin; 403 para roles no autorizados. | **PASS** |
| **KIT-007** | Validaciones en actualización (codigo duplicado, activo fuera de 0/1, tarifa\_dia ![][image3], IDs inválidos/fuera de rango). | PUT /?route=kit/{id} | 400 Bad Request en todos los casos inválidos. | 400 Bad Request tras agregar validación de tope de tarifa y rango entero en KitController. | **PASS** |
| **KIT-008** | Listado general y consulta por ID (GET /?route=kit y GET /?route=kit/1), RBAC e IDs fuera de rango. | GET /?route=kit\[/{id}\] | 200 OK para roles 1, 2, 3; 403 para Técnico (4); 400 para IDs inválidos/enormes. | 200 OK con detalle de equipos para roles 1, 2, 3; 403 para Técnico; 400 para IDs abc, 0 y 99999999999999 tras corrección. | **PASS** |
| **KIT-009** | Incorporar equipo a un kit existente (id\_equipo: 3), bloqueo de duplicado en el mismo kit y rechazo de equipo en Baja (9). | POST /?route=kit/3/equipo | 201 Created para equipo válido; 400 para duplicado o equipo en Baja. | 201 Created al agregar equipo 3; 400 al intentar duplicarlo o agregar equipo 9\. | **PASS** |
| **KIT-010** | Retirar equipo de un kit activo (DELETE /?route=kit/3/equipo/3) y protección de mínimo 2 equipos activos. | DELETE /?route=kit/3/equipo/{eq} | 200 OK mientras queden ![][image1] equipos; 400 si quedaría ![][image2] equipos. | 200 OK al retirar el 3.er equipo; 400 Bad Request al intentar dejar el kit con menos de 2 equipos. | **PASS** |
| **KIT-011** | Restricción de permisos RBAC en gestión de equipos del kit y baja de kit para roles 2, 3 y 4\. | POST / DELETE subrutas kit | 403 Forbidden para Ventas, Bodega y Técnico. | 403 Forbidden en todas las operaciones de escritura/eliminación. | **PASS** |
| **KIT-012** | Baja lógica de kit (DELETE /?route=kit/3) e idempotencia ante segunda solicitud sobre kit ya inactivo. | DELETE /?route=kit/3 | 200 OK en 1.ª ejecución (activo \= 0); 400 Bad Request en 2.ª ejecución. | 200 OK en primera baja; 400 Bad Request (*"El kit ya está inactivo."*) en segunda llamada. | **PASS** |

## **3\. Evidencias Destacadas de Respuestas API**

### **3.1 Creación Exitosa con Advertencias de Equipos Compartidos (KIT-001)**

> * **Request:** POST http\://localhost:8000/?route=kit  
> * **Payload:** {"codigo":"KIT-099","nombre":"Kit Audio QA","tarifa\_dia":420.00,"equipos":\[1,2\]}  
> * **Response (201 Created):**

{  
  "status": "201",  
  "message": "Kit registrado exitosamente. ID: 3",  
  "description": "El recurso se creó correctamente.",  
  "data": {  
    "advertencias": \[  
      "El equipo 1 ya está en: Kit de sonido basico.",  
      "El equipo 2 ya está en: Kit de conferencia."  
    \]  
  }  
}

### **3.2 Creación Exitosa con Equipo en Mantenimiento (KIT-003)**

> * **Request:** POST http\://localhost:8000/?route=kit  
> * **Payload:** {"codigo":"KIT-098","nombre":"Kit Un Equipo","tarifa\_dia":200.00,"equipos":\[2,5\]}  
> * **Response (201 Created):**

{  
  "status": "201",  
  "message": "Kit registrado exitosamente. ID: 4",  
  "description": "El recurso se creó correctamente.",  
  "data": {  
    "advertencias": \[  
      "El equipo 2 ya está en: Kit de conferencia, Kit Audio QA.",  
      "El equipo ILU-002 está en Mantenimiento."  
    \]  
  }  
}

## **4\. Hallazgo Técnico y Remediación Aplicada**

### **4.1 Incidencia Detectada (KIT-007 / KIT-008)**

Al consultar GET http\://localhost:8000/?route=kit/99999999999999, la validación previa (ctype\_digit) permitía el paso de enteros de 64 bits hacia el procedimiento almacenado en MySQL cuyo parámetro p\_id es de tipo INT firmado (máximo 2147483647), provocando una excepción no controlada:  
KitModel::getOne \-\> SQLSTATE\[22003\]: Numeric value out of range: 1264 Out of range value for column 'p\_id' at row 1

### **4.2 Solución Implementada en SRC/Controllers/KitController.php**

Se incorporaron constantes de límite y validaciones estrictas en la capa de controlador antes de invocar al modelo:

> 1. **Control de rango INT de MySQL (1 a 2147483647):** implementado mediante KitController::idEnRango() y aplicado tanto a los parámetros de ruta (getKit, putKit, deleteKit, agregarEquipo, quitarEquipo) como a los elementos del arreglo equipos e id\_equipo.  
> 2. **Control de límite monetario (DECIMAL(10,2)):** validación de tope máximo 99999999.99 en tarifa\_dia dentro de validarBase().  
> 3. **Endurecimiento de tipos:** rechazo explícito de valores booleanos y no escalares en campos requeridos (codigo, nombre, tarifa\_dia, id\_equipo).

### **4.3 Verificación Post-Corrección**

Tras aplicar el cambio en KitController.php, se repitieron las peticiones con IDs fuera de rango (99999999999999) y tarifas excedidas (99999999999), obteniendo respuestas controladas HTTP 400 Bad Request y sin registros de error en el log del servidor.

[image1]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABwAAAASCAYAAABIB77kAAAAY0lEQVR4XmNgGAWjYKiAcCC+DsQZ6BK0BEIMEAtPAHEXlE83ALIY5OMBsRjk45VArIwmR1PgxjBAFoMs/MxAY0thiYnmcQoyGGQBzbML3SwCxQsojkCJA1QQ0BTAUiGIHl4AAFFSE8c9Hdy1AAAAAElFTkSuQmCC>

[image2]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABwAAAASCAYAAABIB77kAAAAWklEQVR4XmNgGAWjYBRQASijC9AKuAHxSigWQpOjKgBZdIIBYhFNfZcBxDsZ6GTRdSDuYqBx0NHNIhAAxdMzIJ7JQAfLkAFdfYkMkC2maYJBB3TLEuiAahYDAO7TEp3kJEqPAAAAAElFTkSuQmCC>

[image3]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAHMAAAASCAYAAABo6+EZAAAAaElEQVR4Xu3XUQmAUBBE0c1gBTNY4XU0ghFeA2O9GfBDTOAO98CA4OdlEasAAAAA4De2ZwhwaFM7tf3zDk0N7dauImoMR3VQX6ufEcDX6ai+VqKGIGqYd1C+p01xlQGIGIDfkwBEbG4Bj4ESakZnQ40AAAAASUVORK5CYII=>