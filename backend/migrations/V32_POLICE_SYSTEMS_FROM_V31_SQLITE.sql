-- Additive V32 police systems migration for an existing SQLite database. Safe to rerun.
CREATE TABLE IF NOT EXISTS v23_police_point_balances (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL UNIQUE REFERENCES accounts(id),
  points INTEGER NOT NULL DEFAULT 0,
  updated_at DATETIME NOT NULL
);
CREATE INDEX IF NOT EXISTS ix_v23_police_point_balances_account_id ON v23_police_point_balances(account_id);

CREATE TABLE IF NOT EXISTS v23_police_point_ledger (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  task_id INTEGER NOT NULL UNIQUE,
  points INTEGER NOT NULL,
  source VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL,
  CONSTRAINT uq_v23_police_points_task UNIQUE(task_id)
);
CREATE INDEX IF NOT EXISTS ix_v23_police_point_ledger_account_id ON v23_police_point_ledger(account_id);
CREATE INDEX IF NOT EXISTS ix_v23_police_point_ledger_task_id ON v23_police_point_ledger(task_id);

CREATE TABLE IF NOT EXISTS v23_police_equipment_stock (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id VARCHAR(48) NOT NULL UNIQUE,
  quantity INTEGER NOT NULL DEFAULT 0,
  updated_at DATETIME NOT NULL
);
CREATE INDEX IF NOT EXISTS ix_v23_police_equipment_stock_item_id ON v23_police_equipment_stock(item_id);

CREATE TABLE IF NOT EXISTS v23_police_equipment_leases (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  item_id VARCHAR(48) NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 1,
  active BOOLEAN NOT NULL DEFAULT 1,
  issued_at INTEGER NOT NULL,
  returned_at INTEGER,
  CONSTRAINT uq_v23_police_equipment_lease UNIQUE(account_id, item_id)
);
CREATE INDEX IF NOT EXISTS ix_v23_police_equipment_leases_account_id ON v23_police_equipment_leases(account_id);
CREATE INDEX IF NOT EXISTS ix_v23_police_equipment_leases_item_id ON v23_police_equipment_leases(item_id);
CREATE INDEX IF NOT EXISTS ix_v23_police_equipment_leases_active ON v23_police_equipment_leases(active);

CREATE TABLE IF NOT EXISTS v23_police_equipment_purchases (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  item_id VARCHAR(48) NOT NULL,
  points_paid INTEGER NOT NULL,
  purchased_at DATETIME NOT NULL,
  CONSTRAINT uq_v23_police_equipment_purchase UNIQUE(account_id, item_id)
);
CREATE INDEX IF NOT EXISTS ix_v23_police_equipment_purchases_account_id ON v23_police_equipment_purchases(account_id);
CREATE INDEX IF NOT EXISTS ix_v23_police_equipment_purchases_item_id ON v23_police_equipment_purchases(item_id);

CREATE TABLE IF NOT EXISTS v23_police_custody (
  target_account_id INTEGER PRIMARY KEY REFERENCES accounts(id),
  booked_by INTEGER NOT NULL REFERENCES accounts(id),
  reason VARCHAR(500) NOT NULL,
  started_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'active',
  released_by INTEGER,
  released_at INTEGER
);
CREATE INDEX IF NOT EXISTS ix_v23_police_custody_booked_by ON v23_police_custody(booked_by);
CREATE INDEX IF NOT EXISTS ix_v23_police_custody_expires_at ON v23_police_custody(expires_at);
CREATE INDEX IF NOT EXISTS ix_v23_police_custody_status ON v23_police_custody(status);

CREATE TABLE IF NOT EXISTS v23_police_warrants (
  target_account_id INTEGER PRIMARY KEY REFERENCES accounts(id),
  issued_by INTEGER NOT NULL REFERENCES accounts(id),
  reason VARCHAR(500) NOT NULL,
  severity INTEGER NOT NULL DEFAULT 1,
  active BOOLEAN NOT NULL DEFAULT 1,
  created_at INTEGER NOT NULL,
  closed_by INTEGER,
  closed_at INTEGER
);
CREATE INDEX IF NOT EXISTS ix_v23_police_warrants_issued_by ON v23_police_warrants(issued_by);
CREATE INDEX IF NOT EXISTS ix_v23_police_warrants_active ON v23_police_warrants(active);
