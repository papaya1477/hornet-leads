# Registro de revisiones de PR (Ciberseguridad)

Registro de las 49 pull requests abiertas en los repositorios de Data y Full Stack entre el 14 y el 17 de diciembre de 2026, con la actuación de Ciberseguridad en cada una, los motivos de rechazo y si se corrigieron.

- **Periodo:** 14/12/2026 – 17/12/2026
- **Repositorios:** `SergioGarlo/DATA-DESAFIO-FINAL` (Data) · `reislandweb/reto_tripulacion_fullstack` (Full Stack) · `papaya1477/hornet-leads` (Ciber, sin PRs en el periodo)
- **Regla del equipo:** `feature/*` → `develop` con 1 aprobación de la vertical; `develop` → `main` con 2 aprobaciones (vertical + Ciber). Nadie fusiona su propio PR.
- **Columna "Revisor":** persona que figura en GitHub y qué hizo (aprobó, pidió cambios, cerró o fusionó).

## Resumen

| Indicador | Valor |
| --- | --- |
| PRs en el periodo | 49 (Data 11 · Full Stack 38) |
| Fusionadas | 38 |
| Fusionadas cumpliendo la regla de aprobación | 1 (Data #2, aprobada por vjsanz) |
| Fusionadas por su propio autor | 29 |
| Cerradas sin fusionar | 11 (Full Stack #26, #40 y #52 y Data #5, cerradas por martinmuherr; Full Stack #28, #36 y #44 a #48, cerradas por su autor) |
| `develop → main` frenadas por Ciber | 3 (Full Stack #26, #40 y #52) |
| Abiertas | 0 |
| Revisiones de Ciber registradas en GitHub | 3 (Full Stack #33, #40 y #41: cambios solicitados por yvaldivia-creator) |
| `develop → main` fusionadas sin aprobación registrada | 6 (Data #1, #7, #9, #10 y #11 · Full Stack #20) |
| Protección de `main` activa | Full Stack: sí, desde el 16/12 (exige revisión de Code Owner) · Data: no |

**Principales hallazgos:** configuración insegura y credenciales en el código (Full Stack #20), XSS en la exportación a PDF (Full Stack #33, sigue en #40), token JWT escrito en los logs (Full Stack #40) y cookie de sesión con `SameSite=None`, con riesgo de CSRF (Full Stack #31). El PR #41 corrigió en `develop` el XSS, el token en los logs, la validación del dominio y el `trust proxy`.

## Registro

El resultado refleja el estado final de cada PR en GitHub: **fusionada** (los cambios se incorporaron) o **cerrada sin fusionar**. Las columnas de rechazo, severidad y corrección se rellenan solo cuando Ciberseguridad pidió cambios o cerró la PR.

### Data · `SergioGarlo/DATA-DESAFIO-FINAL`

| Fecha | PR | Vertical | Revisor | Resultado | Motivo del rechazo | Severidad | Corregida |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-14 | #1 · security update (develop → main) | Data | papaya1477 (autora y merge) | Fusionada en `main`. Actualiza `security.yml`, `.gitignore` y `.gitattributes`; 8 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-14 | #2 · Pipeline de Data (→ develop) | Data | vjsanz (aprobó) · nicolasjh2002-rgb (merge) | Aprobada y fusionada en `develop`. Checklist completa y 4 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-14 | #3 · Bump pandas 3.0.5 → 3.1.2 (→ develop) | Data | papaya1477 (merge) | Fusionada en `develop`. Actualización de Dependabot sin hallazgos de seguridad | No aplica | No aplica | No aplica |
| 2026-12-14 | #4 · Bump numpy 2.5.3 → 2.5.5 (→ develop) | Data | papaya1477 (merge) | Fusionada en `develop`. Actualización de Dependabot sin hallazgos de seguridad | No aplica | No aplica | No aplica |
| 2026-12-15 | #5 · API de Data v1 (→ develop) | Data | martinmuherr (cerró) | Cerrada sin fusionar por Ciberseguridad | Observaciones menores: límite de peticiones global, límite de tamaño eludible con `chunked` y `APP_ENV=development` en `.env.example` | Baja | No; el código se fusionó en #6 |
| 2026-12-15 | #6 · Feature/api v1 (→ develop) | Data | SergioGarlo (autor y merge) | Fusionada en `develop`. Mismo código que #5; 8 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-15 | #7 · Pull into main (develop → main) | Data | papaya1477 (merge) | Fusionada en `main`. 19 commits y 58 archivos; 8 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-16 | #8 · Feature/alias empresas (→ develop) | Data | SergioGarlo (autor y merge) | Fusionada en `develop`. 4 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-16 | #9 · Solución feature empresas (develop → main) | Data | martinmuherr (merge) | Fusionada en `main`. 8 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-16 | #10 · Cambio del README al definitivo (develop → main) | Data | cyberSchnecke (merge) | Fusionada en `main`. Actualiza el README; 8 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-17 | #11 · Añadido informes y cambios en el README (develop → main) | Data | SalvaGasco (merge) · SergioGarlo (autor) | Fusionada en `main`. Añade informes, README e imagen de arquitectura; 8 checks en verde | No aplica | No aplica | No aplica |

### Full Stack · `reislandweb/reto_tripulacion_fullstack`

| Fecha | PR | Vertical | Revisor | Resultado | Motivo del rechazo | Severidad | Corregida |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-14 | #18 · errores y pendientes (→ develop) | Full Stack | Yuusura (autora y merge) | Fusionada en `develop`. semgrep en rojo por falsos positivos, corregidos después en #27 | No aplica | No aplica | No aplica |
| 2026-12-14 | #19 · errores solucionados falta kit ciber (→ develop) | Full Stack | Yuusura (autora y merge) | Fusionada en `develop`. Elimina `seed.js`; semgrep en rojo por falsos positivos, corregidos en #27 | No aplica | No aplica | No aplica |
| 2026-12-14 | #20 · Develop (develop → main) | Full Stack | yvaldivia-creator y martinmuherr (cambios solicitados) · reislandweb (autor y merge) | Fusionada en `main` con cambios pendientes de Ciberseguridad | `DROP TABLE users CASCADE` y usuario con contraseña en claro en `schema.sql`; contraseña de `seed.js` en el historial; falta `trust proxy`; semgrep en rojo | Alta | Parcial: semgrep en #27 y `trust proxy` en #41 |
| 2026-12-15 | #21 · Feature/db setup auth (→ develop, entra en `main` con #20) | Full Stack | reislandweb (autor y merge) | Fusionada. Middleware de roles y limpieza de `schema.sql` | No aplica | No aplica | No aplica |
| 2026-12-15 | #23 · Feature/db setup auth (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. Actualización y limpieza de la base de datos | No aplica | No aplica | No aplica |
| 2026-12-15 | #25 · Refactor role middleware (develop → fix/routes/login) | Full Stack | reislandweb (autor y merge) | Fusionada en `fix/routes/login`. Refactoriza el middleware de roles | No aplica | No aplica | No aplica |
| 2026-12-15 | #26 · Primer merge a main (develop → main) | Full Stack | martinmuherr (cerró) | Cerrada sin fusionar por Ciberseguridad | Paso a `main` sin checklist ni revisión | Media | Sí; se volvió a presentar como #40 |
| 2026-12-15 | #27 · Fix/nosemgrep (→ develop) | Ciber | papaya1477 (autora y merge) | Fusionada en `develop`. Anota los falsos positivos de semgrep con su justificación; checks en verde | No aplica | No aplica | No aplica |
| 2026-12-15 | #28 · Quita código sin uso y silencia falso positivo de Semgrep (→ develop) | Full Stack | Ghyn-GitHub (autor; cerró) | Cerrada sin fusionar por su autor; la sustituyó #27 | No aplica | No aplica | No aplica |
| 2026-12-15 | #29 · actualizacion de rutas y verificacion por rol (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. El middleware de roles admite `admin` y `sales`; checks en verde | No aplica | No aplica | No aplica |
| 2026-12-15 | #30 · Reparacion login (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. Ajuste del inicio de sesión; checks en verde | No aplica | No aplica | No aplica |
| 2026-12-15 | #31 · Ajusta sameSite de la cookie (→ develop) | Full Stack | yvaldivia-creator (revisión posterior) · Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Descripción y pruebas completas | Cookie de sesión con `SameSite=None` en producción: se pierde la protección contra CSRF | Media | No; riesgo bajo mientras CORS siga restringido |
| 2026-12-15 | #32 · Feature/probar api data science (→ develop) | Full Stack | Yuusura (autora y merge) | Fusionada en `develop`. Conecta el backend con la API de Data; el token solo se usa en el servidor | No aplica | No aplica | No aplica |
| 2026-12-15 | #33 · Dashboard: heatmap, mock provinces y exportación a PDF (→ develop) | Full Stack | yvaldivia-creator (cambios solicitados) · reislandweb (autor y merge) | Fusionada en `develop` con cambios solicitados por Ciberseguridad | XSS en la exportación a PDF; HTML sin escapar en el tooltip; 4 dependencias nuevas sin auditar | Media | Sí: el XSS en #41 y las dependencias auditadas en #40 |
| 2026-12-15 | #34 · modularización Dashboard (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. Reorganiza el dashboard en componentes | No aplica | No aplica | No aplica |
| 2026-12-16 | #35 · Corrige mayúsculas en nombres de componentes (→ develop) | Full Stack | Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Descripción y checklist completas | No aplica | No aplica | No aplica |
| 2026-12-16 | #36 · Update Dashboard (→ develop) | Full Stack | reislandweb (autor; cerró) | Cerrada sin fusionar por su autor; el cambio entró por #37 | No aplica | No aplica | No aplica |
| 2026-12-16 | #37 · Feat/dashboard heatmap (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. Actualiza el mapa de calor; checks en verde | No aplica | No aplica | No aplica |
| 2026-12-16 | #38 · Sustituye el logo de la empresa por un placeholder (→ develop) | Full Stack | Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Retira el logo de la marca, sin permiso de uso; checklist completa | No aplica | No aplica | No aplica |
| 2026-12-16 | #39 · update dashboard, data.service y mock (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. Sustituye `getData()` por las rutas `/api/data/*` | No aplica | No aplica | No aplica |
| 2026-12-16 | #40 · Actualización a main para el despliegue en Render (develop → main) | Full Stack | yvaldivia-creator (cambios solicitados) · martinmuherr (cerró) · Ghyn-GitHub (autor) | Cerrada sin fusionar por Ciberseguridad tras la revisión | XSS en el PDF; token JWT escrito en los logs; dominio sin validar al llamar a la API de Data; falta `trust proxy`; cookie `SameSite=None` | Media | Sí, en #41, salvo la cookie |
| 2026-12-16 | #41 · feat: solucionados los errores propuestos por ciber (→ develop) | Full Stack | cyberSchnecke (merge) · yvaldivia-creator (cambios solicitados) · Yuusura (autora) | Fusionada en `develop`. Corrige el XSS, el token en los logs, la validación del dominio y `trust proxy` | Falta un `return` en `data.controller.js` al rechazar un dominio inválido | Baja | No |
| 2026-12-16 | #42 · actualizacion datos de mapa (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. Actualiza los datos del mapa; checks en verde | No aplica | No aplica | No aplica |
| 2026-12-16 | #43 · Feature/fix errores ciber segundo main (→ develop) | Full Stack | Yuusura (autora; cerró) · Ghyn-GitHub (reabrió y merge) | Fusionada en `develop` tras reabrirse; 8 checks en verde | No aplica | No aplica | No aplica |
| 2026-12-16 | #44 · Fix/dashboard import case (→ develop) | Full Stack | Yuusura (autora; cerró) | Cerrada sin fusionar por su autora; rama con historial reescrito | No aplica | No aplica | No aplica |
| 2026-12-16 | #45 · Fix/cookie cross site (→ develop) | Full Stack | Yuusura (autora; cerró) | Cerrada sin fusionar por su autora; rama con historial reescrito | No aplica | No aplica | No aplica |
| 2026-12-16 | #46 · Feature/vista login (→ develop) | Full Stack | Yuusura (autora; cerró) | Cerrada sin fusionar por su autora; rama con historial reescrito | No aplica | No aplica | No aplica |
| 2026-12-16 | #47 · Feature/probar api data science (→ develop) | Full Stack | Yuusura (autora; cerró) | Cerrada sin fusionar por su autora; rama con historial reescrito | No aplica | No aplica | No aplica |
| 2026-12-16 | #48 · Feature/fix errors pre main (→ develop) | Full Stack | Yuusura (autora; cerró) | Cerrada sin fusionar por su autora; rama con historial reescrito | No aplica | No aplica | No aplica |
| 2026-12-16 | #49 · Feature/f07 sales status (→ develop) | Full Stack | Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Estado comercial con `verifyToken`, roles, validación y consultas parametrizadas; descripción, pruebas y checklist completas | No aplica | No aplica | No aplica |
| 2026-12-16 | #50 · fix: quitar import del mock borrado en Dashboard (→ develop) | Full Stack | Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Arreglo de compilación; descripción y checklist completas | No aplica | No aplica | No aplica |
| 2026-12-16 | #51 · fix: corregir mayúsculas en el import de CompanyCard (→ develop) | Full Stack | Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Arreglo de compilación; semgrep falló por un límite de Docker Hub (6 de 8 checks) | No aplica | No aplica | No aplica |
| 2026-12-16 | #52 · merge a main hasta la pr 51 (develop → main) | Full Stack | martinmuherr (cerró) · Ghyn-GitHub (autor) | Cerrada sin fusionar por Ciberseguridad | Paso a `main` sin checklist ni revisión; incluía un commit con semgrep en rojo (#51) | Media | Pendiente de un nuevo paso a `main` revisado |
| 2026-12-16 | #53 · Corrige la altura del mapa de calor en producción (→ develop) | Full Stack | Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Ajuste de estilos; descripción y checklist completas | No aplica | No aplica | No aplica |
| 2026-12-16 | #54 · feat(dashboard): enriquecer entorno real en tarjetas (→ develop) | Full Stack | reislandweb (autor y merge) | Fusionada en `develop`. Mejora las tarjetas del dashboard; checks en verde | No aplica | No aplica | No aplica |
| 2026-12-17 | #55 · feat: nuevos estilos y algunas correcciones (→ develop) | Full Stack | Yuusura (autora y merge) | Fusionada en `develop`. Estilos y correcciones en 9 archivos; checks en verde | No aplica | No aplica | No aplica |
| 2026-12-17 | #56 · Formatea la ficha de detalle de empresa en el modal (→ develop) | Full Stack | Ghyn-GitHub (autor y merge) | Fusionada en `develop`. Mejora el formato de la ficha; checklist completa y checks en verde | No aplica | No aplica | No aplica |
| 2026-12-17 | #57 · Feature/mas correcciones (→ develop) | Full Stack | Yuusura (autora y merge) | Fusionada en `develop`. Correcciones de última hora en 5 archivos; checks en verde | No aplica | No aplica | No aplica |

## Formato de los cambios solicitados

Cuando Ciberseguridad pide cambios, el comentario indica el hallazgo, el riesgo, la severidad y la corrección. Ejemplo real, del PR #40 de Full Stack:

> **Cambios solicitados – Ciberseguridad**
>
> - **Hallazgo:** `backend/middlewares/verifyToken.js` escribe el token JWT en los logs con `console.log(token)`.
> - **Riesgo:** quien tenga acceso a los logs de Render puede copiar el token y suplantar al usuario durante 1 hora (OWASP A09).
> - **Severidad:** Media
> - **Corrección:** eliminar los `console.log` de `verifyToken.js` y el `console.log(dominio)` de `data.controller.js`.
> - **Referencia:** `docs/GUIA_SEGURIDAD.md`, apartado de secretos y registro de eventos.
