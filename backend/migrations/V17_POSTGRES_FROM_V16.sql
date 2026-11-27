CREATE TABLE IF NOT EXISTS faction_action_logs (
  id SERIAL PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  faction_id VARCHAR(32) NOT NULL,
  action_key VARCHAR(64) NOT NULL,
  target_account_id INTEGER,
  details VARCHAR(500) NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_faction_action_logs_account_id ON faction_action_logs(account_id);
CREATE INDEX IF NOT EXISTS ix_faction_action_logs_faction_id ON faction_action_logs(faction_id);
CREATE INDEX IF NOT EXISTS ix_faction_action_logs_action_key ON faction_action_logs(action_key);
CREATE TABLE IF NOT EXISTS faction_member_units (
  account_id INTEGER PRIMARY KEY REFERENCES accounts(id),
  unit_id VARCHAR(40) NOT NULL DEFAULT 'general',
  updated_by INTEGER,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS faction_vehicle_permits (
  id SERIAL PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  vehicle_class VARCHAR(32) NOT NULL,
  granted_by INTEGER NOT NULL REFERENCES accounts(id),
  expires_at BIGINT NOT NULL DEFAULT 0,
  active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE INDEX IF NOT EXISTS ix_faction_vehicle_permits_account_id ON faction_vehicle_permits(account_id);
CREATE INDEX IF NOT EXISTS ix_faction_vehicle_permits_granted_by ON faction_vehicle_permits(granted_by);
