-- ─────────────────────────────────────────────────────────────────────────────
-- Supabase Migration: Sync profiles and period_logs columns
-- Run this in Supabase SQL Editor
-- ─────────────────────────────────────────────────────────────────────────────

-- 1. Ensure profiles table has all expected columns
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS has_completed_onboarding  BOOLEAN     DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS dob                        DATE,
  ADD COLUMN IF NOT EXISTS height                     NUMERIC,
  ADD COLUMN IF NOT EXISTS weight                     NUMERIC,
  ADD COLUMN IF NOT EXISTS cy_len                     INTEGER     DEFAULT 28,
  ADD COLUMN IF NOT EXISTS p_len                      INTEGER     DEFAULT 5,
  ADD COLUMN IF NOT EXISTS cycle_phase                TEXT,
  ADD COLUMN IF NOT EXISTS journal_count              INTEGER     DEFAULT 0,
  ADD COLUMN IF NOT EXISTS reminders_completed        TEXT,
  ADD COLUMN IF NOT EXISTS joined_date                DATE        DEFAULT CURRENT_DATE,
  ADD COLUMN IF NOT EXISTS is_pregnant                BOOLEAN     DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS pregnancy_start_date       TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS is_postpartum              BOOLEAN     DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS postpartum_start_date      TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS trying_to_conceive         BOOLEAN     DEFAULT TRUE,
  ADD COLUMN IF NOT EXISTS stress_level               INTEGER     DEFAULT 2,
  ADD COLUMN IF NOT EXISTS xp                         INTEGER     DEFAULT 0,
  ADD COLUMN IF NOT EXISTS level                      INTEGER     DEFAULT 1,
  ADD COLUMN IF NOT EXISTS total_xp                   INTEGER     DEFAULT 0,
  ADD COLUMN IF NOT EXISTS gems                       INTEGER     DEFAULT 0,
  ADD COLUMN IF NOT EXISTS journal_theme_id           TEXT        DEFAULT 'coquette',
  ADD COLUMN IF NOT EXISTS journal_bg_image           TEXT,
  ADD COLUMN IF NOT EXISTS notifications_enabled      BOOLEAN     DEFAULT TRUE,
  ADD COLUMN IF NOT EXISTS unlocked_achievements      JSONB       DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS achievement_progress       JSONB       DEFAULT '{}'::jsonb,
  ADD COLUMN IF NOT EXISTS updated_at                 TIMESTAMPTZ DEFAULT NOW();

-- 2. Ensure period_logs table exists and has expected columns
CREATE TABLE IF NOT EXISTS public.period_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    period_length INTEGER,
    cycle_length INTEGER,
    is_irregular BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.period_logs
  ADD COLUMN IF NOT EXISTS cycle_length INTEGER,
  ADD COLUMN IF NOT EXISTS period_length INTEGER;

-- 3. Backfill has_completed_onboarding for existing users who logged period data
UPDATE public.profiles p
SET has_completed_onboarding = TRUE
WHERE has_completed_onboarding = FALSE
  AND EXISTS (
    SELECT 1 FROM public.period_logs pl WHERE pl.user_id::text = p.id::text
  );
