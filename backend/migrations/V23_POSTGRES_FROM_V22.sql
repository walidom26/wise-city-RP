-- V23 official factions: durable operations, training credentials, attendance, and armory stock.
CREATE TABLE IF NOT EXISTS v23_faction_records (
  id BIGSERIAL PRIMARY KEY,
  faction_id VARCHAR(32) NOT NULL,
  actor_account_id INTEGER NOT NULL REFERENCES accounts(id),
  target_account_id INTEGER,
  action_key VARCHAR(64) NOT NULL,
  details TEXT NOT NULL DEFAULT '',
  status VARCHAR(20) NOT NULL DEFAULT 'open',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_v23_faction_records_faction_id ON v23_faction_records(faction_id);
CREATE INDEX IF NOT EXISTS ix_v23_faction_records_actor_account_id ON v23_faction_records(actor_account_id);
CREATE INDEX IF NOT EXISTS ix_v23_faction_records_target_account_id ON v23_faction_records(target_account_id);
CREATE INDEX IF NOT EXISTS ix_v23_faction_records_action_key ON v23_faction_records(action_key);
CREATE INDEX IF NOT EXISTS ix_v23_faction_records_status ON v23_faction_records(status);

CREATE TABLE IF NOT EXISTS v23_faction_training (
  id BIGSERIAL PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  faction_id VARCHAR(32) NOT NULL,
  course_id VARCHAR(48) NOT NULL,
  score INTEGER NOT NULL DEFAULT 0,
  passed BOOLEAN NOT NULL DEFAULT FALSE,
  completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_v23_training_account_course UNIQUE(account_id, course_id)
);
CREATE INDEX IF NOT EXISTS ix_v23_faction_training_account_id ON v23_faction_training(account_id);
CREATE INDEX IF NOT EXISTS ix_v23_faction_training_faction_id ON v23_faction_training(faction_id);
CREATE INDEX IF NOT EXISTS ix_v23_faction_training_course_id ON v23_faction_training(course_id);

CREATE TABLE IF NOT EXISTS v23_faction_attendance (
  id BIGSERIAL PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  faction_id VARCHAR(32) NOT NULL,
  started_at BIGINT NOT NULL,
  ended_at BIGINT,
  duration_seconds INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS ix_v23_faction_attendance_account_id ON v23_faction_attendance(account_id);
CREATE INDEX IF NOT EXISTS ix_v23_faction_attendance_faction_id ON v23_faction_attendance(faction_id);
CREATE INDEX IF NOT EXISTS ix_v23_faction_attendance_started_at ON v23_faction_attendance(started_at);

CREATE TABLE IF NOT EXISTS v23_faction_stock (
  id BIGSERIAL PRIMARY KEY,
  faction_id VARCHAR(32) NOT NULL,
  item_id VARCHAR(48) NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_v23_faction_stock UNIQUE(faction_id, item_id)
);
CREATE INDEX IF NOT EXISTS ix_v23_faction_stock_faction_id ON v23_faction_stock(faction_id);
