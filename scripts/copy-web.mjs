import { mkdir, copyFile } from 'node:fs/promises';

await mkdir('www', { recursive: true });
await Promise.all([
  copyFile('index.html', 'www/index.html'),
  copyFile('supabase-config.js', 'www/supabase-config.js')
]);
