

import rateLimit from 'express-rate-limit';

const rateLimitConfig = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per window
  standardHeaders: true, // standard headers like RateLimit-Limit
  legacyHeaders: false, // disable legacy headers
});

export default rateLimitConfig;

