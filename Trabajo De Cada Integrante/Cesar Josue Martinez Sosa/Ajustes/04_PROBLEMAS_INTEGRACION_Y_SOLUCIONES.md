# Bitácora de Problemas Técnicos e Integración — Bloque 3

- **Responsable:** César
- **Alcance:** Problemas encontrados durante el desarrollo, pruebas locales en XAMPP e integración con el shell principal del proyecto, junto con la solución aplicada en cada caso.

---

## 1. Registro de incidencias y soluciones

### Problema 1: Punto de entrada único en `shell.js` para múltiples casos de uso
- **Contexto:** La guía de trabajo (`GUIA_FRONTEND_COMPANEROS_v2.md`) establecía no modificar archivos compartidos del núcleo y `shell.js` contemplaba una sola entrada de menú (`id: 'reservas'`) para todo el Bloque 3 (CU-09, CU-10, CU-11 y CU-12).
- **Solución:** Se diseñó `reservas.js` como contenedor maestro con navegación interna mediante pestañas Bootstrap (*Reservas*, *Contratos* y *Política de cancelación*), delegando el renderizado especializado a `contratos.js` y `politica.js`. De este modo la integración requirió habilitar una sola línea (`modulo: './modulos/reservas.js'`) en `shell.js`.

### Problema 2: Riesgo de ejecutar cambios de fechas o cancelaciones sin vista previa financiera
- **Contexto:** En CU-11, tanto el cambio de fechas como la cancelación pueden generar diferencias de tarifa, penalizaciones por días de anticipación o emisión de nuevas versiones de contrato.
- **Solución:** Se implementó un flujo de confirmación en dos pasos apoyado en el parámetro `confirmar` del backend: primero se consulta con `confirmar: false` para mostrar al usuario la liquidación o recálculo exacto en pantalla, y solo tras su confirmación explícita se envía `confirmar: true`. Asimismo, se condicionó el checkbox de exoneración exclusivamente al rol Administrador (`idRol === 1`).

### Problema 3: Caché persistente de módulos ES (`import`) y rutas duplicadas en entorno local XAMPP
- **Contexto:** Durante las pruebas de integración en navegador (`http://localhost:8080/PROYECTO/Public/app/`), el sistema seguía mostrando el mensaje *"Este módulo está en construcción"* pese a haber editado `shell.js`.
- **Diagnóstico y solución:**
  1. Se detectó que existía una copia de trabajo fuera de `C:\xampp\htdocs\PROYECTO\`, mientras Apache servía la carpeta dentro de `htdocs`. Se verificó directamente la URL `http://localhost:8080/PROYECTO/Public/app/js/shell.js` para confirmar el archivo activo.
  2. Se aplicó limpieza forzada de caché del navegador (*Empty Cache and Hard Reload*) para invalidar los módulos ES cacheados por Chrome, logrando la carga inmediata del módulo.

### Problema 4: Compatibilidad de importaciones tras la unificación visual del módulo
- **Contexto:** Al integrar las mejoras visuales de consulta de disponibilidad por fechas y calendario de equipos en `reservas.js`, el módulo mantenía referencias de importación hacia `contratos.js` y `politica.js`.
- **Solución:** Se verificó mediante la consola de desarrollador (`F12`) que los tres archivos (`reservas.js`, `contratos.js` y `politica.js`) coexistieran en `Public/app/js/modulos/` con sus exportaciones activas (`montar`, `montarContratos`, `abrirVisorContrato` y `montarPolitica`), quedando operativa la vista unificada para validación y captura del Manual de Usuario.
