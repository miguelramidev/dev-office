#!/usr/bin/env bash
# Hook SessionStart (al abrir claude) de dev-office: avisa si hay una versión nueva de la
# oficina o de sus departamentos instalados en este proyecto.
#
# Compara las versiones instaladas en este proyecto (las de installed_plugins.json de Claude
# Code) con las publicadas en el repositorio del marketplace (el de known_marketplaces.json).
# La consulta a internet corre en segundo plano y como mucho una vez cada 24 horas
# (OFFICE_UPDATE_CHECK_HOURS): abrir claude no se demora. El aviso sale con lo que trajo la
# última consulta, así que una versión nueva se avisa a partir de la sesión siguiente.
#
# El aviso es para el CEO (systemMessage): no entra en el contexto del PM ni gasta tokens.
# OFFICE_UPDATE_CHECK=off lo apaga.

# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]//\\//}")/lib.sh"

[ "${OFFICE_UPDATE_CHECK:-on}" = off ] && exit 0
command -v jq >/dev/null 2>&1 || exit 0

INPUT=$(cat)
CLAUDE_DIR="${OFFICE_USER_CLAUDE_DIR:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}}"
CLAUDE_DIR="${CLAUDE_DIR//\\//}"
INSTALLED="$CLAUDE_DIR/plugins/installed_plugins.json"
MARKETS="$CLAUDE_DIR/plugins/known_marketplaces.json"
CACHE="$CLAUDE_DIR/office-update-check.json"
HOURS="${OFFICE_UPDATE_CHECK_HOURS:-24}"
case "$HOURS" in '' | *[!0-9]*) HOURS=24 ;; esac
[ -f "$INSTALLED" ] && [ -f "$MARKETS" ] || exit 0

PROJECT="${CLAUDE_PROJECT_DIR:-$(json_get '.cwd // empty')}"
[ -z "$PROJECT" ] && PROJECT=$(pwd)
ROOT="${CLAUDE_PLUGIN_ROOT:-}"

# Rutas comparables en cualquier sistema (C:\dev\App, /c/dev/App y C:/dev/App son la misma).
NP='def np: gsub("\\\\"; "/") | if test("^/[A-Za-z]/") then .[1:2] + ":" + .[2:] else . end
  | if test("^[A-Za-z]:") then ascii_downcase else . end | sub("/+$"; "");'

