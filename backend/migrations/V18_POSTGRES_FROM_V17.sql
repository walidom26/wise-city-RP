CREATE TABLE IF NOT EXISTS world_zones (
 id BIGSERIAL PRIMARY KEY, zone_key VARCHAR(48) NOT NULL UNIQUE, display_name VARCHAR(100) NOT NULL,
 zone_type VARCHAR(16) NOT NULL, center_x DOUBLE PRECISION NOT NULL DEFAULT 0, center_y DOUBLE PRECISION NOT NULL DEFAULT 0,
 center_z DOUBLE PRECISION NOT NULL DEFAULT 0, radius DOUBLE PRECISION NOT NULL DEFAULT 50, active BOOLEAN NOT NULL DEFAULT TRUE,
 created_by BIGINT NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_world_zones_zone_key ON world_zones(zone_key);
CREATE INDEX IF NOT EXISTS ix_world_zones_zone_type ON world_zones(zone_type);
CREATE TABLE IF NOT EXISTS zone_security_logs (
 id BIGSERIAL PRIMARY KEY, actor_account_id BIGINT NOT NULL, target_account_id BIGINT,
 zone_id BIGINT, action VARCHAR(32) NOT NULL, decision VARCHAR(16) NOT NULL,
 reason VARCHAR(240) NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_zone_security_logs_actor_account_id ON zone_security_logs(actor_account_id);
CREATE INDEX IF NOT EXISTS ix_zone_security_logs_target_account_id ON zone_security_logs(target_account_id);
CREATE INDEX IF NOT EXISTS ix_zone_security_logs_zone_id ON zone_security_logs(zone_id);
