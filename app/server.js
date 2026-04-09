const express = require('express');
const app = express();

const PORT = 3000;

app.get('/', (req, res) => {
  res.send('FoodExpress API is running successfully!');
});

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`FoodExpress app running on port ${PORT}`);
});