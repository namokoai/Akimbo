-- Username-first accounts: email remains only as a legacy/internal compatibility column.
ALTER TABLE users ADD COLUMN username TEXT;
UPDATE users SET username = 'user_' || lower(substr(replace(id, '-', ''), 1, 12))
WHERE username IS NULL OR username = '';
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_username ON users(username COLLATE NOCASE);

-- Store only HMAC auth buckets, never raw IP addresses.
CREATE TABLE IF NOT EXISTS auth_attempts (
  bucket TEXT PRIMARY KEY,
  attempts INTEGER NOT NULL DEFAULT 0,
  window_started_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_auth_attempts_window ON auth_attempts(window_started_at);
