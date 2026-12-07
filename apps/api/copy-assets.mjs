// tsc copies only compiled TypeScript; the rule set and the s.63 template are YAML read at run time.
import { cpSync, globSync } from 'node:fs';
for (const f of globSync('src/**/*.yaml')) cpSync(f, f.replace(/^src/, 'dist'));
