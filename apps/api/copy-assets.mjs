// tsc copies only compiled TypeScript; the rule set and the s.63 template are YAML read at run time, and the pinned
// Android attestation roots are JSON.
import { cpSync, globSync } from 'node:fs';
for (const f of [...globSync('src/**/*.yaml'), ...globSync('src/**/attestation/*.json')])
  cpSync(f, f.replace(/^src/, 'dist'));
