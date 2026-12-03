import { createApp } from './bootstrap';

async function main(): Promise<void> {
  const app = await createApp();
  await app.listen({ port: Number(process.env.PORT ?? 3000), host: '0.0.0.0' });
}

void main();
