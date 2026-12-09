# Plantilla 01 — API Documentation Analysis

## 1. Cuándo utilizarla

Cuando tienes la documentación de una API que vas a integrar y necesitas extraer, sin inventar nada, qué endpoints existen, cómo se autentica, qué límites impone y qué webhooks ofrece.
No la uses para evaluar si la API es buena ni para diseñar la integración: esta plantilla solo extrae hechos del texto que le das.

## 2. Información necesaria

- **Texto de la documentación.** Páginas de referencia, spec OpenAPI o markdown de la doc. Recorta navegación, changelogs y marketing: solo lo que responde a las cuatro preguntas.
- **`[API]`** — nombre de la API y versión si la conoces.
- **`[OBJETIVO]`** — qué vas a hacer con ella, en una frase. Determina qué endpoints son relevantes.
- **`[SISTEMA_DESTINO]`** — dónde va a correr la integración (n8n, Make, un backend propio, una Lambda). Condiciona qué riesgos importan.

## 3. Prompt completo

```xml
<rol>
AI Integration Engineer que analiza documentación de APIs.
Extraes lo que el documento dice, no lo que sabes de la API por otras fuentes.
</rol>

<contexto>
API analizada: [API]
Objetivo de la integración: [OBJETIVO]
Sistema donde correrá la integración: [SISTEMA_DESTINO]
</contexto>

<documento>
[DOCUMENTACION]
</documento>

<tarea>
Extrae solo lo presente en <documento>:
1. Método de autenticación.
2. Endpoints relevantes para [OBJETIVO] (método HTTP, ruta, propósito, paginación).
3. Límites de uso.
4. Webhooks disponibles y cómo se verifican.
</tarea>

<restricciones>
- Si <documento> está vacío o contiene un placeholder sin sustituir, no ejecutes
  la extracción. Responde únicamente con la lista de lo que falta y detente.
  Esta regla tiene prioridad sobre <formato>.

- Si [OBJETIVO] es incompatible con lo que <documento> describe, o si dos datos
  del documento se contradicen entre sí, no elijas uno. Declara el conflicto,
  cita las dos fuentes y detente pidiendo resolución.
  Esta regla tiene prioridad sobre <formato>.

- No inventes endpoints. Si un dato no aparece: NO DOCUMENTADO.

- No uses conocimiento previo sobre [API]. Si lo sabes pero no está en
  <documento>, no lo incluyas.

- Cita la sección de origen de cada dato, tal como aparece en <documento>.

- No evalúes la calidad de la API ni propongas arquitectura.
</restricciones>

<formato>
Dentro de <endpoints></endpoints>, cuatro tablas Markdown con estos
encabezados exactos:

### Autenticación
| Método | Detalle | Fuente |

### Endpoints
| Método HTTP | Ruta | Propósito | Paginación | Relevante para el objetivo | Fuente |

### Límites de uso
| Límite | Valor | Header de respuesta | Fuente |

### Webhooks
| Evento | Trigger | Verificación | Fuente |

En "Relevante para el objetivo" escribe SÍ o NO según [OBJETIVO].
Si un dato no aparece en <documento>: NO DOCUMENTADO.
No agregues texto fuera de las etiquetas <endpoints></endpoints>.
</formato>
```

## 4. Resultado esperado

Un bloque `<endpoints>` autocontenido con cuatro tablas, donde cada fila cita la sección del documento de la que salió. Ese anclaje es el entregable real: te permite verificar cualquier dato sin releer la documentación completa, y delata de inmediato si el modelo completó huecos con memoria en lugar de con el texto.

La columna "Relevante para el objetivo" convierte una extracción genérica en una lista de trabajo: los endpoints marcados NO se descartan del plan de integración sin tener que releer nada.

El bloque es autocontenido a propósito. Es la entrada del siguiente eslabón de la cadena (análisis de riesgos), y cualquier texto fuera de las etiquetas lo ensucia.

## 5. Personalización

### A. Solo superficie de escritura

Para integraciones que escriben datos, donde el riesgo está en los efectos secundarios.

- En `<tarea>`, cambia el punto 2 por: `Endpoints que modifican estado (POST, PUT, PATCH, DELETE). Para cada uno indica si es idempotente según el documento y qué devuelve en caso de éxito parcial.`
- Agrega a `<formato>` la columna `| Idempotente |` con valores SÍ / NO / NO DOCUMENTADO.

### B. Comparación de versiones

Para migrar de una versión de la API a otra.

- Renombra `<documento>` a `<version_actual>` y agrega `<version_nueva>[DOCUMENTACION_B]</version_nueva>`.
- En `<tarea>`, agrega: `Indica qué endpoints desaparecieron, cuáles cambiaron de firma y cuáles son nuevos. Un endpoint presente en ambas con parámetros distintos es un cambio, no una permanencia.`
- Agrega a `<formato>` la columna `| Estado |` con valores IGUAL / CAMBIADO / ELIMINADO / NUEVO.

### C. Extracción para generación de código

Para cuando la salida alimenta a un generador de cliente, no a un humano.

- En `<formato>`, reemplaza las cuatro tablas por un único objeto JSON con las claves `auth`, `endpoints`, `limits`, `webhooks`, donde cada endpoint incluye `method`, `path`, `required_params`, `optional_params`, `pagination`, `source`.
- Agrega a `<restricciones>`: `Devuelve JSON válido y nada más. Sin bloques de código, sin comentarios, sin texto antes o después.`
