# Etapa 1 · Rutas en JSON

De `prueba_json.json`:

| Valor | Ruta |
|---|---|
| "SoporteMX" | bot |
| "whatsapp" | canal.tipo |
| "+528441234567" | canal.numero |
| "facturacion" (lista) | intenciones[1] |
| "Mándame tu RFC." | respuestas[1].texto |
| "saludo" (en respuestas) | respuestas[0].intencion |

## Reglas
- Punto para entrar a una llave de objeto.
- Corchete con índice para entrar a un arreglo; se cuenta desde 0.
- El corchete va pegado al arreglo, nunca al final de la ruta.
- Si una llave es un arreglo, siempre lleva corchete justo después.
