import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';

test('frontend scaffold has required files', () => {
  for (const f of [
    'package.json',
    'next.config.js',
    'instrumentation.js',
    'app/page.js',
    'app/api/health/route.js',
    'app/api/backend-health/route.js',
  ]) {
    assert.ok(fs.existsSync(new URL(`../${f}`, import.meta.url)), `missing ${f}`);
  }
});

test('frontend enables OpenTelemetry instrumentation and W3C propagation (T10.3/T10.4)', () => {
  const cfg = fs.readFileSync(new URL('../next.config.js', import.meta.url), 'utf8');
  const pkg = JSON.parse(fs.readFileSync(new URL('../package.json', import.meta.url), 'utf8'));
  const instrumentation = fs.readFileSync(new URL('../instrumentation.js', import.meta.url), 'utf8');
  const proxy = fs.readFileSync(new URL('../app/api/backend-health/route.js', import.meta.url), 'utf8');

  assert.match(cfg, /instrumentationHook:\s*true/);
  assert.ok(pkg.dependencies['@opentelemetry/sdk-node']);
  assert.ok(pkg.dependencies['@opentelemetry/api']);
  assert.match(instrumentation, /NodeSDK/);
  assert.match(instrumentation, /OTLPTraceExporter/);
  assert.match(proxy, /propagation\.inject/);
});
