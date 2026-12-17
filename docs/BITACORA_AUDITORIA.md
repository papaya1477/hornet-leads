# Bitácora de auditoría de caja blanca

Auditoría de caja blanca del código de Data y Full Stack realizada por Ciberseguridad entre el 14 y el 17 de diciembre de 2026. Cada hallazgo indica dónde está, su severidad (Crítica, Alta, Media o Baja), la recomendación y su estado (Abierto, En corrección, Corregido o Aceptado). Las revisiones sin hallazgos también quedan registradas.

**Columna "Revisor":** persona que figura en GitHub en el PR o commit revisado, y qué hizo (aprobó, pidió cambios, cerró, fusionó o hizo el commit).

## Resumen a 17/12/2026

| Severidad | Total | Abierto | En corrección | Corregido | Aceptado |
| --- | --- | --- | --- | --- | --- |
| Crítica | 0 | 0 | 0 | 0 | 0 |
| Alta | 3 | 0 | 2 | 1 | 0 |
| Media | 10 | 6 | 1 | 3 | 0 |
| Baja | 15 | 12 | 0 | 2 | 1 |
| **Total** | **28** | **18** | **3** | **6** | **1** |

Hallazgos de código: CS-01 a CS-18, CS-25 y CS-26. Hallazgos de proceso: CS-19 a CS-24, CS-27 y CS-28. Las correcciones del PR #41 están en `develop` y pasarán a `main` con el próximo `develop → main`.

## Hallazgos de código

