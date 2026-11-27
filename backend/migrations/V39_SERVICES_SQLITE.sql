-- WISE CITY RP V39: mechanic and taxi persistence (SQLite)
CREATE TABLE IF NOT EXISTS v39_service_orders (
  id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL, mechanic_id INTEGER, vehicle_id INTEGER,
  kind VARCHAR(16) NOT NULL, repair_type VARCHAR(16) NOT NULL DEFAULT 'body', status VARCHAR(20) NOT NULL DEFAULT 'open',
  x FLOAT NOT NULL DEFAULT 0, z FLOAT NOT NULL DEFAULT 0, health_before INTEGER NOT NULL DEFAULT 1000,
  parts_cost INTEGER NOT NULL DEFAULT 0, labor_cost INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL DEFAULT 0, completed_at INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS ix_v39_service_customer ON v39_service_orders(customer_id);
CREATE INDEX IF NOT EXISTS ix_v39_service_mechanic ON v39_service_orders(mechanic_id);
CREATE INDEX IF NOT EXISTS ix_v39_service_vehicle ON v39_service_orders(vehicle_id);
CREATE INDEX IF NOT EXISTS ix_v39_service_kind ON v39_service_orders(kind);
CREATE INDEX IF NOT EXISTS ix_v39_service_status ON v39_service_orders(status);
CREATE TABLE IF NOT EXISTS v39_taxi_rides (
  id INTEGER PRIMARY KEY, passenger_id INTEGER NOT NULL, driver_id INTEGER,
  status VARCHAR(20) NOT NULL DEFAULT 'open', start_x FLOAT NOT NULL DEFAULT 0, start_z FLOAT NOT NULL DEFAULT 0,
  dest_x FLOAT NOT NULL DEFAULT 0, dest_z FLOAT NOT NULL DEFAULT 0, last_x FLOAT NOT NULL DEFAULT 0,
  last_z FLOAT NOT NULL DEFAULT 0, distance FLOAT NOT NULL DEFAULT 0, fare INTEGER NOT NULL DEFAULT 0,
  rating INTEGER, created_at INTEGER NOT NULL DEFAULT 0, started_at INTEGER NOT NULL DEFAULT 0, completed_at INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS ix_v39_taxi_passenger ON v39_taxi_rides(passenger_id);
CREATE INDEX IF NOT EXISTS ix_v39_taxi_driver ON v39_taxi_rides(driver_id);
CREATE INDEX IF NOT EXISTS ix_v39_taxi_status ON v39_taxi_rides(status);
CREATE TABLE IF NOT EXISTS v39_taxi_drivers (
  account_id INTEGER PRIMARY KEY, active BOOLEAN NOT NULL DEFAULT 0,
  rating_sum INTEGER NOT NULL DEFAULT 0, rating_count INTEGER NOT NULL DEFAULT 0, rides INTEGER NOT NULL DEFAULT 0
);
