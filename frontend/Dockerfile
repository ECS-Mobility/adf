# Frontend Vue 3 + Vite — build multi-stage.
# El resultado (dist) se sincroniza a un volumen compartido que sirve Caddy.
FROM node:20-alpine AS build
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm install
COPY . .
RUN npm run build

FROM node:20-alpine AS runtime
WORKDIR /app
COPY --from=build /app/dist ./dist
# Copia el build al volumen compartido y se mantiene vivo (para restart: unless-stopped
# y healthcheck). Al reiniciar, resincroniza.
CMD ["sh", "-c", "mkdir -p /srv/web && cp -a /app/dist/. /srv/web/ && echo 'frontend publicado en /srv/web' && tail -f /dev/null"]
