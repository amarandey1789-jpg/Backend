-- Apex Arena — Render PostgreSQL setup
-- Run this once in your Render PostgreSQL database.

CREATE TABLE IF NOT EXISTS app_state (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS app_state_updated_at_idx ON app_state(updated_at);

CREATE OR REPLACE FUNCTION apex_arena_notify_state()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  PERFORM pg_notify(
    'apex_arena_state',
    json_build_object(
      'key', NEW.key,
      'value', NEW.value
    )::text
  );
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS app_state_realtime_notify ON app_state;
CREATE TRIGGER app_state_realtime_notify
AFTER INSERT OR UPDATE ON app_state
FOR EACH ROW
EXECUTE FUNCTION apex_arena_notify_state();

-- Optional: confirm the table exists.
SELECT key, updated_at FROM app_state ORDER BY key;
