-- ============================================================================
-- Bloom — Daily Stories v2 Architecture Rollback
-- File: supabase/migrations/20261220000001_daily_stories_v2_architecture_rollback.sql
--
-- WARNING — POTENTIAL DATA LOSS FOR NEW V2 CONTENT:
--   Running this rollback will:
--     1. DROP `public.daily_story_slides` — PERMANENTLY DELETING all v2 slide
--        records created since the migration was applied.
--     2. DROP the 10 new v2 columns on `public.daily_stories` — PERMANENTLY
--        DELETING v2 metadata (description, color_palette, background_mode,
--        background_style, cover_background_color, cover_text_color,
--        is_published, sort_order, content_version, updated_at).
--   Existing v1 `daily_stories` rows, IDs, titles, `images`, `phases`,
--   `cover_image_url`, `category`, `place`, and `created_at` are PRESERVED.
--
-- Do NOT run against production unless you have backed up any v2 stories/slides.
-- ============================================================================

BEGIN;

-- 1. Drop v2 slides table (cascades its triggers, constraints, indexes, policies)
DROP TABLE IF EXISTS public.daily_story_slides;

-- 2. Drop v2 indexes on daily_stories
DROP INDEX IF EXISTS public.idx_daily_stories_published_sort;
DROP INDEX IF EXISTS public.idx_daily_stories_category_published;
DROP INDEX IF EXISTS public.idx_daily_stories_phases_gin;

-- 3. Drop v2 trigger and helper function
DROP TRIGGER IF EXISTS trg_daily_stories_set_updated_at ON public.daily_stories;
DROP FUNCTION IF EXISTS public.daily_stories_set_updated_at();

-- 4. Drop v2 RLS policy and restore basic public read policy
DROP POLICY IF EXISTS "daily_stories_public_published_select" ON public.daily_stories;
CREATE POLICY "Enable read access for all users"
  ON public.daily_stories
  FOR SELECT
  TO anon, authenticated
  USING (true);

-- 5. Drop v2 check constraints and columns on daily_stories
ALTER TABLE public.daily_stories
  DROP CONSTRAINT IF EXISTS daily_stories_content_version_chk,
  DROP CONSTRAINT IF EXISTS daily_stories_background_mode_chk,
  DROP CONSTRAINT IF EXISTS daily_stories_background_style_chk,
  DROP CONSTRAINT IF EXISTS daily_stories_color_palette_json_chk;

ALTER TABLE public.daily_stories
  DROP COLUMN IF EXISTS description,
  DROP COLUMN IF EXISTS cover_background_color,
  DROP COLUMN IF EXISTS cover_text_color,
  DROP COLUMN IF EXISTS color_palette,
  DROP COLUMN IF EXISTS background_mode,
  DROP COLUMN IF EXISTS background_style,
  DROP COLUMN IF EXISTS is_published,
  DROP COLUMN IF EXISTS sort_order,
  DROP COLUMN IF EXISTS content_version,
  DROP COLUMN IF EXISTS updated_at;

COMMIT;
