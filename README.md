# dev-office

Una oficina de desarrollo para [Claude Code](https://code.claude.com): vos sos el CEO, un **PM** conversa con vos y coordina, los **departamentos** hacen el trabajo y un **QA** intenta romper todo antes de que llegue a tu código.

> Estado: **en desarrollo activo (versiones 0.x)**. La API de los plugins puede cambiar entre versiones; qué cambió en cada una está en el [registro de cambios](CHANGELOG.md).

## Empezá acá

Si es la primera vez que usás la oficina, seguí estos pasos en orden:

1. **Instalala en tu proyecto:** requisitos, plugins y `office-setup`. → [Instalar en un proyecto](docs/installation.md)
2. **Trabajá con el PM:** `claude --agent office:pm` y contale qué querés hacer. → [Empezar a trabajar](docs/installation.md#4-empezar-a-trabajar)
3. **Mirá la oficina en vivo:** `/office:observer`. → [Ver qué hace el equipo](docs/installation.md#5-ver-qué-hace-el-equipo)
4. **Opcional, Codex o Gemini en algunos roles:** `/office:office-agents`. → [Claude, Codex o Gemini en cada rol](docs/providers.md)
5. **Opcional, un líder por departamento:** `bash .claude/office-agents.sh teams on`. → [Modo equipos](docs/architecture.md#modo-equipos-un-líder-por-departamento)
6. **Opcional, manejala desde el celular:** `/office:telegram`. → [La oficina remota por Telegram](docs/telegram.md)
7. **Mantenela al día:** `/office:update` o la lista de comandos. → [Actualizar](docs/installation.md#6-actualizar)
8. **¿Ya la usabas compartida, o tenés dos cuentas de Atlassian?** Pasala a local y separá las cuentas. → [Migrar la oficina](docs/migration.md)

Si algo no anda: [Problemas comunes](docs/installation.md#8-problemas-comunes). Para entender cómo trabaja todo por dentro: [Arquitectura](docs/architecture.md).

### Comandos de la oficina

| Comando | Para qué |
| --- | --- |
| `claude --agent office:pm` | Abrir la oficina: hablás con el PM. |
| `/office:office-setup` | Preparar un proyecto la primera vez (local o compartida, permisos, ramas, Jira). |
| `/office:doctor` | Diagnóstico de la oficina en el proyecto, como `flutter doctor`: qué falta (herramientas, plugins, configuración, Codex y Gemini, Jira) y cómo arreglarlo. |
| `/office:split-tickets PROJ-100` | Partir una épica o un plan en tickets chicos que se pueden probar solos, con sus bloqueos, y crearlos en Jira. Los que no se bloquean pueden ir a la vez. |
| `/office:start-ticket PROJ-123` | Empezar un ticket de Jira: crea la rama correcta y lo pasa a "en curso". |
| `/office:open-pr` | Abrir el PR del trabajo terminado. |
| `/office:review-fixes` | Resolver los comentarios del PR y revisar lo que corregiste a mano. |
| `/office:handoff-ticket` | Avisarle a otro equipo, en su ticket de Jira, de un cambio que lo afecta. |
| `/office:office-agents` | Elegir Claude, Codex o Gemini para cada rol, y el modo equipos. |
| `/office:observer` | Abrir la oficina en pixel art en el navegador. |
| `/office:decisions` | La memoria del proyecto: al cerrar un ticket deja una nota corta con lo decidido y lo que sorprendió, y al empezar lee solo el índice. |
| `/office:glossary` | El glosario del proyecto: los términos del negocio con su significado exacto, para que todos (vos, los agentes y el código) digan lo mismo con la misma palabra. Lo mantienen el PM y los arquitectos. |
| `/office:retro` | Retrospectiva de una tarea: propone mejoras al entorno del proyecto (un chequeo automático, una regla para QA, un comando más rápido), de la más grave a la menos. |
| `/office:screenshot` | Captura cómo quedó un cambio visible (web en el navegador, app en el emulador) y te la manda por Telegram si el modo remoto está encendido. |
| `/office:telegram` | Manejar la oficina desde Telegram: te llega el último mensaje del PM, le respondés desde el celular y aprobás los permisos con botones. |
| `/office:usage` | Ver cuántos tokens y cuánto tiempo gastó cada agente en cada tarea, por agente y por proveedor. |
| `/office:project-map` | El mapa del proyecto (qué hay en cada carpeta) y el índice de archivos y símbolos, para que los agentes vayan directo a los archivos sin buscarlos. Están siempre activos: el índice se arma solo al empezar cada sesión y el PM crea el mapa en la primera tarea. El comando sirve para crearlo antes o buscar algo a mano. Funciona en proyectos nuevos y ya empezados, de cualquier tamaño. |
| `/office:save-tokens` | Revisar qué hace gastar tokens en el proyecto (un `CLAUDE.md` largo, tests sin acotar, departamentos o QA de más) y proponer qué cambiar. Ver la [guía para gastar menos tokens](docs/tokens.md). |
| `/office:update` | Dejar el botón para actualizar la oficina en todos tus proyectos. |

## Cómo funciona

```
                         CEO (vos)
                             │
                        PM (Opus)
       ┌─────────────┬───────┴───────┬──────────────┐
    Backend       Frontend        Base de datos   Scraping   ...
  architect      designer        developer       developer
  developer      developer       tester          tester
  tester         tester
       └─────────────┴───────┬───────┴──────────────┘
                             │
                        QA (Opus)
                   el enemigo de la app
```

1. **Reunión.** Hablás con el PM sobre qué cambiar, mejorar o priorizar. Opina, te contradice si hace falta y te propone opciones. No activa a nadie hasta que decidas.
2. **Diseño.** Para funciones nuevas o cambios grandes, primero el departamento de investigación mira cómo lo resuelven los referentes de la industria en esa plataforma (web, móvil, backend). Después, los roles de diseño (los arquitectos y el designer de frontend) escriben una propuesta en `docs/design/` que dice qué se toma, qué se adapta y qué se descarta para tu app, y vos la aprobás antes de que se programe. Los bugs y ajustes chicos se saltean este paso.
3. **Ejecución.** Con tu decisión, el PM arma un plan, lo aprobás y activa solo a los departamentos que hacen falta. El resto no trabaja ni gasta tokens.
4. **Calidad.** Todo el código pasa por el tester del departamento y por QA, que trabajan a la vez. Lo que encuentran los dos vuelve al departamento en una sola vuelta, con un máximo de 3. Los tests que se corren son los relacionados con el cambio; la suite completa, una sola vez, al abrir el PR.
5. **Informe.** El PM te entrega un resumen por departamento: qué se hizo, qué archivos cambiaron, resultados de calidad y decisiones pendientes. Si querés ver cuántos tokens y cuánto tiempo gastó cada agente, pedilo con `/office:usage`.

Las tareas chicas (un cambio acotado en un solo departamento) van por un camino corto: sin asesores ni diseño, y con un solo QA. Si configurás varios QA, en las tareas normales trabajan en paralelo.

Vos solo hablás con el PM.

**Modo equipos (opcional).** Cada departamento puede tener un líder: el PM le pasa el encargo, el líder lo reparte entre su developer y su tester, coordina las vueltas entre ellos dentro del departamento y le entrega al PM un reporte con las acciones requeridas. Se activa con `bash .claude/office-agents.sh teams on` y usa los agent teams de Claude Code, que son experimentales y gastan más tokens. Sin activarlo, todo sigue como siempre: el PM coordina a cada developer y tester.

**La oficina en pixel art 3D.** Con `/office:observer` se abre en el navegador una página local donde ves la oficina trabajar en vivo, en pixel art 3D (con la vista clásica a un botón), con nombre para cada empleado y vos como CEO: el PM camina de oficina en oficina y va a buscar el reporte de cada departamento que termina, la gente se levanta a hablar con su líder, el tester le lleva la falla al developer, los QA debaten sus hallazgos y en los ratos libres alguien va por un café o a charlar con otro departamento, y el PM espera en la puerta de Reuniones hasta que lo llamás; cada empleado muestra qué está haciendo, con qué proveedor y cuántos tokens lleva, y con los botones de arriba a la derecha abrís el equipo, la actividad, los tokens por proveedor y la tienda, sin salir de la oficina. Cuando el PM te entrega un informe, al que más trabajó le llega una pizza de compensación. Cada sesión empieza con una oficina básica que se amuebla con los tokens que gasta el equipo: en la tienda comprás escritorios, plantas, cuadros, muebles, cosas para el pasillo y ropa, el nivel sube con los tokens y el catálogo cambia en cada sesión. Con el botón **Proyecto** ves el proyecto como un grafo: carpetas y archivos, quién importa a quién, qué depende de cada archivo y por dónde pasa cada agente, iluminado con su color mientras lee o edita. Se arma con los hooks de la oficina, sin servidor y sin gastar tokens.

**La oficina desde el celular (opcional).** Con `/office:telegram` conectás un bot de Telegram: el último mensaje del PM te llega al chat, le respondés desde el celular y la oficina sigue trabajando en tu computadora, aunque la sesión lleve horas quieta. Los permisos se aprueban con botones, `/estado` te dice en qué anda y, si el cambio se ve, te llega una captura del navegador o del emulador. Guía: [docs/telegram.md](docs/telegram.md).

**Claude, Codex o Gemini en cada rol.** Cada rol de la oficina lo puede hacer el proveedor que elijas: por ejemplo, Codex como developer de backend, Gemini como developer de front y Claude en el resto. Lo configurás con `/office:office-agents` o con el script que queda en el proyecto (`bash .claude/office-agents.sh`, o `.claude\office-agents.cmd` en Windows). Cada rol usa el modelo del mismo nivel que tiene en Claude: los roles de Opus (PM, QA, arquitectos) van con GPT-6 Astra o Gemini 4 Argon, y los de Sonnet con GPT-6.1 Sol o Gemini 3.8 Flash, todos con razonamiento medio. Gemini se usa con Antigravity CLI y tu cuenta de Google. El PM es siempre Claude, pero puede consultar a Codex o Gemini como asesores antes de proponerte un plan. Si configurás más de un QA, cada uno revisa por separado y después validan lo que encontraron los otros: lo confirmado queda y lo que está en disputa te llega con los dos argumentos. Si no configurás nada, todo sigue en Claude como siempre. Guía completa: [docs/providers.md](docs/providers.md).

**Varios tickets a la vez.** Si pedís dos tickets que no dependen entre sí (por ejemplo, dos de la misma épica), el PM los trabaja a la vez en la misma copia del proyecto, cada uno en su rama y con sus propios archivos, y al cerrar commitea cada uno en su rama y abre un PR por ticket. Si se pisan, te dice por qué y los hace en orden. Ver [Trabajo en paralelo](docs/architecture.md#trabajo-en-paralelo).

**Tu oficina, solo tuya.** Por defecto la oficina es local: su configuración no se sube al repositorio, así que en un proyecto en equipo cada uno arma la suya y quien no la usa no ve nada. Los documentos que genera (mapa, decisiones, diseños, colecciones de API, investigaciones) van a git, salvo que el proyecto los quiera locales. Ver [Instalar](docs/installation.md#3-preparar-el-proyecto).

**Ramas y tickets.** Nunca se trabaja sobre las ramas protegidas del proyecto (por ejemplo `main`, `dev` y las `epic/*`): un hook bloquea las ediciones, los commits y los pushes ahí. Si usás Jira, decile al PM "trabajemos en PROJ-123" (o usá `/office:start-ticket PROJ-123`). Según el tipo del ticket, su épica y sus etiquetas, crea la rama correcta (por ejemplo `feature/PROJ-123-<resumen>` desde la rama de su épica), pasa el ticket a "en curso" en Jira y te dice a qué rama va el PR.

**Colecciones de la API.** Si instalás `dept-backend`, el proyecto tiene en `docs/api/` colecciones de Postman con entornos compartidos, autorización y un login que guarda el token solo:

- **La del proyecto:** toda la API (REST y GraphQL), ordenada por recurso, para pasársela al frontend. Si el proyecto ya tiene endpoints, pedile al PM "generá la colección de la API" y la arma completa desde el código.
- **Una por épica** (`docs/api/epics/`): los flujos de la épica en orden, con tests en cada paso, para correrlos de punta a punta con el Collection Runner de Postman. Cuando la épica se integra, queda como prueba de regresión.

Se actualizan cada vez que cambia un endpoint, así siempre tenés la API de tu rama.

**Pull requests y revisiones.** Con el trabajo terminado, pedile al PM "abrí el PR" (o usá `/office:open-pr`): corre las verificaciones, elige el destino según el ticket y te muestra el PR antes de abrirlo. Si después dejás comentarios en el PR o corregís algo a mano, decile "revisá mis correcciones del PR" (o `/office:review-fixes`): lee los comentarios sin resolver, los checks y tus commits, y los corrige el departamento que corresponde. Nada se sube ni se publica sin tu confirmación, y los PRs los mergeás vos.

**Avisos a otros equipos.** Si un cambio obliga a otro equipo a adaptarse (por ejemplo, el backend cambió la API y el front no se tocó), al abrir el PR la oficina busca en Jira el ticket de ese equipo relacionado con el cambio. Le agrega a la descripción qué cambió y qué tiene que hacer, y deja un comentario para que se entere quien lo sigue. Si no hay ticket, propone crearlo en la misma épica. Antes de escribir te muestra el texto, y si el ticket no tiene responsable te pregunta a quién se asigna. También lo podés pedir con `/office:handoff-ticket`. Necesita [`gh`](https://cli.github.com/) con sesión iniciada.

## Plugins

| Plugin         | Contiene                                                                  | Modelos       |
| -------------- | ------------------------------------------------------------------------- | ------------- |
| `office`       | PM, QA, puente a Codex y Gemini, hooks de protección y registro de actividad, observer en pixel art, skills `office-setup`, `start-ticket`, `open-pr`, `review-fixes`, `handoff-ticket`, `office-agents`, `observer`, `telegram`, `usage`, `save-tokens`, `project-map`, `screenshot` y `update` | PM y QA: Opus; puente: Sonnet |
| `dept-backend` | Arquitecto, developer y tester de backend, skills de backend sólido y de colección de Postman | Arquitecto: Opus; developer y tester: Sonnet |
| `dept-frontend` | Arquitecto, designer de UI/UX, developer y tester de web (Next.js, React) y móvil (React Native), skills de frontend sólido, de lectura de diseños entregados (imágenes o Figma) y de pruebas visuales y de accesibilidad | Arquitecto: Opus; el resto: Sonnet |
| `dept-database` | Developer (DB manager) y tester de Postgres y MongoDB, skill de base de datos sólida | Sonnet |
| `dept-scraper` | Developer y tester de scraping, skills de scraping responsable, descubrir la API interna de un sitio y anti-bloqueo (huella y proxies, si el proyecto lo activa) | Sonnet        |
| `dept-docs` | Redactor y revisor de documentación (README, guías, referencia, changelog), skill de documentación sólida | Sonnet |
| `dept-devops` | Arquitecto, developer y tester de CI/CD, despliegues, infraestructura como código, contenedores y servidores, skill de DevOps sólido | Arquitecto: Opus; developer y tester: Sonnet |
| `dept-research` | Investigador y verificador: buscan en internet, en el navegador, en el código y en las herramientas conectadas, y entregan un informe con fuentes en `docs/research/`. Antes de una funcionalidad nueva, buscan si una librería ya resuelve lo que habría que programar, y antes de un diseño, cómo lo resuelven los referentes de la industria; skill de investigación sólida | Sonnet |

Cada departamento es un plugin aparte: instalás solo los que tu proyecto necesita. Todos dependen de `office`.

Para el detalle técnico de cada tecnología, los agentes también usan las skills oficiales de Supabase (Postgres), MongoDB, Vercel (React, Next.js y React Native) y Expo, si las instalás en el proyecto. Ver [skills de la comunidad](docs/community-skills.md).

## Requisitos

- Claude Code actualizado.
- `git` y `jq` (los usan los hooks).
- `gh` con sesión iniciada, para abrir PRs y aplicar correcciones de revisión (opcional).
- Codex CLI o Antigravity CLI (para Gemini) con sesión iniciada, si querés que hagan algún rol (opcional).
- Linux, macOS o Windows. En Windows funciona de forma nativa (con Git for Windows) o dentro de WSL2. Ver [instalación](docs/installation.md).

## Instalación

**Con el instalador**, en la carpeta de tu proyecto. Te pregunta paso a paso (para quién, qué departamentos, ramas protegidas, documentos, Jira), instala y configura todo, y al final corre el diagnóstico:

```bash
# macOS, Linux o Git Bash
bash <(curl -fsSL https://raw.githubusercontent.com/miguelramidev/dev-office/main/dev-office.sh)
```

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/miguelramidev/dev-office/main/dev-office.ps1 | iex
```

El mismo instalador desinstala la oficina de un proyecto o la reinstala desde 0: elegilo en el menú.

**A mano**, dentro de Claude Code, en la carpeta de tu proyecto:

```text
/plugin marketplace add miguelramidev/dev-office
/plugin install office@dev-office
/plugin install dept-backend@dev-office
/plugin install dept-frontend@dev-office
/plugin install dept-database@dev-office
/plugin install dept-scraper@dev-office
/plugin install dept-docs@dev-office
/plugin install dept-devops@dev-office
/plugin install dept-research@dev-office
```

Cuando te pregunte el alcance, elegí el local (solo para vos en este proyecto), salvo que todo el equipo use la oficina.

Después preparás el proyecto con la skill `office-setup`. Por defecto la oficina queda **local**: tu configuración no se sube al repositorio, así que en un proyecto en equipo cada uno arma la suya. Si todo el equipo la usa, podés elegir el modo compartido. Para empezar a trabajar:

```bash
claude --agent office:pm
```

Para comprobar que quedó todo bien, `/office:doctor`: revisa la instalación y, para cada cosa que falta, te dice cómo arreglarla.

Guía completa: [docs/installation.md](docs/installation.md).

**Para actualizar**: al abrir `claude` la oficina te avisa si hay una versión nueva. `/office:update` te deja un script que con un doble click (`update-office.cmd` en Windows, `update-office.command` en macOS) actualiza la oficina en todos tus proyectos.

## Qué va en el plugin y qué en tu proyecto

| En dev-office (genérico)       | En tu proyecto (propio)            |
| ------------------------------ | ---------------------------------- |
| Agentes: PM, QA, departamentos | `CLAUDE.md` y reglas del proyecto  |
| Hooks generales                | Permisos (`.claude/settings.local.json`, o `settings.json` en el modo compartido) |
| Skills genéricas               | Skills propias del proyecto        |

Los agentes leen las reglas de cada proyecto, así que el mismo equipo se adapta a proyectos distintos. Los permisos van siempre en el proyecto porque Claude Code no permite que un plugin los defina.

## Documentación

- [Arquitectura: cómo trabaja la oficina](docs/architecture.md)
  - [Modo equipos: un líder por departamento](docs/architecture.md#modo-equipos-un-líder-por-departamento)
  - [Observer: la oficina en pixel art](docs/architecture.md#observer)
- [Instalar en un proyecto](docs/installation.md)
  - [Actualizar](docs/installation.md#6-actualizar)
  - [Problemas comunes](docs/installation.md#8-problemas-comunes)
- [Claude, Codex o Gemini en cada rol](docs/providers.md)
- [Agregar un departamento](docs/add-department.md)
- [Skills de la comunidad](docs/community-skills.md)
- [Cambios por versión](CHANGELOG.md)

## Licencia

[MIT](LICENSE)
