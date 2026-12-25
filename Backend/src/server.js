const path = require('node:path');

const { createApp } = require('./app');
const { createDatabase } = require('./db');

const port = Number(process.env.PORT || 8081);
const host = process.env.HOST || '127.0.0.1';
const dbPath =
  process.env.DB_PATH || path.join(__dirname, '..', 'data', 'grammora.db');

const db = createDatabase(dbPath);
const server = createApp(db);

server.listen(port, host, () => {
  console.log(`Grammora backend listening on http://${host}:${port}`);
  console.log(`SQLite database: ${dbPath}`);
});
