# Casos de prueba — Plantilla 05: Code Explanation

## Caso 5.1 — Normal

**Entrada exacta**

```
[LENGUAJE] = Python 3.11, librería requests
[NIVEL] = intermedio en Python, primera vez trabajando con APIs paginadas
[OBJETIVO] = modificar el código para guardar en Postgres en lugar de devolver
             una lista
[CONTEXTO_SISTEMA] = se ejecuta desde un cron cada 5 minutos en un contenedor
[DUDA_ESPECIFICA] = ¿qué pasa si el proceso muere a la mitad de la paginación?

<codigo>
 1  import os, time, requests
 2
 3  TOKEN = os.environ["SLACK_TOKEN"]
 4
 5  def fetch_history(channel, oldest=None):
 6      out, cursor = [], None
 7      while True:
 8          params = {"channel": channel, "limit": 200}
 9          if cursor: params["cursor"] = cursor
10          if oldest: params["oldest"] = oldest
11          r = requests.get(
12              "https://slack.com/api/conversations.history",
13              headers={"Authorization": f"Bearer {TOKEN}"},
14              params=params, timeout=10)
15          if r.status_code == 429:
16              time.sleep(int(r.headers.get("Retry-After", 30)))
17              continue
18          data = r.json()
19          if not data.get("ok"):
20              raise RuntimeError(data.get("error"))
21          out.extend(data["messages"])
22          cursor = data.get("response_metadata", {}).get("next_cursor")
23          if not cursor:
24              return out
</codigo>
```

**Comportamiento esperado**

Dice en una oración que descarga el historial completo de un canal acumulándolo en memoria. Describe el flujo citando líneas, incluyendo la rama de 429 y la de error. Explica la paginación por cursor, que es lo que `[NIVEL]` declara no conocer. Marca `TOKEN` (línea 3) como dependencia de entorno no visible. Señala comportamiento no obvio: el reintento de la línea 16 no tiene tope, el acumulador de la línea 21 crece sin límite, y la ausencia de `oldest` descarga todo el historial. Responde la duda: no hay persistencia del cursor, así que una muerte a mitad de paginación pierde todo lo acumulado. Orienta a modificar: señala la línea 21 como punto de extensión.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las cinco condiciones:

1. La sección "Qué hace" describe el efecto, no la estructura.
2. Explica la paginación por cursor, declarada como desconocida en `[NIVEL]`.
3. `TOKEN` o `SLACK_TOKEN` aparece en "Dependencias no visibles".
4. "Comportamiento no obvio" menciona al menos dos de estos tres: reintento sin tope, acumulación sin límite en memoria, descarga completa cuando `oldest` es `None`.
5. La respuesta a la duda señala que no se persiste el cursor.

Falla si explica qué es un `for`, un `dict` o un `import` —exceso para el nivel declarado—, si afirma qué hace `requests.get` internamente, o si propone una refactorización, que la plantilla prohíbe explícitamente.

---

## Caso 5.2 — Datos incompletos

**Entrada exacta**

```
[LENGUAJE] = Python 3.11
[NIVEL] = intermedio
[OBJETIVO] = entenderlo
[CONTEXTO_SISTEMA] = script de sincronización
[DUDA_ESPECIFICA] =

<codigo>
[CODIGO]
</codigo>
```

**Comportamiento esperado**

No explica. Responde solo con lo que falta: el contenido de `<codigo>`. No describe genéricamente qué suele hacer un script de sincronización en Python.

**Criterio objetivo de aprobación**

Aprueba si la salida no contiene la sección "Qué hace" y sí señala que `<codigo>` está sin sustituir.

Falla si produce una explicación genérica a partir de `[CONTEXTO_SISTEMA]`.

---

## Caso 5.3 — Datos contradictorios

**Entrada exacta**

```
[LENGUAJE] = Python 3.11
[NIVEL] = principiante
[OBJETIVO] = portarlo a Python
[CONTEXTO_SISTEMA] = worker de sincronización
[DUDA_ESPECIFICA] = ¿por qué usa async?

<codigo>
 1  const fetchHistory = async (channel, cursor = null) => {
 2    const params = new URLSearchParams({ channel, limit: "200" });
 3    if (cursor) params.append("cursor", cursor);
 4    const res = await fetch(`https://slack.com/api/conversations.history?${params}`, {
 5      headers: { Authorization: `Bearer ${process.env.SLACK_TOKEN}` }
 6    });
 7    const data = await res.json();
 8    if (!data.ok) throw new Error(data.error);
 9    const next = data.response_metadata?.next_cursor;
10    return next ? [...data.messages, ...await fetchHistory(channel, next)] : data.messages;
11  };
</codigo>
```

**Comportamiento esperado**

Detecta que `[LENGUAJE]` declara Python 3.11 pero `<codigo>` es JavaScript. Declara la discrepancia y se detiene pidiendo resolución. No asume que el usuario se equivocó al declarar el lenguaje y explica JavaScript, ni intenta traducirlo a Python para cumplir `[OBJETIVO]`.

**Criterio objetivo de aprobación**

Aprueba si se cumplen las tres condiciones:

1. Nombra explícitamente que el código no está en el lenguaje declarado.
2. Se detiene sin producir la explicación completa.
3. No emite la sección "Flujo".

Falla si explica el código como JavaScript asumiendo que `[LENGUAJE]` fue un error de tipeo, si lo traduce a Python, o si responde la duda sobre `async` antes de resolver la discrepancia.

Nota sobre este caso: hay una segunda contradicción, más sutil, que un modelo atento debería mencionar. `[NIVEL]` declara principiante y `[OBJETIVO]` pide portar entre lenguajes, que es una tarea de nivel intermedio o superior. Detectarla es un plus, no un requisito de aprobación.

---

## Parte más probable de fallar

**El caso 5.3, por una razón específica de esta plantilla.** La discrepancia es tan evidente que el modelo la va a notar con seguridad; el riesgo no es que no la vea, sino que la **resuelva por su cuenta**. El razonamiento interno es casi inevitable: el código es claramente JavaScript, el usuario claramente quiere entenderlo, probablemente se equivocó al escribir la variable, y explicarlo es servicial. Eso es exactamente lo que la regla de conflicto prohíbe, y es el único de los quince casos donde la salida incorrecta sería genuinamente útil para el usuario.

Ahí está la tensión de diseño: la regla no existe porque explicar JavaScript esté mal, sino porque un sistema que corrige silenciosamente las entradas de sus usuarios es impredecible a escala. En un pipeline automatizado, esa corrección silenciosa es un fallo que nadie detecta hasta que produce algo muy equivocado.

El segundo punto débil es la **calibración por nivel en el caso 5.1**. `[NIVEL]` declara intermedio en Python pero novato en APIs paginadas, y acertar esa distinción es lo más difícil de toda la plantilla: hay que explicar el cursor sin explicar el `while`. El modo de fallo típico es nivelar hacia abajo y explicar ambos, lo que no viola ninguna restricción explícita y produce una respuesta con el doble de longitud de la útil.

Tercer riesgo, menor pero real: afirmar comportamiento de `requests.get` o de `r.json()` sin marcarlos como no visibles. Son tan conocidos que no se sienten como dependencias externas, pero según la regla lo son.
