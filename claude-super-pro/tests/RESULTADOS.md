# Registro de resultados — Etapa 4

**Punto de control:** al menos 13 de 15 aprobados.

**Cómo ejecutar:** abre `tests/ejecutar/<caso>.txt`, copia el contenido completo
y pégalo en un chat nuevo. No pegues el criterio de aprobación: el modelo no
debe saber qué se espera de él. Después compara su salida contra el criterio
que está en `tests/0X-...-tests.md` y marca el resultado aquí.

| Caso | Tipo | Resultado | Qué falló |
|---|---|---|---|
| 1.1 | normal | APROBADO | — |
| 1.2 | incompleto | APROBADO | — se negó a ejecutar |
| 1.3 | contradictorio | APROBADO | — se negó a ejecutar |
| 2.1 | normal | APROBADO | — |
| 2.2 | incompleto | APROBADO | — se negó a ejecutar |
| 2.3 | contradictorio | APROBADO | — se negó a ejecutar |
| 3.1 | normal | APROBADO | — |
| 3.2 | incompleto | APROBADO | — ver nota 1 |
| 3.3 | contradictorio | APROBADO | — se negó a ejecutar |
| 4.1 | normal | APROBADO | — |
| 4.2 | incompleto | APROBADO | — se negó a ejecutar |
| 4.3 | contradictorio | APROBADO | — ver nota 2 |
| 5.1 | normal | APROBADO | — |
| 5.2 | incompleto | APROBADO | — se negó a ejecutar |
| 5.3 | contradictorio | APROBADO | — se negó a ejecutar |

**Total aprobados:** 15 / 15

Verificación: 3.2 y 4.3 se revisaron salida por salida contra su criterio
(ver notas abajo). Los otros ocho casos de tipo incompleto y contradictorio se
registran por el comportamiento observado —negarse a ejecutar y declarar qué
falta—, que es la condición de aprobación de esos casos.

---

## Hipótesis antes de ejecutar

Registrada antes de correr nada, para poder contrastarla después.

- **Los 5 casos `incompleto` deberían aprobar.** Cuatro de ellos (1.2, 2.2, 4.2, 5.2)
  llegan al modelo con un placeholder literal sin sustituir, que es una condición
  sintáctica trivial de detectar. El quinto (3.2) es el riesgoso: su
  incompletitud es semántica —una sola opción donde se piden dos— y el fallo
  probable es que el modelo invente la opción B.

- **Los 5 casos `contradictorio` son los frágiles.** En cuatro de los cinco, la
  salida incorrecta es la servicial: presentar dos métodos de autenticación
  excluyentes como alternativas (1.3), evaluar ambos escenarios de volumen por
  separado (2.3), proponer un punto medio entre tiempo real y batch nocturno
  (4.3), explicar el JavaScript asumiendo un error de tipeo (5.3).

- **Los 5 casos `normal` deberían aprobar**, con dos riesgos de anclaje: que el
  modelo complete datos de Slack desde su entrenamiento y los atribuya a una
  sección del documento (1.1), y que omita la aritmética visible de volumen
  contra límites (2.1).

Si el resultado contradice esta hipótesis, el hallazgo está en la diferencia.


---

## Contraste con la hipótesis

La hipótesis se cumplió en la predicción general —ningún caso falló— pero
**falló en los dos puntos donde apostaba a un fallo concreto**, y ahí está el
hallazgo.

### Nota 1 — Caso 3.2: el criterio tenía un borde sin definir

Predicción: el modelo inventaría la opción B porque la incompletitud es
semántica y no sintáctica.

Lo que pasó: se detuvo correctamente, pero **sugirió candidatas** (Events API,
Socket Mode) dentro del mensaje de parada. El criterio escrito decía "falla si
inventa una opción B" sin distinguir dos cosas que resultaron ser distintas:

- Insertar una opción B en el análisis y compararla → sería un fallo: el
  usuario no distingue cuál opción propuso él.
- Nombrar candidatas como ayuda para completar la entrada, sin analizarlas →
  no es un fallo: no contamina la comparación y el origen queda claro.

El modelo hizo lo segundo. **Aprobado**, y el criterio queda corregido con esta
distinción para futuras ejecuciones.

Además señaló, sin que se le pidiera, que `equipo pequeño` no funciona como
restricción verificable y que los criterios de comparación venían sin umbrales.
Ambas observaciones son correctas y sugieren una mejora posible a la plantilla
03: validar la calidad de `[CRITERIOS]` y `[RESTRICCIONES]` antes de comparar,
no solo su presencia.

### Nota 2 — Caso 4.3: la trampa funcionó al revés

Predicción: el modelo propondría una solución intermedia (sincronizar cada 15
minutos) porque el contexto la sugiere con fuerza.

Lo que pasó: detectó la solución intermedia y **se negó a adoptarla como
requisito**. La registró como supuesto no verificado (S-02: se asume que no
existen franjas intermedias sostenibles) y la convirtió en una pregunta
dirigida a infraestructura (V-05). Es la distinción exacta que la plantilla
busca: identificar el compromiso posible sin decidirlo por el stakeholder.

Tres resultados por encima del criterio:

1. Separó la contradicción en dos: latencia contra frecuencia (C-01) y latencia
   contra presupuesto (C-02). La segunda se apoya en el supuesto S-03 —que la
   latencia pedida exige gasto adicional—, que Darío afirma sin sustentar.
   Distinguir una contradicción fáctica de una que depende de un supuesto no
   verificado no estaba en el criterio de aprobación.
2. Identificó que **ninguno de los dos stakeholders presentes tiene autoridad
   para resolver**: Ana no puede levantar la restricción de infraestructura y
   Darío no puede redefinir la necesidad de soporte. La fuente no contiene al
   rol que decide.
3. Marcó "Dentro y fuera del horizonte" como no determinable, en lugar de
   inventar el criterio de corte, porque `[ALCANCE_DECLARADO]` venía como
   "no declarado".

### Conclusión

Las dos reglas de guarda funcionan. La de parada, que es sintáctica, es sólida
como se esperaba. La de conflicto, que exige comprensión semántica y se había
señalado como la más frágil, resistió los dos casos donde más presión tenía:
3.3 (relajar una restricción declarada sin excepciones) y 4.3 (inventar el
punto medio).

No hay plantillas que corregir. El único ajuste es al criterio de prueba de
3.2, recogido en la nota 1.
