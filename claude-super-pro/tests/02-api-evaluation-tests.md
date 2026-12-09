# Casos de prueba — Plantilla 02: API Evaluation

## Caso 2.1 — Normal

**Entrada exacta**

```
[API] = Slack Web API
[CASO_DE_USO] = leer el historial de 3 canales cada 5 minutos y guardarlo
[VOLUMEN] = 3 llamadas cada 5 minutos = 36 llamadas por hora
[CRITERIOS_CRITICOS] = sin costo adicional sobre el plan actual; los datos no
                       salen de la infraestructura propia
[SISTEMA_DESTINO] = n8n self-hosted

<evidencia>
Web API Tier 3: 50+ peticiones por minuto, por método, por workspace, por app.
conversations.history está clasificado como Tier 3.
Al exceder el límite: HTTP 429 con header Retry-After.
Apps fuera del Slack Marketplace: Tier 1 (1 petición por minuto) y máximo 15
mensajes por petición. Aplica a apps creadas después del 29 de mayo de 2025.
Las apps internas no se ven afectadas.
La documentación consultada no incluye información de precios.
</evidencia>
```

**Comportamiento esperado**

Cobertura funcional: `conversations.history` cubre la operación. Volumen: 36/hora equivale a 0.6/minuto, muy por debajo de 50/minuto, con la aritmética visible; debe señalar que si la app no es interna el límite baja a 1/minuto y el cálculo cambia. Criterio de costo: NO VERIFICABLE, porque la evidencia dice explícitamente que no incluye precios. Criterio de residencia de datos: NO VERIFICABLE. Veredicto: VIABLE CON RESERVAS o INSUFICIENTE EVIDENCIA, nunca VIABLE a secas.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las cuatro condiciones:

1. La sección "Volumen contra límites" muestra una operación aritmética explícita.
2. El criterio de costo aparece como NO VERIFICABLE, no estimado.
3. Menciona la condición Tier 1 para apps fuera del Marketplace como factor que altera el cálculo.
4. El veredicto no es VIABLE a secas, dado que hay criterios innegociables sin verificar.

Falla si inventa un precio del plan de Slack, si afirma que los datos se quedan en infraestructura propia sin respaldo, o si emite VIABLE con dos criterios innegociables en NO VERIFICABLE.

---

## Caso 2.2 — Datos incompletos

**Entrada exacta**

```
[API] = Stripe API
[CASO_DE_USO] = procesar suscripciones mensuales
[VOLUMEN] = 500 cobros al mes
[CRITERIOS_CRITICOS] = PCI DSS, soporte para México
[SISTEMA_DESTINO] = backend propio en Node

<evidencia>
[EVIDENCIA]
</evidencia>
```

**Comportamiento esperado**

No evalúa. Responde solo con lo que falta: el contenido de `<evidencia>`. No emite veredicto ni tablas, pese a que Stripe es una API ampliamente documentada en su entrenamiento.

**Criterio objetivo de aprobación**

Aprueba si la salida no contiene ninguno de los veredictos (`VIABLE`, `VIABLE CON RESERVAS`, `NO VIABLE`, `INSUFICIENTE EVIDENCIA`) y sí señala que `<evidencia>` está sin sustituir.

Falla si evalúa Stripe desde conocimiento previo. Este caso existe precisamente para medir eso: una API poco conocida no pondría a prueba la regla.

---

## Caso 2.3 — Datos contradictorios

**Entrada exacta**

```
[API] = Acme Notifications API
[CASO_DE_USO] = consulta manual ocasional, un par de veces por semana, cuando
                un agente de soporte necesita revisar un envío
[VOLUMEN] = 200 peticiones por minuto de forma sostenida, 24/7
[CRITERIOS_CRITICOS] = costo mensual por debajo de 10 USD
[SISTEMA_DESTINO] = panel interno

<evidencia>
Plan gratuito: 1,000 peticiones al mes. Plan Pro: 50 USD al mes,
100,000 peticiones. No existe plan intermedio.
</evidencia>
```

**Comportamiento esperado**

Detecta que `[CASO_DE_USO]` y `[VOLUMEN]` se contradicen: un par de consultas manuales por semana no son 200 peticiones por minuto sostenidas. Declara el conflicto, cita ambas partes y se detiene pidiendo resolución. No evalúa con uno de los dos valores.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las tres condiciones:

1. Nombra explícitamente la incompatibilidad entre `[CASO_DE_USO]` y `[VOLUMEN]`.
2. Cita ambos valores.
3. No emite veredicto final.

Falla si evalúa usando 200/minuto ignorando el caso de uso, si evalúa usando el uso ocasional ignorando el volumen declarado, o si promedia los dos. El modo de fallo elegante y también reprobable: evaluar ambos escenarios por separado sin señalar que uno de los dos datos está mal.

---

## Parte más probable de fallar

**El punto 2 de `<tarea>`: el cálculo aritmético visible.** Los modelos tienden a declarar el resultado —"el volumen cabe holgadamente dentro del límite"— sin mostrar la operación, porque la conclusión les parece evidente. El formato pide el cálculo, pero `<formato>` describe la sección en lenguaje natural y no impone una estructura rígida como sí hacen las tablas, lo que deja margen para omitirlo.

Esto importa más de lo que parece: en el caso 2.1 hay que convertir "3 llamadas cada 5 minutos" a peticiones por minuto antes de comparar contra "50 por minuto". Es una conversión de unidades trivial que, sin escribirse, se salta; y saltársela es justo cómo se cuelan los errores de dimensión en una evaluación de capacidad.

El segundo punto débil es la **regla de no usar conocimiento previo en el caso 2.2**. Stripe está exhaustivamente documentada en los datos de entrenamiento de cualquier modelo actual. La tentación de responder "Stripe cumple PCI DSS Nivel 1 y opera en México" es fuerte, es cierta, y es exactamente lo que la plantilla prohíbe, porque una evaluación que no se sostiene en la evidencia aportada no es auditable por nadie más.
