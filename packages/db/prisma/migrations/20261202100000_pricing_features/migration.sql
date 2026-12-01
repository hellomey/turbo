-- Pro screen (round 22): the list of what Pro gives is a Setting, edited in Desk. Data only, no schema change.
-- Idempotent, and it also applies cleanly to a project that already ran infra/supabase/sql/32_pricing_features.sql.
INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.pro_features', '"Unlimited practice and full mock tests\nFull Sunday Report and readiness trend\nAI doubt help\nOffline study packs\nDetailed study statistics"')
ON CONFLICT ("key") DO NOTHING;
