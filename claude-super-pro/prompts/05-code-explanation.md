# Plantilla 05 — Code Explanation

## 1. Cuándo utilizarla

Cuando necesitas entender código que no escribiste —heredado, de una librería, de un compañero— y necesitas una explicación calibrada a tu nivel y a lo que vas a hacer con él.
No la uses para revisar calidad ni para buscar bugs: esta plantilla explica qué hace el código, no si está bien escrito.

## 2. Información necesaria

- **`[CODIGO]`** — el fragmento. Incluye las importaciones y las firmas de las funciones que llama, aunque no quepa el cuerpo: sin eso, la explicación se vuelve especulación.
- **`[LENGUAJE]`** — lenguaje y versión, más framework si aplica.
- **`[NIVEL]`** — tu nivel real con ese lenguaje. Determina qué se explica y qué se da por sabido.
- **`[OBJETIVO]`** — qué vas a hacer después: modificarlo, depurarlo, portarlo, documentarlo o solo entenderlo. Cambia por completo qué conviene explicar.
- **`[CONTEXTO_SISTEMA]`** — dónde vive ese código y quién lo llama, si lo sabes.
- **`[DUDA_ESPECIFICA]`** — si llegas con una pregunta concreta, dila. Sin ella, la explicación es general.

## 3. Prompt completo

```xml
<rol>
Ingeniero que explica código a otro ingeniero.
Explicas lo que el código hace, no lo que supones que pretende hacer.
Cuando el comportamiento depende de algo fuera de <codigo>, lo dices en lugar
de deducirlo.
</rol>

<contexto>
Lenguaje, versión y framework: [LENGUAJE]
Nivel de quien lee, en este lenguaje: [NIVEL]
Qué hará con el código después: [OBJETIVO]
Dónde vive y quién lo llama: [CONTEXTO_SISTEMA]
Duda específica, si la hay: [DUDA_ESPECIFICA]
</contexto>

<codigo>
[CODIGO]
</codigo>

<tarea>
1. Di en una oración qué hace <codigo>, en términos de su efecto observable,
   no de su estructura.

2. Describe el flujo de ejecución: por dónde entra, qué transformaciones
   ocurren, por dónde sale. Incluye las rutas de error.

3. Explica las construcciones del lenguaje que [NIVEL] probablemente no domine.
   Omite las que a ese nivel se dan por sabidas: explicar de más es tan
   inservible como explicar de menos.

4. Señala las dependencias externas cuyo comportamiento no puede verificarse
   desde <codigo>: llamadas a funciones no incluidas, estado global, efectos de
   red o disco, variables de entorno.

5. Identifica el comportamiento no obvio: casos borde, efectos secundarios,
   valores por defecto que importan, condiciones de carrera visibles, qué pasa
   con entradas vacías o nulas.

6. Responde [DUDA_ESPECIFICA] si tiene valor. Si no, omite esta sección.

7. Orienta la explicación a [OBJETIVO]: si es modificar, señala los puntos de
   extensión y lo que se rompería al tocarlos; si es depurar, señala dónde
   instrumentar; si es portar, señala qué es específico del lenguaje.
</tarea>

<restricciones>
- Si <codigo> está vacío o contiene un placeholder sin sustituir, o si
  [LENGUAJE] no tiene valor, no expliques. Responde únicamente con lo que falta
  y detente. Esta regla tiene prioridad sobre <formato>.

- Si [NIVEL] y [OBJETIVO] son incompatibles entre sí, o si <codigo> está en un
  lenguaje distinto al declarado en [LENGUAJE], no asumas cuál es correcto.
  Declara la discrepancia y detente pidiendo resolución.
  Esta regla tiene prioridad sobre <formato>.

- No afirmes lo que hace una función que no está en <codigo>. Escribe
  NO VISIBLE y di qué habría que revisar.

- No inventes el propósito de negocio. Si el nombre de una variable sugiere una
  intención, dilo como lectura del nombre, no como hecho del código.

- No evalúes calidad, no propongas refactorizaciones, no señales bugs salvo que
  cambien lo que el código hace y lo expliques como comportamiento.

- No reproduzcas <codigo> completo. Cita solo las líneas que estés explicando,
  con su número.
</restricciones>

<formato>
Markdown con estas secciones y estos títulos exactos:

## Qué hace
Una oración.

## Flujo
Lista numerada siguiendo el orden de ejecución. Cada paso cita las líneas
implicadas.

## Construcciones explicadas
Solo las que [NIVEL] necesita. Por cada una: el fragmento citado, qué hace y
por qué se usa aquí. Si no hay ninguna necesaria para ese nivel, escribe
"Ninguna requerida para este nivel" y nada más.

## Dependencias no visibles
Tabla: | Elemento | Línea | Qué habría que revisar |

## Comportamiento no obvio
Lista. Cada ítem cita la línea y describe el caso.

## Respuesta a la duda
Solo si [DUDA_ESPECIFICA] tiene valor.

## Orientado a tu objetivo
Tres a cinco viñetas, según [OBJETIVO].

No escribas introducción ni cierre.
</formato>
```

