CREATE TABLE IF NOT EXISTS medical_states (
  account_id INTEGER PRIMARY KEY REFERENCES accounts(id),
  health INTEGER NOT NULL DEFAULT 100,
  is_down BOOLEAN NOT NULL DEFAULT 0,
  updated_at DATETIME
);
CREATE TABLE IF NOT EXISTS traffic_fines (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  issued_by INTEGER NOT NULL REFERENCES accounts(id),
  reason VARCHAR(240) NOT NULL,
  amount INTEGER NOT NULL,
  paid BOOLEAN NOT NULL DEFAULT 0,
  created_at DATETIME
);
CREATE INDEX IF NOT EXISTS ix_traffic_fines_account_id ON traffic_fines(account_id);
CREATE TABLE IF NOT EXISTS vehicle_impounds (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  vehicle_id INTEGER NOT NULL UNIQUE REFERENCES owned_vehicles(id),
  owner_account_id INTEGER NOT NULL REFERENCES accounts(id),
  reason VARCHAR(240) NOT NULL,
  fee INTEGER NOT NULL DEFAULT 500,
  released BOOLEAN NOT NULL DEFAULT 0,
  created_at DATETIME
);
CREATE INDEX IF NOT EXISTS ix_vehicle_impounds_owner_account_id ON vehicle_impounds(owner_account_id);
