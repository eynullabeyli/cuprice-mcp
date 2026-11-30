FROM node:24-bookworm-slim AS base
WORKDIR /app
ENV NODE_ENV=production
RUN npm install -g pnpm@10.26.1

FROM base AS builder
ENV NODE_ENV=development
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile --ignore-scripts
COPY tsconfig.json ./
COPY src ./src
RUN pnpm exec tsc

FROM base AS runner
ENV PORT=5000
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile --prod --ignore-scripts
COPY --from=builder /app/dist ./dist
COPY public ./public

EXPOSE 5000
CMD ["node", "dist/src/server.js"]
