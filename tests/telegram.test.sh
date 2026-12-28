#!/usr/bin/env bash
# Pruebas de la oficina remota por Telegram
# (plugins/office/skills/telegram/office-telegram.sh), con un curl falso: no se conecta a Telegram.
# Uso: bash tests/telegram.test.sh

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/plugins/office/skills/telegram/office-telegram.sh"
CMD="$ROOT/plugins/office/skills/telegram/office-telegram.cmd"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
FAILED=0
PROJ="$WORK/proj"
FAKE="$WORK/fake"
mkdir -p "$PROJ" "$FAKE/bin" "$FAKE/resp"
(cd "$PROJ" && git init -q -b dev)

# curl falso: anota "<método> <cuerpo>" en $FAKE/calls y responde lo que haya en
# $FAKE/resp/<método> (getUpdates responde una sola vez); si no hay nada, un ok genérico.
cat >"$FAKE/bin/curl" <<'EOF'
#!/usr/bin/env bash
url=""; form=0; for a in "$@"; do case "$a" in http*) url="$a" ;; -F) form=1 ;; esac; done
method="${url##*/}"
if [ "$form" = 1 ]; then
  # El texto de photo y video va por stdin (caption=<-): se anota como si fuera un argumento.
  body="$*"; case "$body" in *"caption=<-"*) body="${body//caption=<-/caption=<- caption=$(cat)}" ;; esac
else body=$(cat); fi
printf '%s %s\n' "$method" "$(printf '%s' "$body" | tr '\n' ' ')" >>"$FAKE/calls"
if [ -f "$FAKE/reject_html" ] && [ "$method" = sendMessage ] && printf '%s' "$body" | grep -q '"parse_mode"'; then
  echo '{"ok":false,"description":"Bad Request: can'"'"'t parse entities"}'
elif [ -f "$FAKE/resp/$method" ]; then
  cat "$FAKE/resp/$method"
  [ "$method" = getUpdates ] && rm -f "$FAKE/resp/$method"
elif [ "$method" = getUpdates ]; then
  echo '{"ok":true,"result":[]}'
else
  echo '{"ok":true,"result":{"message_id":77}}'
fi
EOF
chmod +x "$FAKE/bin/curl"

export FAKE PATH="$FAKE/bin:$PATH"
export OFFICE_TELEGRAM_HOME="$WORK/home" OFFICE_TELEGRAM_NO_POLLER=1 CLAUDE_PROJECT_DIR="$PROJ"
STATE="$PROJ/.office/telegram"

run() { (cd "$PROJ" && bash "$SCRIPT" "$@"); }
hook() { local name="$1"; shift; printf '%s' "${1:-{\}}" | (cd "$PROJ" && bash "$SCRIPT" hook "$name"); }
calls() { cat "$FAKE/calls" 2>/dev/null; }
reset_calls() { rm -f "$FAKE/calls"; }

