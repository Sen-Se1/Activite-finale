import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { trace } from '@opentelemetry/api';
import { NodeSDK } from '@opentelemetry/sdk-node';

test('W3C traceparent est propagé du frontend Next.js vers le backend (T10.4)', async (t) => {
  // Backend stub respectant le contrat de GET /health (apps/backend/src/routes/health.js)
  const upstream = http.createServer((req, res) => {
    const match = /^00-([0-9a-f]{32})-[0-9a-f]{16}-[0-9a-f]{2}$/i.exec(req.headers.traceparent || '');
    res.writeHead(200, { 'content-type': 'application/json' });
    res.end(JSON.stringify({ status: 'ok', ...(match ? { traceId: match[1].toLowerCase() } : {}) }));
  });
  await new Promise((resolve) => upstream.listen(0, '127.0.0.1', resolve));
  const { port } = upstream.address();
  process.env.BACKEND_URL = `http://127.0.0.1:${port}`;

  // Désactive l'export réseau vers un collector absent en test unitaire
  const savedEnv = {
    OTEL_TRACES_EXPORTER: process.env.OTEL_TRACES_EXPORTER,
    OTEL_METRICS_EXPORTER: process.env.OTEL_METRICS_EXPORTER,
    OTEL_LOGS_EXPORTER: process.env.OTEL_LOGS_EXPORTER,
  };
  process.env.OTEL_TRACES_EXPORTER = 'console';
  const originalConsoleDir = console.dir;
  console.dir = () => {};
  process.env.OTEL_METRICS_EXPORTER = 'none';
  process.env.OTEL_LOGS_EXPORTER = 'none';

  const sdk = new NodeSDK({ instrumentations: [] });
  sdk.start();
  t.after(async () => {
    await sdk.shutdown();
    upstream.closeAllConnections?.();
    await new Promise((resolve) => upstream.close(resolve));
    delete process.env.BACKEND_URL;
    console.dir = originalConsoleDir;
    for (const [key, value] of Object.entries(savedEnv)) {
      if (value === undefined) delete process.env[key];
      else process.env[key] = value;
    }
  });

  const { GET } = await import('../app/api/backend-health/route.js');
  const tracer = trace.getTracer('frontend-test');
  await tracer.startActiveSpan('frontend-health-proxy', async (span) => {
    try {
      const expectedTraceId = span.spanContext().traceId;
      const response = await GET();
      const body = await response.json();
      assert.equal(response.status, 200);
      assert.match(body.propagatedHeaders.traceparent, /^00-[0-9a-f]{32}-[0-9a-f]{16}-01$/);
      assert.equal(body.backend.traceId, expectedTraceId);
    } finally {
      span.end();
    }
  });
});
