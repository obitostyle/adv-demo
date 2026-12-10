# Rito numa imagem só (Render e afins): API Node.js + painel + site do escritório atrás do Caddy.
FROM node:24-slim AS painel
WORKDIR /app/painel
COPY painel/package*.json ./
RUN npm ci
COPY painel/ ./
RUN npm run build

FROM node:24-slim
COPY --from=caddy:2 /usr/bin/caddy /usr/bin/caddy
ENV NODE_ENV=production HOST=127.0.0.1 API_PORT=3000 TRUST_PROXY=1 COOKIE_SECURE=1 WHATSAPP_PROVEDOR=simulador IA_PROVEDOR=nenhum
WORKDIR /app/api
COPY api/package*.json ./
RUN npm ci --omit=dev --omit=optional
COPY api/ ./
COPY landing/ /app/landing/
COPY --from=painel /app/painel/dist /app/painel/dist
COPY deploy-render/Caddyfile /etc/caddy/Caddyfile
COPY deploy-render/iniciar.sh /iniciar.sh
RUN chmod +x /iniciar.sh && useradd --system --create-home rito && chown -R rito /app
USER rito
CMD ["/iniciar.sh"]
