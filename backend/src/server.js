import express from 'express';

export const app = express();
app.use(express.json({ limit: '32kb' }));

const modules = [
  ['asset-inventory', 'Asset inventory'],
  ['dns-review', 'DNS records review'],
  ['domain-overview', 'Domain registration overview'],
  ['tls-review', 'TLS certificate review'],
  ['https-validation', 'HTTPS and redirect validation'],
  ['security-headers', 'HTTP security headers review'],
  ['exposure-checklist', 'Public exposure checklist'],
  ['robots-sitemap', 'robots.txt and sitemap review'],
  ['availability', 'Availability and response-time check'],
  ['reporting', 'Assessment report and remediation checklist']
].map(([id, name]) => ({ id, name, mode: 'defensive-review' }));

const authorizations = [];

function validDomain(value) {
  if (typeof value !== 'string' || value.length > 253) return false;
  const domain = value.trim().toLowerCase();
  if (!domain || domain.includes('://') || domain.includes('/') || domain.includes('@')) return false;
  return /^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$/.test(domain);
}

app.get('/health', (_req, res) => res.json({ status: 'ok', service: 'cyberx-pro-api' }));
app.get('/api/modules', (_req, res) => res.json({ modules }));
app.get('/api/authorizations', (_req, res) => res.json({ authorizations }));

app.post('/api/authorizations', (req, res) => {
  const { asset, owner, scope, expiresAt, accepted } = req.body ?? {};
  if (!validDomain(asset) || typeof owner !== 'string' || !owner.trim() ||
      typeof scope !== 'string' || !scope.trim() || accepted !== true) {
    return res.status(400).json({ error: 'Valid domain, owner, scope, and explicit authorization confirmation are required.' });
  }
  const expiry = new Date(expiresAt);
  if (!expiresAt || Number.isNaN(expiry.getTime()) || expiry <= new Date()) {
    return res.status(400).json({ error: 'A future authorization expiry date is required.' });
  }
  const record = {
    id: `auth_${Date.now()}_${authorizations.length + 1}`,
    asset: asset.trim().toLowerCase(),
    owner: owner.trim(),
    scope: scope.trim(),
    expiresAt: expiry.toISOString(),
    createdAt: new Date().toISOString(),
    status: 'recorded'
  };
  authorizations.push(record);
  return res.status(201).json({ authorization: record });
});

app.use((err, _req, res, _next) => {
  res.status(400).json({ error: 'Invalid request.' });
});

if (process.env.NODE_ENV !== 'test') {
  const port = Number(process.env.PORT || 8080);
  app.listen(port, '0.0.0.0', () => console.log(`CyberX Pro API listening on ${port}`));
}
