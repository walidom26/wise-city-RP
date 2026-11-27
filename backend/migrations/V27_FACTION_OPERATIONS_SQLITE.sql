CREATE TABLE IF NOT EXISTS v27_faction_vehicle_checkouts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id INTEGER NOT NULL REFERENCES accounts(id),
    faction_id VARCHAR(32) NOT NULL,
    model_id VARCHAR(48) NOT NULL,
    unit_id VARCHAR(40) NOT NULL,
    checked_out_at INTEGER NOT NULL,
    returned_at INTEGER NULL
);
CREATE INDEX IF NOT EXISTS ix_v27_faction_vehicle_active ON v27_faction_vehicle_checkouts(account_id, returned_at);
