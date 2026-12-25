const fs = require('node:fs');
const path = require('node:path');
const { DatabaseSync } = require('node:sqlite');

/**
 * Opens and initializes the SQLite database schema for Grammora.
 */
function createDatabase(dbPath) {
  if (dbPath && dbPath !== ':memory:') {
    fs.mkdirSync(path.dirname(dbPath), { recursive: true });
  }

  const db = new DatabaseSync(dbPath || ':memory:');
  db.exec('PRAGMA journal_mode = WAL;');
  db.exec('PRAGMA foreign_keys = ON;');

  db.exec(`
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL,
      iterations INTEGER NOT NULL,
      failed_attempts INTEGER NOT NULL DEFAULT 0,
      locked_until TEXT,
      daily_goal INTEGER NOT NULL DEFAULT 5,
      theme_mode TEXT NOT NULL DEFAULT 'light',
      created_at TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS sessions (
      token TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      created_at TEXT NOT NULL,
      expires_at TEXT NOT NULL,
      revoked_at TEXT,
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    CREATE TABLE IF NOT EXISTS learning_decisions (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      item_id TEXT NOT NULL,
      item_type TEXT NOT NULL,
      topic_title TEXT NOT NULL,
      prompt_summary TEXT NOT NULL,
      selected_choice TEXT NOT NULL,
      correct_choice TEXT NOT NULL,
      is_correct INTEGER NOT NULL,
      explanation TEXT NOT NULL,
      user_note TEXT NOT NULL DEFAULT '',
      bookmarked INTEGER NOT NULL DEFAULT 0,
      timestamp_iso TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    CREATE INDEX IF NOT EXISTS idx_decisions_user_time
      ON learning_decisions(user_id, timestamp_iso DESC);

    CREATE TABLE IF NOT EXISTS quiz_results (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      quiz_title TEXT NOT NULL,
      correct_count INTEGER NOT NULL,
      total_count INTEGER NOT NULL,
      duration_seconds INTEGER NOT NULL DEFAULT 0,
      timed INTEGER NOT NULL DEFAULT 0,
      timestamp_iso TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    CREATE TABLE IF NOT EXISTS writing_entries (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      prompt_id TEXT NOT NULL,
      title TEXT NOT NULL,
      response_text TEXT NOT NULL,
      word_count INTEGER NOT NULL,
      timestamp_iso TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    CREATE TABLE IF NOT EXISTS saved_vocabulary (
      user_id TEXT NOT NULL,
      word_id TEXT NOT NULL,
      created_at TEXT NOT NULL,
      PRIMARY KEY (user_id, word_id),
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    CREATE TABLE IF NOT EXISTS daily_challenges (
      user_id TEXT NOT NULL,
      date_key TEXT NOT NULL,
      completed_question_ids TEXT NOT NULL,
      correct_count INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (user_id, date_key),
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );
  `);

  return db;
}

module.exports = { createDatabase };
