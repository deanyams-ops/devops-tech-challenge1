const express = require('express');
const { v4: uuidv4 } = require('uuid');

const ID = uuidv4();
const PORT = 8080;

const app = express();

app.use(express.json());

app.get('*', (req, res) => {
  console.log(`${new Date().toISOString()} GET ${req.path}`);
  res.json({ id: ID });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Backend started on ${PORT}`);
});
