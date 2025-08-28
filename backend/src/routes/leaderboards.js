


const express = require('express');
const router = express.Router();

// Get leaderboard data
router.get('/leaderboard', async (req, res) => {
  try {
    const leaderboard = await db.query(
      `SELECT user_id, score FROM leaderboard ORDER BY score DESC LIMIT 10`
    );
    res.json(leaderboard.rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get dashboard data
router.get('/dashboard', async (req, res) => {
  try {
    const dashboard = await db.query(
      `SELECT * FROM dashboard_data`
    );
    res.json(dashboard.rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;


