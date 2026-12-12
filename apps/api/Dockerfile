# Build context: repo root (see infra/docker-compose.yml).
FROM node:25-slim@sha256:81db02c4b671288a03915da9534dbd54f96d0e7c24d80ccc54f5b36b2e684370 AS build
ENV PNPM_HOME=/pnpm PATH=/pnpm:$PATH
RUN corepack enable
WORKDIR /repo
COPY pnpm-workspace.yaml package.json pnpm-lock.yaml tsconfig.base.json ./
COPY apps/api/package.json apps/api/
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile --filter @lawvault/api...
COPY apps/api apps/api
# The Prisma client is generated (git-ignored, excluded by .dockerignore), so generate it here.
RUN pnpm --filter @lawvault/api exec prisma generate \
 && pnpm --filter @lawvault/api build \
 && pnpm --filter @lawvault/api deploy --prod --legacy /out

FROM node:25-slim@sha256:81db02c4b671288a03915da9534dbd54f96d0e7c24d80ccc54f5b36b2e684370
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /out/node_modules ./node_modules
COPY --from=build /out/package.json ./package.json
COPY --from=build /repo/apps/api/dist ./dist
# Upload quarantine; a named volume mounted here inherits this ownership.
RUN mkdir -p /var/lib/lawvault/uploads && chown node:node /var/lib/lawvault/uploads && chmod 700 /var/lib/lawvault/uploads
USER node
EXPOSE 3000
CMD ["node", "dist/main.js"]
