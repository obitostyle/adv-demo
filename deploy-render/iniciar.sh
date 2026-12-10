#!/bin/sh
# Sobe a API (porta interna 3000) e o Caddy na porta pública que o Render informa em $PORT.
set -e
PORT_PUBLICA="${PORT:-10000}"
# Supabase/Neon: conexão cifrada mesmo quando o endereço colado não diz nada sobre SSL
case "$DATABASE_URL" in
  *sslmode=*) ;;
  *\?*) export DATABASE_URL="$DATABASE_URL&sslmode=no-verify" ;;
  *) export DATABASE_URL="$DATABASE_URL?sslmode=no-verify" ;;
esac
# DEMO=1: cria (uma vez só) o escritório fictício de demonstração. Os dados são inventados.
if [ "$DEMO" = "1" ]; then SEED_CONFIRMA=1 node scripts/seed.js || echo "[demo] seed falhou, seguindo sem dados de exemplo"; fi
PORT=3000 node server.js &
API=$!
PORT="$PORT_PUBLICA" caddy run --config /etc/caddy/Caddyfile --adapter caddyfile &
CADDY=$!
# se um dos dois cair, o contêiner cai junto e o Render reinicia
while kill -0 $API 2>/dev/null && kill -0 $CADDY 2>/dev/null; do sleep 5; done
exit 1
