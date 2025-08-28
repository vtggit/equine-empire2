


const { promClient } = require('./metrics');

const slo = {
  name: 'api_response_time',
  target: 0.5, // 500ms
  metric: promClient.responseTime,
  threshold: 0.95, // 95% of requests should be under target
  description: 'API response time should be below 500ms 95% of the time',
};

module.exports = slo;


