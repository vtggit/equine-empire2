



import { Request, Response, NextFunction } from 'express';

const rateLimit = (limit: number, timeWindow: number) => {
  return (req: Request, res: Response, next: NextFunction) => {
    // Check if the user has exceeded the rate limit
    if (req.rateLimit && req.rateLimit.count >= limit) {
      return res.status(429).json({ message: 'Too many requests' });
    }

    // Increment the rate limit counter
    req.rateLimit = req.rateLimit || { count: 0 };
    req.rateLimit.count += 1;

    // Reset the counter after the time window
    setTimeout(() => {
      delete req.rateLimit;
    }, timeWindow * 1000);
    
    next();
  };
};

export default rateLimit;



