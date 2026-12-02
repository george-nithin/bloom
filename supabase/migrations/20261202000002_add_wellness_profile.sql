-- Add progressive Self Care wellness_profile JSONB column to public.profiles
-- Safe and idempotent for existing deployments.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS wellness_profile JSONB DEFAULT '{}'::jsonb;
