// Writes the cosmetics migration and the matching infra SQL from the avatar manifest and the starter set below.
//   node tools/gen-cosmetics-sql.mjs
// Both files are idempotent. Rows already in the catalogue are kept, so staff edits in Desk survive a re-run.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";

const manifest = JSON.parse(readFileSync("dart/hm_design/assets/avatars/manifest.json", "utf8")).items;
const q = (s) => (s == null ? "NULL" : `'${String(s).replace(/'/g, "''")}'`);
const n = (v) => (v == null ? "NULL" : String(v));
const arr = (a) => `ARRAY[${a.map(q).join(",")}]::text[]`;

// kind, key, name, description, rarity, rule, pricePoints, priceSparks, minLevel, trophyCode, seasonTag, palette
const starter = [
  ["frame", "frame_amber_ring", "Amber ring", "The plain ring every profile starts with.", "common", "free", null, null, null, null, null, ["#F59E0B", "#FFD36E"]],
  ["frame", "frame_neem_leaf", "Neem leaf", "A green ring that wraps your picture like leaves.", "common", "points", 150, null, null, null, null, ["#2F7D4F", "#9BD3A8"]],
  ["frame", "frame_kolam", "Kolam", "A white and rust ring drawn like a doorstep kolam.", "rare", "points", 300, null, null, null, null, ["#B5472B", "#F6E7D4", "#B5472B"]],
  ["frame", "frame_monsoon", "Monsoon blue", "A cool ring for learners who reach level 5.", "rare", "xp_level", null, null, 5, null, null, ["#2563A8", "#8EC5F2"]],
  ["frame", "frame_first_lamp", "First lamp", "Given for lighting your first lamp.", "rare", "trophy", null, null, null, "first_lamp", null, ["#F59E0B", "#FFF1C2", "#F59E0B"]],
  ["frame", "frame_gold_lamp", "Gold lamp", "Given for earning your first Gold.", "epic", "trophy", null, null, null, "first_gold", null, ["#B8860B", "#FFE08A", "#B8860B"]],
  ["frame", "frame_midnight_oil", "Midnight oil", "A deep blue and gold ring. Cosmetic only.", "epic", "sparks", null, 40, null, null, null, ["#1E2A5A", "#F5C451"]],
  ["frame", "frame_season_one", "Season one ring", "Comes with the Season Pass when the first season opens.", "epic", "season_pass", null, null, null, null, "season-1", ["#7A3E1D", "#F2B66B"]],

  ["skin", "skin_brass_lamp", "Brass lamp", "The lamp every Study Map starts with.", "common", "free", null, null, null, null, null, ["#C98A1B", "#FFD36E"]],
  ["skin", "skin_clay_diya", "Clay diya", "A small clay lamp with a warm, low flame.", "common", "points", 250, null, null, null, null, ["#B5602B", "#FFB36B"]],
  ["skin", "skin_paper_lantern", "Paper lantern", "A soft lantern that glows in cream and rose.", "rare", "points", 500, null, null, null, null, ["#E8A0A0", "#FFF3E0"]],
  ["skin", "skin_firefly_jar", "Firefly jar", "Reach level 10 to light your lamps like a jar of fireflies.", "rare", "xp_level", null, null, 10, null, null, ["#9ACD32", "#F4F8C4"]],
  ["skin", "skin_glass_oil", "Glass oil lamp", "A clear glass lamp with a steady blue-gold flame. Cosmetic only.", "epic", "sparks", null, 60, null, null, null, ["#5BA8D6", "#FFE08A"]],

  ["theme", "theme_warm_paper", "Warm paper", "The standard HeyMey look.", "common", "free", null, null, null, null, null, ["#FFF8EC", "#F59E0B"]],
  ["theme", "theme_filter_coffee", "Filter coffee", "Browns and cream, easy on the eyes at night.", "common", "points", 300, null, null, null, null, ["#4A3224", "#E8D5B7"]],
  ["theme", "theme_marina_dusk", "Marina dusk", "Soft blues that fade to orange.", "rare", "points", 600, null, null, null, null, ["#33507A", "#F2A65A"]],
  ["theme", "theme_midnight_ink", "Midnight ink", "A near-black theme with ink-blue accents. Cosmetic only.", "epic", "sparks", null, 50, null, null, null, ["#0F1626", "#6C8CD5"]],
  ["theme", "theme_pongal_harvest", "Pongal harvest", "A harvest-gold theme that comes with the Season Pass.", "epic", "season_pass", null, null, null, null, "season-1", ["#F2C14E", "#8C4A1F"]],

  ["map_skin", "map_standard", "Standard map", "The Study Map as it first appears.", "common", "free", null, null, null, null, null, ["#FFF8EC", "#E9C46A"]],
  ["map_skin", "map_hill_station", "Hill station", "Misty green paths between your lamps.", "rare", "points", 400, null, null, null, null, ["#5E8C61", "#DDE8D5"]],
  ["map_skin", "map_old_library", "Old library", "Shelves and warm wood. Given after five study days.", "rare", "trophy", null, null, null, "five_study_days", null, ["#7B4F2C", "#F3E2C7"]],
  ["map_skin", "map_delta_fields", "Delta fields", "Green rice fields and channels. Reach level 8.", "rare", "xp_level", null, null, 8, null, null, ["#6FA84A", "#F3F0C2"]],
  ["map_skin", "map_night_harbour", "Night harbour", "A calm harbour at night, with lamps on the water. Cosmetic only.", "epic", "sparks", null, 80, null, null, null, ["#14213D", "#FCA311"]],
];

