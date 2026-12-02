-- Add user-selected Bloom avatar character ID to public.profiles
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS avatar_id TEXT;
