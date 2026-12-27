// Instrumentation OpenTelemetry du frontend Next.js (T10.3)
// Export OTLP HTTP vers le collector et propagation W3C tracecontext vers le backend.
module.exports.register = async function register() {
  if (process.env.NEXT_RUNTIME !== 'nodejs' || process.env.OTEL_SDK_DISABLED === 'true') {
    return;
  }

  const { NodeSDK } = await import('@opentelemetry/sdk-node');
  const { getNodeAutoInstrumentations } = await import('@opentelemetry/auto-instrumentations-node');
  const { OTLPTraceExporter } = await import('@opentelemetry/exporter-trace-otlp-http');
  const { Resource } = await import('@opentelemetry/resources');
  const { ATTR_SERVICE_NAME } = await import('@opentelemetry/semantic-conventions');

  const endpoint = process.env.OTEL_EXPORTER_OTLP_ENDPOINT;
  // Sans collector configuré, désactive les exportateurs réseau par défaut du SDK
  if (!endpoint) {
    process.env.OTEL_TRACES_EXPORTER = process.env.OTEL_TRACES_EXPORTER || 'none';
    process.env.OTEL_METRICS_EXPORTER = process.env.OTEL_METRICS_EXPORTER || 'none';
    process.env.OTEL_LOGS_EXPORTER = process.env.OTEL_LOGS_EXPORTER || 'none';
  }

  const sdk = new NodeSDK({
    resource: new Resource({
      [ATTR_SERVICE_NAME]: process.env.OTEL_SERVICE_NAME || 'frontend',
    }),
    traceExporter: endpoint ? new OTLPTraceExporter({ url: endpoint }) : undefined,
    instrumentations: [getNodeAutoInstrumentations()],
  });
  sdk.start();
};
