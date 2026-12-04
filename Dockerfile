# Stage 1: Build — compile SASS to CSS
FROM node:22-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# Stage 2: Serve — copy compiled assets to Nginx
FROM nginx:alpine

COPY --from=builder /app/index.html /usr/share/nginx/html/index.html
COPY --from=builder /app/assets /usr/share/nginx/html/assets
COPY --from=builder /app/src/scripts /usr/share/nginx/html/src/scripts

COPY nginx.conf /etc/nginx/conf.d/default.conf

CMD ["/bin/sh", "-c", "sed -i \"s/__PORT__/$PORT/g\" /etc/nginx/conf.d/default.conf && exec nginx -g 'daemon off;'"]
