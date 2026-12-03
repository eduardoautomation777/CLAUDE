#!/usr/bin/env bash
URL="https://webhook.site/fa13cddf-7e25-4ce5-b29a-331774b800ac"

curl -i -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "X-Origen: ejercicio-etapa4" \
  -d '{"event":"message.created","chat_id":123,"text":"Hola"}'