| Fecha | Revisor | Repo / carpeta | Qué se revisó | Hallazgo | Severidad | Recomendación | Estado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-14 | reislandweb (autor y merge de #20) | Full Stack / `backend/sql/schema.sql` | PR #20 | **CS-01** · `DROP TABLE IF EXISTS users CASCADE` en el script de creación: si se ejecuta contra la BD de Render, borra todos los usuarios. Llegó a `main` el 15/12 (OWASP A05) | Alta | Moverlo a un `reset.sql` de uso exclusivo en local | En corrección (PR #21 y #23; verificar en `main`) |
| 2026-12-14 | reislandweb (autor y merge de #20) | Full Stack / `backend/sql/schema.sql` | PR #20 | **CS-02** · Usuario `admin_prueba` con contraseña `123456` sin hashear y host de la BD de Render en un comentario (OWASP A07 / A05) | Media | Eliminar el `INSERT` y el comentario con el host | En corrección (PR #21 y #23; verificar en `main`) |
| 2026-12-14 | reislandweb (merge de #15) · Yuusura (commit que borra `seed.js`) | Full Stack / historial de git | `seed.js` (añadido en PR #15, eliminado después) | **CS-03** · La contraseña `Password123!` de varias cuentas, admin incluida, sigue en el historial. gitleaks no la detecta (OWASP A07) | Media | Rotar esas contraseñas si se usaron en alguna BD; no hace falta reescribir el historial | Abierto |
| 2026-12-14 | reislandweb (autor y merge de #20) | Full Stack / `backend/app.js` | PR #20 y #40 | **CS-04** · Falta `app.set('trust proxy', 1)`: detrás del proxy de Render todas las peticiones comparten IP, y 10 intentos fallidos bloquean el login de todos durante 15 min. Seguía sin añadirse en #40 (OWASP A04) | Media | Configurar `trust proxy` con el número real de proxies | Corregido en `develop` (PR #41: `app.set("trust proxy", 1)`) |
| 2026-12-14 | papaya1477 (autora y merge de #27) · Ghyn-GitHub (autor de #28, cerrado) | Full Stack / `morgan.js`, `user.validation.js`, `Dashboard.jsx` | Pipeline `security` (Semgrep) | **CS-05** · 4 falsos positivos (API key en el enmascarado de logs y 3 regex sin riesgo de ReDoS) mantenían semgrep en rojo | Baja | Anotar con `// nosemgrep: <regla> -- <motivo>` | Corregido en `develop` (PR #27); entra en `main` con #40 |
| 2026-12-14 | reislandweb (autor y merge de #20) | Full Stack / `backend/services/data.service.js` | PR #20 y #40 | **CS-06** · (Funcional) `getData()` devolvía `data` o `companies` según la rama, y el frontend solo leía `companies`: el dashboard salía vacío cuando respondía la API de Data | Alta | Unificar la forma de la respuesta | Corregido en `develop`: `getData()` se sustituyó por `fetchFromApi()` y rutas `/api/data/*` (PR #32 y #39) |
| 2026-12-15 | martinmuherr (cerró #5) · SergioGarlo (autor y merge de #6) | Data / `api/seguridad.py`, `api/main.py` | PR #5 y #6 | **CS-07** · El límite de 120 peticiones/min por IP es, en la práctica, global: el único cliente es el backend | Baja | Ajustar la cifra con Full Stack | Abierto |
| 2026-12-15 | martinmuherr (cerró #5) · SergioGarlo (autor y merge de #6) | Data / `api/main.py` | PR #5 y #6 | **CS-08** · El límite de 20 KB del cuerpo solo comprueba `Content-Length`; con `Transfer-Encoding: chunked` se elude (expuesto solo en red interna) | Baja | Rechazar `POST` sin `Content-Length` o limitar la lectura del cuerpo | Abierto |
| 2026-12-15 | martinmuherr (cerró #5) · SergioGarlo (autor y merge de #6) | Data / `.env.example` | PR #5 y #6 | **CS-09** · `APP_ENV=development` como valor de ejemplo: si se despliega copiando el archivo, `/docs` queda expuesto | Baja | Usar `APP_ENV=production` como valor por defecto | Abierto |
| 2026-12-15 | SergioGarlo (autor de #2) · nicolasjh2002-rgb (merge de #2) | Data / `data/fullstack/senales.json` | README y contrato de datos | **CS-10** · Según el README, las señales proceden de perfiles de 300 empresas reales y el repo es público; el campo `mx_principal` podría contener hosts reales que identifiquen empresas | Media | Verificar `mx_principal` y anonimizarlo si contiene dominios reales | Abierto (a verificar) |
| 2026-12-15 | SergioGarlo (commits directos de renombrado) | Data / `README.md` | README | **CS-11** · (Funcional) Los comandos de ejecución usaban los nombres antiguos de los scripts (ahora `00_…` a `07_…`) | Baja | Actualizar los comandos | Abierto (verificar con el README definitivo de Data #10) |
| 2026-12-15 | yvaldivia-creator (cambios solicitados en #33 y #40) · reislandweb (autor y merge de #33) | Full Stack / `frontend/src/utils/companyPdf.js` | PR #33, #34 y #40 | **CS-12** · XSS: `document.write` inserta los datos de la empresa sin escapar en una ventana `about:blank` que comparte origen con la app. En #40 la ficha incluye además las señales DNS, que controla el dueño de cada dominio (OWASP A03) | Media | Escapar el HTML de todos los valores interpolados | Corregido en `develop` (PR #41: la ficha se construye con `createElement` y `textContent`) |
| 2026-12-15 | yvaldivia-creator (cambios solicitados en #33) · reislandweb (autor y merge) | Full Stack / `DashboardHeatmap.jsx` | PR #33 | **CS-13** · El `formatter` del tooltip genera HTML con `params.name` sin escapar (hoy solo recibe nombres de provincia del atlas) | Baja | Escapar `params.name` | Abierto |
| 2026-12-15 | yvaldivia-creator (cambios solicitados en #33) · reislandweb (autor y merge) | Full Stack / `frontend/package.json` | PR #33 y #40 | **CS-14** · 4 dependencias nuevas (`echarts`, `echarts-for-react`, `es-atlas`, `topojson-client`) entraron sin pipeline (Checks 0). En #40 el check de dependencias ya pasa en verde; `leaflet` y `react-leaflet` posiblemente sin uso (OWASP A06) | Baja | Eliminar las dependencias sin uso | Abierto |
| 2026-12-16 | Ghyn-GitHub (autor y merge de #31) | Full Stack / `backend/controller/user.controller.js` | PR #31 y #40 | **CS-15** · En producción la cookie `token` pasa a `SameSite=None; Secure; HttpOnly` para funcionar entre dominios `*.onrender.com`. El navegador la envía en peticiones iniciadas desde cualquier web, así que se pierde la protección contra CSRF (OWASP A01) | Media | Servir front y back bajo un mismo sitio y volver a `SameSite=Lax`; si no es posible, validar la cabecera `Origin` en las rutas POST | Abierto. Riesgo bajo: el logout pasó a POST en #41. Desde #49 existe una ruta que modifica datos (`PUT /api/sales-status/:domain`), pero un `PUT` desde otra web exige preflight CORS, que bloquea cualquier origen distinto de `CLIENT_URL`. Hay que mantener CORS restringido |
| 2026-12-16 | Ghyn-GitHub (autor y merge de #31) | Full Stack / `backend/` (tests) | PR #31 | **CS-16** · (Calidad) `npm test` falla en 26 de 27 casos porque los tests llaman a rutas que ya no existen | Baja | Actualizar los tests a las rutas actuales | Abierto |
| 2026-12-16 | yvaldivia-creator (cambios solicitados) · martinmuherr (cerró #40) · Ghyn-GitHub (autor de #40) | Full Stack / `backend/middlewares/verifyToken.js` | PR #40 | **CS-17** · `console.log(token)` escribe el JWT de cada petición en los logs (y también el rol). Con acceso a los logs de Render se puede suplantar al usuario durante la vida del token (1 h) (OWASP A09) | Media | Eliminar los `console.log` de `verifyToken.js` y el `console.log(dominio)` de `data.controller.js` | Corregido en `develop` (PR #41) |
| 2026-12-16 | yvaldivia-creator (cambios solicitados) · martinmuherr (cerró #40) · Ghyn-GitHub (autor de #40) | Full Stack / `backend/controller/data.controller.js` | PR #40 | **CS-18** · `req.params.dominio` se inserta sin validar en la URL de la API de Data (`empresas/${dominio}`): con secuencias como `..%2F` se pueden pedir otras rutas de esa API usando el token del backend. Riesgo limitado, porque la API de Data valida sus entradas (OWASP A10) | Baja | Validar el dominio con la regex de la guía y usar `encodeURIComponent` | Corregido en `develop` (PR #41: `validateDomain` y `encodeURIComponent`); ver CS-25 |
| 2026-12-16 | yvaldivia-creator (cambios solicitados) · Yuusura (autora de #41) · cyberSchnecke (merge de #41) | Full Stack / `backend/controller/data.controller.js` | PR #41 | **CS-25** · (Funcional) Cuando el dominio no es válido, se envía la respuesta de error sin `return`: la función sigue, llama a la API de Data con `empresas/null` e intenta responder otra vez ("Cannot set headers after they are sent"). Además devuelve 500 en lugar de 400 | Baja | `return res.status(400).json({ error: "Dominio inválido" });` | Abierto |
| 2026-12-16 | Yuusura (autora de #41) · cyberSchnecke (merge de #41) | Full Stack / `.gitignore` | PR #41 | **CS-26** · Las reglas usan `FrontEnd/` y `/frontEnd/`, pero la carpeta es `frontend`. En Linux y Mac distinguen mayúsculas, así que no se aplican, incluida la que excluye `FrontEnd/.env` (OWASP A05) | Baja | Escribir las rutas en minúsculas (`frontend/.env`, `frontend/src/data/...`) | Abierto |

## Hallazgos de proceso

| Fecha | Revisor | Repo / carpeta | Qué se revisó | Hallazgo | Severidad | Recomendación | Estado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-14 | SergioGarlo (commits directos) | Data / `develop` | Commits sin PR | **CS-19** · Commits subidos a `develop` sin PR: renombrado de scripts, 2 "Add files via upload" (02efbe9, 4840688) el 16/12, los cambios del README ("Delete README.md", "Add files via upload") y, el 17/12, informes y documentación ("Add files via upload" y renombrados), varios con checks en rojo | Media | Revisar el contenido de los "Add files via upload" y bloquear el push directo a `develop` | Abierto |
| 2026-12-14 | papaya1477 (merge de #1 y #7) · martinmuherr (merge de #9) · cyberSchnecke (merge de #10) · SalvaGasco (merge de #11) | Data / `main` | PR #1, #7, #9, #10 y #11 | **CS-20** · Cinco fusiones `develop → main` sin ninguna aprobación registrada en GitHub. `main` de Data sigue sin protección | Media | Activar en Data el mismo ruleset que en Full Stack (revisión de Code Owner obligatoria) | Abierto |
| 2026-12-15 | reislandweb (autor y merge de #20 y #21) | Full Stack / `main` | PR #20 y #21 (stack #22) | **CS-21** · `develop → main` fusionado sin ninguna aprobación y con semgrep en rojo; CS-01 a CS-06 llegaron a `main` | Alta | Proteger `main` exigiendo la aprobación de Code Owners | En corrección (ruleset activo desde el 16/12: #40 quedó bloqueado, recibió cambios solicitados de Ciber y martinmuherr lo cerró sin fusionar; #52, otro `develop → main` sin revisión, también lo cerró martinmuherr) |
| 2026-12-16 | Yuusura (#18, #19, #32, #55, #57) · reislandweb (#23, #25, #29, #30, #33, #34, #37, #39, #42) · papaya1477 (#27) · Ghyn-GitHub (#31, #35, #38) · SergioGarlo (Data #6, #8) · cyberSchnecke (merge de #41) · Ghyn-GitHub (merge de #43; autor y merge de #49, #50, #51, #53 y #56) · reislandweb (#54) | Full Stack y Data / `develop` | PR fusionados sin aprobación | **CS-22** · Fusiones hechas por el propio autor sin revisión, varias con semgrep en rojo (#18, #19, #21, #23, #25) o sin pipeline (#33). Incluyen cambios de autenticación y control de acceso (#29, #30, #31). En #38 la plantilla se editó para indicar que Ciber "no aplica" en `develop`. #41 se fusionó sin aprobación y antes de que terminara la revisión de Ciber (los cambios solicitados llegaron 3 min después). #43 lo cerró su autora y Ghyn-GitHub lo reabrió y fusionó sin aprobación. #49 a #57 se fusionaron sin aprobación; #51, con semgrep en rojo (ver CS-28) | Media | Exigir 1 aprobación en `develop`, impedir que el autor fusione y bloquear la fusión con checks en rojo | Abierto |
| 2026-12-16 | Autores de los PR (varios) | Full Stack y Data | Plantillas de PR | **CS-23** · La mayoría de los PR se abren con la plantilla vacía, sin "Cómo probarlo" ni checklist de seguridad. Excepciones: Data #2 y #5 y Full Stack #28, #31, #35, #38, #49, #50 y #53; #56 rellena la checklist, pero no "Qué cambia" ni "Cómo probarlo" | Baja | No revisar ni fusionar un PR sin plantilla completa | Aceptado (se comunica al equipo) |
| 2026-12-16 | Ghyn-GitHub (autor de #40) | Full Stack / regla de `main` | PR #40 | **CS-24** · El check obligatorio de la regla de `main` está mal configurado: aparece como un solo check llamado "gitleaks, semgrep, dependencias, trivy", que nunca informa estado ("Expected — Waiting for status"). Bloqueará el merge aunque los 8 checks reales estén en verde | Baja | En Settings → Rules, añadir `gitleaks`, `semgrep`, `dependencias` y `trivy` como checks separados | Abierto |

| 2026-12-16 | Yuusura (autora y cierre de #44, #45, #46, #47 y #48) | Full Stack / historial de git | PR #44 a #48 | **CS-27** · Se abrieron y cerraron sin fusionar 5 PR hacia `develop` con entre 46 y 82 commits cada una (sin checks). Sus commits tienen hashes distintos de los originales, lo que indica que el historial de esas ramas se reescribió; coincide con el commit de #41 "ignorados y eliminados de historial archivos de datos ficticios". GitHub conserva las referencias de las PR cerradas, así que lo borrado del historial sigue accesible desde ellas | Baja | No reescribir el historial de ramas compartidas sin acordarlo con el equipo. Como los datos eran ficticios, basta con dejar de versionarlos (`.gitignore`). Si algún día hay que borrar datos reales del historial, hacerlo de forma coordinada y pedir a GitHub que elimine las referencias en caché | Abierto |

| 2026-12-16 | Ghyn-GitHub (autor y merge de #51) | Full Stack / pipeline `security` | PR #51 | **CS-28** · El job de semgrep falló por un "429 Too Many Requests" de Docker Hub (límite de descargas de imágenes) y el autor decidió ignorarlo y fusionar con 6 de 8 checks. Un fallo de infraestructura deja la PR sin análisis estático | Baja | Volver a lanzar el job en vez de ignorarlo, y evitar el límite: autenticarse en Docker Hub en el workflow o usar una imagen de otro registro (p. ej. GHCR) | Abierto |

## Revisiones sin hallazgos

| Fecha | Revisor | Repo / carpeta | Qué se revisó | Resultado |
| --- | --- | --- | --- | --- |
| 2026-12-14 | vjsanz (aprobó) · nicolasjh2002-rgb (merge) | Data / `scripts/`, `data/` | PR #2 | Sin hallazgos: checklist completa, datos sintéticos, `data/private/` excluido en `.gitignore`, controles anti-SSRF en `recon_dominios.py` y `pip-audit` sin vulnerabilidades |
| 2026-12-14 | papaya1477 (merge de #3 y #4) | Data / `requirements.txt` | PR #3 y #4 (Dependabot) | Sin hallazgos de seguridad. Nota: numpy 2.5.5 exige Python 3.12 o superior; pandas 3.1 cambia `filter()` y `read_csv()` |
| 2026-12-15 | martinmuherr (cerró #5) · SergioGarlo (autor y merge de #6) | Data / `api/` | PR #5 y #6 (API de Data v1) | Sin hallazgos bloqueantes (ver CS-07 a CS-09). Buenas prácticas: token comparado con `hmac.compare_digest`, producción por defecto, validación pydantic con `extra="forbid"`, errores genéricos, sin peticiones salientes ni deserialización de modelos, contenedor sin root y datos sintéticos en `empresas.json` |
| 2026-12-16 | Ghyn-GitHub (autor y merge de #35 y #38) | Full Stack / `frontend/` | PR #35 y #38 | Sin hallazgos: #35 solo renombra componentes; #38 retira el logo de la marca, sin permiso de uso, y elimina imágenes sin uso |
| 2026-12-16 | yvaldivia-creator (cambios solicitados) · martinmuherr (cerró #40) · Ghyn-GitHub (autor de #40) | Full Stack / `backend/` | PR #40 (cambios de #29, #32 y #39) | Mejoras verificadas: `DATA_API_TOKEN` solo se usa en el backend; las rutas `/api/data/*` exigen `verifyToken`; las rutas de alta, edición y borrado de usuarios están desactivadas; el middleware de roles admite `admin` y `sales` (antes rechazaba a todos); las anotaciones `nosemgrep` llevan justificación |

| 2026-12-16 | yvaldivia-creator (cambios solicitados) · Yuusura (autora) · cyberSchnecke (merge) | Full Stack / `backend/`, `frontend/` | PR #41 (correcciones pedidas en #40) | Correcciones verificadas: XSS del PDF (CS-12), token en los logs (CS-17), dominio sin validar (CS-18) y `trust proxy` (CS-04). Además, el logout pasa de GET a POST, `Login.jsx` deja de escribir la respuesta en consola y el login exige el dominio de correo de la empresa (`ALLOWED_DOMAIN`) |
| 2026-12-16 | Ghyn-GitHub (autor y merge) | Full Stack / `backend/`, `frontend/` | PR #49 (estado comercial, F-07a) | Sin hallazgos en la descripción: endpoints `GET` y `PUT /api/sales-status/:domain` con `verifyToken` y `role`, validación del dominio y del estado, consultas parametrizadas, tabla con `CHECK` de los 5 valores permitidos y pruebas de 401, 400 y 200. Observación: la tabla se creó a mano en la BD de Render; conviene dejar el script de creación en el repo |
| 2026-12-16 | Ghyn-GitHub (autor y merge) | Full Stack / `frontend/` | PR #50, #51 y #53 | Sin hallazgos de seguridad: arreglos de compilación (import de un mock borrado y mayúsculas en un import) y de estilo (altura del mapa) |

## Recomendaciones de proceso

1. **Activar en Data la protección de `main`** que ya funciona en Full Stack, y proteger `develop` en ambos repositorios: PR obligatorio, al menos 1 aprobación (2 en `main`, una de Code Owners), checks de `security` en verde, sin force push ni borrado y lista de bypass vacía.
2. **Corregir el check obligatorio de la regla de `main` de Full Stack** (CS-24) para que no bloquee merges legítimos.
3. **Registrar siempre la decisión de Ciber como revisión de GitHub** ("Approve" o "Request changes") y **no fusionar hasta que llegue**, también cuando fusiona alguien de Ciber (como en #41).
4. **No fusionar el propio PR** ni fusionar con checks en rojo o sin ejecutar.

## Cómo se revisa

1. **Inventario**: carpetas, lenguajes, endpoints, formularios, consultas a BD, peticiones salientes.
2. **Revisión por categorías** de la guía: entrada e inyecciones, SSRF, control de acceso, sesiones/JWT, secretos, configuración y dependencias.
3. **Herramientas**: resultados del pipeline `security` (Semgrep, Gitleaks, npm audit / pip-audit, Trivy) y búsqueda manual:

   ```bash
   # Concatenación en SQL
   grep -rnE 'query\(.*(\$\{|\+)' backend/ --include='*.js'
   # Peticiones salientes construidas con datos del usuario
   grep -rnE "(fetch|axios|requests\.get|httpx\.get)\(" backend/ recon-api/ data/
   # HTML sin sanear en React
   grep -rn "dangerouslySetInnerHTML" frontend/
   # Posibles secretos
   git log -p | grep -iE "password|api_key|secret|token|BEGIN RSA"
   ```

4. **Registro** en la tabla y seguimiento hasta que se corrige.
