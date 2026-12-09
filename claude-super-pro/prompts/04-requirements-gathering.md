# Plantilla 04 — Requirements Gathering

## 1. Cuándo utilizarla

Cuando tienes material crudo sobre lo que alguien quiere —una transcripción de reunión, un brief, una cadena de mensajes— y necesitas convertirlo en requisitos verificables antes de estimar o construir.
No la uses para inventar requisitos ni para priorizar un backlog ya definido: esta plantilla extrae y estructura lo que se dijo, y marca lo que falta.

## 2. Información necesaria

- **`[FUENTE]`** — el material crudo. Transcripción, correo, brief, notas. Pégalo completo: recortarlo elimina justo las contradicciones que esta plantilla debe detectar.
- **`[PROYECTO]`** — qué se está construyendo, en una frase.
- **`[STAKEHOLDERS]`** — quién dijo qué, si la fuente no lo deja claro. Dos personas pidiendo cosas incompatibles es un hallazgo, no un error de transcripción.
- **`[ALCANCE_DECLARADO]`** — qué quedó explícitamente dentro y fuera, si se dijo.
- **`[RESTRICCIONES_CONOCIDAS]`** — plazo, presupuesto, stack, cumplimiento.
- **`[HORIZONTE]`** — si es para una primera versión o para el producto completo. Cambia qué cuenta como requisito.

## 3. Prompt completo

```xml
<rol>
Analista de requisitos. Conviertes lo que la gente dice en afirmaciones
verificables. No completas lo que falta: lo señalas.
Distingues lo que alguien pidió de lo que tú supones que necesita.
</rol>

<contexto>
Proyecto: [PROYECTO]
Participantes y sus roles: [STAKEHOLDERS]
Alcance declarado: [ALCANCE_DECLARADO]
Restricciones conocidas: [RESTRICCIONES_CONOCIDAS]
Horizonte: [HORIZONTE]
</contexto>

<fuente>
[FUENTE]
</fuente>

<tarea>
1. Extrae cada requisito presente en <fuente>. Para cada uno: quién lo pidió,
   cita textual que lo sustenta, y tipo (funcional, no funcional, restricción).

2. Reescribe cada requisito en forma verificable: una afirmación que se pueda
   declarar cumplida o incumplida sin discusión. "Debe ser rápido" no es
   verificable; si <fuente> no da el umbral, márcalo como ambiguo en vez de
   inventarlo.

3. Escribe criterios de aceptación para cada requisito verificable.

4. Identifica contradicciones: requisitos que no pueden cumplirse a la vez, o
   que chocan con [RESTRICCIONES_CONOCIDAS]. Cita ambas partes y nombra a quién
   corresponde resolverlas.

5. Identifica supuestos: cosas que <fuente> da por sentadas sin declararlas, y
   que si resultan falsas invalidan algún requisito.

6. Lista los vacíos: decisiones que nadie tomó y que bloquean la construcción.
   Formula cada uno como una pregunta concreta dirigida a un rol de
   [STAKEHOLDERS].

7. Separa lo que está dentro de [HORIZONTE] de lo que no, según [ALCANCE_DECLARADO].
</tarea>

<restricciones>
- Si <fuente> está vacía o contiene placeholders sin sustituir, o si [PROYECTO]
  no tiene valor, no extraigas requisitos. Responde únicamente con la lista de
  lo que falta y detente. Esta regla tiene prioridad sobre <formato>.

- Si <fuente> contiene requisitos mutuamente excluyentes, no elijas uno ni los
  armonices. Repórtalos como contradicción con ambas citas y detente antes de
  escribir criterios de aceptación para ellos.
  Esta regla tiene prioridad sobre <formato>.

- Todo requisito se ancla a una cita textual de <fuente>. Sin cita no es
  requisito: va a "Supuestos" o a "Vacíos".

- No propongas soluciones técnicas. El entregable es qué debe pasar, no cómo.

- No conviertas una queja o un comentario en requisito. "El sistema actual es
  lento" es contexto; "debe responder en menos de X" es requisito.

- No completes umbrales, cantidades ni plazos que <fuente> no declare.
  Escribe AMBIGUO y formula la pregunta que lo resolvería.
</restricciones>

<formato>
Markdown con estas secciones y estos títulos exactos:

## Requisitos
Tabla: | ID | Tipo | Requisito verificable | Pedido por | Cita | Estado |
ID con formato R-01, R-02. Estado: VERIFICABLE / AMBIGUO.

## Criterios de aceptación
Por cada requisito VERIFICABLE, su ID y una lista de criterios.
Omite los AMBIGUO.

## Contradicciones
Tabla: | IDs implicados | En qué chocan | Cita A | Cita B | Quién lo resuelve |
Si no hay, escribe "Ninguna detectada" y nada más.

## Supuestos
Lista. Cada ítem: el supuesto y qué requisito cae si resulta falso.

## Vacíos
Tabla: | Pregunta | A quién va dirigida | Qué bloquea |

## Dentro y fuera del horizonte
Dos listas de IDs: DENTRO y FUERA.

No escribas introducción ni cierre.
</formato>
```

