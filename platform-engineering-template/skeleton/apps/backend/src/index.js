require('dotenv').config();
// Initialiser OpenTelemetry AVANT de charger Express/HTTP (auto-instrumentation)
if (process.env.OTEL_SDK_DISABLED !== 'true') {
  require('./telemetry').startTelemetry();
}
const { createApp } = require('./app');

const port = Number(process.env.PORT || 4000);
const app = createApp();

app.listen(port, '0.0.0.0', () => {
  console.log(`[${process.env.SERVICE_NAME || 'backend'}] listening on port ${port}`);
});
