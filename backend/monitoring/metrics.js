

const { register } = require('prom-client');

// Create metrics
const requestsTotal = register.counter({
  name: 'http_requests_total',
  help: 'Total number of HTTP requests',
  labelNames: ['method', 'path'],
});

const responseTime = register.histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'path'],
  buckets: [0.1, 0.5, 1.0, 2.5, 5.0],
});

// Export metrics
module.exports = {
  requestsTotal,
  responseTime,
};

