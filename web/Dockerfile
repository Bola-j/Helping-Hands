FROM node:24-alpine AS build
WORKDIR /app
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/index.html web/vite.config.js ./
COPY web/src ./src
COPY web/public ./public
RUN npm run build

FROM nginx:1.27-alpine AS runtime
COPY --from=build /app/dist /usr/share/nginx/html

FROM runtime AS production
COPY web/nginx.production.conf /etc/nginx/conf.d/default.conf
EXPOSE 8080

FROM runtime AS development
COPY web/nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 8443