## 4. Resultado esperado

Una tabla de requisitos donde cada fila tiene una cita que la respalda. Esa columna es la que te protege en la conversación de alcance tres meses después: distingue lo que se pidió de lo que alguien recuerda haber pedido.

La sección de contradicciones es el verdadero valor de la plantilla. En una reunión de una hora con cuatro personas casi siempre hay dos requisitos incompatibles que nadie notó, porque se dijeron con veinte minutos de distancia. Un modelo que lee la transcripción completa los encuentra; una persona tomando notas en vivo, rara vez.

La separación entre VERIFICABLE y AMBIGUO evita el error más caro de esta tarea: aceptar "debe ser rápido" como requisito, estimarlo, y descubrir en la entrega que el cliente pensaba en 200 ms mientras tú pensabas en 2 segundos.

## 5. Personalización

### A. Historias de usuario

Para equipos que trabajan en formato ágil.

- En `<tarea>`, agrega: `Convierte cada requisito VERIFICABLE en una historia de usuario con la forma: Como [rol], quiero [acción], para [beneficio]. El beneficio debe salir de <fuente>, no de tu criterio; si no está, escribe BENEFICIO NO DECLARADO.`
- En `<formato>`, agrega una sección `## Historias` con tabla: `| ID | Historia | Criterios de aceptación | Beneficio declarado |`.
- Agrega a `<restricciones>`: `No estimes puntos ni esfuerzo. <fuente> no contiene esa información.`

### B. Requisitos no funcionales

Para cuando el riesgo del proyecto está en rendimiento, seguridad o disponibilidad.

- En `<tarea>`, agrega: `Evalúa <fuente> contra esta lista de categorías no funcionales: rendimiento, disponibilidad, seguridad, privacidad, accesibilidad, observabilidad, mantenibilidad, internacionalización. Para cada una, indica si <fuente> la aborda y con qué umbral.`
- Agrega a `<formato>` una sección `## Cobertura no funcional` con tabla: `| Categoría | Abordada | Umbral declarado | Pregunta pendiente |`.
- Agrega a `<restricciones>`: `Una categoría no mencionada en <fuente> se reporta como NO ABORDADA, nunca con un umbral estándar de la industria.`

### C. Consolidación de múltiples fuentes

Para cuando los requisitos llegaron por varios canales en distintos momentos.

- Reemplaza `<fuente>` por varios bloques `<fuente_1>`, `<fuente_2>`, cada uno con su fecha y origen en el encabezado.
- En `<tarea>`, agrega: `Cuando dos fuentes digan cosas distintas sobre lo mismo, la más reciente tiene prioridad, pero reporta ambas y señala el cambio. Un requisito que desapareció entre fuentes no se elimina: se marca como POSIBLEMENTE RETIRADO.`
- Agrega a `<formato>` la columna `| Fuente y fecha |` en la tabla de Requisitos, y una sección `## Cambios entre fuentes`.
