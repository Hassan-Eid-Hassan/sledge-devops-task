const express = require('express');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(express.json());

// Health check endpoint
app.get('/health', (_req, res) => {
  res.status(200).json({ status: 'ok', uptime: process.uptime() });
});

// Root endpoint — reads a secret from environment (populated by AWS Secrets Manager at runtime)
app.get('/', (_req, res) => {
  const appName = process.env.APP_NAME || 'sledge-nodeApp';
  res.status(200).json({ message: `Welcome to ${appName}`, version: '1.0.0' });
});

// Simulated endpoint that would use AWS SDK (e.g., presigned URLs)
app.get('/assets', (_req, res) => {
  res.status(200).json({
    message: 'Use presigned URLs from S3 for file access',
    endpoint: '/health'
  });
});

// 404 handler
app.use((_req, res) => {
  res.status(404).json({ error: 'Not found' });
});

// Error handler
app.use((err, _req, res, _next) => {
  console.error('Unhandled error:', err.message);
  res.status(500).json({ error: 'Internal server error' });
});

let server;
if (require.main === module) {
  server = app.listen(PORT, () => {
    console.log(`Server listening on port ${PORT}`);
  });
}

module.exports = { app, server };