const rows = [];
manifest.forEach((a, i) => {
  rows.push(`  (${q(a.key)}, 'avatar', ${q(a.name)}, '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, ${q(a.group)}, ${q(a.file)}, ARRAY[]::text[], ${i + 1})`);
});
starter.forEach((s, i) => {
  const [kind, key, name, desc, rarity, rule, pp, ps, lvl, trophy, season, pal] = s;
  rows.push(`  (${q(key)}, ${q(kind)}, ${q(name)}, ${q(desc)}, ${q(rarity)}, ${q(rule)}, ${n(pp)}, ${n(ps)}, ${n(lvl)}, ${q(trophy)}, ${q(season)}, NULL, NULL, ${arr(pal)}, ${(i + 1) * 10})`);
});

const sql = `-- Avatars and cosmetics (release 2.2). Idempotent: safe to run again.
-- 1. The catalogue lives in the database: avatars, frames, lamp skins, themes and Study Map skins, each with a kind, rarity
--    and one unlock rule (free, Points, XP level, Trophy, Season Pass, Sparks). Staff edit it in Desk (Sparks and skins).
-- 2. The account stores a catalogue key ("avatarKey"), never a URL. New accounts get a default picked from the user id.
--    Accounts that had a DiceBear seed get the same deterministic default. The old seed and style columns are dropped.
-- Firewall: only unlockRule = 'sparks' items are sold for money. Games may never pay one out (FW-005).

CREATE TABLE IF NOT EXISTS "CosmeticItem" (
    "key" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "rarity" TEXT NOT NULL DEFAULT 'common',
    "unlockRule" TEXT NOT NULL DEFAULT 'free',
    "pricePoints" INTEGER,
    "priceSparks" INTEGER,
    "minLevel" INTEGER,
    "trophyCode" TEXT,
    "seasonTag" TEXT,
    "collection" TEXT,
    "artworkUrl" TEXT,
    "bundledAsset" TEXT,
    "palette" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CosmeticItem_pkey" PRIMARY KEY ("key")
);
CREATE INDEX IF NOT EXISTS "CosmeticItem_kind_active_sortOrder_idx" ON "CosmeticItem"("kind", "active", "sortOrder");

CREATE TABLE IF NOT EXISTS "UserCosmetic" (
    "userId" UUID NOT NULL,
    "itemKey" TEXT NOT NULL,
    "source" TEXT NOT NULL,
    "acquiredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "UserCosmetic_pkey" PRIMARY KEY ("userId", "itemKey")
);
CREATE INDEX IF NOT EXISTS "UserCosmetic_itemKey_idx" ON "UserCosmetic"("itemKey");

CREATE TABLE IF NOT EXISTS "UserEquipped" (
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "itemKey" TEXT NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "UserEquipped_pkey" PRIMARY KEY ("userId", "kind")
);

-- Seed: the 28 avatars (free) and a starter set. Rows already there are kept.
INSERT INTO "CosmeticItem"
  ("key", "kind", "name", "description", "rarity", "unlockRule", "pricePoints", "priceSparks", "minLevel", "trophyCode", "seasonTag", "collection", "bundledAsset", "palette", "sortOrder")
VALUES
${rows.join(",\n")}
ON CONFLICT ("key") DO NOTHING;

-- Account: the avatar key.
ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "avatarKey" TEXT;

-- The default avatar is the free avatar at position (hash of the user id) mod (number of free avatars), by key order.
CREATE OR REPLACE FUNCTION hm_default_avatar_key(uid UUID) RETURNS TEXT AS $$
  SELECT "key" FROM (
    SELECT "key", row_number() OVER (ORDER BY "key") - 1 AS n, count(*) OVER () AS c
    FROM "CosmeticItem" WHERE "kind" = 'avatar' AND "active" AND "unlockRule" = 'free'
  ) a
  WHERE a.n = abs(hashtext(uid::text)::bigint) % a.c
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION hm_user_default_avatar() RETURNS trigger AS $$
BEGIN
  IF NEW."avatarKey" IS NULL THEN
    NEW."avatarKey" := hm_default_avatar_key(NEW."id");
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS "User_default_avatar" ON "User";
CREATE TRIGGER "User_default_avatar" BEFORE INSERT ON "User"
  FOR EACH ROW EXECUTE FUNCTION hm_user_default_avatar();

-- Existing accounts (DiceBear seeds and never-chosen ones) get the deterministic default. Erased accounts are skipped.
UPDATE "User" SET "avatarKey" = hm_default_avatar_key("id")
  WHERE "avatarKey" IS NULL AND "deletedAt" IS NULL;

-- DiceBear is gone: drop its columns (run after the backfill above).
ALTER TABLE "User" DROP COLUMN IF EXISTS "avatarSeed";
ALTER TABLE "User" DROP COLUMN IF EXISTS "avatarStyle";
`;
writeFileSync("infra/supabase/sql/33_avatars_cosmetics.sql", sql);
mkdirSync("packages/db/prisma/migrations/20261201200000_avatars_cosmetics", { recursive: true });
writeFileSync("packages/db/prisma/migrations/20261201200000_avatars_cosmetics/migration.sql", sql);
console.log(rows.length, "items");
