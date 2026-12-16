import test from 'node:test';
import assert from 'node:assert/strict';
import { app } from '../src/server.js';
import http from 'node:http';

async function withServer(run) {
  const server = http.createServer(app);
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  try { await run(`http://127.0.0.1:${port}`); }
  finally { await new Promise((resolve, reject) => server.close(error => error ? reject(error) : resolve())); }
}

test('health endpoint returns ok', async () => withServer(async base => {
  const response = await fetch(`${base}/health`);
  assert.equal(response.status, 200);
  assert.equal((await response.json()).status, 'ok');
}));

test('module catalogue contains ten defensive modules', async () => withServer(async base => {
  const response = await fetch(`${base}/api/modules`);
  const body = await response.json();
  assert.equal(body.modules.length, 10);
  assert.ok(body.modules.every(item => item.mode === 'defensive-review'));
}));

test('authorization requires explicit consent and valid domain', async () => withServer(async base => {
  const bad = await fetch(`${base}/api/authorizations`, {
    method: 'POST', headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ asset: 'example.com', owner: 'Owner', scope: 'Review', expiresAt: '2099-01-01', accepted: false })
  });
  assert.equal(bad.status, 400);
  const good = await fetch(`${base}/api/authorizations`, {
    method: 'POST', headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ asset: 'example.com', owner: 'Owner', scope: 'DNS and TLS review', expiresAt: '2099-01-01', accepted: true })
  });
  assert.equal(good.status, 201);
}));

test('rejects URL and path as asset identifiers', async () => withServer(async base => {
  const response = await fetch(`${base}/api/authorizations`, {
    method: 'POST', headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ asset: 'https://example.com/admin', owner: 'Owner', scope: 'Review', expiresAt: '2099-01-01', accepted: true })
  });
  assert.equal(response.status, 400);
}));
