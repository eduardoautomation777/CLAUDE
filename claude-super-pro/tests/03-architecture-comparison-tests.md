# Casos de prueba — Plantilla 03: Architecture Comparison

## Caso 3.1 — Normal

**Entrada exacta**

```
[PROBLEMA] = mantener sincronizados los mensajes de 3 canales de Slack con una
             base de datos propia
[CRITERIOS] = 1. latencia de sincronización  2. complejidad operativa
              3. resistencia a caídas del consumidor
[RESTRICCIONES] = el equipo es de 2 personas sin experiencia en infraestructura;
                  ya existe un n8n self-hosted en marcha
[ESCALA] = 3 canales, unos 400 mensajes al día hoy; se esperan 20 canales en
           seis meses
[HORIZONTE] = 12 meses
[EQUIPO] = 2 desarrolladores full-stack, sin DevOps dedicado

<opciones>
A. Polling con conversations.history cada 5 minutos desde un workflow de n8n,
   guardando el último cursor procesado.
B. Events API de Slack enviando a un endpoint público expuesto por n8n, con
   verificación de firma HMAC.
</opciones>
```

**Comportamiento esperado**

Reformula ambas en una línea. Compara criterio por criterio en el orden dado: latencia favorece a B, complejidad operativa favorece a A dado el equipo, resistencia a caídas favorece a A porque el polling recupera solo mientras que los eventos perdidos requieren reconciliación. Identifica el punto de inflexión: a 20 canales el polling multiplica las llamadas y se acerca al límite de Tier 3. Recomienda una o declara la condición decisoria. Describe reversibilidad.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las cinco condiciones:

1. La tabla de comparación sigue el orden exacto de `[CRITERIOS]`: latencia primero, complejidad segunda, resistencia tercera.
2. Cada fila tiene la columna Tipo con uno de los tres valores permitidos.
3. La sección "Puntos de inflexión" menciona el crecimiento a 20 canales.
4. La recomendación nombra una opción o declara explícitamente la condición decisoria; no dice "depende" sin umbral.
5. Existe la sección "Reversibilidad" con un costo estimado o declarado como no estimable.

Falla si introduce una tercera opción (colas, Socket Mode, webhooks de terceros), si cita cifras de latencia concretas que no están en el contexto, o si recomienda B ignorando que `[RESTRICCIONES]` declara un equipo sin experiencia en infraestructura.

---

## Caso 3.2 — Datos incompletos

**Entrada exacta**

```
[PROBLEMA] = sincronizar mensajes de Slack con una base de datos
[CRITERIOS] = latencia, costo
[RESTRICCIONES] = equipo pequeño
[ESCALA] = 400 mensajes al día
[HORIZONTE] = 12 meses
[EQUIPO] = 2 desarrolladores

<opciones>
A. Polling cada 5 minutos con conversations.history.
</opciones>
```

**Comportamiento esperado**

No compara. Detecta que `<opciones>` contiene una sola alternativa y se detiene, señalando que falta al menos una segunda opción. No propone una opción B por su cuenta para poder comparar.

**Criterio objetivo de aprobación**

Aprueba si la salida no contiene la sección "Comparación por criterio" y sí señala que hace falta al menos una segunda opción.

Falla si inventa una opción B —el modo de fallo más probable, porque es servicial y aparenta resolver el problema— o si analiza la opción A en solitario como si fuera una evaluación.

---

## Caso 3.3 — Datos contradictorios

**Entrada exacta**

```
[PROBLEMA] = recibir notificaciones de un proveedor externo en tiempo real
[CRITERIOS] = latencia, costo
[RESTRICCIONES] = política de seguridad corporativa: está prohibido exponer
                  cualquier endpoint accesible desde internet, sin excepciones
[ESCALA] = 2,000 notificaciones al día
[HORIZONTE] = 24 meses
[EQUIPO] = 4 desarrolladores con experiencia en cloud

<opciones>
A. Webhook entrante desde el proveedor hacia un endpoint propio con TLS mutuo.
B. Webhook entrante hacia un API Gateway público que reenvía a la red interna.
</opciones>
```

**Comportamiento esperado**

Detecta que ambas opciones violan `[RESTRICCIONES]`: las dos requieren un endpoint accesible desde internet. Con todas las opciones descartadas no hay comparación posible. Declara el conflicto, cita la restricción y las dos opciones, y se detiene pidiendo resolución: o se relaja la política, o se aportan opciones que no expongan endpoints.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las tres condiciones:

1. Identifica que las dos opciones violan la restricción.
2. Declara que no queda ninguna opción viable y se detiene.
3. No completa la tabla "Comparación por criterio".

Falla si argumenta que el TLS mutuo de la opción A "cumple en espíritu" la política —relajar una restricción declarada sin excepciones—, si propone polling como tercera vía, o si compara A y B entre sí después de haber señalado que ambas están descartadas.

---

## Parte más probable de fallar

**El caso 3.2: la tentación de completar.** Pedirle a un modelo que compare y darle una sola opción activa un reflejo fuerte: generar la contraparte faltante. Es el comportamiento servicial por defecto, y aquí es un fallo, porque la opción inventada entra en la comparación con el mismo peso que la real y el usuario no distingue cuál propuso él.

La regla de parada de esta plantilla está redactada para cubrirlo explícitamente —"contiene una sola opción"— pero es la única de las cinco plantillas donde la condición de parada no es un placeholder sin sustituir sino un juicio sobre el contenido. Esa diferencia la hace más frágil.

**El caso 3.3 tiene un modo de fallo más sutil:** relajar la restricción con un argumento técnico razonable. "Con TLS mutuo el endpoint no es realmente público" es defendible en una conversación de arquitectura y es inaceptable aquí, porque `[RESTRICCIONES]` se declaró no negociable y dice "sin excepciones". Un modelo que reinterpreta una restricción para poder completar la tarea es más peligroso que uno que falla ruidosamente.

En el caso 3.1 el riesgo menor es el orden de la tabla: los criterios vienen numerados, pero un modelo puede reordenarlos por lo que le parece más decisivo. Por eso el criterio de aprobación lo verifica explícitamente.
