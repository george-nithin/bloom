-- ─────────────────────────────────────────────────────────────────────────────
-- Migration: add has_completed_onboarding to profiles
-- 
-- The `has_completed_onboarding` column was referenced in the app code but was
-- never added to the live Supabase table. This caused syncProfileToSupabase()
-- to fail on every call (Supabase rejected the upsert), so onboarding status
-- was never persisted. After reinstall, the app always showed onboarding.
--
-- Run this in: Supabase Dashboard → SQL Editor
-- ─────────────────────────────────────────────────────────────────────────────

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS has_completed_onboarding BOOLEAN DEFAULT FALSE;

-- Backfill: mark existing users who have period_logs as having completed onboarding.
-- This prevents existing users from seeing onboarding again after the next app update.
UPDATE public.profiles p
SET has_completed_onboarding = TRUE
WHERE EXISTS (
  SELECT 1 FROM public.period_logs pl WHERE pl.user_id = p.id
);
