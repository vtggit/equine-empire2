
import { Router } from 'express';
import { validateUser } from '../validators/user.validator';

const router = Router();

router.post('/users', validateUser, (req, res) => {
  res.status(201).json({ message: 'User created successfully' });
});

export default router;
