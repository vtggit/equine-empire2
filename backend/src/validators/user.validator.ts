

import { Request, Response } from 'express';
import { body } from 'express-validator';

export const validateUser = [
  body('name').notEmpty().withMessage('Name is required'),
  body('email').isEmail().withMessage('Invalid email format'),
];

