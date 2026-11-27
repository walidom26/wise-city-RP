CREATE TABLE IF NOT EXISTS v27_faction_vehicle_checkouts (
    id BIGSERIAL PRIMARY KEY,
    account_id BIGINT NOT NULL REFERENCES accounts(id),
    faction_id VARCHAR(32) NOT NULL,
    model_id VARCHAR(48) NOT NULL,
    unit_id VARCHAR(40) NOT NULL,
    checked_out_at BIGINT NOT NULL,
    returned_at BIGINT NULL
);
CREATE INDEX IF NOT EXISTS ix_v27_faction_vehicle_active ON v27_faction_vehicle_checkouts(account_id, returned_at);
