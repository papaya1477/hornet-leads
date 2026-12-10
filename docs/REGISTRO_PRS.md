# Registro de revisiones de PR (Ciberseguridad)

Una fila por PR revisada. Sirve para el informe final y para la presentación ("revisamos N PRs y rechazamos M, sobre todo por…").

| Fecha | PR | Vertical | Revisor | Resultado | Motivo del rechazo | Severidad | Corregida |
| --- | --- | --- | --- | --- | --- | --- | --- |
| | #1 | | | Aprobada / Cambios solicitados | | | Sí / No |

## Plantilla de comentario al pedir cambios

```markdown
**Cambios solicitados – Ciberseguridad**
- Hallazgo: <qué y dónde, p. ej. SQL concatenada en backend/routes/leads.js:42>
- Riesgo: <qué podría hacer un atacante> (OWASP Axx)
- Severidad: Crítica / Alta / Media / Baja
- Corrección: <cómo arreglarlo, con ejemplo si se puede>
- Referencia: docs/GUIA_SEGURIDAD.md §<apartado>
```
