#!/usr/bin/env bash
# Hook PreToolUse (Bash) de Claude Code.
# - Bloquea comandos destructivos aunque esquiven las reglas "deny".
# - Antes de "git commit", pasa gitleaks sobre lo staged y bloquea si hay secretos.
# Salida 2 = bloquear; el mensaje de stderr se le devuelve a Claude.
set -uo pipefail

cmd="$(jq -r '.tool_input.command // empty' 2>/dev/null)"
[ -z "$cmd" ] && exit 0

block() { echo "BLOQUEADO por hook: $1" >&2; exit 2; }

# 1) Comandos destructivos
if grep -Eq '(^|[;&|[:space:]])rm[[:space:]]+-[a-zA-Z]*([rR][a-zA-Z]*f|f[a-zA-Z]*[rR])' <<<"$cmd"; then
  block "rm recursivo forzado. Pídeselo a Ari o mueve los archivos."
fi
# git push forzado: --force, -f (también combinado: -uf) o refspec con +
# (git push origin +main). Cubre "git -C dir push". --force-with-lease pasa.
while IFS= read -r seg; do
  grep -Eq '(^|[[:space:]])git([[:space:]].*)?[[:space:]]push([[:space:]]|$)' <<<"$seg" || continue
  if grep -Eq '[[:space:]](--force|-[a-zA-Z]*f[a-zA-Z]*|\+[^[:space:]]+)[[:space:]]' <<<" ${seg#*push} "; then
    block "git push forzado. Pregunta antes (o usa --force-with-lease con permiso)."
  fi
done < <(tr ';&|' '\n' <<<"$cmd")
if grep -Eq 'git[[:space:]]+reset[[:space:]]+--hard' <<<"$cmd"; then
  block "git reset --hard. Pregunta antes."
fi
if grep -Eq '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh' <<<"$cmd"; then
  block "descargar y ejecutar (curl|sh). Descarga, revisa y luego ejecuta."
fi

# 2) gitleaks antes de cada commit
if grep -Eq '(^|[;&|[:space:]])git[[:space:]]+commit' <<<"$cmd"; then
  if ! command -v gitleaks >/dev/null 2>&1; then
    block "gitleaks no está instalado (brew install gitleaks). No se commitea sin escanear."
  fi
  if grep -Eq '^[[:space:]]+git[[:space:]]' <<<"$(gitleaks help 2>/dev/null)"; then
    out="$(gitleaks git --pre-commit --staged --redact --no-banner 2>&1)"; rc=$?
  else
    out="$(gitleaks protect --staged --redact --no-banner 2>&1)"; rc=$?
  fi
  if [ $rc -ne 0 ]; then
    echo "$out" >&2
    block "gitleaks ha encontrado posibles secretos en lo staged. Revisa antes de commitear."
  fi
fi

exit 0
