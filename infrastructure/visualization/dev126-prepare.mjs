import { mkdir, copyFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
const here=path.dirname(fileURLToPath(import.meta.url));
const vendor=path.resolve(here,'../../docs/site/vendor');
await mkdir(vendor,{recursive:true});
for(const n of ['three.module.js','three.core.js']) await copyFile(path.join(here,'node_modules/three/build',n),path.join(vendor,n));
await copyFile(path.join(here,'node_modules/three/LICENSE'),path.join(vendor,'three-LICENSE.txt'));
console.log('Local Three.js assets prepared; no external CDN required.');
