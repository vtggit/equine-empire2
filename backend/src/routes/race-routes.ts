


import { Router } from 'express';
import { RaceEngine } from '../race-engine';
import { validateUser } from '../validators/user.validator';

const router = Router();
const raceEngine = new RaceEngine();

router.post('/races', validateUser, (req, res) => {
  const { name } = req.body;
  raceEngine.addPlayer(name);
  res.status(201).json({ message: 'Player added to race' });
});

router.get('/races', (req, res) => {
  res.json(raceEngine.players);
});

export default router;


