---
name: retro
description: Retrospectiva de una tarea o sesión de la oficina dev-office (solo cuando el CEO la pide o acepta la que le ofrece el PM) - mira lo que pasó (los reportes, los rechazos de QA, las vueltas del developer, los comandos lentos o colgados, los tokens) y propone mejoras al entorno del proyecto, de la más grave a la menos - un chequeo automático, una regla para QA, un atajo para encontrar archivos, un comando más rápido, información que faltó o instrucciones que sobran. Se usa cuando el CEO la pide, al cerrar una tarea que costó más de lo esperado.
argument-hint: "[tarea o ticket, opcional; por defecto, la sesión actual]"
---

Vas a revisar cómo fue el trabajo para que la próxima tarea salga mejor. No se mejora el código de la tarea: se mejora **el entorno** donde trabajan los agentes (las reglas, los chequeos, los comandos, la información que tienen a mano). Hablale al CEO en su idioma (si escribe en español, con voseo).

## 1. Juntá lo que pasó

De la tarea de `$ARGUMENTS`, o de la sesión actual:

- **Lo que ya tenés en la conversación:** los encargos, los reportes, los rechazos del tester y de QA, las vueltas del developer, lo que preguntó el CEO y lo que hubo que rehacer.
- **El consumo y los tiempos:** `bash <carpeta de la skill usage>/token-report.sh` (skill `office:usage`): qué agente gastó más, los comandos más lentos, los que se cortaron y los que esperaron tu aprobación.
- **El registro de actividad** (`.claude/office-activity.log`) y las notas de decisiones de la tarea, si hacen falta.

No vuelvas a leer el código de la tarea: buscás patrones del trabajo, no defectos.

## 2. Buscá mejoras

Recorré estas categorías. Una mejora entra solo si tiene un hecho concreto de la tarea detrás.

- **Chequeos automáticos:** ¿QA o el tester encontraron algo que una herramienta podría haber atajado sola (lint, tipos, un test, un hook)? Primero mirá los comandos que el proyecto ya tiene (`package.json`, CI): si el chequeo existe pero no se corre, o está roto, ese es el hallazgo. Un error **mecánico** (una API prohibida, una forma de importar, dónde va un archivo) se ataja con una herramienta (una regla del linter, un hook, un paso de CI), nunca con una instrucción más.
- **Reglas para QA:** ¿un error de criterio (no mecánico) se repitió o se escapó? Va como regla del proyecto para QA, que revisa con menos presión que el developer, no como instrucción para el developer. Y al revés: ¿hay una regla que nadie cumple o que no se entiende? Se aclara o se saca.
- **Encontrar archivos:** ¿algún agente tardó en encontrar algo, o leyó de más? Falta una sección en el mapa del proyecto, una línea de "dónde está X" o una dependencia escondida entre archivos que conviene anotar.
- **Comandos:** ¿un comando tardó mucho, se colgó o se repitió? Un comando de tests relacionados, una salida más corta, un timeout, un comando para sumar a los permitidos.
- **Información que faltó:** ¿algún agente necesitó algo que no tenía? Los logs del servidor, el esquema de la base, un ejemplo de respuesta, un término del negocio (va al glosario, skill `office:glossary`).
- **Instrucciones que sobran:** en el `CLAUDE.md` o en las reglas, ¿hay instrucciones que no cambian lo que hacen los agentes, o que repiten lo que ya hace una herramienta? Cada línea se carga en cada agente.
- **La oficina:** ¿algo del flujo de la oficina falló o se repitió (preguntas a mitad de tarea, un proveedor que no anduvo, un paso innecesario)? Va como sugerencia para dev-office, no para el proyecto.

## 3. Proponelas

Mostrale al CEO las mejoras **de la más grave a la menos**, como mucho siete, cada una con:

- **Qué pasó:** el hecho de la tarea, en una línea.
- **Qué cambiar:** el cambio concreto (el texto de la regla, el comando, la regla del linter), y dónde va.
- **Qué evita:** lo que no se repetiría.

Dónde va cada cosa: las reglas del proyecto, en el `CLAUDE.md` o en `.claude/rules/` (con la oficina local, en `.claude/rules/office-project.md`); lo que es solo para QA, en una sección "Para QA" de esas reglas; los atajos para encontrar archivos, en el mapa del proyecto.

No cambies nada sin su sí. Con el sí, aplicá las que aprobó: lo que es documentación o reglas, en el commit de la tarea o en uno aparte; un chequeo nuevo o una dependencia, como cualquier cambio de la oficina (con su ticket, si el proyecto lo pide).
