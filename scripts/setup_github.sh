#!/usr/bin/env bash
# =============================================================================
# Crea el repositorio en GitHub y aplica las reglas de seguridad del proyecto.
#
#   Uso:   ./scripts/setup_github.sh <owner> [repo] [public|private]
#   Ej.:   ./scripts/setup_github.sh tripulacion-hornet hornet-leads public
#
#   <owner>  usuario u organización de GitHub donde se crea el repo
#   [repo]   nombre del repo (por defecto: hornet-leads)
#   [vis]    public (por defecto) o private
#
# Requisitos: git y GitHub CLI (gh) con sesión iniciada (gh auth login).
# En Kali/Debian: sudo apt install gh   |   En Windows: winget install GitHub.cli
#
# Qué hace:
#   1. Inicializa git (si hace falta) y sube la plantilla a GitHub.
#   2. Crea la rama develop.
#   3. Activa Dependabot, secret scanning y push protection.
#   4. Protege main (PR + aprobación de CODEOWNERS/ciber + pipeline en verde).
#   5. Protege develop (PR + 1 aprobación + pipeline en verde).
#   6. Invita a los colaboradores de scripts/colaboradores.txt (opcional).
#
# OJO: en repos PRIVADOS de cuentas gratuitas GitHub no permite proteger ramas.
# Opciones: repo público (no hay secretos ni datos reales) o GitHub Pro gratis
# con el GitHub Student Developer Pack.
# =============================================================================
set -euo pipefail

OWNER="${1:-}"
REPO="${2:-hornet-leads}"
VISIBILITY="${3:-public}"
CHECKS='["gitleaks","semgrep","dependencias","trivy"]'

info() { printf '\033[1;34m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------- comprobaciones
[[ -n "$OWNER" ]] || die "Falta el owner. Uso: $0 <owner> [repo] [public|private]"
[[ "$VISIBILITY" == "public" || "$VISIBILITY" == "private" ]] \
  || die "La visibilidad debe ser 'public' o 'private'"
[[ "$REPO" =~ ^[A-Za-z0-9._-]+$ ]] || die "Nombre de repo no válido: $REPO"
command -v git >/dev/null || die "No se encuentra git"
command -v gh  >/dev/null || die "No se encuentra gh (GitHub CLI)"
gh auth status >/dev/null 2>&1 || die "No hay sesión en gh. Ejecuta: gh auth login"

cd "$(dirname "$0")/.."

if grep -q "@usuario-ciber-1" .github/CODEOWNERS; then
  warn "CODEOWNERS aún tiene los usuarios de ejemplo (@usuario-ciber-N)."
  warn "Sin usuarios reales, GitHub no exigirá la aprobación de ciber en main."
  read -r -p "¿Continuar de todos modos? [s/N] " ans
  [[ "$ans" =~ ^[sS]$ ]] || die "Edita .github/CODEOWNERS y vuelve a ejecutar."
fi

# ---------------------------------------------------------------- 1. repo
if [[ ! -d .git ]]; then
  info "Inicializando git"
  git init -q -b main
fi
if [[ -z "$(git log --oneline -1 2>/dev/null)" ]]; then
  git add -A
  git commit -q -m "chore: estructura inicial y reglas de seguridad"
fi
git branch -M main

if gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
  die "El repo $OWNER/$REPO ya existe. Elige otro nombre o configúralo a mano."
fi

info "Creando $OWNER/$REPO ($VISIBILITY) y subiendo main"
gh repo create "$OWNER/$REPO" "--$VISIBILITY" --source=. --remote=origin --push \
  --description "Desafío de Tripulaciones · Hornetsecurity · captación de leads"

# ---------------------------------------------------------------- 2. develop
info "Creando la rama develop"
git branch develop 2>/dev/null || true
git push -q -u origin develop

# ---------------------------------------------------------------- 3. ajustes de seguridad
info "Ajustes del repo (borrar ramas al fusionar, secret scanning, push protection)"
gh api -X PATCH "repos/$OWNER/$REPO" --silent --input - <<'JSON' \
  || warn "No se pudo activar secret scanning/push protection (actívalo en Settings > Code security)"
{
  "delete_branch_on_merge": true,
  "allow_rebase_merge": false,
  "security_and_analysis": {
    "secret_scanning": { "status": "enabled" },
    "secret_scanning_push_protection": { "status": "enabled" }
  }
}
JSON

info "Activando alertas y actualizaciones de seguridad de Dependabot"
gh api -X PUT "repos/$OWNER/$REPO/vulnerability-alerts" --silent \
  || warn "No se pudieron activar las alertas de Dependabot"
gh api -X PUT "repos/$OWNER/$REPO/automated-security-fixes" --silent \
  || warn "No se pudieron activar las actualizaciones automáticas de Dependabot"

# ---------------------------------------------------------------- 4. proteger main
info "Protegiendo main: PR obligatoria, aprobación de CODEOWNERS (ciber) y pipeline en verde"
gh api -X PUT "repos/$OWNER/$REPO/branches/main/protection" --silent --input - <<JSON \
  || warn "No se pudo proteger main (¿repo privado en cuenta gratuita?). Ver la nota del principio."
{
  "required_status_checks": { "strict": true, "contexts": $CHECKS },
  "enforce_admins": false,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "require_code_owner_reviews": true,
    "dismiss_stale_reviews": true
  },
  "restrictions": null,
  "required_conversation_resolution": true,
  "allow_force_pushes": false,
  "allow_deletions": false
}
JSON

# ---------------------------------------------------------------- 5. proteger develop
info "Protegiendo develop: PR obligatoria, 1 aprobación y pipeline en verde"
gh api -X PUT "repos/$OWNER/$REPO/branches/develop/protection" --silent --input - <<JSON \
  || warn "No se pudo proteger develop."
{
  "required_status_checks": { "strict": false, "contexts": $CHECKS },
  "enforce_admins": false,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "require_code_owner_reviews": false,
    "dismiss_stale_reviews": true
  },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
JSON

gh api -X PATCH "repos/$OWNER/$REPO" --silent -f default_branch=develop \
  || warn "No se pudo poner develop como rama por defecto."

# ---------------------------------------------------------------- 6. colaboradores
COLLAB_FILE="scripts/colaboradores.txt"
if [[ -f "$COLLAB_FILE" ]]; then
  info "Invitando colaboradores de $COLLAB_FILE"
  while read -r user _; do
    [[ -z "$user" || "$user" == \#* ]] && continue
    if [[ "$user" =~ ^[A-Za-z0-9-]+$ ]]; then
      gh api -X PUT "repos/$OWNER/$REPO/collaborators/$user" --silent -f permission=push \
        && info "  invitado: $user" || warn "  no se pudo invitar a $user"
    else
      warn "  usuario no válido, se omite: $user"
    fi
  done < "$COLLAB_FILE"
else
  warn "No existe $COLLAB_FILE: invita al resto del equipo desde Settings > Collaborators."
fi

info "Listo: https://github.com/$OWNER/$REPO"
info "Siguiente paso: abrir una PR de prueba para comprobar que el pipeline 'security' se ejecuta."
