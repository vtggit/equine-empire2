

import { Pool } from 'pg';

class RaceEngine {
  private players: { [id: string]: { name: string, position: number } } = {};

  processTick() {
    // Process each player's movement
    Object.keys(this.players).forEach(playerId => {
      const player = this.players[playerId];
      player.position += 1;
      if (player.position >= 100) {
        // Player has finished the race
        console.log(`Player ${player.name} has finished the race!`);
        delete this.players[playerId];
      }
    });
  }

  addPlayer(name: string) {
    this.players[name] = { name, position: 0 };
  }
}

export default new RaceEngine();

