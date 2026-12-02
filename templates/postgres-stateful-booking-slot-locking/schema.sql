-- Postgres Stateful Booking & Slot-Locking Schema
-- Prevents concurrent double-bookings at the database layer while keeping
-- cancelled slots reusable and preserving multi-step chat session state.

CREATE EXTENSION IF NOT EXISTS btree_gist;

-- 1. Slot reservation ledger with database-level exclusion constraint
CREATE TABLE IF NOT EXISTS booking_slots (
  id                BIGSERIAL PRIMARY KEY,
  resource_id       TEXT NOT NULL DEFAULT 'default_calendar',
  slot_start        TIMESTAMPTZ NOT NULL,
  slot_end          TIMESTAMPTZ NOT NULL,
  slot_range        TSTZRANGE GENERATED ALWAYS AS (tstzrange(slot_start, slot_end, '[)')) STORED,
  status            TEXT NOT NULL DEFAULT 'confirmed' CHECK (status IN ('held', 'confirmed', 'cancelled')),
  chat_id           TEXT NOT NULL,
  contact_email     TEXT NOT NULL,
  contact_name      TEXT,
  idempotency_key   TEXT NOT NULL UNIQUE,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT valid_slot_bounds CHECK (slot_end > slot_start),
  CONSTRAINT no_overlapping_active_bookings
    EXCLUDE USING gist (
      resource_id WITH =,
      slot_range WITH &&
    )
    WHERE (status <> 'cancelled')
);

CREATE INDEX IF NOT EXISTS idx_booking_slots_active_range
  ON booking_slots USING gist (resource_id, slot_range)
  WHERE (status <> 'cancelled');

-- 2. Conflict-safe chat session state (survives SQLSTATE 23P01 conflict retries)
CREATE TABLE IF NOT EXISTS chat_booking_sessions (
  chat_id           TEXT PRIMARY KEY,
  current_step      TEXT NOT NULL DEFAULT 'awaiting_slot',
  resource_id       TEXT NOT NULL DEFAULT 'default_calendar',
  draft_payload     JSONB NOT NULL DEFAULT '{}'::jsonb,
  last_conflict_at  TIMESTAMPTZ,
  expires_at        TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '2 hours'),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Idempotent CRM contact sync ledger (deduped on normalized email)
CREATE TABLE IF NOT EXISTS crm_contact_sync_log (
  contact_email     TEXT PRIMARY KEY,
  hubspot_id        TEXT,
  last_booking_key  TEXT NOT NULL UNIQUE,
  last_synced_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Dead-letter queue table for non-conflict DB / CRM failures
CREATE TABLE IF NOT EXISTS booking_dead_letters (
  id                BIGSERIAL PRIMARY KEY,
  workflow_name     TEXT NOT NULL,
  execution_id      TEXT,
  chat_id           TEXT,
  error_code        TEXT,
  error_message     TEXT,
  raw_payload       JSONB,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Helper view / query example: open 30-min candidate slots over next 24h excluding active bookings
-- SELECT candidate_start, candidate_start + INTERVAL '30 minutes' AS candidate_end
-- FROM generate_series(date_trunc('hour', NOW()) + INTERVAL '1 hour', NOW() + INTERVAL '24 hours', INTERVAL '30 minutes') AS candidate_start
-- WHERE NOT EXISTS (
--   SELECT 1 FROM booking_slots b
--   WHERE b.resource_id = $1
--     AND b.status <> 'cancelled'
--     AND b.slot_range && tstzrange(candidate_start, candidate_start + INTERVAL '30 minutes', '[)')
-- )
-- LIMIT 4;
