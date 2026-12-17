# Hornet Leads · Ciberseguridad

Entregables de la vertical de Ciberseguridad del Desafío de Tripulaciones (The Bridge, diciembre 2026), para la herramienta interna de prospección de pymes de Hornetsecurity.

Este repo no contiene código de la aplicación. Contiene las reglas, el kit de seguridad y la auditoría que ciber aplicó a los repos de las otras verticales.

## Repos auditados

| Vertical | Repo | Contenido |
| --- | --- | --- |
| Full Stack | [reislandweb/reto_tripulacion_fullstack](https://github.com/reislandweb/reto_tripulacion_fullstack) | Frontend React, backend Express, PostgreSQL |
| Data | [SergioGarlo/DATA-DESAFIO-FINAL](https://github.com/SergioGarlo/DATA-DESAFIO-FINAL) | Recon pasivo, datos sintéticos, modelo y API de Data (FastAPI) |

## Contenido

| Fichero | Qué es |
| --- | --- |
| [`docs/GUIA_SEGURIDAD.md`](docs/GUIA_SEGURIDAD.md) | Guía de desarrollo seguro para Node, React y Python (OWASP Top 10, secretos, validación, login, SSRF, inyección CSV) |
| [`docs/REGISTRO_PRS.md`](docs/REGISTRO_PRS.md) | Registro de las PRs revisadas por ciber en los dos repos |
| [`docs/BITACORA_AUDITORIA.md`](docs/BITACORA_AUDITORIA.md) | Hallazgos de seguridad: severidad, corrección y estado |
| [`docs/CONFIGURAR_GITHUB.md`](docs/CONFIGURAR_GITHUB.md) | Cómo se configuraron las ramas protegidas y las reglas |
| [`docs/PREGUNTAS_PRESENTACION.md`](docs/PREGUNTAS_PRESENTACION.md) | Preguntas previstas para ciber en la presentación |
| [`SECURITY.md`](SECURITY.md) | Cómo reportar una vulnerabilidad |
| [`.github/`](.github/) | Kit de seguridad copiado a cada repo |

## Kit de seguridad

Cada repo lleva el mismo kit en `.github/`:

- **Pipeline `security.yml`** en cada PR, con cuatro jobs:
  - `gitleaks`: busca secretos;
  - `semgrep`: análisis estático con OWASP Top 10, Node, React y Python; bloquea los avisos WARNING y ERROR;
  - `dependencias`: `npm audit` y `pip-audit`;
  - `trivy`: vulnerabilidades, configuración insegura y secretos.
- **Acciones fijadas por hash** (SHA), no por etiqueta.
- **`CODEOWNERS`** con los seis miembros de ciber.
- **`dependabot.yml`** con 7 días de espera antes de proponer una versión nueva.
- **Plantilla de PR** con la checklist de seguridad.

## Reglas acordadas

```
feature/*  ──PR (1 aprobación de la vertical)──▶  develop  ──PR (vertical + ciber, checks en verde)──▶  main
```

- `main`: 2 aprobaciones (la vertical y ciber) y el pipeline en verde.
- `develop`: 1 aprobación de la vertical.
- Nadie aprueba ni fusiona su propia PR.
- Los secretos solo van en variables de entorno.

## Principios del producto

- **Recon solo pasivo:** DNS público (MX, SPF, DMARC, tenant de Microsoft 365). Nunca escaneo activo de terceros (art. 197 bis del Código Penal).
- **Datos sintéticos:** dominios `.example`, sin datos personales.
- **Acceso interno:** roles `admin` y `sales`, sin registro público.

## Resumen de la auditoría (17/12/2026)

El detalle de cada hallazgo está en la [bitácora](docs/BITACORA_AUDITORIA.md).

**Corregidos**
- Contraseñas sin cifrar y hash devuelto en las respuestas, en el login inicial.
- Rutas de usuarios y de empresas accesibles sin sesión.
- Login que devolvía 500 a todos los usuarios (PR #29, corregido en la #30).
- Llamadas a cualquier endpoint de la API de Data a través del dominio de la URL (PR #41).
- XSS en la exportación a PDF (PR #41).
- `console.log` que escribían el token de sesión en los logs (PR #41).
- `trust proxy` para que el límite de intentos de login funcione detrás de Render.
- Empresas reales con datos inventados en los datos de prueba del frontend.

**Abiertos o aceptados**
- `main` de Full Stack sin actualizar desde el 15/12; la demo se hace desde `develop`.
- PRs fusionadas por su propio autor y un commit subido sin PR a `develop`.
- La carga del Dashboard hace cientos de peticiones a la API de Data y puede superar su límite por minuto.
- Contraseña de prueba del `seed.js` en el historial de git (hay que rotarla).
- Cookie `SameSite=None`: el login no funciona en Safari.

## Equipo de ciber

[@papaya1477](https://github.com/papaya1477) · [@cyberSchnecke](https://github.com/cyberSchnecke) · [@SalvaGasco](https://github.com/SalvaGasco) · [@spaniart](https://github.com/spaniart) · [@martinmuherr](https://github.com/martinmuherr) · [@yvaldivia-creator](https://github.com/yvaldivia-creator)
