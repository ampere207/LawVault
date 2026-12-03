-- Extensions required by spec §5.1 (geo + RAG vectors). Schema itself is owned by Prisma (P1.1+).
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