ok() { echo "ok    $1"; }
fail() { echo "FALLA $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/      /'; FAILED=1; }
# expect <descripción> <condición de shell>
expect() { if eval "$2"; then ok "$1"; else fail "$1" "$(calls)"; fi; }

# --- Sin configurar y con el modo remoto apagado, los hooks no hacen nada --------------
for h in context send permission; do
  out=$(hook "$h" '{"last_assistant_message":"hola","tool_name":"Bash","tool_input":{"command":"ls"}}' 2>&1); code=$?
  expect "hook $h apagado: sale con 0 sin salida ni llamadas" '[ $code -eq 0 ] && [ -z "$out" ] && [ -z "$(calls)" ]'
done
out=$(hook listen 2>&1); code=$?
expect "hook listen apagado: sale con 0 enseguida" '[ $code -eq 0 ] && [ -z "$out" ]'

# --- setup ---------------------------------------------------------------------------
echo '{"ok":false,"description":"Unauthorized"}' >"$FAKE/resp/getMe"
out=$(run setup 123:malo 2>&1); code=$?
expect "setup con un token inválido falla y no guarda nada" '[ $code -eq 1 ] && [ ! -f "$WORK/home/config.json" ]'

echo '{"ok":true,"result":{"username":"oficina_bot"}}' >"$FAKE/resp/getMe"
echo '{"ok":true,"result":[{"update_id":10,"message":{"chat":{"id":555,"type":"private"},"text":"hola"}}]}' >"$FAKE/resp/getUpdates"
reset_calls
out=$(run setup 123:bueno 2>&1); code=$?
expect "setup sin chat id lo toma del primer mensaje" '[ $code -eq 0 ] && [ "$(jq -r .chat "$WORK/home/config.json")" = 555 ]'
expect "setup guarda el nombre del bot" '[ "$(jq -r .bot "$WORK/home/config.json")" = oficina_bot ]'
expect "setup confirma en el chat" 'calls | grep -q "^sendMessage .*\"chat_id\":\"555\".*conectado"'
perms=$(ls -l "$WORK/home/config.json" | cut -c1-10)
expect "el archivo del bot es solo del usuario" '[ "$perms" = "-rw-------" ]'

out=$(run setup 123:bueno 999 2>&1); code=$?
expect "setup con chat id lo usa sin esperar mensajes" '[ $code -eq 0 ] && [ "$(jq -r .chat "$WORK/home/config.json")" = 999 ]'
out=$(run setup 123:bueno abc 2>&1); code=$?
expect "setup rechaza un chat id que no es número" '[ $code -eq 1 ]'

# Con el bot configurado pero el modo remoto apagado, los hooks siguen sin hacer nada.
reset_calls
out=$(hook send '{"last_assistant_message":"hola"}' 2>&1)
expect "con el modo remoto apagado no manda nada" '[ -z "$(calls)" ]'

# --- on ------------------------------------------------------------------------------
reset_calls
out=$(run on 2>&1); code=$?
expect "on enciende el modo remoto del proyecto" '[ $code -eq 0 ] && [ -f "$STATE/on" ]'
expect "on avisa en el chat con el proyecto y la rama" 'calls | grep -q "^sendMessage .*encendido: proj · dev"'

# --- hook context ----------------------------------------------------------------------
out=$(hook context)
expect "hook context le explica a Claude el puente" 'printf "%s" "$out" | jq -e ".hookSpecificOutput.additionalContext | contains(\"[Telegram · CEO]\")" >/dev/null'
expect "hook context le pide emojis al PM" 'printf "%s" "$out" | jq -e ".hookSpecificOutput.additionalContext | contains(\"emojis\")" >/dev/null'

# --- hook send -------------------------------------------------------------------------
reset_calls
hook send '{"last_assistant_message":"Terminé PROJ-123. Sugerencias: sumar tests."}' >/dev/null
expect "hook send manda el último mensaje del PM con encabezado" 'calls | grep -q "^sendMessage .*PM · proj · dev.*Terminé PROJ-123"'
reset_calls
long=$(awk 'BEGIN { for (i = 0; i < 300; i++) printf "linea %03d: el PM explica el proceso y sus sugerencias.\n", i }')
hook send "$(jq -cn --arg m "$long" '{last_assistant_message: $m}')" >/dev/null
n=$(calls | grep -c '^sendMessage')
maxlen=$(calls | sed 's/^sendMessage //' | jq -r '.text | length' | sort -n | tail -1)
expect "un mensaje largo se parte en varios de menos de 4096 caracteres ($n trozos)" '[ "$n" -ge 3 ] && [ "$maxlen" -le 4096 ]'
expect "los trozos se cortan entre líneas" '[ -z "$(calls | sed "s/^sendMessage //" | jq -r ".text" | grep -v "^linea [0-9][0-9][0-9]: el PM explica el proceso y sus sugerencias.$" | grep -v "^🧑" | grep -v "^$")" ]'
reset_calls
hook send '{"last_assistant_message":""}' >/dev/null
expect "hook send sin texto no manda nada" '[ -z "$(calls)" ]'

# --- Formato de Telegram: la consola no se toca, el chat no muestra los símbolos ----------
reset_calls
hook send "$(jq -cn --arg m $'## Listo\nCorrí `npm test`: **todo en verde**. Usá a < b & c.\n\n```bash\nnpm run build\n```\nFin.' '{last_assistant_message: $m}')" >/dev/null
body=$(calls | grep '^sendMessage ' | sed 's/^sendMessage //' | tail -1)
expect "el código en línea sale como <code>" 'printf "%s" "$body" | jq -e ".text | contains(\"<code>npm test</code>\")" >/dev/null'
expect "la negrita y los títulos salen como <b>" 'printf "%s" "$body" | jq -e ".text | contains(\"<b>todo en verde</b>\") and contains(\"<b>Listo</b>\")" >/dev/null'
expect "un bloque de código sale como <pre> sin las comillas" 'printf "%s" "$body" | jq -e ".text | contains(\"<pre>npm run build</pre>\") and (contains(\"\\u0060\\u0060\\u0060\") | not)" >/dev/null'
expect "el texto se escapa: un < no se toma por una etiqueta" 'printf "%s" "$body" | jq -e ".text | contains(\"a &lt; b &amp; c\")" >/dev/null'
expect "el mensaje pide parse_mode HTML" '[ "$(printf "%s" "$body" | jq -r .parse_mode)" = HTML ]'
reset_calls
hook send "$(jq -cn --arg m $'Mirá:\n```\nsin cerrar' '{last_assistant_message: $m}')" >/dev/null
body=$(calls | grep '^sendMessage ' | sed 's/^sendMessage //' | tail -1)
expect "un bloque sin cerrar no deja las comillas ni etiquetas rotas" '! printf "%s" "$body" | jq -r .text | grep -q "\`\`\`" && ! printf "%s" "$body" | jq -r .text | grep -q "<pre>"'
touch "$FAKE/reject_html"
reset_calls
hook send "$(jq -cn --arg m 'Corrí `npm test`: **ok**' '{last_assistant_message: $m}')" >/dev/null
expect "si Telegram rechaza el formato, reintenta sin formato y sin símbolos" '[ "$(calls | grep -c "^sendMessage ")" -eq 2 ] && calls | grep "^sendMessage " | tail -1 | grep -q "Corrí npm test: ok" && ! calls | grep "^sendMessage " | tail -1 | grep -q parse_mode'
rm -f "$FAKE/reject_html"
reset_calls

# --- hook listen -------------------------------------------------------------------------
jq -cn '{at: 1, text: "arrancá con PROJ-123"}' >>"$STATE/inbox.jsonl"
jq -cn '{at: 2, text: "y avisame al terminar"}' >>"$STATE/inbox.jsonl"
err=$(hook listen 2>&1 >/dev/null); code=$?
expect "hook listen despierta a la sesión (código 2) con un aviso" '[ $code -eq 2 ] && printf "%s" "$err" | grep -q "^\[Telegram · CEO\] El CEO te escribió por Telegram (2 mensaje(s) sin leer)"'
expect "el aviso no trae el texto del CEO" '! printf "%s" "$err" | grep -q "PROJ-123"'
expect "el aviso dice cómo leerlo" 'printf "%s" "$err" | grep -qF "office-telegram.sh\" inbox"'
mkdir -p "$PROJ/.claude" && cp "$SCRIPT" "$PROJ/.claude/office-telegram.sh"
jq -cn '{at: 2, text: "una más"}' >>"$STATE/inbox.jsonl"
err=$(hook listen 2>&1 >/dev/null)
expect "con la copia del proyecto al día, el aviso usa su ruta fija" 'printf "%s" "$err" | grep -qF "Leelos con: bash .claude/office-telegram.sh inbox"'
sed -i.bak 's/^# office-telegram-version: .*/# office-telegram-version: 8/' "$PROJ/.claude/office-telegram.sh"
jq -cn '{at: 2, text: "y otra"}' >>"$STATE/inbox.jsonl"
err=$(hook listen 2>&1 >/dev/null)
expect "con una copia vieja (sin inbox), usa el script del plugin" 'printf "%s" "$err" | grep -qF "office-telegram.sh\" inbox"'
rm -rf "$PROJ/.claude/office-telegram.sh" "$PROJ/.claude/office-telegram.sh.bak"
expect "hook listen anota lo que avisó" '[ "$(cat "$STATE/notified")" = 4 ]'
expect "avisar no marca los mensajes como leídos" '[ ! -f "$STATE/seen" ]'
if command -v timeout >/dev/null 2>&1; then
  timeout 3 bash -c "printf '{}' | bash '$SCRIPT' hook listen" 2>/dev/null; code=$?
  expect "sin mensajes nuevos, hook listen se queda esperando" '[ $code -eq 124 ]'
fi
# Un escuchador nuevo reemplaza al anterior sin matarlo: el anterior sale solo, con 0 (si lo
# cortara una señal, Claude Code lo mostraría como "hook failed" con código 143 o 144).
hook listen '{"hook_event_name":"Stop"}' >/dev/null 2>&1 &
first=$!
sleep 1
hook listen '{"hook_event_name":"UserPromptSubmit"}' >/dev/null 2>&1 &
second=$!
for _ in 1 2 3 4 5 6; do kill -0 "$first" 2>/dev/null || break; sleep 1; done
wait "$first"; code=$?
expect "el escuchador anterior sale solo y con 0 cuando arranca uno nuevo" '[ $code -eq 0 ]'
expect "el nuevo sigue escuchando" 'kill -0 "$second" 2>/dev/null'
kill -TERM "$(cat "$STATE/listen.pid")" 2>/dev/null; wait "$second"; code=$?
expect "si lo cortan con una señal, sale con 0" '[ $code -eq 0 ]'

# --- inbox: el PM lee los mensajes ---------------------------------------------------------
printf '%s\n%s\n' 1 "¿Sigo?" >"$STATE/awaiting"
out=$(run inbox); code=$?
expect "inbox muestra los mensajes sin leer" '[ $code -eq 0 ] && printf "%s" "$out" | grep -q "arrancá con PROJ-123" && printf "%s" "$out" | grep -q "y avisame al terminar"'
expect "inbox dice de dónde vienen" 'printf "%s" "$out" | grep -q "solo acepta su chat"'
expect "inbox les pone la hora" 'printf "%s" "$out" | grep -qE "^\[[0-9]{2}:[0-9]{2}\] arrancá"'
expect "inbox los marca leídos" '[ "$(cat "$STATE/seen")" = 4 ] && [ "$(cat "$STATE/notified")" = 4 ]'
expect "inbox borra el recordatorio pendiente" '[ ! -f "$STATE/awaiting" ]'
out=$(run inbox)
expect "inbox sin mensajes nuevos lo dice" 'printf "%s" "$out" | grep -q "No hay mensajes nuevos"'
jq -cn '{at: 3, text: "otra cosa"}' >>"$STATE/inbox.jsonl"
out=$(run inbox)
expect "inbox muestra solo lo nuevo" 'printf "%s" "$out" | grep -q "otra cosa" && ! printf "%s" "$out" | grep -q "PROJ-123"'
# Un proyecto que venía de la versión anterior (solo "seen") no vuelve a avisar lo ya entregado.
rm -f "$STATE/notified"
if command -v timeout >/dev/null 2>&1; then
  (cd "$PROJ" && timeout 3 bash -c "printf '{}' | bash '$SCRIPT' hook listen") 2>/dev/null; code=$?
  expect "sin notified, toma seen como lo ya avisado" '[ $code -eq 124 ]'
fi

# --- hook permission ---------------------------------------------------------------------
PERM='{"tool_name":"Bash","agent_type":"backend.developer","tool_input":{"command":"npm run migrate"}}'
answer() { # answer <allow|deny>: responde el primer permiso pendiente, como el lector del bot
  local f i=0
  while [ $i -lt 50 ]; do
    f=$(ls "$STATE/perm" 2>/dev/null | grep -v '\.answer$' | head -1)
    [ -n "$f" ] && { printf '%s\n' "$1" >"$STATE/perm/$f.answer"; return; }
    sleep 0.1; i=$((i + 1))
  done
}
reset_calls
answer allow &
out=$(hook permission "$PERM"); wait
expect "permiso aprobado por Telegram: allow" '[ "$(printf "%s" "$out" | jq -r .hookSpecificOutput.decision.behavior)" = allow ]'
expect "el pedido muestra quién pide, la herramienta y el comando, con botones" 'calls | grep -q "^sendMessage .*backend.developer pide permiso · Bash.*npm run migrate.*inline_keyboard"'
expect "el pedido de permiso va sin formato: el comando se ve exacto" '! calls | grep "^sendMessage .*pide permiso" | grep -q parse_mode'
expect "después de responder, el mensaje queda marcado como permitido" 'calls | grep -q "^editMessageText .*Permitido"'
expect "no quedan permisos pendientes" '[ -z "$(ls "$STATE/perm")" ]'
answer deny &
out=$(hook permission "$PERM"); wait
expect "permiso rechazado por Telegram: deny con explicación" '[ "$(printf "%s" "$out" | jq -r .hookSpecificOutput.decision.behavior)" = deny ] && printf "%s" "$out" | jq -e ".hookSpecificOutput.decision.message | contains(\"Telegram\")" >/dev/null'
reset_calls
out=$(OFFICE_TELEGRAM_PERM_WAIT=1 hook permission "$PERM"); code=$?
expect "sin respuesta a tiempo, el pedido pasa a la terminal (sin decisión)" '[ $code -eq 0 ] && [ -z "$out" ]'
expect "y el mensaje avisa que pasó a la terminal" 'calls | grep -q "^editMessageText .*pasó a la terminal"'

# --- Lector del bot ------------------------------------------------------------------------
: >"$STATE/perm/abcd1234"
cat >"$FAKE/resp/getUpdates" <<'EOF'
{"ok":true,"result":[
 {"update_id":20,"message":{"chat":{"id":999,"type":"private"},"text":"corré los tests"}},
 {"update_id":21,"message":{"chat":{"id":4242,"type":"private"},"text":"soy un extraño"}},
 {"update_id":22,"message":{"chat":{"id":999,"type":"private"},"text":"/estado"}},
 {"update_id":23,"callback_query":{"id":"q1","data":"p:abcd1234:allow","message":{"message_id":5,"chat":{"id":999}}}},
 {"update_id":24,"callback_query":{"id":"q2","data":"p:ffff0000:allow","message":{"message_id":6,"chat":{"id":999}}}},
 {"update_id":25,"callback_query":{"id":"q3","data":"p:abcd1234:allow","message":{"message_id":5,"chat":{"id":4242}}}}
]}
EOF
reset_calls
before=$(wc -l <"$STATE/inbox.jsonl")
now_ts=$(date +%s); echo "$now_ts" >"$STATE/alive"
OFFICE_TELEGRAM_POLL_ONCE=1 run _poll
after=$(wc -l <"$STATE/inbox.jsonl")
expect "el lector pasa a la oficina los textos de tu chat" '[ $((after - before)) -eq 1 ] && tail -1 "$STATE/inbox.jsonl" | grep -q "corré los tests"'
expect "el lector ignora otros chats" '! grep -q "extraño" "$STATE/inbox.jsonl"'
expect "/estado se responde sin despertar a la oficina" 'calls | grep -q "^sendMessage .*proj · dev.*La oficina está"'
expect "un botón responde el permiso pendiente" '[ "$(cat "$STATE/perm/abcd1234.answer")" = allow ]'
expect "un botón de un pedido que ya no está pendiente no aprueba nada" '[ ! -f "$STATE/perm/ffff0000.answer" ] && calls | grep -q "^answerCallbackQuery .*ya no está pendiente"'
expect "el lector guarda por dónde va" '[ "$(cat "$WORK/home/offset")" = 26 ]'
expect "el lector se suelta al terminar" '[ ! -f "$WORK/home/poll.json" ]'

# --- /uso y recordatorio de una pregunta pendiente -----------------------------------------
mkdir -p "$PROJ/.office/observer" "$PROJ/.claude"
cat >"$PROJ/.office/observer/events.js" <<'EVT'
OFFICE_EVENT({"type":"session","t":100});
OFFICE_EVENT({"type":"stop","t":110,"agent":"a1","agent_type":"dept-backend:developer","usage":{"i":200000,"o":50000,"cw":150000,"cr":9}});
OFFICE_EVENT({"type":"external","t":115,"provider":"codex","tokens":40000});
OFFICE_EVENT({"type":"turn_end","t":120,"usage":{"i":50000,"o":10000,"cw":10000}});
EVT
echo '{"budget":1000000}' >"$PROJ/.claude/office-agents.json"
echo '{"ok":true,"result":[{"update_id":30,"message":{"chat":{"id":999,"type":"private"},"text":"/uso"}}]}' >"$FAKE/resp/getUpdates"
reset_calls
OFFICE_TELEGRAM_POLL_ONCE=1 run _poll
expect "/uso muestra el total, el tope y el desglose" 'calls | grep -q "^sendMessage .*Total: 510k de 1M (51%).*PM: 70k.*developer: 400k.*codex (puente): 40k"'
rm -f "$PROJ/.claude/office-agents.json" "$PROJ/.office/observer/events.js"
echo '{"ok":true,"result":[{"update_id":31,"message":{"chat":{"id":999,"type":"private"},"text":"/uso"}}]}' >"$FAKE/resp/getUpdates"
reset_calls
OFFICE_TELEGRAM_POLL_ONCE=1 run _poll
expect "/uso sin registro avisa que no hay datos" 'calls | grep -q "^sendMessage .*no hay datos de tokens"'

hook send '{"last_assistant_message":"Terminé el login.\n\n❓ ¿Lo mergeo a dev o abro el PR?"}' >/dev/null
expect "una respuesta del PM con pregunta queda esperando al CEO" '[ -f "$STATE/awaiting" ] && grep -q "Lo mergeo a dev" "$STATE/awaiting"'
reset_calls
OFFICE_TELEGRAM_REMIND=1800 OFFICE_TELEGRAM_POLL_ONCE=1 run _poll
expect "antes de tiempo no manda recordatorio" '! calls | grep -q "te espera"'
printf '%s\n%s\n' "$(( $(date +%s) - 4000 ))" "¿Lo mergeo a dev o abro el PR?" >"$STATE/awaiting"
reset_calls
OFFICE_TELEGRAM_REMIND=1800 OFFICE_TELEGRAM_POLL_ONCE=1 run _poll
expect "pasado el tiempo, un recordatorio con la pregunta" 'calls | grep -q "^sendMessage .*te espera desde hace 30 min.*Lo mergeo a dev"'
expect "el recordatorio se manda una sola vez" '[ ! -f "$STATE/awaiting" ]'
hook send '{"last_assistant_message":"Listo, todo en verde."}' >/dev/null
expect "una respuesta sin pregunta no deja recordatorio" '[ ! -f "$STATE/awaiting" ]'
hook send '{"last_assistant_message":"¿Seguimos?"}' >/dev/null
hook listen '{"hook_event_name":"UserPromptSubmit"}' >/dev/null 2>&1 &
sleep 1; kill $! 2>/dev/null; wait $! 2>/dev/null
expect "si respondés desde la terminal, se borra la pregunta pendiente" '[ ! -f "$STATE/awaiting" ]'
reset_calls

# Un poll.json escrito en Windows con la ruta convertida (C:/dev/x) es del mismo proyecto que /c/dev/x.
sleep 30 &
spid=$!
printf '{"pid": %s, "project": "C:/dev/x"}\n' "$spid" >"$WORK/home/poll.json"
out=$(cd "$PROJ" && CLAUDE_PROJECT_DIR=/c/dev/x bash "$SCRIPT" status 2>&1)
expect "status muestra la ruta de un poll.json viejo normalizada" 'printf "%s" "$out" | grep -q "activo para /c/dev/x$"'
out=$(cd "$PROJ" && CLAUDE_PROJECT_DIR=/c/dev/x bash "$SCRIPT" off 2>&1)
expect "off reconoce como suyo un poll.json con C:/dev/x" '[ ! -f "$WORK/home/poll.json" ] && ! kill -0 "$spid" 2>/dev/null'
kill "$spid" 2>/dev/null; wait "$spid" 2>/dev/null
reset_calls

# --- photo -------------------------------------------------------------------------------
mkdir -p "$PROJ/.office/screenshots"
printf 'png' >"$PROJ/.office/screenshots/home.png"
printf 'txt' >"$PROJ/notas.txt"
printf 'png' >"$WORK/afuera.png"
printf 'mp4' >"$WORK/afuera.mp4"
reset_calls
out=$(run photo .office/screenshots/home.png "Pantalla de inicio" 2>&1); code=$?
expect "photo manda la captura como foto con el proyecto y el texto" '[ $code -eq 0 ] && calls | grep -q "^sendPhoto .*photo=@.*home.png" && calls | grep -q "caption=📸 proj · dev"'
expect "photo manda el texto como campo de texto por stdin, no por argumento" 'calls | grep -q -- "-F caption=<-" && ! calls | grep -q -- "--form-string caption="'
reset_calls
out=$(run photo .office/screenshots/home.png "Reintentando: ñandú 📸" 2>&1); code=$?
expect "photo conserva la ñ y el emoji del texto" '[ $code -eq 0 ] && calls | grep -q "Reintentando: ñandú 📸"'
reset_calls
out=$(run photo "$WORK/afuera.png" 2>&1); code=$?
expect "photo rechaza imágenes de fuera del proyecto" '[ $code -eq 1 ] && [ -z "$(calls)" ]'
out=$(run photo notas.txt 2>&1); code=$?
expect "photo rechaza archivos que no son imágenes" '[ $code -eq 1 ] && [ -z "$(calls)" ]'
out=$(run photo .office/screenshots/../../notas.png 2>&1); code=$?
expect "photo con una imagen que no existe falla sin mandar nada" '[ $code -eq 1 ] && [ -z "$(calls)" ]'
echo '{"ok":false,"description":"PHOTO_INVALID_DIMENSIONS"}' >"$FAKE/resp/sendPhoto"
reset_calls
out=$(run photo .office/screenshots/home.png 2>&1)
expect "si Telegram no la acepta como foto, la manda como archivo" 'calls | grep -q "^sendDocument .*document=@.*home.png"'
rm -f "$FAKE/resp/sendPhoto"

printf 'mp4' >"$PROJ/.office/screenshots/flujo.mp4"
reset_calls
out=$(run video .office/screenshots/flujo.mp4 "Flujo de login" 2>&1); code=$?
expect "video manda el archivo con sendVideo y el texto" '[ $code -eq 0 ] && calls | grep -q "^sendVideo .*video=@.*flujo.mp4" && calls | grep -q "caption=🎬 proj · dev"'
out=$(run video .office/screenshots/home.png 2>&1); code=$?
expect "video rechaza formatos que no son de video" '[ $code -eq 1 ]'
out=$(run photo .office/screenshots/flujo.mp4 2>&1); code=$?
expect "photo rechaza un video" '[ $code -eq 1 ]'
out=$(run video "$WORK/afuera.mp4" 2>&1); code=$?
expect "video rechaza archivos de fuera del proyecto" '[ $code -eq 1 ]'
dd if=/dev/zero of="$PROJ/.office/screenshots/enorme.mp4" bs=1048576 count=51 2>/dev/null
reset_calls
out=$(run video .office/screenshots/enorme.mp4 2>&1); code=$?
expect "video de más de 50 MB se rechaza con explicación" '[ $code -eq 1 ] && printf "%s" "$out" | grep -q "50 MB" && [ -z "$(calls)" ]'
rm -f "$PROJ/.office/screenshots/enorme.mp4"
echo '{"ok":false,"description":"unsupported"}' >"$FAKE/resp/sendVideo"
reset_calls
out=$(run video .office/screenshots/flujo.mp4 2>&1)
expect "si Telegram no lo acepta como video, lo manda como archivo" 'calls | grep -q "^sendDocument .*document=@.*flujo.mp4"'
rm -f "$FAKE/resp/sendVideo"

# --- status, test y off ----------------------------------------------------------------------
out=$(run status 2>&1)
expect "status muestra el bot, el chat y el modo remoto" 'printf "%s" "$out" | grep -q "@oficina_bot · chat 999" && printf "%s" "$out" | grep -q "encendido"'
reset_calls
out=$(run test 2>&1); code=$?
expect "test manda un mensaje de prueba" '[ $code -eq 0 ] && calls | grep -q "^sendMessage .*Prueba de dev-office"'
reset_calls
out=$(run off 2>&1); code=$?
expect "off apaga el modo remoto y avisa" '[ $code -eq 0 ] && [ ! -f "$STATE/on" ] && calls | grep -q "^sendMessage .*apagado"'
reset_calls
reset_calls
out=$(run photo .office/screenshots/home.png 2>&1); code=$?
expect "con el modo remoto apagado, photo no manda nada" '[ $code -eq 0 ] && [ -z "$(calls)" ]'
out=$(hook send '{"last_assistant_message":"hola"}'; hook context)
expect "apagado, los hooks vuelven a no hacer nada" '[ -z "$out" ] && [ -z "$(calls)" ]'
out=$(run forget 2>&1)
expect "forget borra el bot guardado" '[ ! -f "$WORK/home/config.json" ]'

# --- Archivos --------------------------------------------------------------------------------
v_sh=$(grep -m1 '^# office-telegram-version:' "$SCRIPT" | awk '{print $3}')
v_cmd=$(grep -m1 'office-telegram-version:' "$CMD" | tr -d '\r' | awk '{print $3}')
expect "el .sh y el .cmd tienen la misma versión ($v_sh)" '[ -n "$v_sh" ] && [ "$v_sh" = "$v_cmd" ]'
expect "el .cmd tiene finales de línea CRLF" '[ "$(grep -c $'"'"'\r$'"'"' "$CMD")" -eq "$(wc -l <"$CMD" | tr -d " ")" ]'
expect "los hooks del plugin usan el script de la skill" 'grep -q "skills/telegram/office-telegram.sh\\\\\" hook permission" "$ROOT/plugins/office/hooks/hooks.json"'

if [ "$FAILED" -eq 0 ]; then
  echo "Todas las pruebas pasan."
else
  echo "Hay pruebas que fallan."
  exit 1
fi
