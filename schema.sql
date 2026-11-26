-- ROADGUARD AI starter schema
-- PostgreSQL + PostGIS
-- Review and apply migrations in a development database first.

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE roles (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    role_id BIGINT NOT NULL REFERENCES roles(id),
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(30),
    password_hash TEXT NOT NULL,
    preferred_language VARCHAR(10) NOT NULL DEFAULT 'en',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE roads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    road_name VARCHAR(200) NOT NULL,
    authority_area VARCHAR(200),
    road_type VARCHAR(60),
    geometry geometry(MultiLineString, 4326),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX roads_geometry_gix ON roads USING GIST (geometry);

CREATE TABLE road_segments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    road_id UUID REFERENCES roads(id) ON DELETE SET NULL,
    segment_name VARCHAR(200),
    geometry geometry(LineString, 4326),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX road_segments_geometry_gix ON road_segments USING GIST (geometry);

CREATE TABLE media_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    uploaded_by UUID REFERENCES users(id) ON DELETE SET NULL,
    storage_key TEXT NOT NULL UNIQUE,
    media_type VARCHAR(30) NOT NULL,
    original_filename TEXT,
    file_size_bytes BIGINT,
    sha256 CHAR(64),
    captured_at TIMESTAMPTZ,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE damage_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    submitted_by UUID REFERENCES users(id) ON DELETE SET NULL,
    road_segment_id UUID REFERENCES road_segments(id) ON DELETE SET NULL,
    media_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
    damage_type VARCHAR(60),
    severity VARCHAR(20),
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING_AI',
    location geometry(Point, 4326),
    location_source VARCHAR(30) NOT NULL DEFAULT 'UNKNOWN',
    location_accuracy_m DOUBLE PRECISION,
    description TEXT,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    verified_at TIMESTAMPTZ
);
CREATE INDEX damage_reports_location_gix ON damage_reports USING GIST (location);
CREATE INDEX damage_reports_status_idx ON damage_reports(status);

CREATE TABLE ai_detections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id UUID NOT NULL REFERENCES damage_reports(id) ON DELETE CASCADE,
    model_name VARCHAR(100) NOT NULL,
    model_version VARCHAR(80) NOT NULL,
    class_name VARCHAR(80) NOT NULL,
    confidence DOUBLE PRECISION NOT NULL CHECK (confidence >= 0 AND confidence <= 1),
    bbox JSONB,
    attributes JSONB,
    processed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE report_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id UUID NOT NULL REFERENCES damage_reports(id) ON DELETE CASCADE,
    reviewer_id UUID NOT NULL REFERENCES users(id),
    decision VARCHAR(30) NOT NULL,
    corrected_damage_type VARCHAR(60),
    corrected_severity VARCHAR(20),
    notes TEXT,
    reviewed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE road_health_assessments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    road_segment_id UUID NOT NULL REFERENCES road_segments(id) ON DELETE CASCADE,
    score NUMERIC(5,2) CHECK (score >= 0 AND score <= 100),
    method_version VARCHAR(80) NOT NULL,
    contributing_factors JSONB NOT NULL DEFAULT '{}'::jsonb,
    assessed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE official_alerts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_name VARCHAR(120) NOT NULL,
    source_event_id VARCHAR(200),
    alert_type VARCHAR(60) NOT NULL,
    severity VARCHAR(30),
    title TEXT NOT NULL,
    message TEXT,
    affected_area geometry(MultiPolygon, 4326),
    source_url TEXT,
    issued_at TIMESTAMPTZ,
    effective_at TIMESTAMPTZ,
    expires_at TIMESTAMPTZ,
    fetched_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    verification_status VARCHAR(30) NOT NULL DEFAULT 'SOURCE_RECEIVED',
    raw_payload JSONB,
    UNIQUE (source_name, source_event_id)
);
CREATE INDEX official_alerts_area_gix ON official_alerts USING GIST (affected_area);

CREATE TABLE hazard_observations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    observation_type VARCHAR(60) NOT NULL,
    source_type VARCHAR(30) NOT NULL,
    location geometry(Point, 4326),
    confidence DOUBLE PRECISION CHECK (confidence >= 0 AND confidence <= 1),
    verification_status VARCHAR(30) NOT NULL DEFAULT 'UNVERIFIED',
    media_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
    observed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    details JSONB NOT NULL DEFAULT '{}'::jsonb
);
CREATE INDEX hazard_observations_location_gix ON hazard_observations USING GIST (location);

CREATE TABLE complaints (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id UUID REFERENCES damage_reports(id) ON DELETE SET NULL,
    submitted_by UUID REFERENCES users(id) ON DELETE SET NULL,
    complaint_text TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'OPEN',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE maintenance_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id UUID REFERENCES damage_reports(id) ON DELETE SET NULL,
    assigned_to UUID REFERENCES users(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    task_type VARCHAR(40) NOT NULL,
    priority VARCHAR(20) NOT NULL DEFAULT 'NORMAL',
    status VARCHAR(30) NOT NULL DEFAULT 'ASSIGNED',
    due_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

CREATE TABLE repair_updates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    task_id UUID NOT NULL REFERENCES maintenance_tasks(id) ON DELETE CASCADE,
    updated_by UUID REFERENCES users(id) ON DELETE SET NULL,
    status VARCHAR(30) NOT NULL,
    notes TEXT,
    evidence_media_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE notification_preferences (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    push_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    weather_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    disaster_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    road_hazard_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    location_based_alerts BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    alert_id UUID REFERENCES official_alerts(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    delivery_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    provider_message_id TEXT,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE model_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    model_name VARCHAR(100) NOT NULL,
    version VARCHAR(80) NOT NULL,
    artifact_uri TEXT NOT NULL,
    metrics JSONB NOT NULL DEFAULT '{}'::jsonb,
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (model_name, version)
);

CREATE TABLE audit_logs (
    id BIGSERIAL PRIMARY KEY,
    actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(80) NOT NULL,
    entity_id TEXT,
    request_id VARCHAR(100),
    details JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO roles(name) VALUES
('PUBLIC_USER'), ('INSPECTOR'), ('REPAIR_TEAM'),
('MUNICIPAL_ADMIN'), ('DISTRICT_ADMIN'), ('SUPER_ADMIN')
ON CONFLICT (name) DO NOTHING;
