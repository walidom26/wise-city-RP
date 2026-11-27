-- WISE CITY RP V40: shared authoritative faction command contract (SQLite)
-- Existing V23/V27 tables remain authoritative; these tables provide immutable appointment and uniform issue history.
CREATE TABLE IF NOT EXISTS v40_faction_appointments (
  id INTEGER PRIMARY KEY,
  faction_id VARCHAR(32) NOT NULL,
  actor_account_id INTEGER NOT NULL,
  target_account_id INTEGER NOT NULL,
  old_rank INTEGER NOT NULL,
  new_rank INTEGER NOT NULL,
  old_unit_id VARCHAR(40) NOT NULL,
  new_unit_id VARCHAR(40) NOT NULL,
  reason VARCHAR(300) NOT NULL,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS ix_v40_appointments_faction ON v40_faction_appointments(faction_id, created_at);
CREATE TABLE IF NOT EXISTS v40_uniform_issues (
  id INTEGER PRIMARY KEY,
  account_id INTEGER NOT NULL,
  faction_id VARCHAR(32) NOT NULL,
  rank INTEGER NOT NULL,
  unit_id VARCHAR(40) NOT NULL,
  uniform_id VARCHAR(120) NOT NULL,
  issued_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS ix_v40_uniform_account ON v40_uniform_issues(account_id, issued_at);