# Los plugins del marketplace de la oficina instalados para este proyecto (o para el usuario):
# nombre, versión y carpeta dentro del repositorio, uno por línea.
PLUGINS=$(jq -r --arg p "$PROJECT" --arg root "$ROOT" "$NP"'
  ($p | np) as $pk
  | (.plugins // {}) as $all
  | ([$all | to_entries[] | select(any(.value[]; ((.installPath // "") | np) == ($root | np))) | .key | split("@")[1]] | first) as $m
  | select($m != null)
  | $all | to_entries[] | select(.key | endswith("@" + $m))
  | .key as $id
  | [.value[] | select(.scope == "user" or .scope == "managed" or ((.projectPath // "") | np) == $pk)]
  | select(length > 0)
  | (max_by(.version | split(".") | map(tonumber? // 0))) as $e
  | "\($m)|\($id | split("@")[0])|\($e.version)|\($e.entryDeclarations.relativeSource // ("./plugins/" + ($id | split("@")[0])))"
' "$INSTALLED" 2>/dev/null | tr -d '\r')
[ -z "$PLUGINS" ] && exit 0
MARKET="${PLUGINS%%|*}"

# De dónde se baja el plugin.json publicado de cada plugin.
SOURCE=$(jq -c --arg m "$MARKET" '.[$m].source // empty' "$MARKETS" 2>/dev/null | tr -d '\r')
[ -z "$SOURCE" ] && exit 0
KIND=$(printf '%s' "$SOURCE" | jq -r '.source // empty' | tr -d '\r')
REPO="" REF="" DIR=""
case "$KIND" in
  github) REPO=$(printf '%s' "$SOURCE" | jq -r '.repo // empty' | tr -d '\r') ;;
  git | url)
    # Solo un repositorio de GitHub (https://github.com/dueño/repo o git@github.com:dueño/repo).
    url=$(printf '%s' "$SOURCE" | jq -r '.url // empty' | tr -d '\r')
    re='^(https://|git@)github\.com[:/]([^/]+/[^/]+)$'
    url="${url%/}"; url="${url%.git}"
    [[ $url =~ $re ]] && REPO="${BASH_REMATCH[2]}"
    ;;
  directory) DIR=$(printf '%s' "$SOURCE" | jq -r '.path // empty' | tr -d '\r') ;;
esac
REF=$(printf '%s' "$SOURCE" | jq -r '.ref // "HEAD"' | tr -d '\r')
[ -z "$REPO" ] && [ -z "$DIR" ] && exit 0

latest_of() { # latest_of <carpeta del plugin en el repositorio>
  local rel="${1#./}" body
  if [ -n "$DIR" ]; then
    body=$(cat "${DIR//\\//}/$rel/.claude-plugin/plugin.json" 2>/dev/null)
  else
    command -v curl >/dev/null 2>&1 || return 0
    body=$(curl -fsSL --max-time 5 "https://raw.githubusercontent.com/$REPO/$REF/$rel/.claude-plugin/plugin.json" 2>/dev/null)
  fi
  printf '%s' "$body" | jq -r '.version // empty' 2>/dev/null | tr -d '\r'
}

# Baja las versiones publicadas y las guarda en el cache.
refresh() {
  local lock="$CACHE.lock" json='{}' line name rel v
  # Un solo proceso a la vez; un candado de más de un minuto quedó de una corrida cortada.
  if ! mkdir "$lock" 2>/dev/null; then
    [ -n "$(find "$lock" -maxdepth 0 -mmin +1 2>/dev/null)" ] || return 0
    rmdir "$lock" 2>/dev/null; mkdir "$lock" 2>/dev/null || return 0
  fi
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    name=$(printf '%s' "$line" | cut -d'|' -f2)
    rel=$(printf '%s' "$line" | cut -d'|' -f4)
    v=$(latest_of "$rel")
    [ -n "$v" ] && json=$(printf '%s' "$json" | jq -c --arg n "$name" --arg v "$v" '.[$n] = $v')
  done <<EOF
$PLUGINS
EOF
  mkdir -p "$(dirname "$CACHE")"
  jq -cn --argjson t "$(date +%s)" --argjson l "$json" '{checked: $t, latest: $l}' >"$CACHE.tmp" && mv "$CACHE.tmp" "$CACHE"
  rmdir "$lock" 2>/dev/null
}

CHECKED=$(jq -r '.checked // 0' "$CACHE" 2>/dev/null | tr -d '\r')
case "$CHECKED" in '' | *[!0-9]*) CHECKED=0 ;; esac
if [ $(( $(date +%s) - CHECKED )) -ge $(( HOURS * 3600 )) ]; then
  if [ -n "${OFFICE_UPDATE_CHECK_SYNC:-}" ]; then
    refresh
  else
    # En segundo plano y suelto de la sesión: no demora la apertura de claude.
    (refresh) </dev/null >/dev/null 2>&1 &
    disown 2>/dev/null || true
  fi
fi

[ -f "$CACHE" ] || exit 0

# Versión x.y.z como número comparable.
vnum() { printf '%s' "$1" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n1 | awk -F. '{ print $1 * 1000000 + $2 * 1000 + $3 }'; }

NEWER=""
while IFS= read -r line; do
  [ -z "$line" ] && continue
  name=$(printf '%s' "$line" | cut -d'|' -f2)
  have=$(printf '%s' "$line" | cut -d'|' -f3)
  latest=$(jq -r --arg n "$name" '.latest[$n] // empty' "$CACHE" 2>/dev/null | tr -d '\r')
  [ -n "$latest" ] && [ -n "$have" ] || continue
  [ "$(vnum "$latest")" -gt "$(vnum "$have")" ] && NEWER="$NEWER, $name $have → $latest"
done <<EOF
$PLUGINS
EOF
[ -z "$NEWER" ] && exit 0

jq -cn --arg m "dev-office: hay una versión nueva (${NEWER#, }). Actualizá con /office:update y reiniciá Claude Code. Qué cambió: CHANGELOG.md del repositorio." '{systemMessage: $m}'
exit 0
