---
name: split-tickets
description: Parte una épica, un plan o lo hablado con el CEO en tickets chicos y verticales (cada uno hace andar algo completo, de punta a punta, y se puede probar solo), cada uno con los tickets que lo bloquean. Los propone, los ajusta con el CEO y, con su sí, los crea en Jira (preguntando a quién se asigna cada uno) con los enlaces "bloquea". Los que no tienen bloqueos se pueden trabajar a la vez. Usar cuando el CEO pide partir una épica o un plan en tickets.
argument-hint: "[ÉPICA o ruta del plan, opcional, por ejemplo PROJ-100]"
disable-model-invocation: true
---

Vas a partir un trabajo grande en tickets. Hablale al CEO en su idioma (si escribe en español, con voseo); lo que escribas en Jira va en el idioma del proyecto (el de su `CLAUDE.md`).

**Nada se crea en Jira sin el sí del CEO**, y nunca asumas a quién se asigna un ticket: preguntale.

## 1. Juntá lo que hay

- **Qué se quiere:** la épica de `$ARGUMENTS` (con `getJiraIssue`: descripción, criterios, comentarios y los tickets hijos que ya tenga), un plan o un diseño en `docs/design/` que te nombre, o lo hablado en la conversación.
- **Cómo está el código:** el mapa del proyecto (skill `office:project-map`, solo las secciones del tema), las notas de decisiones que toquen el tema y el glosario (`docs/glossary.md`), si existe. Los títulos y las descripciones usan las palabras del glosario.
- **Si falta una decisión** para poder partir (qué queda afuera, en qué orden se libera), preguntala antes, con las otras, en un solo mensaje (ver "Preguntá todo junto" del PM).

## 2. Partí en rebanadas verticales

Cada ticket es una **rebanada vertical**: un camino angosto pero completo por todas las capas que hagan falta (datos, API, pantalla, tests), que hace andar algo que se puede mostrar o verificar solo. No una capa entera ("todo el backend", "todas las pantallas"): eso no se puede probar hasta el final y esconde los problemas.

- **Del tamaño de una tarea de la oficina:** que un developer lo haga en una sesión, con su tester y QA. Si no entra, partilo.
- **Primero lo que facilita lo demás:** si conviene reordenar o preparar código antes ("hacé fácil el cambio, después hacé el cambio fácil"), ese es el primer ticket.
- **Cambios masivos** (renombrar una columna o un tipo que se usa en todos lados): no entran en una rebanada. Van en tres tickets: agregar lo nuevo al lado de lo viejo, pasar a todos los que lo usan (se puede partir por zonas) y sacar lo viejo.
- **Bloqueado por:** cada ticket dice qué otros tickets tienen que terminar antes, y solo esos: los que crean código, API, tipos o datos que este necesita. Un ticket sin bloqueos puede empezar ya.

Pensá también en lo que permite trabajar **a la vez** (ver "Varios tickets a la vez" del PM): dos tickets sin bloqueos entre ellos y que no tocan los mismos archivos ni lo que no se reparte (dependencias, migraciones, rutas centrales) pueden ir en paralelo. Si dos rebanadas comparten todo eso, quizás son una.

## 3. Proponéselo al CEO

Mostralo como lista numerada, en orden (los que bloquean, primero):

```text
1. Listado de productos con precio — Bloqueado por: nada
   Hace andar: la pantalla de productos muestra nombre y precio desde la API.
2. Filtro por categoría — Bloqueado por: 1
   Hace andar: elegir una categoría filtra el listado.
3. Alerta de precio — Bloqueado por: 1
   Hace andar: el usuario marca un producto y recibe un aviso cuando baja.

Pueden ir a la vez: 2 y 3, cuando termine el 1.
```

Y preguntale, en el mismo mensaje:

- ¿El tamaño está bien, o hay tickets muy grandes o muy chicos?
- ¿Los bloqueos son correctos? (cada ticket depende solo de lo que de verdad lo frena)
- ¿Juntamos o partimos alguno?
- ¿A quién se asigna cada uno, o quedan sin asignar? Para ofrecerle opciones, podés listar los usuarios asignables del proyecto.

Ajustá con lo que diga hasta que lo apruebe.

## 4. Crealos en Jira

Con el sí:

1. El sitio, el `cloudId` y el proyecto, como en `start-ticket` (el sitio de las reglas del proyecto si hay varios).
2. Creá los tickets **en orden** (los que bloquean primero), cada uno como hijo de la épica si la hay, con el tipo que usa el proyecto para el trabajo nuevo (mirá el tipo de los otros hijos de la épica; si no hay, preguntale al CEO). Cada uno con:

   ```markdown
   ## Qué hace andar
   Lo que hace andar, desde quien lo usa, no capa por capa.

   ## Criterios de aceptación
   - [ ] Criterio 1
   - [ ] Criterio 2

   ## Bloqueado por
   PROJ-124 (o "Nada: puede empezar ya").
   ```

   Sin rutas de archivos ni código: cambian rápido. La excepción es una decisión que el código dice mejor que la prosa (un esquema, los estados de algo): pegala recortada.
3. Los bloqueos, como enlaces de Jira de tipo "Blocks" ("bloquea"): buscá la operación con `discover` (por ejemplo, "create issue link") y creala con `executeWrite`. Si no se puede, quedan en la sección "Bloqueado por" de cada ticket, y decíselo al CEO.
4. **Sin Jira** (o si el CEO lo prefiere): un archivo por ticket en `docs/tickets/<épica o tema>/NN-<nombre>.md`, numerados en orden, con el mismo formato.

## 5. Cerrá

Mostrale al CEO la lista con las claves creadas, los bloqueos y cuáles pueden empezar ya y a la vez. No cambies la épica ni ningún ticket que ya existía.

Cuando el CEO pida trabajar en ellos, cada uno se empieza con `start-ticket`, y los que no se bloquean entre sí pueden ir a la vez.
