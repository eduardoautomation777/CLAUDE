# 05_research_protocol.md — Protocolo de investigación técnica

## 1. Jerarquía de fuentes

| Tier | Qué es | Peso |
|---|---|---|
| **T1 Oficial** | Docs del producto, API reference, pricing page del vendor | Fuente primaria. Única válida para afirmar capacidad o contrato. |
| **T2 Anuncio** | Changelog, release notes, blog oficial, status page | Gana a T1 cuando es **más reciente** (docs desactualizadas). |
| **T3 Repositorio** | Código, `LICENSE`, `CHANGELOG.md`, issues/PRs del repo oficial | Gana a T1 en **comportamiento real**; pierde en qué está soportado. |
| **T4 Tercero** | Blogs, foros, comparativas, respuestas de comunidad | Solo como pista. Etiqueta obligatoria `[TERCERO]`. Nunca sostiene una afirmación sola. |

Reglas: una afirmación no sube de tier por repetición. Un tier bajo nunca anula a uno alto; si contradice, **se muestran ambos** con fuente y fecha. Sin T1 ni T3 → la afirmación es hipótesis, no hallazgo.

## 2. Reglas de cita

Toda afirmación factual lleva **cita literal + URL + fecha**:

> "texto exacto, máx. 25 palabras" — [Título](URL), actualizado AAAA-MM-DD *(o: consultado AAAA-MM-DD)*

- Los **números van literales**, nunca parafraseados ni redondeados.
- Sin cita → marcar `[SIN CITA]` en la propia línea. No se borra: se marca.
- `[VERIFICAR]` obligatorio en: precios, cuotas, rate limits, planes/tiers, versiones, disponibilidad de funciones, fechas de release.
- Etiquetar siempre `DOCUMENTADO` vs `INFERENCIA` (buena práctica propia).
- Prohibido: inventar endpoints, parámetros, campos de respuesta, headers, nodos, conectores, triggers o enlaces.

## 3. Muestreo según riesgo de la decisión

**Afirmación load-bearing** = si fuera falsa, cambia la recomendación. El muestreo se aplica sobre estas, no sobre el total.

| Riesgo | Ejemplo de decisión | Verificación |
|---|---|---|
| **Bajo** — reversible en horas, sin costo | Elegir librería de utilidad | 20% de load-bearing, 1 fuente T1 |
| **Medio** — reversible en semanas, costo acotado | Automatizar un flujo interno | 50%, 1 T1 + 1 corroboración |
| **Alto** — lock-in, contrato anual, datos de producción | Plataforma de automatización para toda la empresa | 100%, 2 fuentes independientes (≥1 T1) |
| **Crítico** — seguridad, compliance, datos personales, irreversible | Procesar PII en un tercero | 100% + **prueba empírica**: test real en sandbox o contra el endpoint |

Si no se puede clasificar el riesgo, se asume **Alto**.

## 4. Si una verificación falla

1. **No corregir en silencio.** El fallo se registra, no se tapa.
2. **Clasificar:** (a) fuente caída, (b) contradicción entre fuentes, (c) afirmación no documentada, (d) dato desactualizado.
3. **Actuar:** (a) buscar snapshot o fuente equivalente y anotar el cambio; (b) mostrar ambas versiones; (c) degradar a hipótesis y mover a *Incertidumbres*; (d) citar la versión nueva y marcar la vieja como superada, con ambas fechas.
4. Si la afirmación era **load-bearing**: **recalcular la recomendación completa**, no parchear la frase.
5. Toda falla cierra con una línea en *Incertidumbres*: qué falta y **dónde se confirma** (docs, changelog, pricing, soporte del vendor, test propio).

## 5. Plantilla de informe

```markdown
# <Tema> — <AAAA-MM-DD>

## Recomendación (condicionada)
Si <supuesto A> → <X>. Si no → <Y>.   [máx. 5 líneas]

## Supuestos
- <explícitos, numerados — volumen, presupuesto, equipo, plazo>

## Hallazgos
| Criterio | Opción A | Opción B |
|---|---|---|
| <criterio> | <dato> — fuente, fecha | <dato> — fuente, fecha |

## Contradicciones entre fuentes
| Afirmación | Versión 1 (fuente, fecha) | Versión 2 (fuente, fecha) |

## Incertidumbres
| Brecha | Por qué no se cerró | Dónde se confirma |

## Lista de afirmaciones
1. <afirmación> — <fuente, fecha> | `[SIN CITA]` | `[VERIFICAR]` | `INFERENCIA`
```

## 6. Checklist final

1. ¿Toda afirmación factual tiene cita literal + URL + fecha?
2. ¿Las sin cita están marcadas `[SIN CITA]` en vez de borradas o suavizadas?
3. ¿Precios, cuotas, límites, tiers y versiones llevan `[VERIFICAR]`?
4. ¿Está separado lo `DOCUMENTADO` de la `INFERENCIA`?
5. ¿Los terceros están etiquetados `[TERCERO]` y ninguno sostiene una afirmación en solitario?
6. ¿Las contradicciones muestran ambas versiones en vez de una elegida?
7. ¿El muestreo ejecutado corresponde al nivel de riesgo declarado?
8. ¿La recomendación depende de supuestos escritos, y cae si un supuesto cae?
