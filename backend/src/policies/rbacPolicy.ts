


import { Request, Response, NextFunction } from 'express';

export const roles = {
  admin: ['adminPanel', 'userManagement', 'systemSettings'],
  user: ['dashboard', 'profile', 'training'],
};

export const checkRole = (requiredRole: string) => {
  return (req: Request, res: Response, next: NextFunction) => {
    if (!req.user || !req.user.role || req.user.role !== requiredRole) {
      return res.status(403).json({ message: 'Forbidden' });
    }
    next();
  };
};



