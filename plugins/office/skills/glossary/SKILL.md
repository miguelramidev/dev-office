---
name: glossary
description: Glosario del proyecto en docs/glossary.md - los términos del negocio con su significado exacto y las palabras que no se usan en su lugar. Los agentes lo leen para nombrar igual el código, los tests, los tickets y los encargos, y gastar menos palabras; el PM y los arquitectos lo mantienen cuando se aclara un término. Usar cuando se aclara o se discute qué significa un término del proyecto, o al nombrar algo nuevo del negocio.
---

# Glosario del proyecto

Un glosario hace que todos (el CEO, el PM, los agentes y el código) digan lo mismo con la misma palabra. "Hay un problema con la conciliación" reemplaza a "hay un problema cuando un movimiento del banco se cruza con un gasto cargado a mano que ya estaba". Las tareas se explican en menos palabras, el código se nombra igual en todos lados y es más fácil de recorrer.

## Dónde está

`docs/glossary.md` (o la ruta que diga el `CLAUDE.md` del proyecto). Se crea con el primer término aclarado, no antes. En un monorepo con dominios muy distintos, puede haber uno por paquete (`apps/<app>/docs/glossary.md`) y el de la raíz los nombra.

Si los documentos de la oficina son locales (`--docs local`), el glosario también.

## Formato

```markdown
# Glosario

## Pagos

**Conciliación:** cruzar un movimiento del banco con un gasto cargado a mano para no contarlo dos veces.
_Evitar:_ matcheo, cruce.

**Movimiento:** una línea del extracto del banco, tal como llega.
_Evitar:_ transacción (en este proyecto es otra cosa: ver Transacción).
```

- Un término por entrada, en **negrita**, con una o dos frases de qué es para el negocio.
- **_Evitar:_** los sinónimos que se usaban y que no se usan más. Es lo que más sirve: corta las confusiones.
- Agrupado por tema, con títulos `##`, si pasa de unos 15 términos.
- **Nada de implementación:** ni tablas, ni clases, ni rutas, ni cómo se calcula en el código. El glosario no es una especificación ni un borrador: es solo el significado de las palabras. Las decisiones van a `docs/decisions/` (skill `office:decisions`).
- Corto: si un término necesita un párrafo, probablemente son dos términos.

## Quién lo lee

- **Todos los agentes,** cuando la tarea usa términos del negocio: buscan en el glosario las palabras del encargo, no lo leen entero. Nombran el código, los tests y los textos con esos términos, y evitan los de "_Evitar:_".
- **El PM,** al empezar una tarea, para escribir los encargos con esas palabras.

## Quién lo escribe y cuándo

Lo escriben el PM y los arquitectos, en el momento en que se aclara un término, no al final:

- **El CEO usa una palabra que choca con el glosario** ("dijiste cancelación, pero el glosario dice que es otra cosa: ¿cuál es?"), o **una palabra ambigua** ("cuenta": ¿el usuario o la cuenta bancaria?): el PM lo pregunta en su ronda de preguntas, y con la respuesta, agrega o corrige la entrada.
- **Un diseño nombra un concepto nuevo del negocio:** el arquitecto lo agrega y lo dice en su reporte.
- **El código dice otra cosa que el glosario:** se le pregunta al CEO cuál vale, y se corrige el que esté mal.

Los developers no lo editan: si encuentran un término que falta o que choca, lo dicen en su reporte.

Agregar o corregir una entrada es un cambio de documentación chico: va en el commit de la tarea, sin pedir aprobación aparte. Borrar o cambiar el significado de un término que ya se usa se le pregunta al CEO.
