# Hornet Leads

Herramienta interna de ventas para Hornetsecurity (Desafío de Tripulaciones, diciembre 2026). A partir del dominio de una pyme española indica si usa Microsoft/Windows, qué proveedor de seguridad tiene, qué productos se le pueden vender y la sitúa en un mapa de calor.

> El nombre del repo y de la app es provisional.

## Estructura

| Carpeta | Vertical | Contenido |
| --- | --- | --- |
| `frontend/` | Full Stack | React, SPA mobile first, mapa de calor |
| `backend/` | Full Stack | Node + Express, autenticación, API, BD |
| `data/` | Data Science | Datos sintéticos, modelo de scoring, API de predicción |
| `recon-api/` | Ciberseguridad | Servicio de reconocimiento pasivo de dominios (OSINT) |
| `infra/` | Full Stack + Ciber | Docker, docker-compose, despliegue |
| `docs/` | Todos | Guía de seguridad, bitácora de auditoría, registro de PRs |

Si Full Stack prefiere otra estructura o repos separados, se cambia; las reglas de seguridad de `.github/` se copian a cada repo.

## Flujo de trabajo

```
feature/<vertical>-<tarea>  ──PR──▶  develop  ──PR (aprueba ciber)──▶  main
```

1. Crea tu rama desde `develop`: `git switch develop && git pull && git switch -c feature/fullstack-login`
2. Haz commits pequeños y descriptivos.
3. Abre una PR hacia `develop` y rellena el checklist de seguridad de la plantilla.
4. El pipeline `security` tiene que salir en verde (Gitleaks, Semgrep, dependencias, Trivy).
5. Para pasar a producción se abre una PR `develop → main`, que **solo se fusiona con la aprobación de Ciberseguridad**.

Si Ciber pide cambios, el comentario explica el hallazgo, el riesgo y cómo corregirlo. Corrige en la misma rama y la PR se actualiza sola.

## Antes del primer commit

```bash
cp .env.example .env        # rellena tus valores; .env nunca se sube
```

- Lee [docs/GUIA_SEGURIDAD.md](docs/GUIA_SEGURIDAD.md) (10 minutos) y ten a mano el checklist del final.
- Nada de datos personales reales en el repo: los datos son sintéticos.

## Seguridad

Ver [SECURITY.md](SECURITY.md). Si ves un secreto expuesto o un fallo, avisa por privado al portavoz de Ciberseguridad.
