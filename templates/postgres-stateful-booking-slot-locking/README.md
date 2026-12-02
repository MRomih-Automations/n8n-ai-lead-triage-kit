# Postgres Stateful Booking & Slot-Locking Blueprint

A production-ready n8n + PostgreSQL booking architecture that prevents concurrent double-bookings at the database layer, preserves multi-step chat state across slot conflicts without Redis, performs idempotent CRM email upserts, and routes unexpected failures into a dead-letter alert queue.

## Architecture Guarantees

1. **Database-Level Slot Locking (`tstzrange` + `btree_gist`):**
   - `booking_slots` uses a `GENERATED ALWAYS AS (tstzrange(slot_start, slot_end, '[)')) STORED` column with `EXCLUDE USING gist (resource_id WITH =, slot_range WITH &&) WHERE (status <> 'cancelled')`.
   - Concurrent booking races are atomically rejected by PostgreSQL (`SQLSTATE 23P01`), while cancelled bookings immediately free their time range without manual cleanup.

2. **Conflict-Safe Session Continuity (Zero Restart Friction):**
   - Before attempting the slot `INSERT`, `chat_booking_sessions` persists the user's `chat_id`, selected `resource_id`, and `draft_payload` (`JSONB`).
   - On `SQLSTATE 23P01`, the workflow transitions `current_step` to `awaiting_alternative_slot`, queries the next 4 open slots via `generate_series` + `NOT EXISTS`, and returns HTTP `409` with instant alternative options so Telegram/bot users pick another slot without losing their details.

3. **Idempotent CRM Upserts:**
   - Every submission computes a deterministic `idempotency_key` (`chat_id:resource_id:slot_start`) with `ON CONFLICT (idempotency_key) DO NOTHING` in Postgres and upserts HubSpot contacts strictly keyed on normalized lowercase `email`.

4. **Dead-Letter Persistence & Ops Alerting:**
   - Any non-conflict database error writes full context to `booking_dead_letters` and fires an immediate Telegram alert via `$env.TELEGRAM_BOT_TOKEN` / `$env.TELEGRAM_CHAT_ID`.

## Files

- [`schema.sql`](schema.sql) — PostgreSQL extensions, exclusion constraints, session state table, CRM sync ledger, and dead-letter table.
- [`workflow.json`](workflow.json) — Sanitized, importable n8n workflow with `continueErrorOutput` conflict routing and dead-letter alerts.

## Quick Setup

1. Run [`schema.sql`](schema.sql) against your PostgreSQL database (`psql -f schema.sql`).
2. Import [`workflow.json`](workflow.json) into n8n and bind your **Postgres Production DB** + **HubSpot Private App Token** credentials.
3. Set `TELEGRAM_BOT_TOKEN` and `TELEGRAM_CHAT_ID` in n8n environment variables for dead-letter alerting.

---

Engineered by **Mohamed Romih | MRomih Automations** ([Contra Portfolio](https://contra.com/mohamed_romih_jj5w3q2x)).
