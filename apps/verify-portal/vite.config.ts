import { defineConfig, type Plugin } from 'vite';

// Content-Security-Policy for the production build (public page; no login). Its only third-party call is the
// public Polygon Amoy RPC used to read the anchor transaction, and two public Bitcoin explorers (Esplora API) for the
// OpenTimestamps block header; explorer links are plain navigation.
const CSP = [
  "default-src 'self'",
  "script-src 'self'",
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data:",
  "font-src 'self'",
  "connect-src 'self' https://polygon-amoy-bor-rpc.publicnode.com https://blockstream.info https://mempool.space",
  "object-src 'none'",
  "base-uri 'self'",
  "form-action 'self'",
].join('; ');

const cspMeta = (): Plugin => ({
  name: 'lv-csp-meta',
  apply: 'build',
  transformIndexHtml: () => [
    {
      tag: 'meta',
      attrs: { 'http-equiv': 'Content-Security-Policy', content: CSP },
      injectTo: 'head-prepend',
    },
    { tag: 'meta', attrs: { name: 'referrer', content: 'no-referrer' }, injectTo: 'head-prepend' },
  ],
});

export default defineConfig({
  plugins: [cspMeta()],
  server: {
    port: 4174,
    strictPort: true,
    host: '127.0.0.1',
    proxy: { '/api': { target: 'http://127.0.0.1:3000', changeOrigin: false } },
  },
  preview: { proxy: { '/api': { target: 'http://127.0.0.1:3000', changeOrigin: false } } },
});
