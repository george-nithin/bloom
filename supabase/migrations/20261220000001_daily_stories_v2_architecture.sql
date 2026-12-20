-- ============================================================================
-- Bloom — Daily Stories v2 Architecture Migration
-- File: supabase/migrations/20261220000001_daily_stories_v2_architecture.sql
--
-- Purpose:
--   Upgrades `public.daily_stories` with additive v2 metadata columns and
--   creates the relational `public.daily_story_slides` table for 4-layer
--   native story rendering (background, transparent illustration, native
--   educational text, independent controls).
--
-- Safety Guarantees:
--   - Strictly additive on `public.daily_stories`.
--   - Preserves all existing rows, IDs, `images`, `phases`, `category`,
--     `place`, and `cover_image_url`.
--   - Existing stories remain `content_version = 1` and `is_published = true`.
--   - No unrestricted INSERT/UPDATE/DELETE for `anon` or `authenticated`.
--   - Transaction-safe and idempotent where appropriate.
-- ============================================================================

BEGIN;

-- ── 0. Fail-fast Precondition ───────────────────────────────────────────────
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_name = 'daily_stories'
  ) THEN
    RAISE EXCEPTION 'Migration aborted: public.daily_stories table does not exist.';
  END IF;
END $$;

-- ── 1. Dedicated updated_at trigger helper (does not touch shared helpers) ──
CREATE OR REPLACE FUNCTION public.daily_stories_set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.daily_stories_set_updated_at() FROM PUBLIC;

-- ── 2. Extend public.daily_stories (Additive Only) ──────────────────────────
ALTER TABLE public.daily_stories
  ADD COLUMN IF NOT EXISTS description TEXT,
  ADD COLUMN IF NOT EXISTS cover_background_color TEXT,
  ADD COLUMN IF NOT EXISTS cover_text_color TEXT,
  ADD COLUMN IF NOT EXISTS color_palette JSONB,
  ADD COLUMN IF NOT EXISTS background_mode TEXT NOT NULL DEFAULT 'random',
  ADD COLUMN IF NOT EXISTS background_style TEXT NOT NULL DEFAULT 'organic_shapes',
  ADD COLUMN IF NOT EXISTS is_published BOOLEAN NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS sort_order INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS content_version INTEGER NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ;

-- Backfill updated_at safely without overwriting existing non-null values
UPDATE public.daily_stories
SET updated_at = COALESCE(created_at, now())
WHERE updated_at IS NULL;

ALTER TABLE public.daily_stories
  ALTER COLUMN updated_at SET DEFAULT now(),
  ALTER COLUMN updated_at SET NOT NULL;

-- Validation constraints on daily_stories (idempotent)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'daily_stories_content_version_chk'
      AND conrelid = 'public.daily_stories'::regclass
  ) THEN
    ALTER TABLE public.daily_stories
      ADD CONSTRAINT daily_stories_content_version_chk
      CHECK (content_version IN (1, 2));
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'daily_stories_background_mode_chk'
      AND conrelid = 'public.daily_stories'::regclass
  ) THEN
    ALTER TABLE public.daily_stories
      ADD CONSTRAINT daily_stories_background_mode_chk
      CHECK (background_mode IN ('fixed', 'random', 'sequential', 'per_slide', 'random_per_slide'));
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'daily_stories_background_style_chk'
      AND conrelid = 'public.daily_stories'::regclass
  ) THEN
    ALTER TABLE public.daily_stories
      ADD CONSTRAINT daily_stories_background_style_chk
      CHECK (background_style IN (
        'solid',
        'organic_shapes',
        'layered_waves',
        'linear_gradient',
        'radial_gradient',
        'geometric_shapes',
        'soft_curves',
        'abstract_circles',
        'diagonal_composition',
        'layered_tonal',
        'minimal_abstract',
        'editorial_color_block'
      ));
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'daily_stories_color_palette_json_chk'
      AND conrelid = 'public.daily_stories'::regclass
  ) THEN
    ALTER TABLE public.daily_stories
      ADD CONSTRAINT daily_stories_color_palette_json_chk
      CHECK (color_palette IS NULL OR jsonb_typeof(color_palette) IN ('object', 'array'));
  END IF;
END $$;

-- updated_at trigger on daily_stories
DROP TRIGGER IF EXISTS trg_daily_stories_set_updated_at ON public.daily_stories;
CREATE TRIGGER trg_daily_stories_set_updated_at
  BEFORE UPDATE ON public.daily_stories
  FOR EACH ROW
  EXECUTE FUNCTION public.daily_stories_set_updated_at();

