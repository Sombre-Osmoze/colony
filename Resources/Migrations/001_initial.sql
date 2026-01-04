-- Colony Database Schema
-- Migration: 001_initial.sql

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Device types enum
CREATE TYPE device_type AS ENUM (
    'ios',
    'linux_gtk',
    'linux_qt',
    'linux_cli',
    'macos',
    'windows',
    'android'
);

-- Devices table
CREATE TABLE devices (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(255) NOT NULL,
    public_key      VARCHAR(44) NOT NULL UNIQUE,  -- WireGuard base64 public key
    device_type     device_type NOT NULL,
    mesh_ip         INET NOT NULL UNIQUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_seen       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Device endpoints table (tracks IP/port/MAC for each device)
CREATE TABLE device_endpoints (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    device_id       UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
    ip_address      INET NOT NULL,
    port            INTEGER NOT NULL CHECK (port > 0 AND port <= 65535),
    mac_address     MACADDR,
    is_current      BOOLEAN NOT NULL DEFAULT true,
    discovered_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_devices_name ON devices(name);
CREATE INDEX idx_devices_public_key ON devices(public_key);
CREATE INDEX idx_devices_mesh_ip ON devices(mesh_ip);
CREATE INDEX idx_devices_last_seen ON devices(last_seen);

CREATE INDEX idx_device_endpoints_device_id ON device_endpoints(device_id);
CREATE INDEX idx_device_endpoints_current ON device_endpoints(device_id, is_current) WHERE is_current = true;

-- Function to update last_seen timestamp
CREATE OR REPLACE FUNCTION update_last_seen()
RETURNS TRIGGER AS $$
BEGIN
    NEW.last_seen = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update last_seen on device update
CREATE TRIGGER trigger_update_last_seen
    BEFORE UPDATE ON devices
    FOR EACH ROW
    EXECUTE FUNCTION update_last_seen();

-- Future: Timeseries table for monitoring (commented out for MVP)
-- CREATE TABLE device_metrics (
--     device_id       UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
--     timestamp       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
--     bytes_in        BIGINT,
--     bytes_out       BIGINT,
--     connected_peers INTEGER,
--     latency_ms      INTEGER,
--     PRIMARY KEY (device_id, timestamp)
-- );
-- 
-- CREATE INDEX idx_device_metrics_timestamp ON device_metrics(timestamp);
