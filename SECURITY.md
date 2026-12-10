# Política de seguridad

Este repositorio forma parte del Desafío de Tripulaciones (reto Hornetsecurity). El equipo de Ciberseguridad es responsable de la seguridad del proyecto durante todo su ciclo de vida (SSDLC).

## Reglas del repositorio

- `main` es producción: solo se modifica mediante Pull Request aprobada por Ciberseguridad y con el pipeline `security` en verde.
- `develop` es integración: requiere PR, pipeline en verde y una aprobación.
- Las ramas de trabajo se llaman `feature/<vertical>-<tarea>` o `fix/<vertical>-<tarea>`.
- Nada de push directo, force push ni borrado de `main`/`develop`.
- Las normas de desarrollo seguro están en [docs/GUIA_SEGURIDAD.md](docs/GUIA_SEGURIDAD.md).

## Cómo reportar una vulnerabilidad

Si encuentras un fallo de seguridad (en el código, en el despliegue o un secreto expuesto):

1. **No** abras un issue público ni lo comentes en el canal general.
2. Avisa por mensaje directo al portavoz de Ciberseguridad o a su suplente.
3. Incluye dónde está (fichero, endpoint o commit), cómo reproducirlo y su posible impacto.

Si es un **secreto expuesto** (clave, token, contraseña), avisa en el momento: hay que rotarlo enseguida, aunque se borre del código.

## Qué hace Ciberseguridad con el aviso

1. Confirma el fallo y le asigna severidad (Crítica / Alta / Media / Baja).
2. Lo registra en [docs/BITACORA_AUDITORIA.md](docs/BITACORA_AUDITORIA.md).
3. Propone la corrección a la vertical responsable y revisa la PR que lo arregla.
