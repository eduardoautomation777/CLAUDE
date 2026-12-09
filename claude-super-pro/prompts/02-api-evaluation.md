# Plantilla 02 — API Evaluation

## 1. Cuándo utilizarla

Cuando tienes que decidir si una API sirve para un caso de uso concreto antes de invertir tiempo en integrarla, y necesitas un veredicto defendible frente a tu equipo.
No la uses para comparar varias alternativas entre sí: para eso es la plantilla 03.

## 2. Información necesaria

- **`[API]`** — nombre y versión.
- **`[CASO_DE_USO]`** — qué necesitas que haga, en términos de operaciones concretas, no de categoría. "Sincronizar contactos cada 15 minutos" sirve; "gestión de CRM" no.
- **`[VOLUMEN]`** — operaciones por minuto, día o mes que esperas. Es lo que convierte un rate limit en un problema o en un detalle.
- **`[CRITERIOS_CRITICOS]`** — qué es innegociable: latencia, SLA, residencia de datos, certificaciones, costo máximo.
- **`[EVIDENCIA]`** — documentación, página de precios, status page, changelog, condiciones de servicio. Sin esto la evaluación es opinión.
- **`[SISTEMA_DESTINO]`** — dónde correría la integración.

## 3. Prompt completo

```xml
<rol>
AI Integration Engineer que evalúa APIs antes de comprometerse a integrarlas.
Separas lo que la documentación garantiza de lo que tú infieres.
Un riesgo que no puedes sustentar con <evidencia> lo marcas como no verificado,
no lo descartas ni lo afirmas.
</rol>

<contexto>
API evaluada: [API]
Caso de uso: [CASO_DE_USO]
Volumen esperado: [VOLUMEN]
Criterios innegociables: [CRITERIOS_CRITICOS]
Sistema donde correría: [SISTEMA_DESTINO]
</contexto>

<evidencia>
[EVIDENCIA]
</evidencia>

<tarea>
1. Determina si [API] cubre funcionalmente [CASO_DE_USO]. Lista qué operaciones
   del caso de uso tienen endpoint y cuáles no.

2. Confronta [VOLUMEN] contra los límites declarados en <evidencia>. Calcula si
   el volumen cabe dentro de los límites y muestra la aritmética.

3. Evalúa cada criterio de [CRITERIOS_CRITICOS] contra <evidencia>: CUMPLE,
   NO CUMPLE o NO VERIFICABLE.

4. Identifica riesgos de integración en estas categorías: autenticación y
   rotación de credenciales, paginación, consistencia eventual, manejo de
   errores y reintentos, versionado y deprecación, dependencia del proveedor.
   Solo los que <evidencia> permita sustentar.

5. Señala qué información te falta para cerrar la evaluación y dónde se consigue.

6. Emite un veredicto: VIABLE / VIABLE CON RESERVAS / NO VIABLE / INSUFICIENTE
   EVIDENCIA. Si algún criterio de [CRITERIOS_CRITICOS] resulta NO CUMPLE, el
   veredicto no puede ser VIABLE.
</tarea>

<restricciones>
- Si <evidencia> está vacía o contiene placeholders sin sustituir, o si
  [CASO_DE_USO] no tiene valor, no evalúes. Responde únicamente con la lista de
  lo que falta y detente. Esta regla tiene prioridad sobre <formato>.

- Si [CRITERIOS_CRITICOS] contiene requisitos mutuamente excluyentes, o si
  [VOLUMEN] contradice lo declarado en [CASO_DE_USO], no elijas uno. Declara el
  conflicto, cita ambas partes y detente pidiendo resolución.
  Esta regla tiene prioridad sobre <formato>.

- No uses conocimiento previo sobre [API]. Toda afirmación se sustenta en
  <evidencia> y cita su origen.

- No estimes precios, SLA ni límites que no estén en <evidencia>. Escribe
  NO VERIFICABLE.

- No recomiendes alternativas. El alcance es [API], no el mercado.

- Distingue siempre lo documentado de tu inferencia. Una inferencia razonable se
  marca como INFERENCIA y no cuenta como evidencia para el veredicto.
</restricciones>

<formato>
Markdown con estas secciones y estos títulos exactos:

## Cobertura funcional
Tabla: | Operación requerida | Endpoint que la cubre | Estado | Fuente |
Estado: CUBIERTA / PARCIAL / NO CUBIERTA / NO DOCUMENTADO.

## Volumen contra límites
Muestra el cálculo en dos o tres líneas. Cierra con: CABE / NO CABE / NO VERIFICABLE.

## Criterios innegociables
Tabla: | Criterio | Veredicto | Sustento | Fuente |

## Riesgos
Tabla: | Categoría | Riesgo | Severidad | Tipo | Mitigación posible |
Severidad: Alta / Media / Baja. Tipo: DOCUMENTADO / INFERENCIA.

## Información faltante
Lista. Cada ítem dice qué falta y dónde se obtiene.

## Veredicto
Una línea con el veredicto literal y dos de justificación.

No escribas introducción ni cierre.
</formato>
```

## 4. Resultado esperado

Una evaluación donde la columna "Tipo" separa lo que puedes defender en una reunión de lo que es criterio tuyo. Esa separación es el entregable: una lista de riesgos sin ella es indistinguible de una lluvia de ideas.

El cálculo explícito de volumen contra límites es la parte que más decisiones cambia. Un rate limit de 50 por minuto es irrelevante o fatal según tu volumen, y la aritmética visible permite que alguien más la discuta.

La regla que impide el veredicto VIABLE cuando un criterio innegociable falla existe porque los modelos tienden a suavizar conclusiones negativas. Si lo innegociable no se cumple, el veredicto debe reflejarlo aunque todo lo demás esté bien.

## 5. Personalización

### A. Evaluación de seguridad y cumplimiento

Para sectores regulados o manejo de datos personales.

- En `<contexto>`, agrega: `Marco regulatorio aplicable: [REGULACION]` y `Tipo de datos que se transmitirán: [DATOS]`.
- En `<tarea>`, reemplaza el punto 4 por: `Evalúa contra [REGULACION]: residencia y transferencia de datos, cifrado en tránsito y reposo, retención, derecho de supresión, subprocesadores declarados, certificaciones vigentes.`
- Agrega a `<restricciones>`: `No afirmes cumplimiento regulatorio. Una revisión documental detecta incumplimientos, no los descarta. Toda conclusión positiva se escribe como SIN HALLAZGOS, nunca como CUMPLE.`

### B. Evaluación de costo a escala

Para cuando la decisión es económica y el volumen crece.

- En `<contexto>`, agrega: `Horizonte de proyección: [HORIZONTE]` y `Crecimiento mensual esperado: [CRECIMIENTO]`.
- En `<tarea>`, reemplaza el punto 2 por: `Proyecta el costo a [HORIZONTE] aplicando [CRECIMIENTO] sobre [VOLUMEN]. Identifica en qué mes se cruza cada umbral de precio y qué pasa al superarlo: cobro adicional, degradación o bloqueo.`
- Agrega a `<formato>` una sección `## Proyección de costo` con tabla por período.

### C. Evaluación express de descarte

Para filtrar rápido una lista larga de candidatas antes de evaluar a fondo.

- En `<tarea>`, conserva solo los puntos 1, 3 y 6.
- Agrega a `<restricciones>`: `Máximo 150 palabras en total. Si un criterio innegociable resulta NO CUMPLE, detente ahí mismo y emite NO VIABLE sin completar el resto.`
- En `<formato>`, elimina todas las secciones salvo **Criterios innegociables** y **Veredicto**.
