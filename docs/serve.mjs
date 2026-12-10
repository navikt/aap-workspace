import http from 'node:http';
import { readFile, readdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

process.title = 'aap-docs-server';

const docs = dirname(fileURLToPath(import.meta.url));
const markdown = new Set((await readdir(docs)).filter((name) => name.endsWith('.md')));
const routes = new Map([
  ['/', ['index.html', 'text/html; charset=utf-8']],
  ['/index.html', ['index.html', 'text/html; charset=utf-8']],
  ...[...markdown].map((name) => [`/${name}`, [name, 'text/markdown; charset=utf-8']]),
]);

http.createServer(async (request, response) => {
  const route = routes.get(request.url.split('?')[0]);
  if (!route || (request.method !== 'GET' && request.method !== 'HEAD')) {
    response.writeHead(404);
    response.end();
    return;
  }
  try {
    const [name, type] = route;
    const body = await readFile(join(docs, name));
    response.writeHead(200, { 'Content-Type': type, 'X-Content-Type-Options': 'nosniff' });
    response.end(request.method === 'HEAD' ? undefined : body);
  } catch {
    response.writeHead(500);
    response.end();
  }
}).listen(5000, '127.0.0.1', () => {
  console.log('Dokumentasjon: http://127.0.0.1:5000/');
});
