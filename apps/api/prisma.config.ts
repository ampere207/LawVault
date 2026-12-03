// Prisma 7 configuration. DATABASE_URL comes from the environment (infra/.env via the Makefile, or the container).
import { defineConfig } from 'prisma/config';

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: { path: 'prisma/migrations' },
  datasource: { url: process.env['DATABASE_URL'] ?? '' },
});
