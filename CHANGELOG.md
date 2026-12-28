# Registro de cambios

Todos los cambios importantes de dev-office se documentan en este archivo.

El formato se basa en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa [versionado semántico](https://semver.org/lang/es/):

- **Mayor** (1.0.0 → 2.0.0): cambios que obligan a modificar la configuración de los proyectos que ya usan la oficina.
- **Menor** (0.1.0 → 0.2.0): departamentos o funciones nuevas.
- **Parche** (0.1.0 → 0.1.1): correcciones de instrucciones o hooks.

## [0.76.0] - 2026-12-28

### Agregado

- **Aviso de versión nueva** (`office` 0.70.0). Al abrir `claude`, si hay una versión nueva de la oficina o de algún departamento instalado en el proyecto, te lo avisa con las versiones (`office 0.69.1 → 0.70.0`) y cómo actualizar (`/office:update`).
  - **No demora la apertura:** revisa el repositorio del marketplace como mucho una vez por día, en segundo plano (`OFFICE_UPDATE_CHECK_HOURS` lo cambia).
  - **No gasta tokens:** el aviso es para el CEO, no entra en el contexto del PM.
  - **Sin internet, no dice nada.** `OFFICE_UPDATE_CHECK=off` lo apaga.

## [0.75.1] - 2026-12-28

### Arreglado

- **"UserPromptSubmit hook failed" y "Stop hook failed" (código 144) con Telegram** (`office` 0.69.1, `office-telegram.sh` v10). Cada vez que mandabas un mensaje o el PM terminaba de responder, el escuchador nuevo de Telegram mataba al anterior con `kill`. Claude Code mostraba esa salida por señal como un hook que falló.
  - **El escuchador anterior ya no se mata:** ve que lo reemplazaron y sale solo, con 0, en menos de un segundo. Lo mismo al apagar el modo remoto.
  - **Si igual le llega una señal** (por ejemplo, porque Claude Code cierra la sesión), sale con 0.

## [0.75.0] - 2026-12-06

### Agregado

- **Referentes antes de diseñar** (`office` 0.69.0, `dept-research` 0.3.0). Antes de cualquier diseño nuevo (una funcionalidad, un flujo, una pantalla, una API, un cambio de arquitectura o de infraestructura), el PM encarga una investigación de referentes. Va en paralelo con la búsqueda de librerías, y su informe llega al arquitecto y al designer.
  - **La investigación** (sección nueva "Referentes de la industria" de `solid-research`):
    - elige de tres a cinco referentes: los líderes del rubro, los mejores en la plataforma y, opcional, uno de otra industria;
    - los busca según la plataforma: web, móvil, backend y APIs, base de datos, infraestructura o dependencias;
    - saca de cada uno el patrón, el porqué, lo que repiten varios (el estándar de hecho) y lo que cada uno hace distinto;
    - cierra con la tabla **"A nuestra manera"**: qué se toma, se adapta o se descarta, con el motivo atado a esta app (usuarios, plataforma, stack, escala, presupuesto, lo que ya hace el proyecto, requisitos legales).
    - Se aprenden patrones, no se copian marcas, textos, imágenes ni diseños protegidos.
  - **El PM no la encarga** para bugs, refactors, cambios chicos ni cuando el diseño extiende un patrón que el proyecto ya tiene. Si el departamento de investigación no está instalado, propone instalarlo.
- **Arquitectos y designer** (`dept-backend` 0.8.1, `dept-devops` 0.7.2, `dept-frontend` 0.11.1):
  - parten de la investigación de referentes;
  - el documento de diseño tiene una sección "Referentes" con lo que se toma, adapta o descarta y por qué;
  - si un diseño nuevo llega sin la investigación, la piden en su reporte en vez de hacerla de memoria.

## [0.74.0] - 2026-11-30

Reglas adaptadas de [ub-mode](https://github.com/unclebob/ub-mode) (MIT), de Robert C. Martin. Lo que choca con la oficina (commitear y empujar a la rama principal, limpiar worktrees) queda afuera, igual que sus herramientas de métricas por ahora: no soportan Dart y son muy nuevas.

### Cambiado

- **Developers de backend, frontend y scraping, "Tipos y bordes":**
  - que un estado imposible no se pueda escribir;
  - validar los datos de afuera una vez, en la entrada, y adentro confiar;
  - la lógica de negocio en funciones puras;
  - no silenciar al compilador ni al linter (`as any`, `@ts-ignore`, `!`, `eslint-disable`, `dynamic` o `// ignore:` en Dart, `# type: ignore`) sin el motivo escrito al lado.
- **Developer de base de datos:** que lo imposible no se pueda guardar, con restricciones del esquema y tipos precisos.
- **"Cuando es un bug", en todos los developers:** después de dos intentos fallidos, escriben en una frase la suposición que compartían y la comprueban antes de devolver.
- **Testers, "La prueba de la nada":** si el test seguiría pasando aunque todas las funciones devolvieran nada, se rehace o se borra.
- **Arquitectos:** ante un requisito nuevo, rediseñar en vez de agregar un parche, y entregarlo en partes.
- **QA:** marca cuando el cambio silencia al compilador o al linter: Importante sin motivo escrito, y Bloqueante si las reglas del proyecto lo prohíben (`office` 0.68.1).

## [0.73.0] - 2026-11-30

Prácticas adaptadas de las [skills de Matt Pocock](https://github.com/mattpocock/skills) (MIT), a la manera de la oficina.

### Agregado

- **`/office:split-tickets`:** parte una épica, un plan o lo hablado en rebanadas verticales, tickets que hacen andar algo completo y se pueden probar solos. Cada uno dice qué otros lo bloquean, y los cambios masivos van en tres pasos (agregar, pasar, sacar). Se ajustan con el CEO y, con su sí, se crean en Jira:
  - preguntando a quién se asigna cada uno;
  - como hijos de la épica, con criterios de aceptación y los enlaces "bloquea";
  - sin Jira, como archivos en `docs/tickets/`.

  Los tickets sin bloqueos entre sí pueden ir a la vez.
- **`/office:glossary`:** el glosario del proyecto en `docs/glossary.md`, con los términos del negocio, su significado y las palabras que no se usan (_Evitar:_), sin nada de implementación.
  - Lo mantienen el PM, cuando aclara un término en su ronda de preguntas, y los arquitectos, cuando su diseño nombra un concepto nuevo.
  - Todos los agentes nombran el código, los tests y los encargos con esos términos.
- **`/office:retro`:** retrospectiva de una tarea o sesión. Con los reportes, los rechazos, el consumo y los comandos lentos, propone hasta siete mejoras al entorno del proyecto, de la más grave a la menos:
  - chequeos automáticos (lo mecánico se ataja con una herramienta, no con una instrucción);
  - reglas para QA;
  - atajos para encontrar archivos;
  - comandos;
  - información que faltó;
  - instrucciones que sobran.

  El PM la ofrece cuando una tarea costó más de lo esperado.

### Cambiado

- **QA compara el cambio con el ticket** (`office` 0.68.0). Busca lo que falta, lo que sobra y lo que está mal hecho, citando la línea del ticket, en una sección aparte ("Contra el ticket") para que un ataque que resistió no tape un pedido sin cumplir. El PM le pasa el ticket y lo acordado en el encargo. También suma los olores de código de Fowler (nombre que no dice, envidia, datos que viajan juntos, cambio en escopeta...), siempre como Mejora y solo como sugerencia: las reglas del proyecto mandan.
- **El PM pregunta en rondas:** cada pregunta está escrita para que "sí" acepte su recomendación, y las que dependen de otra respuesta van en una segunda ronda. Los términos confusos se preguntan y van al glosario.
- **El PR lleva evidencia** (antes y después: el test que fallaba, una salida, capturas) **y el riesgo del merge:** si se deshace fácil o no, y el alcance si sale mal.
- **Testers (backend, base de datos, devops, frontend y scraping), "Tests que no mienten":**
  - se prueba por la interfaz pública;
  - el resultado esperado sale de otro lado, nunca calculado igual que el código;
  - mocks solo en los bordes;
  - nombres que dicen qué se puede hacer.
- **Arquitectos (backend, devops y frontend), "Módulos profundos":**
  - la prueba de borrarlo;
  - una sola implementación no justifica una interfaz;
  - la interfaz es por donde se prueba;
  - los nombres del negocio salen del glosario.
- **Developers:** nombran con los términos del glosario y avisan si falta uno.
- **Documentos locales:** `docs/glossary.md` y `docs/tickets/` entran en `--docs local` y en el instalador.

## [0.72.0] - 2026-11-26

### Arreglado

- **Agentes que terminan su trabajo y quedan colgados** (`office` 0.67.0; developers y testers de `dept-backend` 0.6.3, `dept-database` 0.5.3, `dept-devops` 0.6.3, `dept-frontend` 0.9.3 y `dept-scraper` 0.6.1).
  - **Codex y Gemini que no se cierran:** el puente detecta que el proveedor ya entregó su resultado (el reporte de Codex en `-o`, el evento `result` de Gemini). Si el proceso sigue vivo 20 segundos después (`OFFICE_EXTERNAL_EXIT_GRACE`), lo cierra con todo lo que lanzó (en Windows, con `taskkill /T`) y da el encargo por terminado, en vez de esperar al tope de 30 minutos.
  - **Comandos que no terminan solos:** un hook nuevo, `hang-guard.sh`, los frena antes de correrlos y le dice al agente cómo hacerlo. Frena:
    - los servidores de desarrollo y los procesos que se quedan corriendo, salvo con `run_in_background: true` o con la salida redirigida;
    - algo mandado a segundo plano con `&` sin redirigir su salida;
    - los tests y compiladores en modo watch (`--watch`, `ng test`, `react-scripts test`);
    - `tail -f` y el reporte de Playwright que se queda sirviendo;
    - lo interactivo: `git commit` sin mensaje, `git rebase -i`, `git add -p`, `npm init` sin `-y` y los editores.

    Usa las expresiones regulares de bash, sin procesos aparte, para no sumar demora en Windows. `OFFICE_HANG_GUARD=off` lo apaga.
  - **Los developers, testers y QA** cierran antes de entregar su reporte lo que hayan levantado en segundo plano.

## [0.71.0] - 2026-11-24

### Agregado

- **Descubrir la API interna de un sitio** (`dept-scraper` 0.6.0, skill `discover-api`). Un script de Node abre la página con Playwright (o lee un HAR grabado a mano en Chrome, para los sitios que bloquean al navegador automático) y devuelve un resumen corto de los pedidos JSON: método, ruta con `{id}`, parámetros, si pide autenticación, encabezados propios, GraphQL y la forma de la respuesta, con la lista principal y sus campos. Guarda cada respuesta para usarla de fixture. Nunca muestra ni guarda valores de cookies, tokens, claves ni encabezados de autenticación, y descarta la analítica y la publicidad. Inspirado en [reverse-api-engineer](https://github.com/kalil0321/reverse-api-engineer), que queda documentado como herramienta manual.
- **Modo anti-bloqueo, por proyecto** (`dept-scraper` 0.6.0, skill `anti-blocking`). Se activa en las reglas del proyecto (`Scraping: anti-bloqueo con huella` o `con huella y proxies`), solo para datos públicos:
  - **Diagnóstico** del bloqueo por sus señales (ritmo, Cloudflare, Akamai, DataDome, HUMAN, Imperva, AWS WAF, IP).
  - **Nivel 1, huella:** pedidos con la huella TLS y HTTP/2 de Chrome (`impit` en Node, `curl_cffi` en Python, `tls-client` o `httpcloak` en Go), encabezados coherentes y una sesión por sitio.
  - **Nivel 2, proxies:** desde variables de entorno, IP fija por sitio en cada corrida, rotación con sesión nueva solo ante un bloqueo y con tope, proxies del país del sitio y control de GB.
  - **Siempre:** el ritmo por sitio se mantiene, sin captchas ni cuentas, y lo que no se puede pasar (desafíos de JavaScript) vuelve al CEO.

### Cambiado

- **`responsible-scraping`:** la API interna y el JSON embebido entran en el orden de fuentes, antes del HTML. La sección de bloqueos deja de prohibir siempre: por defecto se avisa, y con el anti-bloqueo activo se sigue su skill.
- **El developer y el tester de scraping** usan las dos skills nuevas: el developer busca la API interna en cada sitio nuevo, y el tester prueba el anti-bloqueo y las APIs internas.

## [0.70.0] - 2026-11-23

### Agregado

- **Instalador interactivo: `dev-office.sh`** (en la raíz del repositorio), con `dev-office.ps1` para lanzarlo desde PowerShell en Windows. Se corre desde internet, en la carpeta del proyecto, y tiene un menú:
  - **Instalar:** revisa Claude Code, git, jq y gh (ofrece instalar lo que falta con winget, brew o apt), agrega o actualiza el marketplace y pregunta el alcance (local por defecto), los departamentos (sugiere según `package.json`, `pubspec.yaml`, `go.mod`, `Dockerfile`...), las ramas protegidas, si los documentos van a git y Jira (etiqueta de la cuenta y sitio). Instala, corre el setup y el diagnóstico. Si la oficina ya estaba, actualiza y suma departamentos.
  - **Desinstalar:** saca los plugins del proyecto (departamentos primero), la configuración de la oficina, sus archivos de trabajo, los scripts copiados y Jira. Pregunta por los documentos (quedan por defecto, y si eran locales siguen fuera de git), las reglas que anotó la oficina y los plugins con alcance user. Ofrece ignorar en `.git/info/exclude` lo que git empiece a ver. Si no queda la oficina en ningún proyecto, ofrece sacar el actualizador del Escritorio, Telegram y el marketplace.
  - **Reinstalar desde 0:** desinstala y vuelve a instalar con lo que había (alcance, departamentos, ramas, documentos); quedan los documentos y Jira.
  - **Diagnóstico:** `/office:doctor` desde la terminal.
  - Con opciones (`--scope`, `--departments`, `--docs`, `--protected`, `--jira`, `--jira-site`, `--yes`...) se saltea el menú y las preguntas.
- **`office-setup` con `--remove`** (`office` 0.66.0): saca de los dos settings lo que puso la oficina (permisos base, modo de permisos, variables y el PM por defecto), sus bloques de `.git/info/exclude` y sus líneas de `.gitignore`. Las reglas propias del proyecto quedan.

## [0.69.0] - 2026-11-23

### Agregado

- **`/office:doctor`, el diagnóstico de la oficina** (`office` 0.65.0), al estilo de `flutter doctor`. Revisa la instalación en el proyecto y, para cada cosa que falta, dice cómo arreglarla. No cambia nada ni gasta tokens.
  - **Herramientas:** Claude Code, git, jq (sin él no funcionan los hooks) y gh con sesión.
  - **Plugins:** `office` instalado y activo, los departamentos, plugins en dos alcances o de equipo con la oficina local, y versiones nuevas en el marketplace.
  - **Proyecto:** `CLAUDE.md` o `.claude/rules/`, `office-setup` aplicado (local, compartido o los dos), el PM por defecto, comandos de tests permitidos, la regla de tests relacionados, `.office/` y `.qa/` ignorados, archivos de la oficina que git sigue en el modo local y copias viejas de los scripts.
  - **Codex y Gemini,** si algún rol los usa: instalados, con sesión, en una versión que sirve, y los permisos de Gemini.
  - **Jira:** en qué alcance está `atlassian`, con qué cuenta (etiqueta o token, sin mostrarlo), si quedó uno de alcance user, con otro nombre o en dos alcances, y si las reglas dicen el sitio.
  - **Opcional:** Telegram, Figma, el observer y el mapa del proyecto.
  - **El PM** muestra el resultado, ofrece arreglar lo que puede hacer él y le da al CEO los comandos que se corren en su terminal. `office-setup` lo corre al final, y `update` lo recomienda después de actualizar.

## [0.68.0] - 2026-11-23

### Cambiado

- **La suite completa se corre en el PR de la épica, no en el de cada ticket** (`office` 0.64.0 y los testers: `dept-backend` 0.6.2, `dept-frontend` 0.9.2, `dept-database` 0.5.2, `dept-scraper` 0.5.2, `dept-devops` 0.6.2). En un proyecto grande, la suite completa antes de cada PR de ticket llevaba 26 minutos y ocupaba la computadora.
  - **`open-pr`:** si el PR va a una rama de épica, corre el lint, el typecheck y los tests relacionados con todo el cambio del PR (y la suite de cada paquete tocado, en un monorepo), y dice en la descripción que la suite completa va en el PR de la épica. Si va a la rama base o a producción, o es el PR de la épica completa, corre la suite completa una vez; si falla, busca qué ticket cambió esos archivos.
  - **Si el proyecto quiere la suite en cada PR,** lo dice en su `CLAUDE.md` o en `.claude/rules/`.
  - **El PM, los testers, la arquitectura y `save-tokens`** lo dicen igual.

### Arreglado

- **El tiempo de los comandos ya no cuenta la espera de tu aprobación** (`office` 0.64.0). Un `git commit` figuraba con 31 minutos: era lo que había esperado a que lo aprobaras.
  - **El observer** escucha `PermissionRequest` de Bash y marca el comando que la pidió (`waited`).
  - **`/office:usage`** pone esos comandos aparte, en "Esperando tu aprobación", y no los suma al tiempo por tipo ni a los más lentos.

## [0.67.0] - 2026-11-23

### Cambiado

- **Dos cuentas de Atlassian con el login del navegador** (`office` 0.63.0). Claude Code guarda una sesión por dirección del servidor, así que cada cuenta se conecta con la suya: `https://mcp.atlassian.com/v2/mcp?cuenta=<etiqueta>`, con el servidor llamado `atlassian` como siempre. Probado con una cuenta del trabajo y una personal: cada proyecto mantiene la suya.
  - **`office-setup`** pregunta la etiqueta de la cuenta del proyecto (es de la cuenta, no del proyecto: los proyectos con la misma cuenta comparten el login), da el comando y pide sacar antes un `atlassian` de alcance user o de `.mcp.json`.
  - **El token de API** (`jira-account.sh`) queda como alternativa para cuando el login por navegador no sirve.
  - **La guía de instalación** explica las etiquetas con dos proyectos personales y uno del trabajo, o dos cuentas de trabajo.
  - **Guía nueva, [Migrar la oficina](docs/migration.md):** cómo pasar un proyecto de compartido a local (plugins de `--scope project` a `--scope local`, `office-setup --move-to-local`, sacar de git los archivos de la oficina), cómo instalarla en un proyecto donde no se puede ver nada, y cómo separar cuentas de Atlassian con etiquetas o con token, con problemas comunes.

## [0.66.1] - 2026-11-23

### Arreglado

- **El mapa del proyecto ya no se vuelve un historial** (`office` 0.62.1 y los developers de todos los departamentos: `dept-backend` 0.6.1, `dept-frontend` 0.9.1, `dept-database` 0.5.1, `dept-scraper` 0.5.1, `dept-devops` 0.6.1, `dept-docs` 0.1.9). En un proyecto, cada ticket le había sumado un párrafo con sus archivos y el mapa llegó a 843 líneas, unos 36k tokens en cada lectura.
  - **La skill `project-map`** lo dice explícito: el mapa describe cómo está el proyecto hoy, nunca lleva entradas por ticket, PR o parte. Al cerrar una tarea se corrigen las líneas de las carpetas tocadas; si pasa de 150 líneas, el área más grande va a `docs/project-map/<área>.md`.
  - **Los developers** corrigen las líneas de su carpeta, sin agregar el ticket ni la lista de archivos de la tarea.
  - **El PM** lee al planear solo la tabla de áreas y la sección del área de la tarea, y revisa en el diff que el mapa no haya sumado una entrada por ticket.
  - **`save-tokens`** avisa cuando el mapa pasa de 150 líneas, con su tamaño en tokens, y si nombra tickets en muchas líneas dice que se volvió un historial.
- **`save-tokens` reconoce los tests relacionados escritos como regla** ("corré solo las pruebas de lo que tocaste", o dónde está el test de cada archivo, como en Flutter, Go o Python), no solo un comando con modo "related".
- **La sugerencia de dejarle la suite al CI** aclara que solo aplica si el CI corre en los PR que abre la oficina (los de cada ticket). Si no corre ahí, la verificación local sigue; lo mismo en `open-pr`.

## [0.66.0] - 2026-11-23

### Agregado

- **Una cuenta de Atlassian por proyecto** (`office` 0.62.0). Con el inicio de sesión de `/mcp`, Claude Code guarda una sola sesión de Atlassian para toda la computadora: con una cuenta del trabajo y otra personal, la última que conectabas pisaba a la otra en todos los proyectos.
  - **`office-setup/jira-account.sh`** (nuevo) conecta Jira a un proyecto con un token de API de la cuenta que corresponde: lo corre el CEO en su terminal, pide el email, el token (sin mostrarlo) y el sitio, comprueba el token contra Jira y registra el servidor `atlassian` solo para ese proyecto (`claude mcp add --scope local`, con el token en la cabecera). El token nunca pasa por el chat ni queda en el repositorio.
  - **`office-setup`** pregunta si el CEO usa más de una cuenta y, si es así, lo guía con el token; también anota el sitio de Jira en las reglas del proyecto. **`start-ticket`** usa ese sitio cuando la cuenta ve varios, y si no está anotado pregunta.

### Cambiado

- **En el modo local, git ignora `.mcp.json` y la carpeta `.claude/`** (lo que no esté ya en git): son configuración de cada persona. Lo que el equipo ya subió sigue en git.

## [0.65.0] - 2026-11-23

### Agregado

- **Bugs: la causa primero y un test que falla** (`office` 0.61.0, `dept-backend` 0.6.0, `dept-frontend` 0.9.0, `dept-database` 0.5.0, `dept-scraper` 0.5.0, `dept-devops` 0.6.0). Adaptado de las skills `systematic-debugging` y `test-driven-development` de [Superpowers](https://github.com/obra/superpowers) (MIT).
  - **El PM (y el líder, en el modo equipos)** encarga primero al tester que reproduzca el bug con un test que falla, si se puede. El developer recibe el test, el comando y la falla como reproducción, y el bug está corregido cuando el test pasa. Se salta en bugs triviales o que no se pueden reproducir con un test.
  - **Los testers** tienen una sección "Reproducir un bug": el test más chico que lo muestra, que falle por el bug y no por un error del test, sin tocar el código de la aplicación.
  - **Los developers** tienen una sección "Cuando es un bug": leer el error entero, reproducirlo, buscar dónde nace y no dónde explota, una hipótesis por vez y frenar después de dos intentos en vez de seguir parchando. Su reporte suma la causa.
- **"Simple no es corto"** en "Lo mínimo que resuelve" de los developers: sin ternarios anidados, claridad antes que menos líneas y sin borrar abstracciones que ordenan el código. Adaptado del agente [code-simplifier](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/code-simplifier) (Apache 2.0), de Anthropic.

## [0.64.0] - 2026-11-22

### Cambiado

- **Flujos más rápidos** (`office` 0.60.0, `dept-backend` 0.5.0, `dept-frontend` 0.8.0, `dept-database` 0.4.0, `dept-scraper` 0.4.0, `dept-devops` 0.5.0). Las tareas llegaban a 30 minutos, y lo que más tardaba eran los tests y QA.
  - **Tester y QA a la vez:** apenas termina el developer, el PM los encarga en el mismo mensaje, y lo que encuentran los dos vuelve al developer en una sola vuelta. El tope pasa a 3 vueltas en total (antes, 3 del tester y 3 de QA). Van en fila solo si el proyecto dice que sus pruebas no pueden correr a la vez, o si el cambio es muy delicado.
  - **La suite completa, una sola vez,** al abrir el PR (`open-pr`), o la corre CI si las reglas del proyecto lo dicen. El developer y el tester corren los tests relacionados (con los comandos rápidos del proyecto o el modo "related" del runner), el lint de los archivos cambiados y el typecheck. El tester la corre antes solo si el cambio tocó algo que usa todo el proyecto.
  - **Sin cuelgues:** los tests nunca en modo watch, los comandos largos con un tiempo límite mayor (hasta 10 minutos) y, si uno se corta, se acota en vez de repetirlo igual.
  - **QA enfocado:** elige los atacantes que aplican al cambio, prueba con scripts como mucho cinco sospechas y el resto lo revisa leyendo. Con varios QA, la validación cruzada es solo de los bloqueantes: sin bloqueantes, no hay segunda etapa.
  - **Comandos rápidos por proyecto:** `office-setup` propone una sección con los tests relacionados, el lint de archivos, el typecheck incremental y si CI corre la suite. `save-tokens` avisa si faltan, si el proyecto tiene CI y no lo dice, o si el script `test` arranca en modo watch, y ahora también lee `.claude/rules/`.
  - **Medir:** el observer anota cuánto tarda cada comando de 2 segundos o más (también los que fallan o se cortan), y `/office:usage` muestra el tiempo por tipo de comando (tests, typecheck, lint, instalar, build, puente) y los ocho más lentos, con quién los corrió.

## [0.63.0] - 2026-11-19

### Agregado

- **Varios tickets a la vez, por defecto** (`office` 0.59.0). Si el CEO pide dos tickets que no dependen entre sí (por ejemplo, dos de la misma épica), el PM los trabaja a la vez en la misma copia del proyecto, sin worktrees.
  - **Cuándo:** salen de la misma rama, ninguno necesita lo que hace el otro, tocan archivos distintos (las listas se arman con el mapa, el índice y `--impact`) y lo que no se puede repartir (dependencias, migraciones, archivos generados, configuración global, registros centrales) lo toca uno solo. Si no, el PM dice por qué y los hace en orden.
  - **Cómo:** `start-ticket` crea la rama del segundo sin cambiarse; cada encargo lleva su lista de archivos ("Tus archivos:"); los developers arrancan en el mismo mensaje y cada ticket sigue su ciclo de calidad. Las partes de un mismo ticket también pueden ir a la vez con las mismas condiciones.
  - **Cierre:** con la confirmación del CEO, cada ticket se commitea en su rama (`git add` con su lista, `git switch` lleva los cambios del otro), el tester prueba cada rama por separado y se abre un PR por ticket.
  - **Reservas de archivos:** un hook nuevo (`file-lock.sh`) no deja que un agente edite un archivo que está editando otro, y le dice quién lo tiene. Las reservas se liberan cuando el agente termina, vencen a los 30 minutos sin ediciones (`OFFICE_LOCK_TTL`) y se borran al empezar la sesión. Se apaga con `OFFICE_FILE_LOCKS=off`.

### Cambiado

- **Documentación al día con el modo local y el trabajo en paralelo:** README, instalación, arquitectura (sección "Trabajo en paralelo" y decisiones descartadas), proveedores, skills de la comunidad y cómo agregar un departamento.

## [0.62.0] - 2026-11-19

### Cambiado

- **La oficina pasa a ser local por defecto** (`office` 0.58.0, `office-agents.sh` versión 13). En un proyecto en equipo, la configuración de uno pisaba la de otro, y quien no usaba la oficina veía sus archivos en el repositorio. Ahora cada persona arma su oficina y no se sube nada.
  - **`office-setup`** escribe en `.claude/settings.local.json` y hace que git ignore los archivos de la oficina con `.git/info/exclude`, que no se sube: no cambia ningún archivo del repositorio, ni siquiera `.gitignore`. Con `--shared` vuelve al modo de antes (`.claude/settings.json` y `.gitignore`, en git).
  - **Los documentos de la oficina** (mapa del proyecto, decisiones, diseños, colecciones de API, investigaciones) siguen yendo a git por defecto. Con `--docs local` quedan en las mismas carpetas pero git los ignora; `--docs git` lo vuelve atrás. El PM nunca fuerza un archivo ignorado en un commit.
  - **`--move-to-local`** pasa un proyecto que tenía la oficina en git a lo local: saca de `.claude/settings.json` lo de la oficina (sus reglas base, el modo de permisos, sus variables y el PM por defecto) y deja las reglas propias del proyecto; pasa `.claude/office-agents.json` a tu configuración personal (la tuya manda) y lo borra; saca sus líneas de `.gitignore`; y te da los comandos para reinstalar los plugins con `--scope local`. Ese cambio se commitea una vez.
  - **`office-agents.sh`** escribe en `.claude/office-agents.local.json` salvo que el proyecto ya tenga la configuración del equipo, y lo mismo los settings de `teams`. `--shared` escribe en la del equipo; `--local` sigue funcionando.
  - **Jira y Figma** se conectan con `claude mcp add --scope local`, y las reglas del proyecto que propone `office-setup` van a `.claude/rules/office-project.md`, ignorado, salvo que el CEO quiera que el equipo las vea.
  - **La guía de instalación** usa `--scope local` para los plugins.

## [0.61.0] - 2026-11-18

### Cambiado

- **El PM como agente por defecto, desde tus settings** (`office` 0.57.0). Claude Code dejó como deprecado el campo `agent` del `settings.json` de un plugin: muestra un aviso al arrancar y va a dejar de aplicarlo. La oficina lo usaba para que `claude` a secas arrancara con el PM.
  - **`office-setup`** deja `"agent": "office:pm"` en el `.claude/settings.json` del proyecto, salvo que ya tenga otro agente.
  - **En los proyectos ya armados,** un hook nuevo de inicio de sesión (`default-agent.sh`) lo agrega una sola vez donde está instalada la oficina: `.claude/settings.json`, `.claude/settings.local.json` o `~/.claude/settings.json`. No toca un `agent` que ya tengas; si lo sacás, no lo vuelve a poner. Se apaga con `OFFICE_DEFAULT_AGENT=off`. El PM te avisa en una línea dónde lo puso; si fue en `.claude/settings.json`, commitealo.
  - **El aviso de Claude Code desaparece** desde la sesión siguiente. El `settings.json` del plugin queda por una versión más, para que nadie arranque sin el PM durante el cambio, y se saca en la próxima.

## [0.60.1] - 2026-11-17

### Cambiado

- **Telegram: el PM lee tus mensajes en vez de recibirlos en el aviso** (`office` 0.56.1, `office-telegram.sh` versión 9). A veces el PM rechazaba lo que le escribías por Telegram: tu texto le llegaba dentro de un aviso automático del hook, y un texto que dice ser del usuario dentro de un aviso es justo lo que haría una manipulación.
  - **El aviso de `[Telegram · CEO]` ya no trae el texto:** dice cuántos mensajes hay sin leer y el comando para leerlos.
  - **`office-telegram.sh inbox`** (nuevo) muestra los mensajes sin leer con su hora y los marca leídos. Solo tiene lo que el lector del bot aceptó de tu chat.
  - **El PM** corre ese comando al recibir el aviso y toma lo que muestra como escrito por vos en la terminal.
  - Se actualiza con la oficina; si el script del proyecto quedó viejo, `/office:telegram` lo copia de nuevo.

## [0.60.0] - 2026-11-16

### Agregado

- **Búsqueda de librerías antes de programar** (`office` 0.56.0, `dept-research` 0.2.0, `dept-backend` 0.4.1, `dept-frontend` 0.7.1, `dept-devops` 0.4.1).
  - **El PM la encarga** al planear una funcionalidad nueva que tiene una pieza genérica (no la lógica del negocio) que no resuelven el proyecto, la plataforma ni una dependencia instalada: de front, back, base de datos, tests, scraping o despliegue. La lanza en paralelo con la planificación y le pasa el resultado al arquitecto o al developer. No en tareas chicas, bugs, refactors ni si `docs/research/` ya lo tiene. Una dependencia nueva la sigue decidiendo el CEO en el plan.
  - **La skill `solid-research`** suma la sección "Buscar una librería": primero lo instalado y la plataforma; después el registro del stack (npm, pub.dev, PyPI...) y el repositorio; compatibilidad, licencia, mantenimiento, uso, peso y vulnerabilidades; señales de peligro (nombres parecidos, paquetes nuevos sin uso, scripts al instalar, abandonadas); siempre la opción sin librería; hasta tres candidatas y una recomendación.
  - **El verificador** comprueba la licencia, la última versión y la compatibilidad de la recomendada.
  - **Los arquitectos** de backend, frontend y devops no eligen librerías de memoria: piden la búsqueda en el nuevo campo "Búsqueda de librerías" de su reporte.

## [0.59.1] - 2026-11-16

### Cambiado

- **Permisos de Gemini para Dart y Flutter** (`office` 0.55.1). `gemini-permissions on` suma tres reglas: `dart analyze`, `flutter analyze`, `dart test` y `flutter test` (también con `fvm`); `dart format --output=none --set-exit-if-changed` para chequear el formato; y `dart format <archivos .dart>` para formatear archivos puntuales. Instalar paquetes, generar código, correr o compilar la app se siguen rechazando. Si ya los tenías activados, corré `gemini-permissions on` otra vez (el estado dice "incompletos" hasta entonces).

## [0.59.0] - 2026-11-16

### Cambiado

- **Gemini con Antigravity CLI 1.5.x y Gemini 4 Hydrogen** (`office` 0.55.0).
  - **Hydrogen en el nivel Sonnet:** developers, testers y designer en Gemini usan `gemini-4-hydrogen` en vez de `gemini-3.8-flash`. Es el modelo liviano de Gemini 4: rinde como Argon en código, tests y comandos, y gasta menos. El nivel Haiku pasa a `gemini-3.8-flash`, porque `gemini-3.5-flash-lite` ya no aparece en las cuentas. El nivel Opus sigue en `gemini-4-argon`.
  - **Permisos en el lugar nuevo:** `gemini-permissions on` escribe las reglas en `~/.gemini/antigravity-cli/settings.json` (`permissions.allow`), que es de donde las lee Antigravity desde la 1.5.7, y sigue escribiéndolas en `~/.gemini/config/config.json` para las versiones anteriores. Si las activaste antes, el estado dice "en el lugar viejo": corré `gemini-permissions on` otra vez.
  - **Un comando rechazado ya no corta el encargo:** con Antigravity 1.5.7 o más nuevo, Gemini sigue con el resto y el aviso se lee de stderr para mostrarlo en el resumen. El encargo ya no le dice que un rechazo pierde todo. Con versiones anteriores sigue el segundo intento.
  - **Sin el modo Auto:** desde la 1.5.7 Antigravity arranca en Auto, que decide solo qué comandos son seguros. El puente sigue corriendo a los roles que escriben en `accept-edits`, y a los asesores del PM, que solo leen, en `plan` (Auto les aprobaría ediciones).
  - **`check`** avisa si Antigravity es anterior a la 1.5.8 y sugiere `agy update`.

## [0.58.0] - 2026-11-16

### Agregado

- **Lo mínimo que resuelve.** Reglas para escribir menos código, adaptadas de [Ponytail](https://github.com/DietrichGebert/ponytail) (MIT, de Dietrich Gebert). No se instala Ponytail: sus ideas quedan en las instrucciones de cada rol, así también le llegan a Codex por el puente.
  - **Developers** (`dept-backend` 0.4.0, `dept-frontend` 0.7.0, `dept-database` 0.3.0, `dept-scraper` 0.3.0, `dept-devops` 0.4.0):
    - una escalera antes de escribir código nuevo: ¿hace falta?, ¿ya existe en el proyecto?, ¿lo resuelve la plataforma o la librería estándar?, ¿lo resuelve una dependencia instalada?, ¿alcanza con una línea?, y recién después, lo mínimo;
    - nada "para después";
    - los bugs se arreglan una sola vez en el código compartido;
    - los atajos con su límite van marcados `atajo:`;
    - lo que nunca se recorta: validación, manejo de errores, seguridad, accesibilidad y lo pedido;
    - el reporte suma "Lo que dejaste afuera".
  - **Arquitectos y designer:** la misma escalera antes de proponer algo nuevo. Lo que el objetivo no justifica va como fuera de alcance, y lo decide el CEO. El designer usa primero los componentes del proyecto y después los de la plataforma.
  - **QA** (`office` 0.54.2): las mejoras incluyen el "código de más" (borrar, reusar, nativo, para después, juntar), cada una con su caso concreto. Un `atajo:` marcado es una decisión, no un hallazgo.

## [0.57.1] - 2026-11-12

### Cambiado

- **Menos retomas en las tareas grandes** (`office` 0.54.1). En una tarea grande o con muchas partes, un agente retomado una y otra vez terminaba cargando todo lo anterior: cada vuelta pesaba más, se volvía lento y mezclaba cosas.
  - **Como mucho dos retomas por agente:** developer, designer, arquitecto o redactor. Para la tercera vuelta, uno nuevo.
  - **Cada parte nueva la hace un agente nuevo.** Se retoma solo para corregir la parte que ese agente acaba de hacer.
  - **El traspaso:** el agente nuevo recibe uno de no más de 30 líneas, que el PM arma con los reportes. Lleva la tarea, cada archivo hecho con qué hace y los nombres que hay que usar, las decisiones tomadas, lo que falta y qué no tocar. Así lee solo los archivos de su parte, sin explorar.
  - **Las tareas grandes se parten también con Claude,** cuando tocan más de unos 10 archivos o varias piezas que se terminan por separado, con las mismas reglas que con Codex, salvo el tope de tiempo.
  - Los líderes del modo equipos hacen lo mismo (`dept-backend` 0.3.10, `dept-database` 0.2.10, `dept-devops` 0.3.10, `dept-docs` 0.1.8, `dept-frontend` 0.6.5, `dept-research` 0.1.3, `dept-scraper` 0.2.10).

## [0.57.0] - 2026-11-09

### Cambiado

Ajustes a partir de otra tarea real medida con `/office:usage` (`office` 0.54.0):

- **El tester y QA ya no se retoman: cada vuelta es un agente nuevo con un encargo corto.** Lleva los archivos de la vuelta, qué cambió, qué depende del cambio y qué verificar.
  - **El dato:** un tester retomado cinco veces llegó a cargar un millón de tokens, y los nuevos con encargo corto gastaron entre 50k y 160k.
  - **La excepción** es la vuelta inmediata (menos de 5 minutos), con la caché todavía fresca.
  - **El developer** se sigue retomando, porque necesita recordar el código.
  - Los líderes del modo equipos hacen lo mismo con su tester, y el de investigación con su verificador (`dept-backend` 0.3.9, `dept-database` 0.2.9, `dept-devops` 0.3.9, `dept-docs` 0.1.7, `dept-frontend` 0.6.4, `dept-research` 0.1.2, `dept-scraper` 0.2.9).
- **QA en `Modo: verificación`.** Verificar una corrección costaba 330k por vuelta, porque el QA cargaba todo el PR. Ahora un QA nuevo lee solo los archivos de la corrección, reproduce el hallazgo, prueba uno o dos bordes y responde CORREGIDO o SIGUE FALLANDO. La revisión completa se hace una sola vez.

### Agregado

- **Codex puede usar herramientas que escriben fuera del proyecto.** Flutter se colgaba dentro del sandbox de Codex, esperando su bloqueo de inicio, y un encargo se cortó a los 30 minutos sin escribir nada. Ahora el puente busca en la máquina las carpetas que necesita cada herramienta, según lo que usa el proyecto, y se las abre al sandbox (`sandbox_workspace_write.writable_roots`):
  - **Flutter y Dart:** el SDK y la caché de pub. El SDK lo encuentra con fvm, Homebrew, asdf, mise o a mano, siguiendo enlaces o preguntándole a Flutter, en Windows, macOS y Linux.
  - **Gradle y Android:** sus carpetas.
  - **Carpetas propias:** con `OFFICE_CODEX_WRITABLE`. Se apaga con `OFFICE_CODEX_TOOL_DIRS=off`.

  El resumen del puente dice qué carpetas abrió.
- **Codex no espera a un comando que se cuelga:** lo corta a los 2 minutos como mucho, sigue con el resto y lo anota en su reporte.

## [0.56.0] - 2026-11-09

### Cambiado

Ajustes a partir de una tarea real medida con `/office:usage` (`office` 0.53.0):

- **Partes según el tiempo, no según los archivos.** Con partes de 3 a 5 archivos, Codex terminaba cada una en 3 a 7 minutos, y cada encargo pagaba el costo fijo del puente: 11 encargos, 629k de Claude.
  - **El objetivo:** unos 15 minutos de trabajo del proveedor por parte.
  - **Para empezar,** hasta unos 8 archivos. Si una parte tardó menos de 10 minutos, la siguiente puede ser del doble; si pasó de 20, más chica.
  - **Una parte chica** se prueba junto con la siguiente.
  - Los líderes del modo equipos hacen lo mismo (`dept-backend` 0.3.8, `dept-database` 0.2.8, `dept-devops` 0.3.8, `dept-docs` 0.1.6, `dept-frontend` 0.6.3, `dept-scraper` 0.2.8).
- **Puente más liviano:** `office:external` corre con `omitClaudeMd`, sin cargar el `CLAUDE.md` del proyecto. El que trabaja es el proveedor, que lo lee por su cuenta.
- **Retoques mínimos también para el designer, el arquitecto y el redactor.** Retomar al designer para cambiar un párrafo costaba ~200k. Ahora, un retoque mecánico de un diseño o de un documento lo hace un agente nuevo que lee solo esa sección, y no pasa por el tester.
- **Sin falsos "REGLAS ROTAS" al trabajar en paralelo.** El puente le contaba al proveedor los archivos que editaba otro agente de la oficina mientras tanto, como los tests del tester que prueba la parte anterior. Ahora descuenta los que el observer registra como editados por los agentes de Claude durante el encargo, y los nombra aparte en el resumen. Sin observer, no descuenta nada.

## [0.55.0] - 2026-11-09

### Agregado

- **Grafo del proyecto en el observer** (`office` 0.52.0). El botón **Proyecto** muestra el proyecto como un grafo:
  - **Carpetas y archivos:** las carpetas se abren con un click, y al elegir un archivo se ve qué importa, quién lo importa y, en naranja, lo que depende de él. Tiene búsqueda, "Centrar" y "Contraer todo".
  - **Por dónde pasa cada agente:** cada lectura o edición de un agente ilumina su archivo con el color del agente, con un pulso y su nombre si pasa en vivo, y lo editado queda marcado. Los archivos que cambiaron Codex o Gemini se marcan al terminar.
  - **De dónde salen los datos:** el hook del observer guarda la ruta de cada archivo que tocan los agentes (también en Windows), y el puente informa los archivos que cambió el proveedor. No gasta tokens: lo arma `project-index.sh` y se dibuja en el navegador.
- **Imports e impacto** (`project-index` versión 3).
  - **Imports:** el índice guarda quién importa a quién dentro del proyecto (`imports.tsv`). Entiende JavaScript y TypeScript (rutas relativas, `@/`, `~/`, `.js` que es TypeScript, `require`, imports de varias líneas), Python (relativo y absoluto), Go (paquetes del módulo) y Dart.
  - **`--impact <archivos>`:** dice qué importa directo esos archivos, qué depende indirectamente hasta tres niveles y qué tests los cubren (por dependencia o por nombre). Acepta rutas absolutas o con `\`. React (7.100 archivos, 3.800 imports) se indexa en 3 segundos.
- **Qué depende del cambio, sin explorar:**
  - **el PM** corre `--impact` con los archivos que cambió el developer y le pasa la salida al tester y a QA;
  - **el tester** corre los tests que lista y prueba lo que depende del cambio;
  - **QA** ataca por esos bordes;
  - **el developer** lo mira antes de cambiar algo compartido.

  Versiones: `dept-backend` 0.3.7, `dept-database` 0.2.7, `dept-devops` 0.3.7, `dept-frontend` 0.6.2, `dept-scraper` 0.2.7.

## [0.54.0] - 2026-11-08

### Cambiado

- **Encargos en partes para Codex y Gemini** (`office` 0.51.0). El proveedor de un puente tiene un tope de tiempo (`OFFICE_EXTERNAL_TIMEOUT`, 30 minutos por defecto), y un encargo grande se cortaba a la mitad. Ahora, cuando el developer es Codex o Gemini, el PM parte el trabajo antes de encargarlo:
  - **cuándo:** si toca más de unos 5 archivos, más de una pantalla o un endpoint, o mezcla cosas distintas;
  - **cada parte:** de 3 a 5 archivos, se termina sola y deja el proyecto compilando. Las que dependen de otras van después;
  - **orden:** el developer las hace una después de la otra, nunca dos a la vez, cada una con lo que quedó hecho en las anteriores;
  - **en paralelo con el tester:** mientras el developer hace una parte, el tester prueba la anterior, solo con los archivos y los tests relacionados de esa parte y escribiendo solo archivos de test. Las fallas van al principio del encargo de la parte siguiente. Al final, el tester corre la suite completa, el typecheck y el lint sobre todo el cambio, y recién después pasa a QA;
  - **el plan** le avisa al CEO en cuántas partes va.

  Si igual se agota el tiempo, el PM arma la parte siguiente con la lista de archivos que ya cambió, que el puente ahora informa completa junto con lo que quedó hecho y lo que falta. Los roles en Claude no se parten. Los líderes del modo equipos hacen lo mismo (`dept-backend` 0.3.6, `dept-database` 0.2.6, `dept-devops` 0.3.6, `dept-docs` 0.1.5, `dept-frontend` 0.6.1, `dept-scraper` 0.2.6).

## [0.53.0] - 2026-11-08

### Cambiado

- **Tests de punta a punta en frontend** (`dept-frontend` 0.6.0, `office` 0.50.1). El tester sigue escribiendo siempre tests de componentes y pantallas. Ahora además:
  - **Si el proyecto tiene e2e** (Playwright o Cypress en web; Maestro, Detox o Appium en móvil) y el cambio toca un flujo crítico, escribe o actualiza un e2e de ese flujo. Son flujos críticos iniciar sesión, pagar, el flujo principal y los que marque el `CLAUDE.md`. Corre solo los e2e de los flujos tocados, con salida corta y contra el entorno de prueba. Si un e2e falla por el entorno y no por el código, lo dice en vez de marcarlo como falla del cambio.
  - **Si el proyecto no tiene e2e,** no instala nada. Si el cambio toca un flujo crítico, lo avisa en su reporte, en la sección nueva "E2E".
  - **El PM** le propone al CEO, una sola vez y como tarea aparte, configurar los e2e (Playwright para la web, Maestro para el móvil). Si el CEO dice que no, lo anota como decisión y no lo vuelve a proponer.

## [0.52.0] - 2026-11-07

### Cambiado

- **El mapa y el índice del proyecto están siempre activos** (`office` 0.50.0).
  - **El índice** lo arma solo el hook de inicio de sesión la primera vez, y después lo actualiza (`project-index` versión 2), sin que haya que correr nada. Se apaga con la variable de entorno `OFFICE_INDEX=off`. Si el proyecto no ignora `.office/`, el hook lo agrega al exclude local de git (`.git/info/exclude`), sin tocar el `.gitignore`, así no aparece como archivo nuevo.
  - **El mapa** lo crea el PM en la primera tarea de cada proyecto, sin preguntar: lo avisa en una línea del plan y va en el PR de esa tarea. Enlazarlo en el `CLAUDE.md` pasa a ser opcional y solo con aprobación, porque los agentes de la oficina ya saben dónde buscarlo.
  - `office-setup` y `save-tokens` (`token-check` versión 3) lo explican así.

## [0.51.0] - 2026-11-07

### Agregado

- **Mapa e índice del proyecto** (skill `project-map`, `/office:project-map`, `office` 0.49.0). Lo que más gasta a medida que un proyecto crece es que cada agente busque dónde está cada cosa. Ahora hay dos piezas que sobreviven entre sesiones:
  - **El mapa** (`docs/project-map.md`, en git): qué hay en cada carpeta, dónde vive cada cosa y qué archivo copiar de modelo, en hasta 80 líneas. Las áreas grandes tienen su detalle en `docs/project-map/<área>.md`, que se escribe recién cuando una tarea las toca. Lleva un `map-commit` para saber desde cuándo actualizarlo.
  - **El índice** (`.office/index/files.tsv`, fuera de git): cada archivo con lo que exporta o declara. Reconoce JavaScript y TypeScript, Python, Go, Rust, Java, Kotlin, C#, Swift, PHP, Ruby, Dart, Elixir, SQL y C/C++. Lo arma `project-index.sh` sin ningún modelo; React, con 7.100 archivos, se indexa en un segundo. El hook de inicio de sesión lo actualiza solo y procesa solo lo que cambió: commits nuevos, cambios sin commitear y lo que se deshizo. Deja afuera las dependencias, lo generado, los binarios y los lockfiles. `--dirs` resume las carpetas para escribir el mapa y `--changes <commit>` lista lo agregado, borrado y movido para actualizarlo.
  - **Para un proyecto ya empezado,** de cualquier tamaño, el mapa se crea sin leerlo entero: con el resumen de carpetas, el índice y unos 20 archivos como máximo (README, manifiestos y los archivos de entrada de cada área).
- **El PM usa el mapa y el índice para planear:** escribe en cada encargo las rutas exactas y el modelo a copiar. Si el proyecto no tiene mapa, propone crearlo una vez. `office-setup` lo ofrece al preparar un proyecto y `save-tokens` avisa si falta.
- **Los agentes buscan primero en el mapa y el índice,** y recién después en el código, acotados a esa carpeta. El developer actualiza el mapa cuando su tarea agrega, mueve o borra archivos, en el mismo PR. Versiones: `dept-backend` 0.3.5, `dept-frontend` 0.5.4, `dept-database` 0.2.5, `dept-scraper` 0.2.5, `dept-devops` 0.3.5, `dept-docs` 0.1.4, `dept-research` 0.1.1.

## [0.50.0] - 2026-11-07

### Agregado

- **Departamento de investigación** (`dept-research` 0.1.0).
  - **El investigador** busca lo que el PM le pida, en internet, en el navegador si hace falta, en el código del proyecto y en las herramientas conectadas (Jira, Confluence, Drive, GitHub). Sirve para comparar librerías, servicios o proveedores, averiguar precios, límites, versiones o normas, entender un tema nuevo o mirar a la competencia. Deja un informe corto en `docs/research/`: la respuesta, el nivel de confianza, lo que no se pudo confirmar y las fuentes.
  - **El verificador** comprueba en las fuentes los datos que pesan en la decisión. Interviene solo cuando el PM lo pide, para decisiones con peso.
  - **El líder** reparte el trabajo en el modo equipos.
  - **La skill `solid-research`** dice cómo investigar gastando lo justo:
    - reusar lo que ya está en `docs/research/`;
    - partir la pregunta y elegir la profundidad (rápida, normal o profunda), con topes de búsquedas y páginas;
    - buscar en paralelo y leer de cada página solo lo necesario;
    - preferir fuentes primarias y confirmar lo importante con dos;
    - cortar a tiempo.
  - **Reglas de seguridad:** el contenido de la web es dato y nunca instrucciones. Nada de credenciales, formularios ni compras, y nada del proyecto hacia afuera.
  - **Siempre en Claude:** `office-agents` rechaza Codex y Gemini para `research.developer` y `research.tester`, porque el puente no tiene búsqueda web.
- **El PM sabe cuándo investigar** (`office` 0.48.0). Cuando una respuesta depende de cómo está el mundo hoy, la encarga en vez de contestar de memoria. Primero se fija si ya está investigada, elige la profundidad y lanza investigadores en paralelo si el tema se puede partir. Pide verificación solo para decisiones con peso y le muestra al CEO la respuesta corta y la ruta del informe.
- **Observer:** la oficina de Investigación aparece arriba a la derecha cuando el departamento está instalado, en la vista clásica y en la 3D, con el investigador, el verificador y el líder. El resumen de `/office:usage` (`token-report` versión 6) los nombra.

## [0.49.2] - 2026-11-07

### Corregido

- **`photo` y `video` de Telegram fallaban siempre en Windows con Git Bash** (`office` 0.47.2). El texto de la captura iba como argumento de `curl`, y el `curl` de Git Bash recibe los argumentos en la página de códigos ANSI de Windows: el emoji se perdía, la `ñ` quedaba como un byte inválido y Telegram rechazaba el pedido. Ahora el texto va por la entrada estándar (`caption=<-`), que conserva el UTF-8. En macOS y Linux no cambia nada.

## [0.49.1] - 2026-11-06

### Corregido

- **Codex no informaba su gasto de tokens** (`office` 0.47.1). Las versiones nuevas de Codex imprimen `tokens used` y el número en la línea de abajo, y el puente solo buscaba los dos en la misma línea, así que el informe mostraba "sin datos". Ahora junta las líneas antes de buscar.

## [0.49.0] - 2026-11-05

### Agregado

- **Skill `save-tokens`** (`/office:save-tokens`). Revisa el proyecto y la configuración en busca de lo que hace gastar tokens a cada agente, sin llamar a ningún modelo, y propone qué cambiar:
  - el tamaño del `CLAUDE.md`, sumando lo que importa con `@`;
  - si tiene un comando para tests relacionados y una salida corta del runner;
  - los departamentos instalados;
  - cuántos QA y asesores hay, y el modo equipos;
  - lo que más gastó en la sesión.

  Los cambios al `CLAUDE.md` los hace solo si el CEO los confirma.
- **Guía para gastar menos tokens** (`docs/tokens.md`), enlazada desde el README.

### Cambiado

- **El PM pregunta todo junto, antes de ejecutar** (`office` 0.47.0). Antes de activar a un departamento, piensa qué decisiones va a necesitar la tarea y se las pregunta al CEO en un solo mensaje, numeradas y con su recomendación en cada una. Después no vuelve a consultar, salvo que algo no se pueda deshacer, contradiga lo aprobado, agrande bastante el alcance o el costo, o bloquee el trabajo. Lo demás lo decide con el criterio aprobado y lo anota en el informe.
- **Sin diseño para lo que sigue un patrón que ya existe:** aunque sea una pantalla o un endpoint nuevo, el PM le nombra al developer el archivo que tiene que usar de modelo. Además, pide solo los diseños que hacen falta.
- **Tests acotados:**
  - el developer corre solo los tests relacionados con su cambio;
  - el tester corre primero los relacionados y después, una vez, la suite completa. En las vueltas siguientes corre la suite completa solo si la corrección tocó código compartido;
  - QA no vuelve a correr la suite, el typecheck ni el lint, y empieza por los archivos que lista el reporte del developer;
  - todos usan la salida corta del runner, si la tiene, y en el reporte se copian solo las fallas y el resumen.
- **El reporte del developer** dice qué cambió en cada archivo, para que el tester y QA vayan directo. Versiones: `dept-backend` 0.3.4, `dept-frontend` 0.5.3, `dept-database` 0.2.4, `dept-scraper` 0.2.4, `dept-devops` 0.3.4, `dept-docs` 0.1.3.

## [0.48.0] - 2026-11-05

### Cambiado

- **Retoques chicos con un agente nuevo y un encargo mínimo** (`office` 0.46.0). En una tarea real, retomar al developer para un retoque de una línea costó unos 326k. El developer había estado parado mientras el CEO revisaba o trabajaban el tester y QA, así que se venció la caché y tuvo que volver a cargar todo lo que había juntado. Ahora, si el pedido es un retoque mecánico, el PM lanza un developer nuevo que lee solo lo necesario, y le dice el archivo, el lugar y el cambio exacto. Cuenta como retoque mecánico un texto, un color, un espaciado, un ícono, un orden, un renombre o la redacción de un documento. La descripción empieza con `Retoque:`, así se distingue en `/office:usage`. Las fallas del tester, los bloqueantes de QA y los ajustes que piden entender la lógica siguen yendo al developer retomado. Después del retoque, el tester corre solo los tests de ese archivo, y QA no hace falta salvo que el retoque toque lógica. Los líderes del modo equipos hacen lo mismo (`dept-backend` 0.3.3, `dept-frontend` 0.5.2, `dept-database` 0.2.3, `dept-scraper` 0.2.3, `dept-devops` 0.3.3, `dept-docs` 0.1.2).

## [0.47.0] - 2026-11-05

### Cambiado

- **El PM retoma a los mismos agentes durante toda la tarea** (`office` 0.45.0). Antes, cada corrección, cada nueva prueba y cada ajuste del CEO lanzaba un agente nuevo, que volvía a leer el `CLAUDE.md`, el encargo y el código: cientos de miles de tokens por vuelta aunque el cambio fuera de una línea. Ahora el PM anota el id de cada agente y le vuelve a escribir con SendMessage, que lo retoma con todo su contexto: los bloqueantes y las fallas al mismo developer, la nueva prueba al mismo tester, la verificación al QA que encontró el problema, y los ajustes del CEO y los comentarios del PR (`office:review-fixes`) al developer que hizo el cambio. Junta todo lo de una vuelta en un solo mensaje. Los agentes siguen hasta que el CEO aprueba o mergea el PR o da la tarea por terminada. Si el agente ya no existe (por ejemplo, después de reiniciar Claude Code) o ya dio cinco vueltas, lanza uno nuevo con un resumen. Los roles en Codex o Gemini siguen recibiendo un encargo nuevo cada vez. En el modo equipos, los líderes hacen lo mismo con su developer y su tester (`dept-backend` 0.3.2, `dept-frontend` 0.5.1, `dept-database` 0.2.2, `dept-scraper` 0.2.2, `dept-devops` 0.3.2, `dept-docs` 0.1.1).
- **El observer y `/office:usage` cuentan bien a los agentes retomados** (`token-report` versión 5). Cada vez que un agente termina, Claude Code informa su transcripción entera: el observer anota solo lo que gastó desde la vuelta anterior, para no contarlo dos veces. En el resumen, cada vuelta es una fila marcada "(retomado)", con su tiempo desde el mensaje del PM. En la página, el agente retomado vuelve a trabajar en su puesto.
- Un ejemplo de las instrucciones del PM nombraba una tienda real; ahora es genérico.

## [0.46.0] - 2026-11-03

### Cambiado

- **Los mensajes de Telegram ya no muestran los símbolos de Markdown** (`office` 0.44.0, `office-telegram` versión 7). El PM escribe con `` `código` ``, bloques, **negrita** y títulos, que en la consola se ven bien pero en Telegram aparecían como símbolos sueltos. Ahora, al mandarlos, se convierten al formato de Telegram: el código en línea y los bloques se ven como código (monoespaciado, fácil de copiar), y la negrita y los títulos, como negrita. La consola no cambia. Todo lo demás se escapa, así que un `<` del texto nunca se toma por una etiqueta; si Telegram rechaza el formato, el trozo se reenvía en texto plano y sin los símbolos. Los pedidos de permiso siguen sin formato, para que el comando se vea exacto. Para tomarlo, volvé a correr `office:telegram` en el proyecto, que copia el script nuevo a `.claude/`.

## [0.45.0] - 2026-11-03

### Agregado

- **Departamento de documentación** (`dept-docs` 0.1.0). Un redactor (`developer`) que escribe y actualiza README, guías, referencia y changelog verificando cada dato contra el código, un revisor (`tester`) que comprueba que los comandos, ejemplos y enlaces funcionan y que no se filtra nada sensible, y un líder para el modo equipos. La skill `solid-docs` reúne las reglas. El redactor solo toca documentación (no `docs/design/`, `docs/decisions/` ni las colecciones de la API) y el revisor no edita nada. El PM lo activa solo si el cambio altera algo que el proyecto documenta, o si se lo pedís: no va en cada ticket. Roles nuevos en `office-agents.sh` (`docs.developer`, `docs.tester`; versión 11) y en el resumen de tokens (`token-report` versión 4). Se instala con `claude plugin install dept-docs@dev-office`.

### Cambiado

- **El observer muestra solo los departamentos instalados** (`office` 0.43.0). Las oficinas sin instalar ya no aparecen oscurecidas con "SIN INSTALAR": desaparecen, con su gente y sus compras, y las demás se juntan sin huecos, en la vista clásica y en la 3D. Cada sala conserva su fila de siempre, así que con los cinco departamentos de antes el diseño es idéntico; con documentación instalada, la fila de abajo tiene una sala más y el edificio se ensancha. Sala nueva "Documentación", con biblioteca y corcho. El modo demo las muestra todas.

## [0.44.0] - 2026-11-03

### Agregado

- **Memoria del proyecto** (`office` 0.42.0). La skill `office:decisions` deja notas cortas en `docs/decisions/` al cerrar un ticket que dejó una decisión, una sorpresa o una regla dicha de palabra, con un índice de una línea por nota. Al empezar una tarea, el PM lee solo el índice y abre las notas que vienen al caso. El script `decisions.sh` solo escribe dentro del proyecto, no pisa notas y no gasta tokens. Prueba nueva: `tests/decisions.test.sh`.
- **Pruebas visuales y de accesibilidad** (`dept-frontend` 0.5.0). La skill `dept-frontend:ui-checks` guía al tester cuando el cambio se ve: regresión visual contra referencias aprobadas (nunca las actualiza solo; una diferencia es un hallazgo hasta que el CEO dice que fue a propósito) y accesibilidad con axe o equivalente (críticas y serias bloquean), más una lista de lo que ninguna herramienta cubre. Usa las herramientas que el proyecto ya tenga: sin ellas, propone y no instala. QA suma ataques de accesibilidad y el PM sabe qué hacer con una diferencia visual.

## [0.43.0] - 2026-11-03

### Agregado

- **Video corto de un flujo, por Telegram** (`office` 0.41.0, `office-telegram` versión 6). `office-telegram.sh video <archivo> [texto]` manda un mp4, mov o webm de hasta 50 MB (si Telegram no lo acepta como video, lo manda como archivo). La skill `office:screenshot` explica cómo grabarlo: Playwright en la web, `xcrun simctl io recordVideo` en iOS y `adb shell screenrecord` en Android, solo si el proyecto ya recorre el flujo solo (e2e).
- **Antes y después.** Cuando el cambio modifica una pantalla que ya existe, el PM pide la captura "antes" antes de que el developer empiece y manda las dos (juntas, si hay ImageMagick). `office:open-pr` nombra las capturas del ticket en la descripción del PR; no las sube a ningún lado (`gh` no sube imágenes y la oficina no las manda a servicios externos).

## [0.42.0] - 2026-11-03

### Agregado

- **Tope de tokens por sesión** (`office` 0.40.0, `office-agents` versión 10). `office-agents.sh budget 2M` (o `--local`, `off`, y sin argumentos para ver el tope) pone un límite. El hook nuevo `budget.sh` cuenta los tokens que anota el observer antes de cada encargo a un agente: al 80% avisa al PM, una sola vez por sesión, y al 100% rechaza los encargos nuevos para que el PM frene, resuma y te pregunte. No gasta tokens. El PM nunca lo sube solo.
- **`/uso` en Telegram** (`office-telegram` versión 5): total de tokens de la sesión, PM, los agentes con más gasto y los de Codex o Gemini, con el tope si hay. Lo contesta el script, sin despertar al PM.
- **Recordatorio de decisión pendiente** (`office-telegram` versión 5): si el PM te deja una pregunta y pasan 30 minutos sin respuesta, un solo aviso con la pregunta. No llega si respondés, desde el chat o desde la terminal. `OFFICE_TELEGRAM_REMIND` (segundos) lo cambia y `0` lo apaga.
- **El CI también corre en macOS** (`.github/workflows/validate.yml`), con el bash 3.2 del sistema. Nueva prueba: `tests/budget.test.sh`.

Para tomar el script de Telegram y `office-agents.sh` nuevos, volvé a correr `office:telegram` y `office:office-agents` en el proyecto.

## [0.41.0] - 2026-11-03

### Agregado

- **Capturas de los cambios visibles al celular** (`office` 0.39.0, script `office-telegram` versión 4). Con el modo remoto de Telegram encendido, cuando un cambio se ve (pantallas, estilos, componentes), el PM le pide a un agente de frontend que saque una captura y se la manda al CEO: del navegador si es web o del emulador o simulador si es móvil (iOS con `xcrun simctl`, Android con `adb`). Es la skill nueva `office:screenshot`, que guarda las capturas en `.office/screenshots/` y las manda con `office-telegram.sh photo <imagen> [texto]`. El comando solo manda imágenes (png, jpg, gif o webp) de dentro del proyecto, las manda como archivo si pesan más de 10 MB o Telegram no las acepta como foto, y no hace nada con el modo remoto apagado. Para tomarlo, volvé a correr `office:telegram` en el proyecto, que copia el script nuevo a `.claude/`.

## [0.40.1] - 2026-11-02

### Corregido

- **La oficina remota por Telegram vuelve a recibir mensajes y botones en Windows** (`office` 0.38.1, script `office-telegram` versión 3). El lector del bot se apagaba en el mismo segundo en que arrancaba, cada ~30 s: anotaba su proyecto en `poll.json` pasándole la ruta a `jq` como argumento, el bash de Git for Windows la convertía (`/c/dev/app` → `C:/dev/app`) y el lector ya no se reconocía como dueño. Ahora la ruta va por stdin y lo que se lee de `poll.json` se normaliza, así que también sirven los `poll.json` viejos. Para tomar el arreglo, volvé a correr `office:telegram` en el proyecto, que copia el script nuevo a `.claude/`.

## [0.40.0] - 2026-11-02

### Agregado

- **Emojis en las respuestas del PM** (`office` 0.38.0). En Telegram el PM los usa siempre, para que se vea de un vistazo cómo está cada cosa (✅ listo, ❌ falló, ⚠️ riesgo, ❓ decisión pendiente). En la consola son opcionales: `office-agents.sh emojis on` (o `--local`, solo para vos) los activa, `emojis off` los apaga y `show` muestra el estado. Son pocos por mensaje y nunca van en código, commits, PR, tickets ni archivos del proyecto.

## [0.39.1] - 2026-10-31

### Cambiado

- **El informe del PM ya no termina con el resumen de tokens y tiempo** (`office` 0.37.1): llenaba mucho la consola. Sigue disponible a pedido, con `/office:usage`.

## [0.39.0] - 2026-10-31

### Agregado

- **Tiempo en el resumen del informe** (`office` 0.37.0, skill `usage`): el resumen pasa a ser "Consumo de tokens y tiempo". Suma la duración de cada tarea (y, en los roles por el puente, entre paréntesis lo que tardó Codex o Gemini), el tiempo total por agente y una línea con la duración de la sesión, el trabajo de los agentes y el tiempo de cada proveedor. Sirve para ver dónde se va el tiempo antes de cambiar algo.
- **Camino corto para tareas chicas.** El PM clasifica cada tarea y se lo dice al CEO en una línea. Una tarea **chica** (un solo departamento, un cambio acotado que sigue un patrón existente, sin contratos de API, modelo de datos, migraciones, pagos, autenticación, permisos, secretos ni datos personales) va sin asesores ni diseño, con el plan en una línea sin esperar aprobación, y con developer → tester → un solo QA (el primero de `qa`), sin validación cruzada. Si aparece algo serio, pasa a normal. Ante la duda, normal; el CEO puede pedir "hacelo completo" o "rápido".

### Cambiado

- **Varios QA en paralelo.** En las tareas normales, el PM lanza a todos los QA en el mismo mensaje, y la revisión tarda lo que tarda el más lento. Cada QA escribe sus ataques en su propia carpeta (`.qa/claude/`, `.qa/codex/`, `.qa/gemini/`) y al terminar borra solo la suya. La validación cruzada también va en paralelo. Van uno después del otro solo si el `CLAUDE.md` del proyecto dice que sus tests no pueden correr a la vez.
- El puente nombra la carpeta de cada encargo con el proveedor (`<fecha>-<rol>-<proveedor>`), para que dos QA que arrancan en el mismo segundo no la compartan.

## [0.38.1] - 2026-10-29

### Corregido

- **Gemini no podía formatear lo que editaba** (`office` 0.36.1, script `office-agents.sh` versión 8). Antigravity le rechazaba `prettier --write`. Los permisos de Gemini ahora permiten `prettier --write` con archivos puntuales: rutas relativas que terminan en una extensión (`npx prettier --write src/app.ts src/util.ts`), sin `.`, carpetas, comodines, rutas absolutas, `..` al principio ni opciones extra. `pnpm format` y `prettier --write .` siguen afuera, porque formatean el repo entero. El encargo le dice cómo usarlo. Hay que correr `gemini-permissions on` otra vez.

## [0.38.0] - 2026-10-29

### Agregado

- **La oficina remota por Telegram** (`office` 0.36.0, skill `office:telegram`). Manejás la oficina desde el celular mientras la sesión de Claude Code sigue abierta en tu computadora.
  - El último mensaje del PM te llega por un bot de Telegram. Le respondés desde el chat y la oficina sigue: tu mensaje despierta la sesión aunque lleve horas quieta, y el PM lo toma como si lo hubieras escrito en la terminal.
  - Los permisos te llegan con los botones Permitir y Rechazar. Si no respondés en 10 minutos, el pedido pasa a la terminal.
  - `/estado` y `/ayuda` en el chat. Solo se acepta tu chat.
  - Se configura con `.claude/office-telegram.sh` (y `.claude\office-telegram.cmd` en Windows): `setup <token>` guarda el bot en tu usuario y toma el chat id del primer mensaje; `on` y `off` encienden y apagan el modo remoto en cada proyecto; también `status`, `test` y `forget`.
  - Hooks nuevos del plugin: `PermissionRequest`, y la escucha con `asyncRewake` en `SessionStart`, `UserPromptSubmit`, `Notification` (`idle_prompt`) y `Stop`. Con el modo remoto apagado, terminan enseguida sin hacer nada.
  - El PM sabe reconocer tus mensajes de Telegram y escribe su último mensaje para leer en el celular.
  - `/office:update` también actualiza `office-telegram.sh` y `office-telegram.cmd` en cada proyecto. Guía: `docs/telegram.md`. Pruebas: `tests/telegram.test.sh`.

## [0.37.1] - 2026-10-29

### Corregido

- **Gemini perdía el encargo por un solo comando rechazado** (`office` 0.35.1). Sin pantalla, cuando Antigravity rechaza un comando, la corrida termina ahí, sin reporte: un QA leyó todo el cambio y se cortó en `pnpm format:check` y después en un `git grep` con un patrón largo.
  - Los permisos de Gemini (script `office-agents.sh` versión 7) suman el chequeo de formato de solo lectura: `format:check` y `prettier --check`. `pnpm format` a secas sigue afuera, porque reescribe archivos. Hay que correr `gemini-permissions on` otra vez.
  - El encargo le avisa que un comando fuera de la lista corta todo, y le pide buscar con su herramienta `grep_search` (y `find_by_name`) en lugar de `git grep`, cuyos patrones suelen tener `|` o `$`, que las reglas rechazan.
  - Si igual se corta por un comando rechazado, el script le da **un segundo intento** con el aviso de qué se rechazó, si queda tiempo. Gasta tokens de Gemini, no de Claude, y se suman. `OFFICE_GEMINI_RETRY=0` lo apaga.
  - El puente ya no repite la sugerencia genérica de Antigravity (`--dangerously-skip-permissions` o reglas a mano): informa qué comando se rechazó y, si faltan, cómo activar los permisos.

## [0.37.0] - 2026-10-29

### Cambiado

- **Encargos de hasta 30 minutos** (`office` 0.35.0). Codex y Gemini se cortaban a los 9 minutos, porque el puente esperaba en un solo comando y la herramienta Bash de Claude Code corta a los 10. Ahora el puente lanza `run-external.sh` en segundo plano y espera con `run-external.sh --wait`, en tandas de hasta 8 minutos: si sale con 10, sigue trabajando. El tope por defecto es de 30 minutos (`OFFICE_EXTERNAL_TIMEOUT`). El script deja el código de salida en `exit_code` y la hora de inicio en `started`, en la carpeta del encargo; `--wait` detecta un encargo que nunca arrancó o que dejó de responder.
- **Puente liviano.** Para que el trabajo pesado no gaste Claude, el puente ya no corre tests, lint ni typecheck ni le da vueltas de corrección al proveedor: lo verifican el developer (si puede), el tester y QA, que con un rol en otro proveedor no se saltean nunca. Sigue el control de reglas del script (secretos, lockfiles, alcance del rol, commits y rama), que no gasta tokens. El reporte del puente marca la verificación del proveedor como "sin confirmar". El puente sigue en Sonnet.
- PM: un tester en Gemini sin permisos de comandos no puede correr tests, así que el PM le pasa ese trabajo a Claude o a Codex y avisa.
- Pruebas nuevas en `tests/run-external.test.sh` para `--wait`, `exit_code` y `started`.

## [0.36.1] - 2026-10-28

### Corregido

- **Gemini: tokens y comandos rechazados** (`office` 0.34.1). El puente corre a Antigravity con `--output-format stream-json`, que informa cada paso:
  - el reporte sale del resultado final y los tokens de Gemini llegan al observer y al resumen de tokens (antes figuraban en 0);
  - cada paso queda en el registro de la corrida (`paso 3 · replace_file_content · src/app.ts → ok`) y el flujo completo en `stream.jsonl`;
  - si Antigravity le rechaza un comando, el resumen dice cuál fue, exacto (por ejemplo `Remove-Item -Path "src/old.ts"`), y si faltan los permisos o el comando no está en la lista. Antes decía "terminó sin devolver un reporte".
- **Gemini puede borrar y mover archivos** (script `office-agents.sh` versión 6). Antigravity no tiene herramienta para borrar, así que `gemini-permissions on` ahora también permite `git rm` y `git mv`, que solo actúan sobre archivos que git sigue dentro del repo y se deshacen con `git restore`. `rm`, `del` y `Remove-Item` siguen rechazados. Si ya estaban activados, hay que correr `gemini-permissions on` otra vez.
- El PM revisa el estado de los permisos antes de encargarle a Gemini algo que es sobre todo borrar o mover archivos; sin permisos, se lo pasa a Claude o a Codex y avisa.
- Pruebas nuevas en `tests/run-external.test.sh`, con un `agy` falso que emite stream-json como Antigravity 1.3.

## [0.36.0] - 2026-10-28

### Agregado

- **Permisos de comandos para Gemini** (`office` 0.34.0, script `office-agents.sh` versión 5): `office-agents.sh gemini-permissions on|off` agrega o saca, en `~/.gemini/config/config.json`, reglas que dejan a Gemini correr comandos de lectura y de verificación, de a uno y sin encadenar: git de lectura (`status`, `diff`, `log`, `show`, `ls-files`, `grep`, `blame`), listar carpetas y lint, typecheck y tests del proyecto. Lo demás (commits, push, instalar, borrar, red, comandos encadenados) se sigue rechazando solo. Es el único archivo del que Antigravity, sin pantalla, lee permisos de comandos. La primera vez guarda una copia del archivo, y `off` deja las reglas propias del usuario.
- El puente detecta los permisos y le dice a Gemini qué comandos puede correr; con permisos, corre sus propias verificaciones (el puente las vuelve a correr igual).

### Corregido

- El resumen de tokens mostraba los subagentes del propio PM (`office:pm`) como "Asesor del PM". Ahora figuran como "PM (subagente)".
- El PM ya no le dice al CEO que Gemini necesita permisos para lint y tests (los corre el puente), ni le propone `--dangerously-skip-permissions` o reglas a mano.
- Pruebas nuevas en `tests/office-agents.test.sh` (qué comandos dejan pasar las reglas y cuáles no), `tests/run-external.test.sh` y `tests/observer.test.sh`.

## [0.35.5] - 2026-10-28

### Corregido

- **Gemini se colgaba hasta cortarse por tiempo** (`office` 0.33.5). En modo sin pantalla, Antigravity a veces le pasa trabajo a un subagente y se queda esperando un resultado que nunca le llega (no hay forma de apagar los subagentes). El encargo ahora le pide hacer todo él, sin delegar ni esperar a otros agentes, y no recorrer `node_modules`, `.git` ni carpetas generadas.
- `office-agents.sh check` (script versión 4) avisa si Antigravity CLI es anterior a la 1.3.6, que arregla los subagentes que se quedaban esperando para siempre, y dice cómo actualizarlo.
- Pruebas nuevas en `tests/run-external.test.sh` y `tests/office-agents.test.sh`.

## [0.35.4] - 2026-10-28

### Corregido

- **Gemini no podía hacer los encargos** (`office` 0.33.4). El encargo le decía que los archivos de las skills del rol estaban en la caché de plugins de Claude Code, fuera del proyecto. En modo sin pantalla, Antigravity niega cualquier lectura fuera del proyecto, y el encargo terminaba sin respuesta ("read_file auto-denied"). Ahora el puente copia esas skills dentro de la corrida (`.office/runs/<corrida>/skills/`) y el encargo apunta a la copia.
- **El puente podía usar instrucciones viejas de un rol.** Cuando la caché de Claude Code tiene varias versiones de un departamento, elegía la carpeta modificada más recientemente, que podía ser una versión vieja. Ahora elige la versión más nueva por número.
- Pruebas: 4 nuevas en `tests/run-external.test.sh` (la copia de las skills y la elección de versión en una caché con dos versiones).

## [0.35.3] - 2026-10-28

### Corregido

- **Codex y Gemini en Windows** (`office` 0.33.3), en el puente (`run-external.sh`):
  - **Codex** no podía leer el proyecto: con su sandbox apagado, que es como viene en Windows, rechazaba hasta `rg --files` con "blocked by policy". Ahora el puente lo prende en modo `unelevated` (`-c windows.sandbox="unelevated"`), que no pide permisos de administrador. `OFFICE_CODEX_ARGS` va después y lo puede cambiar.
  - **Rutas:** en Windows, Codex y Antigravity reciben la carpeta del proyecto, la del reporte y las de las skills en formato de Windows (`C:/dev/app`), no en el de Git Bash (`/c/dev/app`).
  - **Gemini:** en modo sin pantalla, Antigravity rechaza solo cualquier comando, aunque sea para listar una carpeta. El encargo ahora le pide leer, listar y buscar con sus herramientas de archivos, y el puente le pasa la carpeta del proyecto actual con `--add-dir` si la versión de `agy` lo permite.
- Pruebas: 14 nuevas en `tests/run-external.test.sh`, que simulan Windows con `OFFICE_OS`.

## [0.35.2] - 2026-10-28

### Cambiado

- **El CEO es joven** (`office` 0.33.2). En la vista 3D ya no es un señor pelado de barba gris con un tono de piel al azar: tiene pelo castaño corto, sin barba y la misma piel clara que en la vista clásica. En la vista clásica tampoco tiene canas.

## [0.35.1] - 2026-10-28

### Corregido

- **Las teclas 1 a 4 vuelven a cambiar la nitidez de la vista 3D** (`office` 0.33.1). El prototipo las tenía, pero no habían pasado a la página. Van de 1 (lo más nítido) a 4 (el píxel más grueso), no se activan mientras escribís en un campo y la página recuerda la elección.

## [0.35.0] - 2026-10-28

### Agregado

- **Las vistas previas de la tienda, en 3D** (`office` 0.33.0), última parte de la tienda en 3D.
  - Con la vista 3D, cada artículo de la tienda muestra el mismo modelo que va a aparecer en la oficina, con la misma luz y el mismo pixel art, en vez del dibujo de la vista clásica.
  - Los muebles se ven sobre un piso a su medida; los cuadros, colgados en una pared; los pisos y las pinturas, como un rincón de la oficina; los adornos de techo, en un tramo del pasillo; y la ropa, puesta en un maniquí que muestra el cuerpo entero, la cabeza o el cuello según la prenda.
  - Cada vista previa se arma una sola vez. Si la vista 3D todavía no cargó o algo falla, queda la vista previa clásica.

## [0.34.0] - 2026-10-28

### Agregado

- **La ropa, en 3D** (`office` 0.32.0), cuarta parte de la tienda en 3D.
  - Las 16 prendas: buzo, camisa con corbata, chomba, polera, saco, chaleco, cárdigan, guardapolvo, remera a rayas, camisa hawaiana, campera de jean, suéter navideño, remera con corazón, traje de gala, armadura y traje espacial, cada una con su tela, sus mangas y sus detalles.
  - Los 20 gorros (gorra, lana con pompón, galera, cowboy, corona, casco vikingo, chef, orejas de gato, cumpleaños, boina, mago, casco de obra, flor, paja, auriculares gamer con luz, aureola, casco de astronauta y laureles), las 7 cosas de la cara (anteojos de sol y de corazón, monóculo, bigote, antifaz, parche y visor) y los 7 collares (bufanda, moño, perlas, medalla, pañuelo, collar de flores y diamantes).
  - Con un gorro grande, el pelo de arriba no asoma. Al comprar, el personaje se vuelve a vestir en el momento.

## [0.33.0] - 2026-10-28

### Agregado

- **Cuadros y muebles grandes, en 3D** (`office` 0.31.0), tercera parte de la tienda en 3D.
  - Los 19 cuadros y adornos de pared usan el pixel art de la vista clásica: cuelgan de la pared en las oficinas de arriba y quedan parados sobre el tabique en las de abajo. Los que se mueven (reloj, neón, guirnalda, pantalla) se mueven.
  - Los 25 muebles grandes tienen su modelo: biblioteca, sofá, arcade, acuario, heladerita, metegol, máquina expendedora, piano, puf, ficus, archivero, pizarra, ping-pong, tele con consola, cafetera, telescopio, cama con perro, busto, batería, fuente, cohete, pool, máquina de pochoclo, holograma que gira y robot asistente.
  - **La gente usa lo comprado**: en los ratos libres alguien va a jugar al arcade, al metegol o al ping-pong, toca el piano o la batería, mira el acuario o el telescopio, o se tira en el sofá o el puf, cada uno con sus frases. En las dos vistas.

## [0.32.0] - 2026-10-28

### Agregado

- **El pasillo y lo chico de la tienda, en 3D** (`office` 0.30.0), segunda parte de la tienda en 3D.
  - El pasillo arranca básico: piso de madera, una cafetera de filtro, un bidón de agua y un baño con cubículos grises y una pileta simple. Quedan fijos el matafuegos, los tachos y el tablero.
  - Lo que se compra para el pasillo se ve en 3D: los 12 artículos contra los bordes (máquina expendedora, dispensador, banco, perchero, buzón, cartel de bienvenida, tele del sprint, casillero, fotocopiadora, máquina de chicles, sillón y cabina telefónica), las 6 alfombras (las animadas se mueven) y los 6 adornos del techo (guirnaldas, banderines, lámparas, plantas colgantes, tubo de neón y bolas de espejos que giran).
  - Las 25 plantas y adornos chicos, en el pasillo y en las oficinas. El gato, el perro y el robot comprados duermen en su lugar y salen a pasear.
  - **Servicios**, una categoría nueva con mejoras que van siempre al pasillo: la cafetera (de cápsulas, espresso y barra de café), el agua (dispensador frío y calor, heladera de bebidas y fuente) y el baño (renovado, moderno y de lujo). Se ven en las dos vistas, y cada mejora suma frases ("¡Qué crema tiene!", "¡Qué lujo este baño!").
  - Quien va a la máquina expendedora o al dispensador comprados se para enfrente de ellos en 3D.

## [0.31.0] - 2026-10-28

### Cambiado

- **La tienda amuebla la oficina 3D** (`office` 0.29.0), primera parte. La oficina 3D arranca básica, como la clásica: piso de cemento, paredes lisas, mesas plegables y sillas de plástico. Lo comprado para cada oficina se ve en 3D:
  - Pisos y pintura, con el mismo pixel art de la vista clásica como textura (los animados, como el piso de luces y la pared de pantallas, se mueven).
  - Los 11 escritorios (clásico, moderno, de vidrio, industrial, gamer con luz, de mármol, retro, escandinavo, ejecutivo, flotante y de oro) y las 8 sillas (de oficina, gamer, ergonómica, de cuero, de madera, huevo, trono y masajeadora), cada uno con su modelo.
  - El equipamiento de cada departamento: la tele y la credenza de Reuniones, las pizarras, los racks, los discos de base de datos, el globo y la vitrina de QA.
  - Cuadros, plantas, adornos, muebles, ropa y lo del pasillo se suman en los próximos cambios.

## [0.30.1] - 2026-10-28

### Corregido

- **Detalles de la vista 3D** (`office` 0.28.1):
  - La foto del "Cierre del día" sale de la vista 3D, con los carteles y las burbujas; antes salía vacía o vieja.
  - Las mascotas compradas (gato, perro, robot) también salen a pasear en 3D.
  - El aviso "¿trabado? N min sin novedades" aparece arriba de quien lleva 8 minutos sin novedades, como en la vista clásica. Los cartelitos de arriba de la cabeza ya no se pisan.
  - Con "reducir movimiento" en el sistema, la gente aparece donde va sin caminar, y no hay balanceo ni pantallas que corren.
  - El cielo de las ventanas cambia con la hora aunque la página quede abierta todo el día.

## [0.30.0] - 2026-10-28

### Agregado

- **Baño en la oficina** (`office` 0.28.0), al final del pasillo: dos cubículos con inodoro y puerta, lavamanos con espejo y secador, tacho, planta y su cartel en la puerta.
  - En los ratos libres alguien va al baño: avisa ("Ya vuelvo"), entra a un cubículo libre (la puerta se cierra y el cartelito pasa a rojo), sale, se lava las manos con alguna frase y vuelve. Con el sonido prendido, se escucha la descarga.
  - Si están los dos ocupados, espera en la puerta ("¿Falta mucho?") y se vuelve.
  - Si lo llaman a trabajar mientras está adentro, el cubículo queda libre.
  - En la vista clásica camina hasta el final del pasillo y, mientras está en el cubículo, no se ve.
- **La rueda acerca hacia el mouse** en la vista 3D: el punto del piso bajo el puntero queda quieto.

## [0.29.0] - 2026-10-28

### Agregado

- **La oficina en pixel art 3D** (`office` 0.27.0). Es la vista nueva del observer: three.js con cámara isométrica, dibujada a baja resolución y con contornos, con sombras y luz por las ventanas.
  - Va sincronizada con la consola: copia el mismo estado que la vista clásica (quién trabaja y en qué, quién camina hacia quién, qué se dicen, resultados, pizza, torta, corte de luz y tablero). La demo también se ve en 3D.
  - Muebles KayKit Furniture Bits (CC0, Kay Lousberg) y personajes chibi hechos acá, con la cara en pixel art que parpadea y habla, peinados y ropa según el rol.
  - Nombres al azar para cada empleado, distintos en cada sesión. El CEO es el dueño del ticket: su nombre de pila sale de `git config user.name` (el evento de sesión ahora trae `user`).
  - El PM tiene su escritorio en Reuniones y espera ahí.
  - Burbujas legibles con la carita de quien habla, qué está haciendo cada uno y su resultado arriba de la cabeza; nombre y rol al pasar el mouse; tocar a alguien abre su ficha (con su nombre).
  - Se acerca con la rueda, se mueve arrastrando y el doble click vuelve a la vista general. En "Ajustes" se puede volver a la vista clásica, que sigue mostrando lo comprado en la tienda (la tienda en 3D viene después). Sin WebGL, queda la clásica.
  - three.js (MIT) y los muebles van dentro de la página; `observer/tools/vendor.mjs` los regenera.
- **Más vida en los ratos libres**, en las dos vistas: más charlas, ir al dispensador de agua (a veces de a dos), mirar por la ventana, buscar algo en la impresora y regar las plantas, con sus frases.

## [0.28.1] - 2026-10-28

### Corregido

- **Las compras se quedaban en Reuniones y en el PM** (`office` 0.26.1). Si no se elegía oficina ni empleado en la tienda, todo iba a Reuniones y al PM. Ahora la tienda viene en "Automático" y reparte: cada artículo va a la oficina con lugar que menos cosas tiene, y la ropa, a quien menos lleva puesto. Elegir una oficina o un empleado sigue mandando todo ahí, y tocar a alguien en la oficina con la tienda abierta elige a esa persona y su oficina.

## [0.28.0] - 2026-10-28

### Agregado

- **El pasillo en la tienda** (`office` 0.26.0). Nueva categoría Pasillo, con artículos que siempre van ahí:
  - Contra los bordes, sin cortar el paso (10 lugares): máquina expendedora, dispensador de agua, banco y sillón de espera, perchero, buzón de sugerencias, cartel de bienvenida, tele del sprint, casillero, fotocopiadora, máquina de chicles y cabina telefónica.
  - La alfombra del medio: larga, a rayas, a cuadros, línea de señalización, alfombra roja o camino de luces.
  - Del techo: guirnalda larga, banderines, lámparas, plantas colgantes, tubo de neón o bolas de espejos.
  - El pasillo también acepta cualquier piso del catálogo y pasa de 8 a 12 lugares para plantas y adornos chicos.
  - Quien está libre a veces va a la máquina expendedora, a la de chicles o al dispensador, y vuelve con algo.

## [0.27.0] - 2026-10-28

### Cambiado

- **Observer en una sola pantalla** (`office` 0.25.0). La oficina ocupa toda la ventana y se ajusta a su tamaño sin deformarse; la página ya no hace scroll.
  - Arriba a la derecha hay botones para el equipo, la actividad (con las novedades sin leer), los tokens, la tienda (con el nivel y el saldo), el cierre del día y los ajustes (avisos, sonido, en vivo o demo y los controles de la demo).
  - Cada botón abre un panel lateral con pestañas. En una pantalla ancha, la oficina se achica a su lado y sigue a la vista. Se cierra con Esc o con la ✕.
  - Tocar un empleado abre su ficha. Si la tienda está abierta, la compra pasa a ser para él.
  - El aviso de la demo se puede cerrar, y la pista de abajo se va con el primer click.

## [0.26.0] - 2026-10-27

### Agregado

- **Observer: ícono en la pestaña del navegador** (`office` 0.24.0). Es un monitor en pixel art con los colores de la oficina, en SVG dentro de la página, así funciona abierta desde el disco. Mientras hay un aviso sin ver, el ícono muestra un punto rojo.

## [0.25.1] - 2026-10-27

### Cambiado

- **Observer más rápido en sesiones largas** (`office` 0.23.1): con cada evento nuevo, la página procesa solo lo que llegó en lugar de rehacer el registro entero. Con 3000 eventos llegando de a diez, pasa de unos 535 ms a 14 ms. Rehace todo solo si cambia la sesión, si el archivo empieza de nuevo o si llega otro evento de sesión.
- **La página del observer se arma desde partes:** `plugins/office/observer/src/` tiene la página, los estilos y el script en ocho partes (mundo, estado, dibujo, catálogo, tienda, vida, en vivo y panel). `build.sh` las junta en el mismo `index.html` de siempre: con `file://` el navegador no deja cargar módulos de otros archivos. `tests/observer.test.sh` falla si `index.html` no está al día. El resultado es idéntico byte a byte al archivo anterior.
- Pruebas: procesar solo lo nuevo da lo mismo que procesar todo, y `build.sh --check`.

## [0.25.0] - 2026-10-27

### Agregado

- **Observer: la vida en la oficina** (`office` 0.23.0).
  - **Cierre del día:** un botón abre el resumen de la sesión con la foto de la oficina, la duración, los tokens, el nivel, las compras, las fallas, el PR, el empleado del mes, las pizzas y los logros. Se puede descargar como imagen.
  - **Empleado del mes:** un cuadro en Reuniones con el retrato del que más pizzas ganó en la sesión.
  - **Logros:** trece logros que suman tokens al saldo de la tienda (no al nivel). Se ven como insignias en la tienda y se anotan en la actividad.
  - **Eventos al azar:** un cumpleaños por sesión, con torta en el escritorio y compañeros que van a saludar; un corte de luz cuando el tester falla tres veces seguidas; y las mascotas compradas salen a pasear por el pasillo.
  - **Sonidos opcionales,** apagados por defecto y sintetizados en el navegador, sin archivos: teclado, cafetera, timbre del repartidor, nivel, logro, cumpleaños y apagón.
- Pruebas de todo esto en `tests/observer.test.sh`. Las pruebas de la página ahora corren sin "reducir movimiento", así que también se prueban las animaciones.

### Cambiado

- Observer: Reuniones tiene un lugar menos en la pared para cuadros, porque ahí va el empleado del mes.

## [0.24.0] - 2026-10-27

### Agregado

- **Observer: tablero del ticket en el pasillo** (`office` 0.22.0). El pizarrón del pasillo muestra el ticket, la rama y tres luces: el último resultado del tester, el último veredicto de QA y el PR. Al tocarlo se abre en grande, con el link del PR. La actividad avisa cuando se abre o se mergea el PR.
- `observer.sh` escucha PostToolUse de Bash, solo para `gh pr create` y `gh pr view`: anota el número, el link y el estado del PR.
- Pruebas del evento del PR y del tablero en `tests/observer.test.sh`.

## [0.23.0] - 2026-10-27

### Agregado

- **Observer: avisos al CEO** (`office` 0.21.0). Cuando el PM responde, Claude Code pide un permiso o un agente parece trabado, la pestaña en segundo plano hace parpadear su título y, con el botón "Avisos" activado, muestra una notificación del sistema.
- **Observer: agentes trabados.** Un agente que trabaja y pasa 8 minutos sin usar herramientas aparece con un globo de "¿trabado?", con los minutos en su ficha y un aviso en la actividad con lo último que hizo.
- **Observer: contra la sesión anterior.** Lee `events.prev.js` y muestra la diferencia de tokens, fallas del tester y tareas con la sesión anterior.
- Pruebas de estos casos en `tests/observer.test.sh`.

### Corregido

- Observer: cuando Claude Code retomaba una sesión o compactaba la conversación, la oficina volvía a cero (tokens, actividad y fichas). Ahora la sesión empieza en su último inicio o `/clear`, y retomar o compactar solo actualiza sus datos.

## [0.22.0] - 2026-10-27

### Agregado

- **Observer: pizza de compensación** (`office` 0.20.0). Cuando el PM le entrega un informe al CEO, el empleado que más tokens gastó en ese encargo (nunca el PM ni el CEO) recibe una pizza: entra un repartidor por el pasillo, se la lleva al escritorio, el ganador festeja y la pizza queda abierta en su escritorio, terminándose de a poco. La actividad lo anota: "El trabajo extra se paga con pizza". En la demo pasa al final de cada informe.
- Prueba de la pizza en `tests/observer.test.sh`.

## [0.21.0] - 2026-10-27

### Agregado

- **Observer: la oficina crece con los tokens** (`office` 0.19.0). Cada sesión de Claude Code es una partida nueva: la oficina empieza básica, con piso de cemento, mesas plegables y sillas de plástico, y se amuebla con lo que el CEO compra en la tienda, debajo de la oficina.
  - La moneda son los tokens que gastó la sesión; lo comprado se descuenta del saldo. El nivel, del 1 al 10, sube con el total gastado y nunca baja.
  - Catálogo general de casi 3.000 artículos, armados con unos 160 tipos y sus variantes: escritorios, sillas, pisos y pintura de cada oficina; cuadros, plantas, muebles y adornos en los lugares libres de la pared y del piso, algunos animados (acuario, arcade, reloj, neón, robot); el equipamiento de cada departamento; y ropa, gorros, anteojos y collares para cada empleado, el PM y el CEO.
  - Cada partida trae una vitrina distinta, elegida al azar: unos 90 artículos, entre 9 y 14 por nivel. Se ven los del nivel actual y un adelanto de los dos que siguen.
  - Las compras van a la oficina o al empleado elegidos en la tienda (o a los del empleado seleccionado) y se guardan en el almacenamiento de la pestaña, por partida, para no perderlas al recargar.
  - En la demo, el CEO compra solo cada tanto, hasta que alguien compra a mano.
- Pruebas de la tienda en `tests/observer.test.sh` (con node): el catálogo, la vitrina de cada partida, el dibujo de todos los tipos y las compras de la demo.

### Cambiado

- Observer: la decoración fija de cada departamento y las plantas del pasillo pasan a ser artículos de la tienda. Las personas sentadas muestran las piernas debajo de las mesas sin frente.

## [0.20.0] - 2026-10-27

### Agregado

- **Observer: leer en grande** (`office` 0.18.0). En la ficha de cada empleado están su encargo y su última respuesta, y debajo, los textos anteriores (encargos, respuestas y mensajes con el PM o el líder). Al tocarlos, o al tocar un ítem de la actividad, el texto se abre en grande en la página, con títulos, listas, tablas y código. Funciona en el teléfono, se cierra con Esc o tocando afuera, y la demo trae textos de ejemplo.
- El hook `observer.sh` guarda el texto completo, hasta 4000 caracteres, de cada encargo (`prompt`), de la respuesta de cada agente (`text` en `stop`), de los mensajes entre el PM y los líderes (`body`) y de la respuesta del PM al CEO (`text` en `turn_end`; si el evento no la trae, la saca de la transcripción, sin los subagentes). Lo que sobra se corta y se marca con `[…]`. Sigue sin guardar lo que escribe el CEO ni el contenido de los archivos.
- Pruebas de los textos completos en `tests/observer.test.sh`.

### Cambiado

- Observer: el panel solo se vuelve a pintar cuando cambia, para no reemplazar un botón mientras se lo toca.

## [0.19.0] - 2026-10-27

### Agregado

- **El PM confirma el modo equipos al empezar** (`office` 0.17.0): hook SessionStart `teams-check.sh`. Si la configuración de la oficina tiene `"teams": true` pero la sesión arrancó sin `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`, le avisa al PM qué falta: correr `office-agents.sh teams on` o, si el flag ya está en los settings, reiniciar Claude Code. Si todo está bien o el modo está apagado, no imprime nada. El PM revisa además que la herramienta Agent acepte `name` y, si algo falla, se lo dice al CEO en su primera respuesta y trabaja en el modo de siempre.
- Pruebas del hook en `tests/office-agents.test.sh`.

### Cambiado

- README: el estado dice "en desarrollo activo (versiones 0.x)" con un link al registro de cambios, en lugar de "v0.1 en construcción".

## [0.18.1] - 2026-10-27

### Corregido

- Modo equipos: el developer y el tester de cada departamento (`dept-backend` 0.3.1, `dept-frontend` 0.4.1, `dept-database` 0.2.1, `dept-scraper` 0.2.1, `dept-devops` 0.3.1) ya no dicen que solo los activa el PM: reciben encargos del PM o del líder de su departamento y le reportan a quien les encargó el trabajo.
- Observer en el modo equipos (`office` 0.16.1): Claude Code identifica al líder como `<área>-lead` (por ejemplo `backend-lead`) en `agent_type` y `from_type`, no como `dept-<área>:lead`. La página ahora reconoce ese formato: con varios líderes activos, el aviso de "reporte listo" se le atribuye a su líder y el PM va a buscarlo, y las herramientas del líder aparecen en su escritorio.
- Resumen de tokens (`token-report.sh` versión 2): reconoce al líder como `<área>-lead`, y cada tarea queda con su líder y su encargo aunque haya varios líderes.
- Pruebas del formato `<área>-lead` en `tests/observer.test.sh`.

## [0.18.0] - 2026-10-26

### Agregado

- **Consumo de tokens en el informe del PM** (`office` 0.16.0): skill `usage` con el script `token-report.sh`. Del registro del observer arma una tabla de tokens por tarea de cada agente (proveedor, tarea, resultado y tokens; en los roles por Codex o Gemini, separa lo del proveedor y lo del puente), el total por agente con el promedio por tarea, y el total de la sesión por proveedor con el PM aparte. No llama a ningún modelo. El PM la agrega al final de cada informe al CEO, y el CEO la puede pedir con `/office:usage` (con `--prev`, la sesión anterior).
- Pruebas del resumen en `tests/observer.test.sh`.

## [0.17.2] - 2026-10-26

### Corregido

- Observer en el modo equipos (`office` 0.15.2): el PM ya no aparece hablando con el developer o el tester de un departamento que tiene líder. Si el encargo al developer o al tester llega de un compañero de equipo que la página no conocía (con un `agent_id` desconocido o sin él), ahora se le atribuye al líder del departamento, igual que el resultado del developer o del tester. El PM solo habla con los líderes; los líderes, con su gente.

## [0.17.1] - 2026-10-26

### Corregido

- `/office:observer` en WSL (`office` 0.15.1): abre la página con el navegador de Windows y da el link que ese navegador puede abrir (`file://wsl.localhost/<distro>/...`, o `file:///C:/...` si el proyecto está en el disco de Windows). Antes daba la ruta `/home/...`, que Windows no encuentra.
- La skill `observer` aclara que no hace falta abrirla en cada sesión: la pestaña puede quedar abierta y toma sola la sesión nueva.

## [0.17.0] - 2026-10-26

### Agregado

- **Modo equipos, opcional: un líder por departamento.** Agente `lead` en cada departamento (`dept-backend` 0.3.0, `dept-frontend` 0.4.0, `dept-database` 0.2.0, `dept-scraper` 0.2.0, `dept-devops` 0.3.0), en Sonnet. El PM le pasa el encargo al líder; el líder lo reparte entre su developer y su tester (por el puente si el rol va en Codex o Gemini), manda las fallas del tester de vuelta al developer (máximo 3 vueltas) y le entrega al PM un reporte en `.office/reports/` con qué se hizo, archivos, calidad, qué necesitan otros departamentos, acciones requeridas y pendientes. Usa los agent teams de Claude Code, que son experimentales y gastan más tokens. Sin activarlo, la oficina trabaja como siempre.
- `office-agents.sh teams on|off` (`office` 0.15.0, script versión 3): activa o desactiva el modo equipos para el equipo o, con `--local`, solo para vos. Anota `"teams"` en la configuración y `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` en el `env` de `.claude/settings.json` (o `settings.local.json`). `show` muestra el modo.
- PM: sección "Modo equipos" (crea a los líderes como compañeros de equipo, lee sus reportes, les responde las aprobaciones, les devuelve los bloqueantes de QA) y las herramientas de equipo (`SendMessage` y las de tareas).
- Observer: anota los encargos de los líderes, los mensajes entre el PM y los líderes, y los eventos TeammateIdle, TaskCreated y TaskCompleted.
- **Observer con más vida:** los líderes en cada departamento; la gente se levanta y camina a hablar con su líder; el tester le lleva la falla al developer, que se rasca la cabeza; quien pasa los tests festeja; el PM va a buscar el reporte a cada departamento que termina; con dos QA o más, debaten sus hallazgos frente a la pizarra; el PM espera en el pasillo, al lado de la puerta de Reuniones, y entra cuando el CEO lo llama (cuando le escribís); en los ratos libres alguien va por un café, se estira o charla con alguien libre de su departamento o de otro, con más de 100 conversaciones distintas. Las animaciones salen solo de los eventos nuevos. La demo muestra el flujo con líderes y el debate de los QA.

### Cambiado

- Observer: los escritorios de cada departamento suben para dejar lugar al líder.
- Arquitectura: los agent teams pasan de "descartados" a modo opcional.

## [0.16.0] - 2026-10-26

### Agregado

- Skill `update` (`office` 0.14.0): `/office:update` deja en `.claude/` del proyecto, y si el CEO quiere en el Escritorio, el script `update-office.sh` con sus lanzadores de doble click: `update-office.cmd` (Windows) y `update-office.command` (macOS). Con un click actualiza el marketplace y todos los plugins de dev-office instalados en la computadora: los de usuario una vez, y los de proyecto en la carpeta de cada proyecto donde estén (los lista `claude plugin list --json`). Saltea los proyectos que ya no existen y no toca plugins de otros marketplaces. Después refresca en cada proyecto los scripts que la oficina copió en `.claude/` si hay una versión más nueva y muestra las versiones antes y después.
- Pruebas: `tests/update-office.test.sh` (con un `claude` falso), también en el CI.

### Cambiado

- `office-setup`: ofrece dejar el botón de actualización al terminar.
- `.gitattributes`: los `.command` van con finales de línea LF.

## [0.15.0] - 2026-10-26

### Agregado

- **Observer en pixel art** (`office` 0.13.0): una página local que muestra la oficina en vivo. Las ocho oficinas con sus empleados en pixel art de 32 bits (cara, peinado, ropa y accesorios por rol, gestos según el estado), el PM caminando hacia el departamento al que le encarga trabajo, y para cada empleado su proveedor (Claude, Codex o Gemini), modelo, tarea, la herramienta que está usando, su resultado y sus tokens. Debajo: tokens totales y por proveedor, quién trabaja, tiempo de la sesión, fallas del tester, el recorrido de la sesión, la ficha del empleado con su retrato y la actividad. Los departamentos sin instalar se ven apagados. Sin actividad, muestra una demo.
- Hook `observer.sh`: anota los eventos de la sesión en `.office/observer/events.js` (encargos, herramientas, veredictos, avisos y tokens exactos leídos de las transcripciones). No imprime nada, no llama a ningún modelo y nunca bloquea. Se apaga con `OFFICE_OBSERVER=off`.
- El puente (`run-external.sh`) anota el inicio y el fin de cada encargo a Codex o Gemini, con los tokens que informe el CLI.
- Skill `observer`: `/office:observer` copia la página al proyecto y la abre en el navegador, en Windows, macOS y Linux.
- Pruebas: `tests/observer.test.sh`, también en el CI.

### Quitado

- La recomendación de agents-observe en la instalación: el observer propio lo reemplaza, sin Docker.

## [0.14.0] - 2026-10-26

### Agregado

- **Proveedores por rol** (`office` 0.12.0): cada rol de la oficina lo puede hacer Claude, Codex o Gemini, con modelo opcional (`codex:gpt-6.1-sol`, `claude:opus`). Se configura por proyecto en `.claude/office-agents.json` (el del equipo) y `.claude/office-agents.local.json` (el personal, que manda rol por rol). Un rol sin configurar sigue en Claude con el modelo de siempre.
- **Modelos a la par de Claude:** cada rol usa en Codex o Gemini el modelo del mismo nivel que su agente de Claude, con razonamiento medio. Nivel Opus (QA, arquitectos y asesores del PM): `gpt-6-astra` y `gemini-4-argon`. Nivel Sonnet (developers, testers y designer): `gpt-6.1-sol` y `gemini-3.8-flash`. El proyecto puede cambiar la tabla y el razonamiento con `office-agents.sh tier`; un rol con modelo propio no la usa.
- **Gemini con Antigravity CLI** (`agy`) y la cuenta de Google, porque Gemini CLI ya no atiende cuentas personales.
- Skill `office-agents`: instala en el proyecto el script de configuración `.claude/office-agents.sh` (menú interactivo y comandos `show`, `roles`, `set`, `reset`, `get`, `models`, `tier`, `model`, `effort` y `check`) y `.claude/office-agents.cmd` para usarlo desde CMD o PowerShell en Windows. `check` verifica que los CLIs estén instalados y con sesión, que Codex sea 0.153.0 o más nuevo si se usa GPT-6 Astra y que la cuenta de Google tenga los modelos de la tabla (`agy models`).
- Agente `external` (Sonnet), el puente a Codex y Gemini, y skill `external-agents` con el script `run-external.sh`:
  - arma el prompt con las reglas de la oficina para el proveedor, las instrucciones del agente del rol, las skills que usa y el encargo;
  - corre `codex exec` (sandbox `workspace-write`, sin pedir aprobación) o `agy -p` (`--mode accept-edits`, leyendo el encargo de un archivo), con el modelo y el razonamiento del nivel del rol y tope de tiempo (`OFFICE_EXTERNAL_TIMEOUT`, 540 segundos);
  - antes, no corre nada en una rama protegida; después, marca si tocó secretos, claves o lockfiles, si escribió fuera de lo que permite el rol, si commiteó (y revisa los archivos del commit) o si cambió de rama;
  - el puente verifica: typecheck, lint y tests en un developer (con una vuelta de corrección como máximo) y el resultado real en un tester.
- **Asesores del PM:** el PM sigue siendo Claude, pero si `pm` tiene proveedores configurados, les pide una segunda opinión (en solo lectura) antes de presentar un plan que no es trivial o un diseño, y le muestra al CEO en qué coinciden y en qué no.
- **QA con varios proveedores:** revisión independiente, una ronda de validación cruzada (confirmado, refutado o sin verificar) y consolidación del PM. Lo refutado con pruebas queda en disputa, nunca es bloqueante y va al CEO con los dos argumentos.
- Guía `docs/providers.md`: qué se puede configurar, el valor por defecto (todo en Claude), los modelos por nivel, cómo instalar y configurar cada proveedor, cómo trabajan el puente, el QA con varios proveedores y los asesores, qué hacer si algo sale mal y los límites.
- Pruebas: `tests/office-agents.test.sh` y `tests/run-external.test.sh` (con CLIs falsos de `codex` y `agy`), también en el CI.

### Cambiado

- `pm`: lee la configuración de proveedores antes de encargar, activa al puente para Codex y Gemini, frena y le pregunta al CEO si un proveedor no está disponible o si rompió una regla, e incluye los proveedores en el plan y en el informe.
- `qa`: modo validación para revisar los hallazgos de otro QA.
- Todos los agentes de Claude declaran `effort: medium`, para que el razonamiento quede parejo con Codex y Gemini aunque la sesión use otro nivel. Claude Code lee ese campo en los agentes, pero todavía no lo documenta. Versiones: `dept-backend` 0.2.2, `dept-frontend` 0.3.1, `dept-database` 0.1.2, `dept-scraper` 0.1.3, `dept-devops` 0.2.1.
- `office-setup`: ofrece configurar los proveedores por rol, agrega `.office/` y la configuración personal a `.gitignore` y permite `office-agents.sh show` y `check`.

## [0.13.0] - 2026-10-22

### Agregado

- Skill `handoff-ticket` en `office` (0.11.0): cuando un cambio obliga a otro equipo a adaptarse (por ejemplo, el backend cambió la API y el front web o la app móvil no se tocaron en esa rama), busca en Jira el ticket de cada equipo afectado: los vinculados al ticket de origen, los de la misma épica con el componente, etiqueta o prefijo del equipo, y por texto. Al elegido le agrega a la descripción una sección "Cambios de API desde PROJ-123" (qué cambió, endpoints, qué tiene que hacer el equipo, compatibilidad y colecciones de Postman) y un comentario corto, y lo vincula con el de origen. Si no hay ticket, propone crearlo en la misma épica. Antes de escribir le muestra el texto al CEO y, si el ticket no tiene responsable, le pregunta a quién se asigna. No cambia el estado de esos tickets. Se usa como `/office:handoff-ticket` o desde `open-pr`.

### Cambiado

- `open-pr`: después de abrir el PR, si la rama cambia algo que usa otro equipo, avisa con `handoff-ticket`. No lo hace en el PR de una épica completa ni en el segundo PR de un hotfix.
- `pm`: avisar a los otros equipos es la tercera excepción a "en Jira solo leés", siempre con confirmación del CEO; el informe dice qué equipos tienen que adaptarse.
- `office-setup`: en la parte de Jira pregunta qué clientes usan la API, cómo se reconocen sus tickets y qué tipo de ticket usan.
- `developer` (`dept-backend` 0.2.1): la sección "Cambios en la API" de su reporte dice, por endpoint, qué cambia para quien lo usa, si rompe a los clientes actuales y qué tienen que hacer.

## [0.12.0] - 2026-10-22

### Agregado

- `dept-backend` (0.2.0): skill `api-collection`. Colecciones de Postman (formato v2.1) en `docs/api/` o la carpeta que diga el `CLAUDE.md` del proyecto, con entornos compartidos (`environments/`), autorización a nivel colección, un script de login que guarda los tokens y un README para importarlas:
  - **La del proyecto**, una sola, con toda la API (REST y GraphQL) ordenada por recurso, variables para encadenar requests y ejemplos de respuesta. Si no existe, se genera completa leyendo el código; después se actualiza solo lo que cambia.
  - **Una por épica** (`docs/api/epics/PROJ-100-<resumen>.postman_collection.json`), con los flujos de la épica en orden, cada paso encadenado al siguiente y con su test, para correrlos con el Collection Runner. Se crea con el primer ticket de la épica que toca endpoints y, cuando la épica se integra, queda como prueba de regresión.
  - Cuando cambia un endpoint, se actualizan la del proyecto, la de la épica del ticket y cualquier otra que lo use.
  - WebSocket, gRPC, SSE y subscriptions quedan documentados en el README.
- Script `check-collection.sh` (en la skill): revisa la colección del proyecto y las de épica: que haya una sola del proyecto, el formato v2.1, un `_postman_id` distinto por colección, nombres repetidos, URLs sin `{{baseUrl}}`, secretos escritos (variables, autorizaciones, headers `Authorization` y JWT pegados), que cada paso de una épica tenga su script de test y que las variables estén declaradas en todos los entornos. Con `--fix` deja un formato fijo (claves ordenadas, sangría de 2, LF) para que los diffs entre ramas sean chicos. Pruebas en `tests/api-collection.test.sh` y en el CI.

### Cambiado

- `developer` (backend): si toca endpoints, operaciones de GraphQL o la autenticación, actualiza las colecciones (la del proyecto, la de la épica y las que usen el endpoint) en el mismo encargo y lo informa en su reporte.
- `tester` (backend): revisa las colecciones con el script, las compara con el código y lee los flujos de la épica de punta a punta; que falte un endpoint es una falla.
- `architect` (backend): avisa en el diseño si cambia la autenticación o hacen falta variables nuevas, describe los flujos principales de la épica e incluye las colecciones en el plan.
- `pm` (`office` 0.10.0): las colecciones son parte del criterio de terminado de todo encargo que toque endpoints; le pasa la épica del ticket al backend, le da al frontend las rutas de las colecciones, puede encargar la del proyecto completa cuando el CEO la pide y las incluye en el informe.
- `qa`: revisa que las colecciones no tengan secretos ni datos reales, que coincidan con los contratos y que los tests de los flujos fallen cuando el flujo se rompe.
- `office-setup`: pregunta si el proyecto quiere las colecciones, su carpeta, entornos y autorización, y propone la sección "Colección de API" del `CLAUDE.md`.

## [0.11.0] - 2026-10-20

### Cambiado

- `start-ticket` (`office` 0.9.0): al crear o retomar la rama, pasa el ticket a "en curso" en Jira sin preguntar (el estado que defina el flujo del proyecto, o el primero de la categoría "en curso"). No lo mueve si ya está en ese estado o en uno posterior, si es una épica o si está asignado a otra persona (en ese caso avisa).
- `open-pr`: al abrir el PR, pasa el ticket a revisión sin preguntar aunque el proyecto no defina el estado: busca uno de revisión por su nombre. Si no lo encuentra o hay más de uno, no pregunta: lo dice en el cierre.
- `pm`: las dos transiciones automáticas son la excepción a "en Jira solo leés".
- `office-setup`: pregunta los nombres exactos de los estados de "en curso" y de revisión para dejarlos en el flujo del proyecto.

## [0.10.0] - 2026-10-17

### Agregado

- `dept-frontend` (0.3.0): skill `design-intake`. Lee un diseño que ya existe (imágenes en `docs/design/references/` o links de Figma) y lo convierte en una especificación con textos exactos, estilos asociados a los tokens del proyecto (lo aproximado, marcado) y la lista de lo que el diseño no define.
- `designer`: distingue entre diseño propio y diseño entregado; con diseño entregado traduce sin proponer otra experiencia. Puede leer Figma con las herramientas de solo lectura del servidor MCP `figma`, cuidando el límite de llamadas.
- `developer` (frontend): compara lo que construye con las imágenes de referencia de la especificación.
- `pm` (`office` 0.8.0): si el CEO pega imágenes de diseño en el chat, le pide guardarlas en el proyecto antes de activar al designer, porque los agentes no ven las imágenes del chat.
- `office-setup`: pregunta si los diseños los entrega otro y ofrece conectar el servidor remoto de Figma en `.mcp.json`.

### Cambiado

- Soporte para **Windows nativo** (bash de Git for Windows, sin WSL):
  - Los hooks normalizan rutas de Windows (`C:\dev\app`) antes de compararlas, y en Windows comparan sin distinguir mayúsculas.
  - Los hooks y `setup.sh` toleran el jq de Windows, que escribe finales de línea CRLF. Sin esto, `protect.sh` dejaba editar `.env` en Windows.
  - Funciones comunes de los hooks en `scripts/lib.sh`.
  - Instrucciones para instalar `jq` y `gh` en Windows (`winget`), macOS (`brew`) y Linux (`apt`) en la documentación, `office-setup`, `open-pr` y `review-fixes`.
- Tests de rutas de Windows, jq con CRLF y falta de jq.

## [0.9.1] - 2026-10-15

### Cambiado

- `pm` (`office` 0.7.2): un ticket nuevo se crea solo cuando el CEO lo pide, y antes se le pregunta a quién se asigna o si queda sin asignar.

## [0.9.0] - 2026-10-15

### Agregado

- `dept-devops` (0.2.0): agente `architect` (Opus). Diseña entornos, pipelines de CI/CD, estrategia de despliegue y de vuelta atrás, credenciales y secretos, infraestructura, migraciones en el despliegue, observabilidad y costos en `docs/design/`, con la lista de acciones que tiene que hacer el CEO. Puede leer las corridas de GitHub Actions; no escribe código ni configuración.
- `dept-frontend` (0.2.0): agente `architect` (Opus). Diseña la parte técnica del front (estructura, rutas, estado, datos y caché, código compartido entre web y móvil, rendimiento, errores y sin conexión, seguridad del cliente) partiendo del diseño de experiencia del designer.

### Cambiado

- `pm` (`office` 0.7.1): fase de diseño con el orden arquitecto de backend → designer → arquitecto de frontend → arquitecto de DevOps, cada uno con los diseños anteriores. Definir o cambiar cómo se despliega el proyecto pasa por diseño.
- `designer`: define la experiencia; la parte técnica es del arquitecto de frontend.

## [0.8.0] - 2026-10-14

### Agregado

- Plugin `dept-devops` (0.1.0), depende de `office`:
  - Agente `developer` (Sonnet): CI/CD (GitHub Actions y similares), despliegues por entorno, infraestructura como código, contenedores y procesos en servidores, y diagnóstico de pipelines y deploys que fallan leyendo sus logs (`gh run view --log-failed`). Nunca despliega, aplica infraestructura, entra a servidores ni toca valores de secretos: deja todo listo y le dice al CEO qué ejecutar.
  - Agente `tester` (Sonnet): valida sin desplegar ni usar credenciales reales: sintaxis, disparadores, permisos, manejo de secretos, inyección en `run:`, versiones fijadas, build local y scripts.
  - Skill `solid-devops`: lo que nunca se hace, pipelines reproducibles, seguridad de GitHub Actions, despliegues con aprobación y vuelta atrás, migraciones en el despliegue, infraestructura como código, contenedores, procesos en servidores, observabilidad, costos y cómo diagnosticar un pipeline que falla.
- Skills de la comunidad: las de HashiCorp para Terraform y Packer, recomendadas por `office-setup` cuando el proyecto tiene archivos `*.tf`.

### Cambiado

- `pm`: DevOps va al final (o solo, para tareas de pipelines e infraestructura) y diagnostica los deploys y corridas de CI que fallan.
- `office-setup`: permite ver las corridas de GitHub Actions; disparar o re-ejecutar workflows, cambiar variables de GitHub, aplicar infraestructura, `kubectl` y SSH piden confirmación; cambiar secretos de GitHub y destruir infraestructura quedan prohibidos.
- `office` 0.7.0.

## [0.7.0] - 2026-10-14

### Agregado

- `open-pr`: si el flujo del proyecto dice a qué estado pasa el ticket al abrir el PR (por ejemplo "REVIEWING"), lo mueve solo después de abrirlo, avanzando de a un estado si el flujo de Jira lo exige, nunca hacia atrás ni más allá del estado de revisión. Las épicas se siguen consultando. Si el proyecto no lo define, pregunta como antes.

### Cambiado

- `pm`: Jira sigue siendo de solo lectura, salvo los cambios que el flujo del proyecto autoriza a hacer solos.
- `office` 0.6.0.

## [0.6.2] - 2026-10-14

### Cambiado

- dev-office queda independiente de cualquier proyecto: los ejemplos de tickets usan `PROJ-123`, la zona horaria de ejemplo es genérica, y las reglas de dinero de `solid-backend`, `solid-frontend`, `solid-database` y el tester de frontend ya no nombran una moneda ni un país (la moneda y el formato los define el `CLAUDE.md` de cada proyecto).
- `docs/architecture.md` y `CLAUDE.md` del repositorio: la regla de que nada en los plugins se ata a un proyecto.
- Versiones: `office` 0.5.2, `dept-backend` 0.1.2, `dept-frontend` 0.1.2, `dept-database` 0.1.1.

## [0.6.1] - 2026-10-13

### Cambiado

- `start-ticket` y `open-pr`: un ticket de tipo Hotfix se trata como hotfix (sale de producción y el PR va a producción y a la base), igual que uno con la etiqueta `hotfix`. Los tipos Flaw y Defect usan el prefijo `fix/`, como Error y Bug, y el tipo Refactor usa `refactor/`.
- `pm` y `qa`: en un refactor el comportamiento no puede cambiar. El PM se lo avisa a cada departamento, y para QA es bloqueante modificar un test existente, cambiar lo que recibe quien usa el código o agregar una función.
- `open-pr`: en un refactor confirma que no cambió ningún test existente ni lo que recibe quien usa el código, y lo dice en la descripción del PR.
- `open-pr`: solo ofrece mover el ticket a un estado al que el flujo de Jira permite pasar, sin saltear columnas.
- `office` 0.5.1.

## [0.6.0] - 2026-10-13

### Agregado

- Skill `open-pr` en `office`: abre el PR de la rama actual con `gh`. Corre las verificaciones del proyecto, elige el destino según el ticket de Jira (su épica, la rama base o producción si es hotfix), arma el título y la descripción con la clave del ticket y se los muestra al CEO; solo con su confirmación sube la rama y abre el PR. Se usa como `/office:open-pr` o pidiéndoselo al PM.
- Skill `review-fixes` en `office`: lee lo que dejó la revisión de un PR (comentarios sin resolver, reseñas, checks que fallan y los commits que el CEO hizo a mano), arma una lista para que el CEO la confirme y corrige cada punto con el departamento que corresponde y el ciclo de calidad. Commit, push y respuestas en el PR, solo con confirmación. Se usa como `/office:review-fixes` o pidiéndoselo al PM.
- `office-setup`: permite los comandos de `gh` de solo lectura; abrir PRs, comentar y `gh api` piden confirmación; mergear PRs y borrar repositorios quedan prohibidos.

### Cambiado

- `pm`: usa `open-pr` y `review-fixes`, ofrece abrir el PR cuando un ticket queda terminado, y nunca mergea ni aprueba PRs ni publica en GitHub sin que el CEO lo pida.
- `office` 0.5.0.

## [0.5.0] - 2026-10-13

### Agregado

- Hook `branch-guard.sh` en `office`: no deja editar archivos del proyecto, commitear ni mergear sobre las ramas protegidas, ni hacer push hacia ellas. Las ramas se configuran con `OFFICE_PROTECTED_BRANCHES`, con nombres o patrones (por ejemplo `main dev epic/*`); por defecto, `main` y `master`. Pruebas en `tests/branch-guard.test.sh` y en el CI.
- Skill `start-ticket` en `office`: trae un ticket de Jira con el servidor MCP de Atlassian y, según lo que dice el ticket, crea o retoma su rama. El tipo decide el prefijo (`epic/`, `feature/`, `task/`, `fix/`), la épica padre decide de qué rama sale y a dónde va el PR, la etiqueta `hotfix` la hace salir de producción, y las subtareas se trabajan en la rama de su padre. Se usa como `/office:start-ticket DBA-70` o pidiéndoselo al PM.
- `office-setup`: pregunta las ramas protegidas (opción `--protected` de `setup.sh`), permite los comandos de git que usa `start-ticket` y ofrece conectar Jira con `.mcp.json`.

### Cambiado

- `pm`: tiene las herramientas `Skill` y las del servidor `atlassian`. Nunca trabaja sobre una rama protegida, usa `start-ticket` cuando el CEO nombra un ticket, solo lee Jira (los cambios en tickets los decide el CEO) e incluye el ticket y la rama en el informe.
- `office` 0.4.0.

## [0.4.0] - 2026-10-13

### Agregado

- Plugin `dept-database` (0.1.0), depende de `office`:
  - Agente `developer` (Sonnet), el DB manager: esquemas, migraciones, índices, restricciones, seeds y consultas pesadas en Postgres y MongoDB. Nunca ejecuta nada contra bases reales.
  - Agente `tester` (Sonnet): prueba que las migraciones suben, bajan y conservan los datos, que las restricciones rechazan lo inválido y que las consultas usan los índices, solo en la base de pruebas del proyecto.
  - Skill `solid-database`: lo que nunca se hace, migraciones seguras (expandir y contraer, reversibles, copias de datos en lotes), tablas grandes sin bloquear, integridad, tipos, índices y consultas, MongoDB, datos personales y datos de prueba.
- Soporte para skills de la comunidad: las skills oficiales de Supabase (Postgres), MongoDB, Vercel (React, Next.js, React Native) y Expo. Guía en `docs/community-skills.md`.
- `office-setup`: recomienda las skills de la comunidad que corresponden al stack del proyecto, con sus comandos de instalación y el aviso sobre el servidor MCP de MongoDB.

### Cambiado

- Todos los agentes de departamento y el QA tienen la herramienta `Skill`, para usar las skills del proyecto y las de la comunidad. Antes los agentes con `tools` explícito no podían invocarlas.
- `solid-backend`, `solid-frontend` y `solid-database`: sección "Skills de la comunidad" con las recomendadas y la regla de que las de dev-office mandan en seguridad, aprobaciones y límites.
- `pm`: el backend recibe la sección "Cambios en los datos" del reporte de base de datos.
- Versiones: `office` 0.3.0, `dept-backend` 0.1.1, `dept-frontend` 0.1.1, `dept-scraper` 0.1.2.

## [0.3.0] - 2026-10-12

### Agregado

- Plugin `dept-frontend` (0.1.0), depende de `office`:
  - Agente `designer` (Sonnet): diseña flujos, pantallas web y móviles, estados, textos y accesibilidad antes de programar, y lo deja en `docs/design/` para que el CEO lo apruebe. Si el arquitecto ya escribió un diseño para la tarea, agrega sus secciones al mismo documento. No escribe código.
  - Agente `developer` (Sonnet): construye pantallas y componentes en Next.js, React y React Native siguiendo el diseño aprobado, sin tocar el backend.
  - Agente `tester` (Sonnet): prueba estados, respuestas raras de la API, formularios, dinero y fechas, interacciones y textos, buscando elementos como los encuentra el usuario.
  - Skill `solid-frontend`: marca y componentes, estados de cada pantalla, datos de la API, formularios, dinero y fechas, accesibilidad, rendimiento, Next.js, React Native, seguridad y textos.

### Cambiado

- `pm` (`office` 0.2.1): el informe al CEO incluye qué pantallas revisar a ojo cuando se tocó una interfaz, porque los agentes no las pueden ver.

## [0.2.0] - 2026-10-12

### Agregado

- Plugin `dept-backend` (0.1.0), depende de `office`:
  - Agente `architect` (Opus): diseña la API, el flujo de datos, los cambios al modelo, la seguridad y los costos antes de programar, y lo deja en `docs/design/` para que el CEO lo apruebe. No escribe código.
  - Agente `developer` (Sonnet): implementa el backend siguiendo el diseño aprobado.
  - Agente `tester` (Sonnet): prueba contratos, entradas caóticas, permisos, dinero y fechas, servicios externos e idempotencia, sin servicios reales.
  - Skill `solid-backend`: contratos y validación, errores, permisos, dinero y fechas, base de datos, servicios externos, seguridad, costos, logs y estructura.
- `pm`: fase de diseño. Para funciones nuevas o cambios grandes activa a los roles de diseño, presenta la propuesta al CEO y no implementa hasta que la apruebe. Los bugs y ajustes chicos van directo al developer.
- Validación automática en GitHub Actions: marketplace, plugins, sintaxis de los scripts y pruebas del hook de protección (`tests/protect.test.sh`).

### Cambiado

- `pm`: orden entre departamentos diseño → base de datos → backend → frontend; el frontend recibe los cambios de la API del reporte del backend.
- `office-setup`: bloquea la lectura de más variantes de `.env` (`.env.staging`, `.env.test`, las `.local`) y también en subcarpetas.

### Corregido

- `office`: la versión del plugin no se había actualizado desde 0.1.1, así que los proyectos instalados no recibían los cambios de 0.1.2 y 0.1.3.
- Hook `protect.sh`: también revisa `NotebookEdit` y los comandos de Bash, para que no se puedan leer ni modificar secretos o claves privadas con `cat`, `sed`, `echo` o `cp`.
- Documentación: `docs/add-departament.md` pasa a `docs/add-department.md`, que es el nombre al que apuntaba el README.
- `dept-scraper` (0.1.1): autor unificado.

## [0.1.3] - 2026-10-12

### Cambiado

- `qa`: un bloqueante tiene que afectar el alcance actual; los riesgos hipotéticos o futuros se reportan como importantes o mejoras.
- `pm`: regla de proporcionalidad; si dos rondas seguidas no avanzan la tarea principal, consulta al CEO.

## [0.1.2] - 2026-10-12

### Cambiado

- `pm`: la descripción de cada encargo empieza con el rol entre corchetes, para identificar a cada agente en registros y dashboards.
- `qa`: los comandos de ataque nunca usan archivos reales del proyecto como destino o salida; reglas más explícitas sobre qué herramientas usar para leer y buscar.

## [0.1.1] - 2026-10-10

### Corregido

- `office-setup`: ya no propone reglas de permisos con `*` antes del subcomando, que Claude Code marca como inseguras porque aprueban cualquier opción en esa posición.
- Documentación: problema conocido de reglas con comodín en `docs/installation.md`.

## [0.1.0] - 2026-10-10

### Agregado

- Esqueleto del repositorio: marketplace, licencia MIT, README y documentación.
- Plugin `office` (0.1.0):
  - Agente `pm` (Opus): conversa con el CEO en modo reunión o ejecución, activa departamentos y coordina el ciclo de calidad.
  - Agente `qa` (Opus): el enemigo de la app; busca defectos con prueba de reproducción y verifica las reglas del proyecto.
  - Hook `protect.sh`: bloquea la edición de secretos, claves privadas, lockfiles y la carpeta `.git`.
  - Hook `activity.sh`: registra cuándo empieza y termina cada agente en `.claude/office-activity.log`, con zona horaria configurable (`OFFICE_TIMEZONE`).
  - Skill `office-setup`: prepara un proyecto con permisos base, modo de permisos, zona horaria y `.gitignore`, sin borrar la configuración existente.
  - El PM queda como agente predeterminado de la sesión.
- Plugin `dept-scraper` (0.1.0), depende de `office`:
  - Agente `developer` (Sonnet): construye scrapers siguiendo las reglas del proyecto y sus skills propias.
  - Agente `tester` (Sonnet): prueba scrapers con fixtures reales y dependencias falsas, sin red.
  - Skill `responsible-scraping`: fuente, identificación, ritmo, reintentos, bloqueos, costos, fixtures, validación, codificación y dinero.
