-- WISE CITY RP V28.4: additive emergency dispatch and field-care tables.
-- Safe for existing V28.3 databases; does not alter or delete prior tables/data.
CREATE TABLE IF NOT EXISTS rp_emergency_incidents (
    id SERIAL PRIMARY KEY,
    caller_id INTEGER NOT NULL REFERENCES accounts(id),
    service VARCHAR(16) NOT NULL,
    category VARCHAR(24) NOT NULL,
    description VARCHAR(500) NOT NULL,
    x DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    y DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    z DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    status VARCHAR(16) NOT NULL DEFAULT 'open',
    assigned_to INTEGER NULL,
    created_at INTEGER NOT NULL DEFAULT 0,
    accepted_at INTEGER NOT NULL DEFAULT 0,
    resolved_at INTEGER NOT NULL DEFAULT 0,
    outcome VARCHAR(300) NOT NULL DEFAULT ''
);
CREATE INDEX IF NOT EXISTS ix_rp_emergency_incidents_caller_id ON rp_emergency_incidents(caller_id);
CREATE INDEX IF NOT EXISTS ix_rp_emergency_incidents_service ON rp_emergency_incidents(service);
CREATE INDEX IF NOT EXISTS ix_rp_emergency_incidents_status ON rp_emergency_incidents(status);
CREATE INDEX IF NOT EXISTS ix_rp_emergency_incidents_assigned_to ON rp_emergency_incidents(assigned_to);

CREATE TABLE IF NOT EXISTS rp_emergency_events (
    id SERIAL PRIMARY KEY,
    incident_id INTEGER NOT NULL REFERENCES rp_emergency_incidents(id),
    actor_id INTEGER NOT NULL REFERENCES accounts(id),
    event VARCHAR(24) NOT NULL,
    details VARCHAR(300) NOT NULL DEFAULT '',
    created_at INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS ix_rp_emergency_events_incident_id ON rp_emergency_events(incident_id);
CREATE INDEX IF NOT EXISTS ix_rp_emergency_events_actor_id ON rp_emergency_events(actor_id);

CREATE TABLE IF NOT EXISTS rp_medical_care_logs (
    id SERIAL PRIMARY KEY,
    incident_id INTEGER NOT NULL REFERENCES rp_emergency_incidents(id),
    patient_id INTEGER NOT NULL REFERENCES accounts(id),
    medic_id INTEGER NOT NULL REFERENCES accounts(id),
    treatment VARCHAR(24) NOT NULL,
    health_before INTEGER NOT NULL,
    health_after INTEGER NOT NULL,
    created_at INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS ix_rp_medical_care_logs_incident_id ON rp_medical_care_logs(incident_id);
CREATE INDEX IF NOT EXISTS ix_rp_medical_care_logs_patient_id ON rp_medical_care_logs(patient_id);
CREATE INDEX IF NOT EXISTS ix_rp_medical_care_logs_medic_id ON rp_medical_care_logs(medic_id);
