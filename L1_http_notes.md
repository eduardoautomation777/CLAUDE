# L1 · HTTP — métodos y códigos

| Método | URL | Código | Qué cambió |
|---|---|---|---|
| GET | /posts/1 | 200 | Nada. Solo leyó. |
| POST | /posts | 201 | Nada. Devolvió id 101 y su location, pero /posts/101 da 404. |
| PUT | /posts/1 | 200 | Nada. Devolvió el objeto "actualizado", pero /posts/1 sigue igual. |
| DELETE | /posts/1 | 200 | Nada. Devolvió {} y el recurso sigue ahí. |

## Hallazgo
jsonplaceholder simula las respuestas sin persistir datos.
Un 200/201 confirma que el servidor procesó la petición, no que el dato exista.
Verificar siempre con un GET posterior.

## Códigos de error
- 404 (GET /posts/101):
- 400 (httpbin.org/status/400):
- 401 (httpbin.org/status/401):
- 500 (httpbin.org/status/500):
