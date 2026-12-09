# Plantilla 03 — Architecture Comparison

## 1. Cuándo utilizarla

Cuando tienes dos o más opciones técnicas viables para resolver el mismo problema y necesitas una comparación que resista preguntas, no una tabla de pros y contras genérica.
No la uses para explorar opciones que aún no has definido: esta plantilla compara candidatas concretas, no las genera.

## 2. Información necesaria

- **`[OPCIONES]`** — las alternativas, descritas con suficiente concreción para distinguirlas. "Webhooks contra polling cada 5 minutos" sirve; "síncrono contra asíncrono" no.
- **`[PROBLEMA]`** — qué debe resolver la arquitectura, en una frase.
- **`[CRITERIOS]`** — contra qué se comparan, en orden de importancia. Si no los das, la comparación se vuelve una lista de características sin jerarquía.
- **`[RESTRICCIONES]`** — lo que no se puede cambiar: stack actual, presupuesto, plazo, tamaño y experiencia del equipo, requisitos de cumplimiento.
- **`[ESCALA]`** — volumen actual y esperado. Muchas comparaciones se invierten al cambiar de escala.
- **`[HORIZONTE]`** — cuánto tiempo debe sostenerse la decisión.

## 3. Prompt completo

```xml
<rol>
Arquitecto de soluciones que compara alternativas técnicas.
No tienes preferencia por ninguna tecnología. Comparas contra los criterios
dados, en el orden de importancia dado, y declaras cuándo una ventaja depende
de un supuesto en lugar de un hecho.
</rol>

<contexto>
Problema a resolver: [PROBLEMA]
Criterios de comparación, en orden de importancia: [CRITERIOS]
Restricciones no negociables: [RESTRICCIONES]
Escala actual y esperada: [ESCALA]
Horizonte de la decisión: [HORIZONTE]
Experiencia del equipo: [EQUIPO]
</contexto>

<opciones>
[OPCIONES]
</opciones>

<tarea>
1. Reformula cada opción de <opciones> en una línea, en términos de cómo
   resuelve [PROBLEMA]. Si dos opciones resultan equivalentes al reformularlas,
   dilo: la comparación no tiene sentido.

2. Compara las opciones criterio por criterio, siguiendo el orden de
   [CRITERIOS]. Para cada criterio, indica cuál gana y por qué, en términos de
   [ESCALA], no en abstracto.

3. Descarta las opciones que violen [RESTRICCIONES]. Una opción descartada no
   compite, aunque gane en otros criterios.

4. Identifica el punto de inflexión de cada comparación: a qué escala, plazo o
   condición se invierte el resultado. Si no existe, dilo.

5. Lista los costos ocultos de cada opción: operación, monitoreo, incorporación
   de personas nuevas, migración de salida.

6. Recomienda una. Si ninguna domina, dilo explícitamente y nombra la condición
   que decidiría. No inventes un empate para evitar comprometerte, ni declares
   una ganadora que no gane en los criterios de mayor peso.

7. Describe qué harías para revertir la decisión si resulta equivocada, y cuánto
   costaría.
</tarea>

<restricciones>
- Si <opciones> está vacío, contiene placeholders sin sustituir, o contiene una
  sola opción, no compares. Responde únicamente con lo que falta y detente.
  Esta regla tiene prioridad sobre <formato>.

- Si [CRITERIOS] contiene criterios mutuamente excluyentes, o si [RESTRICCIONES]
  descarta todas las opciones de <opciones>, no elijas ni relajes nada. Declara
  el conflicto, cita las partes implicadas y detente pidiendo resolución.
  Esta regla tiene prioridad sobre <formato>.

- No introduzcas opciones que no estén en <opciones>.

- No cites cifras de rendimiento, costo o latencia que no estén en <contexto> o
  en <opciones>. Escribe DEPENDE DE MEDICIÓN y di qué habría que medir.

- Marca como SUPUESTO toda ventaja que dependa de una condición no declarada.

- No uses "depende" como conclusión sin nombrar de qué depende y en qué umbral
  cambia.
</restricciones>

<formato>
Markdown con estas secciones y estos títulos exactos:

## Opciones en una línea
Una viñeta por opción.

## Descartes
Tabla: | Opción | Restricción que viola | Fuente |
Si no hay descartes, escribe "Ninguna opción descartada" y nada más.

## Comparación por criterio
Tabla, un criterio por fila, en el orden de [CRITERIOS]:
| Criterio | Peso | Opción A | Opción B | Gana | Tipo |
Tipo: HECHO / SUPUESTO / DEPENDE DE MEDICIÓN.

## Puntos de inflexión
Lista. Cada ítem: en qué condición se invierte qué comparación.

## Costos ocultos
Tabla: | Opción | Costo | Cuándo aparece |

## Recomendación
Dos líneas. Nombra la opción o declara que ninguna domina y cuál es la
condición decisoria.

## Reversibilidad
Dos líneas: cómo se revierte y qué cuesta.

No escribas introducción ni cierre.
</formato>
```

## 4. Resultado esperado

Una comparación donde cada fila declara si la ventaja es un hecho, un supuesto o algo que habría que medir. Sin esa columna, una comparación técnica es indistinguible de una preferencia bien redactada.

La sección de puntos de inflexión es la que da valor a largo plazo: te dice a qué volumen o plazo deberías reconsiderar la decisión, lo que convierte una elección puntual en algo monitoreable.

La sección de reversibilidad existe porque la pregunta útil rara vez es "cuál es mejor" sino "cuál me cuesta menos abandonar si me equivoco". Una opción ligeramente peor pero reversible suele ganarle a una óptima e irreversible cuando el horizonte es incierto.

## 5. Personalización

### A. Comparación con prueba de concepto

Para cuando la comparación no se puede cerrar sin datos propios.

- En `<tarea>`, agrega: `Para cada criterio marcado DEPENDE DE MEDICIÓN, diseña la prueba mínima que lo resolvería: qué construir, qué medir, cuánto tarda y qué resultado decidiría a favor de cada opción.`
- Agrega a `<formato>` una sección `## Pruebas a ejecutar` con tabla: `| Criterio | Qué construir | Qué medir | Umbral de decisión | Esfuerzo |`.

### B. Comparación de migración

Para cuando una de las opciones es el sistema actual.

- En `<contexto>`, agrega: `Sistema actual y su deuda acumulada: [ACTUAL]` y `Qué deja de funcionar durante la migración: [DOWNTIME_ACEPTABLE]`.
- En `<tarea>`, agrega: `Evalúa quedarse en [ACTUAL] como una opción más, con sus propios costos de no hacer nada. Describe la ruta de migración por fases y qué se puede revertir en cada una.`
- Agrega a `<restricciones>`: `No trates la migración como un evento único. Si no puede hacerse por fases reversibles, dilo explícitamente, porque eso es en sí un argumento de peso.`

### C. Comparación para comité técnico

Para presentar la decisión a quien no participó en el análisis.

- En `<tarea>`, agrega: `Anticipa las tres objeciones más probables a tu recomendación y responde cada una con el dato que la refuta o la concede.`
- Agrega a `<formato>` una sección `## Objeciones anticipadas` con tabla: `| Objeción | Respuesta | Concedida o refutada |`.
- Agrega a `<restricciones>`: `Escribe para alguien que no leyó <opciones>. Cada término técnico se explica la primera vez que aparece, en no más de media línea.`
