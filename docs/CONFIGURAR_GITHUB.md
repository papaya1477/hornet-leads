# Configurar el repositorio en GitHub

Dos opciones: el script (2 minutos) o a mano desde la web (10 minutos). El resultado es el mismo.

## Antes de nada

1. Decidid **dónde vive el repo**: una organización de GitHub creada para la tripulación (recomendado) o la cuenta de una persona.
2. **Público o privado.** En cuentas gratuitas, GitHub solo permite proteger ramas en repos **públicos**. Como no hay secretos ni datos reales, público está bien. Si lo queréis privado, quien lo cree necesita GitHub Pro (gratis con el GitHub Student Developer Pack).
3. Editad `.github/CODEOWNERS` y poned los **usuarios de GitHub de ciber** en lugar de `@usuario-ciber-N`.
4. Opcional: apuntad en `scripts/colaboradores.txt` los usuarios de todo el equipo para invitarlos.

## Opción A: script

Necesita `git` y GitHub CLI con sesión iniciada (`gh auth login`). En Windows, desde Git Bash o WSL.

```bash
cd hornet-leads
./scripts/setup_github.sh <owner> hornet-leads public
```

## Opción B: a mano desde la web

1. **Crear el repo** vacío en GitHub (sin README) y subir la plantilla:

   ```bash
   cd hornet-leads
   git init -b main && git add -A && git commit -m "chore: estructura inicial y reglas de seguridad"
   git remote add origin https://github.com/<owner>/hornet-leads.git
   git push -u origin main
   git branch develop && git push -u origin develop
   ```

2. **Settings → General**: activar *Automatically delete head branches*. Rama por defecto: `develop`.
3. **Settings → Code security**: activar *Dependabot alerts*, *Dependabot security updates*, *Secret scanning* y *Push protection*.
4. **Settings → Branches → Add classic branch protection rule** para `main`:
   - Require a pull request before merging → 1 approval, *Dismiss stale approvals*, **Require review from Code Owners**.
   - Require status checks to pass → *Require branches to be up to date* y añadir `gitleaks`, `semgrep`, `dependencias`, `trivy` (aparecen tras la primera ejecución del pipeline).
   - Require conversation resolution before merging.
   - Sin force push ni borrado (vienen desactivados por defecto).
5. La misma regla para `develop`, pero **sin** *Require review from Code Owners* ni *up to date*.
6. **Settings → Collaborators**: invitar al resto del equipo con rol *Write*.

## Comprobar que funciona

1. Crear una rama `feature/ciber-prueba`, cambiar una línea del README y abrir una PR hacia `develop`.
2. Ver que el pipeline `security` arranca con sus 4 checks.
3. Intentar un `git push` directo a `main`: GitHub debe rechazarlo.
