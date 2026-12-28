#!/usr/bin/env bash
# Pruebas del aviso de versión nueva (plugins/office/scripts/update-check.sh), con un curl de
# mentira que sirve los plugin.json "publicados" desde una carpeta: sin internet.
# Uso: bash tests/update-check.test.sh

REPO="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$REPO/plugins/office/scripts/update-check.sh"
WORK=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$WORK"' EXIT
FAILED=0
CD="$WORK/claude"
PROJ="$WORK/proj"
OTHER="$WORK/other"
REMOTE="$WORK/remote"
BIN="$WORK/bin"
mkdir -p "$CD/plugins" "$PROJ" "$OTHER" "$BIN"

export OFFICE_USER_CLAUDE_DIR="$CD"
export PATH="$BIN:$PATH"
unset OFFICE_UPDATE_CHECK OFFICE_UPDATE_CHECK_HOURS CLAUDE_CONFIG_DIR

ok() { echo "ok    $1"; }
fail() { echo "FALLA $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/      /'; FAILED=1; }
expect() { if eval "$2"; then ok "$1"; else fail "$1" "$out"; fi; }
has() { printf '%s' "$out" | grep -qF -- "$1"; }

# curl de mentira: https://raw.githubusercontent.com/<dueño>/<repo>/<ref>/<ruta> → $REMOTE/<ref>/<ruta>.
cat >"$BIN/curl" <<EOF
#!/usr/bin/env bash
for a in "\$@"; do url="\$a"; done
echo "\$url" >>"$WORK/curl.log"
[ -f "$WORK/offline" ] && exit 6
path="\${url#https://raw.githubusercontent.com/}"
path="\${path#*/*/}"
cat "$REMOTE/\$path" 2>/dev/null || exit 22
EOF
chmod +x "$BIN/curl"

publish() { # publish <ref> <plugin> <versión>
  mkdir -p "$REMOTE/$1/plugins/$2/.claude-plugin" && echo "{\"name\":\"$2\",\"version\":\"$3\"}" >"$REMOTE/$1/plugins/$2/.claude-plugin/plugin.json"
}
entry() { # entry <plugin> <versión> <scope> [proyecto]
  jq -cn --arg n "$1" --arg v "$2" --arg s "$3" --arg p "${4:-}" --arg cd "$CD" '{scope: $s, version: $v, installPath: "\($cd)/plugins/cache/dev-office/\($n)/\($v)", entryDeclarations: {relativeSource: "./plugins/\($n)"}} + (if $p == "" then {} else {projectPath: $p} end)'
}
installed() { # installed "<plugin>|<versión>|<scope>|<proyecto>" ...
  local json='{}' n v s p
  for x in "$@"; do
    IFS='|' read -r n v s p <<<"$x"
    json=$(printf '%s' "$json" | jq -c --arg k "$n@dev-office" --argjson e "$(entry "$n" "$v" "$s" "$p")" '.[$k] += [$e]')
  done
  jq -n --argjson p "$json" '{version: 2, plugins: $p}' >"$CD/plugins/installed_plugins.json"
}
market() { jq -n --argjson s "$1" '{"dev-office": {source: $s, installLocation: "x"}}' >"$CD/plugins/known_marketplaces.json"; }
run() { # run [entorno...]: corre el hook en el proyecto, como lo corre Claude Code
  out=$(cd "$PROJ" && env CLAUDE_PROJECT_DIR="$PROJ" CLAUDE_PLUGIN_ROOT="$CD/plugins/cache/dev-office/office/$OFFICE_V" OFFICE_UPDATE_CHECK_SYNC=1 "$@" bash "$HOOK" <<<'{"hook_event_name":"SessionStart","source":"startup"}' 2>&1)
  code=$?
}
fresh() { rm -f "$CD/office-update-check.json" "$WORK/curl.log" "$WORK/offline"; }

OFFICE_V=0.69.1
market '{"source":"github","repo":"duenio/dev-office"}'
installed "office|0.69.1|local|$PROJ" "dept-backend|0.8.1|local|$PROJ" "dept-frontend|0.11.1|local|$OTHER"
publish HEAD office 0.70.0
publish HEAD dept-backend 0.8.1
publish HEAD dept-frontend 0.12.0

fresh; run
expect "versión nueva: avisa con lo instalado y lo publicado" '[ $code -eq 0 ] && has "office 0.69.1 → 0.70.0" && has "/office:update"'
expect "el aviso es un systemMessage para el CEO" 'printf "%s" "$out" | jq -e ".systemMessage | test(\"dev-office: hay una versión nueva\")" >/dev/null'
expect "no avisa lo que está al día" '! has "dept-backend"'
expect "no avisa los plugins de otro proyecto" '! has "dept-frontend"'
expect "consulta el repositorio del marketplace" 'grep -q "^https://raw.githubusercontent.com/duenio/dev-office/HEAD/plugins/office/.claude-plugin/plugin.json$" "$WORK/curl.log"'
expect "guarda lo consultado" 'jq -e ".latest.office == \"0.70.0\" and (.checked > 0)" "$CD/office-update-check.json" >/dev/null'

rm -f "$WORK/curl.log"; run
expect "dentro de las 24 horas no vuelve a consultar, pero sigue avisando" '[ ! -f "$WORK/curl.log" ] && has "office 0.69.1 → 0.70.0"'
jq '.checked = 1' "$CD/office-update-check.json" >"$WORK/c" && mv "$WORK/c" "$CD/office-update-check.json"
run
expect "pasadas las 24 horas, vuelve a consultar" '[ -f "$WORK/curl.log" ]'

publish HEAD dept-backend 0.9.0
fresh; run
expect "varios plugins con versión nueva: los nombra a todos" 'has "office 0.69.1 → 0.70.0, dept-backend 0.8.1 → 0.9.0"'

OFFICE_V=0.70.0
installed "office|0.70.0|local|$PROJ" "dept-backend|0.9.0|local|$PROJ"
fresh; run
expect "todo al día: no dice nada" '[ $code -eq 0 ] && [ -z "$out" ]'

OFFICE_V=0.69.1
installed "office|0.69.1|user|"
fresh; run
expect "instalado para el usuario: también avisa" 'has "office 0.69.1 → 0.70.0"'

fresh; touch "$WORK/offline"; run
expect "sin internet: no avisa ni falla" '[ $code -eq 0 ] && [ -z "$out" ]'

fresh; run OFFICE_UPDATE_CHECK=off
expect "OFFICE_UPDATE_CHECK=off lo apaga" '[ $code -eq 0 ] && [ -z "$out" ] && [ ! -f "$WORK/curl.log" ]'

# Otras fuentes del marketplace.
market '{"source":"github","repo":"duenio/dev-office","ref":"estable"}'
publish estable office 0.69.5
fresh; run
expect "respeta la rama del marketplace" 'has "office 0.69.1 → 0.69.5"'
market '{"source":"git","url":"https://github.com/duenio/dev-office.git"}'
fresh; run
expect "un marketplace por URL de GitHub" 'has "office 0.69.1 → 0.70.0"'
mkdir -p "$WORK/local/plugins/office/.claude-plugin" && echo '{"version":"0.71.0"}' >"$WORK/local/plugins/office/.claude-plugin/plugin.json"
market "$(jq -cn --arg p "$WORK/local" '{source: "directory", path: $p}')"
fresh; run
expect "un marketplace en una carpeta: lo lee de ahí, sin internet" 'has "office 0.69.1 → 0.71.0" && [ ! -f "$WORK/curl.log" ]'
market '{"source":"git","url":"https://gitlab.example.com/duenio/dev-office.git"}'
fresh; run
expect "un marketplace que no sabe consultar: no dice nada" '[ $code -eq 0 ] && [ -z "$out" ]'

# Sin los archivos de Claude Code, o con la oficina instalada en otro lado.
market '{"source":"github","repo":"duenio/dev-office"}'
fresh; out=$(cd "$PROJ" && CLAUDE_PROJECT_DIR="$PROJ" CLAUDE_PLUGIN_ROOT="/en/otro/lado" OFFICE_UPDATE_CHECK_SYNC=1 bash "$HOOK" <<<'{}' 2>&1); code=$?
expect "sin la oficina en installed_plugins.json: no dice nada" '[ $code -eq 0 ] && [ -z "$out" ]'
rm -f "$CD/plugins/installed_plugins.json"
fresh; run
expect "sin installed_plugins.json: no dice nada" '[ $code -eq 0 ] && [ -z "$out" ]'

# Sin OFFICE_UPDATE_CHECK_SYNC, la consulta va en segundo plano y no demora.
installed "office|0.69.1|local|$PROJ"
fresh
T0=$(date +%s)
out=$(cd "$PROJ" && CLAUDE_PROJECT_DIR="$PROJ" CLAUDE_PLUGIN_ROOT="$CD/plugins/cache/dev-office/office/0.69.1" bash "$HOOK" <<<'{}' 2>&1)
expect "en segundo plano: vuelve enseguida" '[ $(( $(date +%s) - T0 )) -le 2 ]'
for _ in 1 2 3 4 5; do [ -f "$CD/office-update-check.json" ] && break; sleep 1; done
expect "en segundo plano: deja el cache para la próxima sesión" 'jq -e ".latest.office == \"0.70.0\"" "$CD/office-update-check.json" >/dev/null'

jq -e '.hooks.SessionStart | any(.matcher == "startup" and (.hooks | any(.command | test("update-check.sh"))))' "$REPO/plugins/office/hooks/hooks.json" >/dev/null && ok "hooks.json lo corre al abrir claude" || fail "hooks.json no lo registra"

[ "$FAILED" -eq 0 ] && echo "Todas las pruebas pasan." || { echo "Hay pruebas que fallan."; exit 1; }
