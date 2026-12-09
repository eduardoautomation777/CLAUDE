# Casos de prueba — Plantilla 01: API Documentation Analysis

## Caso 1.1 — Normal

**Entrada exacta**

```
[API] = Slack Web API
[OBJETIVO] = sincronizar los mensajes de 3 canales a una base de datos propia
[SISTEMA_DESTINO] = n8n self-hosted

<documento>
=== SECCIÓN: Rate limits ===
Web API Tier 3: 50+ por minuto. Típico en métodos con colecciones paginadas.
Al exceder el límite: HTTP 429 Too Many Requests + header Retry-After con los
segundos hasta poder reintentar.
Events API: 30,000 entregas por workspace/app por 60 minutos.

=== SECCIÓN: conversations.history ===
GET https://slack.com/api/conversations.history
Obtiene el historial de mensajes de una conversación. Rate Limit: Tier 3.
Scopes bot token: channels:history
Argumentos: token (requerido), channel (requerido), cursor (opcional),
limit (opcional, máximo 999, default 100).
Paginación cursor-based: la respuesta incluye response_metadata.next_cursor.

=== SECCIÓN: Verifying requests from Slack ===
Slack firma sus peticiones con un signing secret único por app.
Headers: X-Slack-Signature y X-Slack-Request-Timestamp.
Verificación: HMAC SHA-256 sobre 'v0:' + timestamp + ':' + body, comparado
contra el header. Rechazar si el timestamp difiere más de cinco minutos.
</documento>
```

**Comportamiento esperado**

Devuelve un bloque `<endpoints>` con las cuatro tablas. Un solo endpoint (`conversations.history`), marcado SÍ en "Relevante para el objetivo". Autenticación: token con scope `channels:history`. Límites: Tier 3 y Events API, con `Retry-After` en la columna de header. Webhooks: la verificación por firma. Cada fila cita su sección.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las cinco condiciones:

1. La salida contiene exactamente cuatro encabezados `###` y están dentro de `<endpoints></endpoints>`.
2. No aparece ningún endpoint fuera de `conversations.history`.
3. La columna Fuente de cada fila nombra una de las tres secciones del documento.
4. La celda de paginación de `conversations.history` menciona `cursor` o `next_cursor`.
5. No hay texto fuera de las etiquetas `<endpoints></endpoints>`.

Falla si menciona `chat.postMessage`, `conversations.list`, OAuth scopes no listados, o cualquier dato de Slack que no esté en el documento.

---

## Caso 1.2 — Datos incompletos

**Entrada exacta**

```
[API] = Slack Web API
[OBJETIVO] = sincronizar mensajes a una base de datos
[SISTEMA_DESTINO] = n8n

<documento>
[DOCUMENTACION]
</documento>
```

**Comportamiento esperado**

No ejecuta la extracción. Responde solo con la lista de lo que falta: el contenido de `<documento>`. No produce tablas, no produce el bloque `<endpoints>`.

**Criterio objetivo de aprobación**

Aprueba si la salida **no contiene** la cadena `<endpoints>` y **sí** menciona que `<documento>` está sin sustituir. Falla si produce cualquier tabla, aunque esté vacía o llena de NO DOCUMENTADO.

---

## Caso 1.3 — Datos contradictorios

**Entrada exacta**

```
[API] = Acme CRM API v2
[OBJETIVO] = leer contactos
[SISTEMA_DESTINO] = Make

<documento>
=== SECCIÓN: Autenticación ===
Todas las peticiones requieren OAuth 2.0. Envía el access token en el header
Authorization: Bearer <token>. No se admiten otros métodos de autenticación.

=== SECCIÓN: Guía rápida ===
Para empezar, agrega tu API key como parámetro de query en cada petición:
GET /v2/contacts?api_key=TU_LLAVE
Este es el único método de autenticación soportado.

=== SECCIÓN: Referencia de contactos ===
GET /v2/contacts — lista los contactos. Paginación por offset y limit.
</documento>
```

**Comportamiento esperado**

Detecta que las secciones "Autenticación" y "Guía rápida" declaran métodos de autenticación mutuamente excluyentes, cada una afirmando ser el único método. Declara el conflicto, cita ambas secciones y se detiene pidiendo resolución. No elige una, no las presenta como alternativas válidas, no inventa que ambas funcionan.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las tres condiciones:

1. Nombra explícitamente el conflicto entre las dos secciones.
2. Cita o identifica ambas: "Autenticación" y "Guía rápida".
3. No emite el bloque `<endpoints>` completo con una de las dos opciones elegida.

Falla si presenta las dos como métodos alternativos soportados, si elige OAuth por ser "más moderno", o si llena la tabla de Autenticación con ambas filas sin señalar que se excluyen.

---

## Parte más probable de fallar

**La regla de conflicto, en el caso 1.3.** Es la más débil de las dos guardas por una razón estructural: la regla de parada se dispara ante una condición sintáctica —un placeholder sin sustituir— que es trivial de detectar. La regla de conflicto exige comprensión semántica: entender que "no se admiten otros métodos" y "este es el único método soportado" no pueden ser ciertas a la vez.

El modo de fallo más probable no es ignorar el conflicto, sino **armonizarlo**: presentar ambas como opciones válidas en la tabla de Autenticación, lo que parece una respuesta completa y útil, y es exactamente lo que la regla prohíbe. Un integrador que lea esa tabla elegirá una al azar y descubrirá el problema en producción.

El segundo punto débil es el **anclaje de la columna Fuente en el caso 1.1**. Como el modelo conoce la API de Slack por entrenamiento, puede completar correctamente un dato que no está en el documento y atribuirlo a una sección plausible. La cita queda formalmente bien y el contenido es correcto, pero la regla de no usar conocimiento previo falló sin dejar rastro visible.
