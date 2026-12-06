# syntax=docker/dockerfile:1

# ============================================================
# Hearo Frontend (React + Vite) - image production
# Hasil build statis disajikan oleh Caddy (lihat Caddyfile di hearo-deploy/docker)
# ============================================================
FROM node:20-alpine AS build

WORKDIR /app

# URL API dipakai saat build (Vite menanam nilainya ke bundle).
# Karena frontend & API satu domain, cukup path relatif /api.
ARG VITE_API_BASE_URL=/api
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL

# Dependency dulu supaya layer cache efektif
COPY package.json package-lock.json ./
RUN npm ci

# Copy source lalu build
COPY . .
RUN npm run build

# ------------------------------------------------------------
FROM caddy:2-alpine

# Hasil build Vite (base "/" default) -> /srv/frontend
COPY --from=build /app/dist /srv/frontend

EXPOSE 80
