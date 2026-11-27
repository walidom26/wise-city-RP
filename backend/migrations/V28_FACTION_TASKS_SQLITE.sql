CREATE TABLE IF NOT EXISTS v27_faction_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  faction_id VARCHAR(32) NOT NULL,
  title VARCHAR(120) NOT NULL,
  description VARCHAR(500) NOT NULL,
  unit_id VARCHAR(40) NOT NULL DEFAULT 'general',
  min_rank INTEGER NOT NULL DEFAULT 1,
  status VARCHAR(16) NOT NULL DEFAULT 'open',
  assigned_account_id INTEGER NULL REFERENCES accounts(id),
  created_at INTEGER NOT NULL,
  claimed_at INTEGER NULL,
  completed_at INTEGER NULL,
  created_by INTEGER NULL REFERENCES accounts(id)
);
CREATE INDEX IF NOT EXISTS ix_v27_faction_tasks_faction_id ON v27_faction_tasks(faction_id);
CREATE INDEX IF NOT EXISTS ix_v27_faction_tasks_status ON v27_faction_tasks(status);
CREATE INDEX IF NOT EXISTS ix_v27_faction_tasks_assigned_account_id ON v27_faction_tasks(assigned_account_id);
