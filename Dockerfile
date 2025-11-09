# ===== Base con dev-deps (para test/build) =====
FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci

# ===== Etapa de test =====
FROM deps AS test
WORKDIR /app
COPY . .
RUN npm test

# ===== Etapa de build (Nest compila a dist/) =====
FROM deps AS build
WORKDIR /app
COPY . .
RUN npm run build

# ===== Deps de producción (sin devDependencies) =====
FROM node:20-alpine AS prod-deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev

# ===== Imagen final =====
FROM node:20-alpine AS final
WORKDIR /app
ENV NODE_ENV=production

# node_modules de prod
COPY --from=prod-deps /app/node_modules ./node_modules
# artefactos compilados
COPY --from=build /app/dist ./dist
# package.json/lock
COPY --from=build /app/package*.json ./

# Puerto típico Nest
ENV PORT=3000
EXPOSE 3000

# Arranque en prod (usa dist/main)
CMD ["npm", "run", "start:prod"]
