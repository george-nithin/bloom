-- Add JSONB columns for rich menstrual cycle, pregnancy, and wellness tag data
-- These store the full recommendation objects (status + modification) from exercises.json

ALTER TABLE public.exercises
  ADD COLUMN IF NOT EXISTS menstrual_cycle jsonb DEFAULT '{}'::jsonb,
  ADD COLUMN IF NOT EXISTS pregnancy_data jsonb DEFAULT '{}'::jsonb,
  ADD COLUMN IF NOT EXISTS women_wellness_tags text[] DEFAULT '{}';

-- Rename the boolean 'pregnancy' column to avoid conflict with the new jsonb column
-- The boolean columns are still kept for backward compatibility / quick filtering
-- but the new JSONB columns store the detailed per-phase/trimester recommendations.

COMMENT ON COLUMN public.exercises.menstrual_cycle IS 'JSONB with keys: menstruation, follicular, ovulation, luteal — each has status and modification';
COMMENT ON COLUMN public.exercises.pregnancy_data IS 'JSONB with keys: trimester_1, trimester_2, trimester_3 — each has status and modification';
COMMENT ON COLUMN public.exercises.women_wellness_tags IS 'Array of tags like cramp_relief, pregnancy_safe, back_pain_relief, etc.';
