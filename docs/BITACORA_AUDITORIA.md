# Bitácora de auditoría de caja blanca

Revisión continua del código de Data y Full Stack. Se añade una entrada cada 2–3 días aunque no haya hallazgos ("Sin hallazgos"). Severidad: Crítica / Alta / Media / Baja. Estado: Abierto / En corrección / Corregido / Aceptado.

| Fecha | Revisor | Repo / carpeta | Qué se revisó | Hallazgo | Severidad | Recomendación | Estado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-11 | | | | | | | |
| 2026-12-14 | | | | | | | |
| 2026-12-16 | | | | | | | |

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
