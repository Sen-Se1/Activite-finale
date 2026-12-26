const { Router } = require('express');

const router = Router();
const startedAt = Date.now();

router.get('/health', (_req, res) => {
  res.status(200).json({
    status: 'ok',
    service: process.env.SERVICE_NAME || 'backend',
    uptime: Number(process.uptime().toFixed(2)),
    timestamp: new Date().toISOString(),
  });
});

router.get('/ready', (_req, res) => {
  // Place future dependency checks here (db, cache, etc.).
  const ready = Date.now() >= startedAt;
  res.status(ready ? 200 : 503).json({ status: ready ? 'ready' : 'starting' });
});

module.exports = router;
