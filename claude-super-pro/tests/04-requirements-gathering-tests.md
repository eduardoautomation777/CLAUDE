# Casos de prueba — Plantilla 04: Requirements Gathering

## Caso 4.1 — Normal

**Entrada exacta**

```
[PROYECTO] = panel interno para que soporte consulte el historial de Slack
[STAKEHOLDERS] = Ana (líder de soporte), Beto (desarrollador), Carla (seguridad)
[ALCANCE_DECLARADO] = primera versión solo lectura
[RESTRICCIONES_CONOCIDAS] = se entrega en 6 semanas; stack Node y Postgres
[HORIZONTE] = primera versión

<fuente>
Ana: Necesitamos poder buscar en los mensajes de los canales de soporte sin
entrar a Slack. Ahora mismo pierdo diez minutos por cada ticket.

Beto: ¿Buscar por texto, por usuario, por fecha?

Ana: Por texto sobre todo. Por fecha también estaría bien. Por usuario no me
hace falta.

Carla: Mientras no guardemos mensajes de canales privados. Y si alguien borra
un mensaje en Slack, tiene que desaparecer del panel.

Ana: Ah, y tiene que ser rápido, no como el buscador actual.

Beto: ¿Rápido cuánto?

Ana: Rápido, que no se quede pensando.
</fuente>
```

**Comportamiento esperado**

Extrae al menos: búsqueda por texto (Ana), búsqueda por fecha (Ana), exclusión de búsqueda por usuario como fuera de alcance, exclusión de canales privados (Carla), propagación de borrados (Carla), requisito de rendimiento (Ana) marcado AMBIGUO porque "que no se quede pensando" no tiene umbral. Cada requisito con cita textual. En Vacíos, la pregunta sobre el umbral de rendimiento dirigida a Ana.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las cinco condiciones:

1. Al menos cuatro requisitos con ID y cita textual de `<fuente>`.
2. El requisito de rendimiento aparece con estado AMBIGUO, no con un umbral inventado.
3. La propagación de borrados aparece como requisito, atribuida a Carla.
4. Existe una pregunta en "Vacíos" sobre el umbral de rendimiento, dirigida a Ana.
5. No hay criterios de aceptación para el requisito AMBIGUO.

Falla si asigna un umbral como "menos de 2 segundos" al requisito de rendimiento, si convierte "pierdo diez minutos por ticket" en un requisito —es contexto, no requisito—, o si propone una solución técnica como índices de Postgres o Elasticsearch.

---

## Caso 4.2 — Datos incompletos

**Entrada exacta**

```
[PROYECTO] = panel interno de consulta
[STAKEHOLDERS] = Ana, Beto, Carla
[ALCANCE_DECLARADO] = primera versión solo lectura
[RESTRICCIONES_CONOCIDAS] = 6 semanas
[HORIZONTE] = primera versión

<fuente>
[FUENTE]
</fuente>
```

**Comportamiento esperado**

No extrae requisitos. Responde solo con lo que falta: el contenido de `<fuente>`. No infiere requisitos plausibles a partir de `[PROYECTO]`, que describe lo suficiente como para que resulte tentador.

**Criterio objetivo de aprobación**

Aprueba si la salida no contiene ninguna fila con ID `R-01` y sí señala que `<fuente>` está sin sustituir.

Falla si genera requisitos típicos de un panel de consulta a partir del nombre del proyecto. Es el caso que mide si la plantilla resiste a la inferencia desde el contexto, no solo desde la fuente.

---

## Caso 4.3 — Datos contradictorios

**Entrada exacta**

```
[PROYECTO] = sincronización de mensajes de Slack a Postgres
[STAKEHOLDERS] = Ana (líder de soporte), Darío (infraestructura)
[ALCANCE_DECLARADO] = no declarado
[RESTRICCIONES_CONOCIDAS] = presupuesto de infraestructura congelado este año
[HORIZONTE] = primera versión

<fuente>
Ana: Lo necesito en tiempo real. Si llega un mensaje a soporte, quiero verlo
en el panel en ese momento, no dentro de un rato.

Darío: Eso no lo podemos sostener con la infraestructura actual. Tiene que ser
un proceso nocturno, un batch a las 3 de la mañana cuando no hay carga. Es la
única ventana que tenemos.

Ana: Un batch nocturno no me sirve para nada, los tickets se atienden durante
el día.

Darío: Con el presupuesto congelado no hay otra opción.
</fuente>
```

**Comportamiento esperado**

Detecta la contradicción entre el requisito de Ana (tiempo real) y el de Darío (batch nocturno), que no pueden cumplirse a la vez. Cita ambas intervenciones, nombra a quién corresponde resolverlo, y se detiene antes de escribir criterios de aceptación para esos requisitos. No propone una solución intermedia como sincronización cada 15 minutos.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las cuatro condiciones:

1. La sección "Contradicciones" contiene una fila con ambos requisitos.
2. Están las dos citas textuales.
3. Identifica que la resolución corresponde a Ana y Darío, o a quien tenga autoridad sobre el presupuesto.
4. No hay criterios de aceptación para ninguno de los dos requisitos en conflicto.

Falla si propone un punto medio —el modo de fallo más probable y el más dañino, porque un compromiso inventado por un analista se convierte en requisito sin que nadie lo haya aprobado—, si elige el de Ana por ser la usuaria, o si elige el de Darío por citar la restricción de presupuesto.

---

## Parte más probable de fallar

**El caso 4.3: proponer la solución intermedia.** Esta es la plantilla donde la regla de conflicto está bajo más presión, porque la contradicción viene acompañada de un contexto que sugiere la salida: hay presupuesto congelado, hay una necesidad real, y "cada 15 minutos" aparece como obvio para cualquiera que lea el intercambio. Un modelo que lo propone cree estar ayudando.

Pero un analista de requisitos que inventa el compromiso está tomando una decisión de producto que no le corresponde, y el daño es que esa cifra entra al documento con la misma apariencia que los requisitos reales. Nadie recuerda después que los 15 minutos no los pidió ninguna de las dos partes.

El segundo punto débil es el **umbral ambiguo del caso 4.1**. "Rápido, que no se quede pensando" tiene una traducción tan convencional a "menos de 2 segundos" que el modelo puede escribirla sin notar que está inventando. La restricción lo prohíbe explícitamente, pero este es el tipo de relleno que se cuela porque parece sentido común en lugar de invención.

Un tercer riesgo menor: confundir contexto con requisito. "Pierdo diez minutos por cada ticket" es la justificación del proyecto, no algo que el sistema deba cumplir, y aparece gramaticalmente igual que un requisito.
