

import { RaceEngine } from './race-engine';

const startTickLoop = () => {
  const interval = setInterval(() => {
    RaceEngine.processTick();
  }, 1000); // Every second

  process.on('SIGINT', () => {
    clearInterval(interval);
    console.log('Tick loop stopped');
    process.exit(0);
  });
};

export { startTickLoop };

