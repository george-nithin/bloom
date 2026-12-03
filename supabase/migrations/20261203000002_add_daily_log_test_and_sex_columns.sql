-- Add ovulation test, pregnancy test, libido, and sex activities columns to daily_logs
ALTER TABLE IF EXISTS public.daily_logs
  ADD COLUMN IF NOT EXISTS libido TEXT,
  ADD COLUMN IF NOT EXISTS lh_test_result TEXT,
  ADD COLUMN IF NOT EXISTS pregnancy_test_result TEXT,
  ADD COLUMN IF NOT EXISTS sex_activities TEXT[] DEFAULT '{}'::TEXT[];
