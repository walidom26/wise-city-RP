CREATE TABLE IF NOT EXISTS player_licenses (id INTEGER PRIMARY KEY, account_id INTEGER NOT NULL REFERENCES accounts(id), license_type VARCHAR(24) NOT NULL, status VARCHAR(16) NOT NULL DEFAULT 'pending', reviewed_by INTEGER, created_at DATETIME NOT NULL);
CREATE INDEX IF NOT EXISTS ix_player_licenses_account_id ON player_licenses(account_id);
CREATE TABLE IF NOT EXISTS player_reports (id INTEGER PRIMARY KEY, reporter_id INTEGER NOT NULL REFERENCES accounts(id), target_id INTEGER NOT NULL REFERENCES accounts(id), category VARCHAR(24) NOT NULL, description VARCHAR(1000) NOT NULL, status VARCHAR(16) NOT NULL DEFAULT 'open', reviewed_by INTEGER, created_at DATETIME NOT NULL);
CREATE INDEX IF NOT EXISTS ix_player_reports_reporter_id ON player_reports(reporter_id);
CREATE INDEX IF NOT EXISTS ix_player_reports_target_id ON player_reports(target_id);
CREATE TABLE IF NOT EXISTS gang_territories (id INTEGER PRIMARY KEY, territory_key VARCHAR(48) NOT NULL UNIQUE, display_name VARCHAR(80) NOT NULL, controlling_gang VARCHAR(32) NOT NULL DEFAULT 'none', influence INTEGER NOT NULL DEFAULT 0, updated_at DATETIME NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS ix_gang_territories_territory_key ON gang_territories(territory_key);
CREATE TABLE IF NOT EXISTS daily_claims (account_id INTEGER PRIMARY KEY REFERENCES accounts(id), claim_day VARCHAR(10) NOT NULL, streak INTEGER NOT NULL DEFAULT 1);