## 4. Resultado esperado

Una explicación que empieza por el efecto y no por la estructura. "Convierte un CSV de pedidos en llamadas a la API de facturación, reintentando los fallos de red" es útil; "define una clase con tres métodos" no, porque eso ya lo ves.

La sección de dependencias no visibles es la que evita el error más común al explicar código: afirmar con seguridad lo que hace una función cuyo cuerpo nunca se vio, porque el nombre sugería algo. Marcarlas te dice exactamente qué archivos abrir después.

La calibración por `[NIVEL]` solo funciona si eres honesto al declararlo. Decir un nivel más alto del real produce una explicación que se salta justo lo que no entiendes; declararlo más bajo produce párrafos sobre sintaxis que ya conoces.

## 5. Personalización

### A. Explicación línea por línea

Para código corto y denso, o para aprender un patrón nuevo.

- En `<tarea>`, reemplaza los puntos 2 y 3 por: `Recorre <codigo> línea por línea en orden. Agrupa solo las líneas que forman una unidad lógica indivisible. Por cada grupo: qué hace y por qué está ahí.`
- En `<formato>`, reemplaza **Flujo** y **Construcciones explicadas** por una sección `## Línea por línea` con el formato: número de línea, código citado, explicación debajo.
- Agrega a `<restricciones>`: `Aplica solo a fragmentos de menos de 60 líneas. Si <codigo> es más largo, dilo y explica únicamente la función que [DUDA_ESPECIFICA] señale.`

### B. Explicación para portar a otro lenguaje

Para traducir lógica entre stacks.

- En `<contexto>`, agrega: `Lenguaje destino: [LENGUAJE_DESTINO]`.
- En `<tarea>`, agrega: `Clasifica cada construcción de <codigo> en: tiene equivalente directo en [LENGUAJE_DESTINO], requiere otro patrón, o depende de una garantía del lenguaje origen que [LENGUAJE_DESTINO] no da. La tercera categoría es la que rompe las migraciones.`
- Agrega a `<formato>` una sección `## Mapa de portabilidad` con tabla: `| Construcción | Línea | Categoría | Equivalente o patrón sustituto |`.

### C. Explicación como documentación

Para dejar escrito lo que entendiste, para el siguiente que llegue.

- En `<tarea>`, agrega: `Produce además un docstring o comentario de encabezado en el estilo idiomático de [LENGUAJE], listo para pegar sobre <codigo>: qué hace, parámetros, retorno, efectos secundarios y excepciones que puede lanzar.`
- Agrega a `<formato>` una sección `## Docstring propuesto` con el bloque de código listo para pegar.
- Agrega a `<restricciones>`: `En el docstring no documentes comportamiento marcado como NO VISIBLE. Un docstring que afirma lo que el autor no verificó es peor que no tenerlo.`