-- ── 3. Create public.daily_story_slides ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.daily_story_slides (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  story_id UUID NOT NULL REFERENCES public.daily_stories(id) ON DELETE CASCADE,
  slide_order INTEGER NOT NULL,
  heading TEXT,
  content TEXT,
  content_blocks JSONB,
  illustration_url TEXT,
  illustration_alt TEXT,
  illustration_alignment TEXT NOT NULL DEFAULT 'center',
  illustration_scale NUMERIC(4, 2) NOT NULL DEFAULT 1.00,
  background_color TEXT,
  background_style TEXT,
  background_config JSONB,
  text_color TEXT,
  layout_type TEXT NOT NULL DEFAULT 'illustration_top',
  slide_type TEXT NOT NULL DEFAULT 'content',
  duration_seconds INTEGER,
  source_references JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  CONSTRAINT daily_story_slides_story_order_unique UNIQUE (story_id, slide_order),
  CONSTRAINT daily_story_slides_order_non_negative_chk CHECK (slide_order >= 0),
  CONSTRAINT daily_story_slides_alignment_chk CHECK (
    illustration_alignment IN ('top', 'center', 'bottom', 'left', 'right')
  ),
  CONSTRAINT daily_story_slides_scale_chk CHECK (
    illustration_scale > 0 AND illustration_scale <= 3.00
  ),
  CONSTRAINT daily_story_slides_background_style_chk CHECK (
    background_style IS NULL OR background_style IN (
      'solid',
      'organic_shapes',
      'layered_waves',
      'linear_gradient',
      'radial_gradient',
      'geometric_shapes',
      'soft_curves',
      'abstract_circles',
      'diagonal_composition',
      'layered_tonal',
      'minimal_abstract',
      'editorial_color_block'
    )
  ),
  CONSTRAINT daily_story_slides_layout_type_chk CHECK (
    layout_type IN (
      'illustration_top',
      'illustration_center',
      'illustration_bottom',
      'illustration_full',
      'text_only',
      'title_cover',
      'split_content'
    )
  ),
  CONSTRAINT daily_story_slides_slide_type_chk CHECK (
    slide_type IN (
      'cover',
      'introduction',
      'content',
      'explanation',
      'tips',
      'myth_fact',
      'warning',
      'summary',
      'disclaimer'
    )
  ),
  CONSTRAINT daily_story_slides_duration_chk CHECK (
    duration_seconds IS NULL OR (duration_seconds >= 2 AND duration_seconds <= 120)
  ),
  CONSTRAINT daily_story_slides_content_blocks_chk CHECK (
    content_blocks IS NULL OR jsonb_typeof(content_blocks) = 'array'
  ),
  CONSTRAINT daily_story_slides_background_config_chk CHECK (
    background_config IS NULL OR jsonb_typeof(background_config) = 'object'
  ),
  CONSTRAINT daily_story_slides_source_references_chk CHECK (
    source_references IS NULL OR jsonb_typeof(source_references) = 'array'
  )
);

-- updated_at trigger on daily_story_slides
DROP TRIGGER IF EXISTS trg_daily_story_slides_set_updated_at ON public.daily_story_slides;
CREATE TRIGGER trg_daily_story_slides_set_updated_at
  BEFORE UPDATE ON public.daily_story_slides
  FOR EACH ROW
  EXECUTE FUNCTION public.daily_stories_set_updated_at();

-- ── 4. Indexes ──────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_daily_stories_published_sort
  ON public.daily_stories (is_published, sort_order ASC, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_daily_stories_category_published
  ON public.daily_stories (category)
  WHERE is_published = true;

CREATE INDEX IF NOT EXISTS idx_daily_stories_phases_gin
  ON public.daily_stories USING GIN (phases);

CREATE INDEX IF NOT EXISTS idx_daily_story_slides_story_order
  ON public.daily_story_slides (story_id, slide_order ASC);

-- ── 5. Row Level Security & Least-Privilege Grants ──────────────────────────
ALTER TABLE public.daily_stories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_story_slides ENABLE ROW LEVEL SECURITY;

-- Remove any legacy overly-permissive client write policies if present
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON public.daily_stories;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.daily_stories;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.daily_stories;
DROP POLICY IF EXISTS "Enable read access for all users" ON public.daily_stories;
DROP POLICY IF EXISTS "daily_stories_public_published_select" ON public.daily_stories;

CREATE POLICY "daily_stories_public_published_select"
  ON public.daily_stories
  FOR SELECT
  TO anon, authenticated
  USING (is_published = true);

DROP POLICY IF EXISTS "daily_story_slides_public_published_select" ON public.daily_story_slides;

CREATE POLICY "daily_story_slides_public_published_select"
  ON public.daily_story_slides
  FOR SELECT
  TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.daily_stories s
      WHERE s.id = daily_story_slides.story_id
        AND s.is_published = true
    )
  );

-- Explicit table privileges: read-only for anon/authenticated, full for service_role
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.daily_stories FROM PUBLIC, anon, authenticated;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.daily_story_slides FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.daily_stories TO anon, authenticated;
GRANT SELECT ON public.daily_story_slides TO anon, authenticated;
GRANT ALL ON public.daily_stories TO service_role;
GRANT ALL ON public.daily_story_slides TO service_role;

COMMIT;

-- ============================================================================
-- Post-Execution Verification Queries (Run separately in SQL Editor — READ-ONLY)
-- ============================================================================
-- 1. Verify daily_stories new columns & existing legacy rows preserved:
--    SELECT content_version, is_published, count(*)
--    FROM public.daily_stories
--    GROUP BY content_version, is_published;
--
-- 2. Verify daily_story_slides table, constraints, and indexes:
--    SELECT column_name, data_type, is_nullable, column_default
--    FROM information_schema.columns
--    WHERE table_schema = 'public' AND table_name = 'daily_story_slides'
--    ORDER BY ordinal_position;
--
-- 3. Verify RLS and policies (no client write policies):
--    SELECT tablename, policyname, cmd, roles, qual
--    FROM pg_policies
--    WHERE schemaname = 'public'
--      AND tablename IN ('daily_stories', 'daily_story_slides')
--    ORDER BY tablename, policyname;
