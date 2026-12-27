// Proxy de santé avec propagation W3C tracecontext vers le backend Express (T10.4)
import { context, propagation, trace } from '@opentelemetry/api';

export const dynamic = 'force-dynamic';

export async function GET() {
  const apiUrl = process.env.BACKEND_URL || process.env.NEXT_PUBLIC_API_URL || 'http://localhost:4000';
  const tracer = trace.getTracer('frontend-backend-health');

  return tracer.startActiveSpan('GET /api/backend-health', async (span) => {
    const headers = {};
    // Injecte traceparent / tracestate à partir du span actif
    propagation.inject(context.active(), headers);

    try {
      const upstream = await fetch(`${apiUrl}/health`, { headers, cache: 'no-store' });
      const body = await upstream.json();
      return Response.json({
        status: upstream.ok ? 'ok' : 'degraded',
        backend: body,
        propagatedHeaders: headers,
      }, { status: upstream.ok ? 200 : 502 });
    } catch (error) {
      return Response.json({ status: 'error', message: error.message, propagatedHeaders: headers }, { status: 502 });
    } finally {
      span.end();
    }
  });
}
