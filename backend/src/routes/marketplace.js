

const express = require('express');
const router = express.Router();

// Get marketplace items
router.get('/items', (req, res) => {
  res.json([
    { id: 1, name: 'Item 1', price: 10 },
    { id: 2, name: 'Item 2', price: 20 }
  ]);
});

// Create a new item
router.post('/items', (req, res) => {
  const newItem = req.body;
  // Save to database
  res.status(201).json(newItem);
});

module.exports = router;

