-- Ensure explicit account role tracking for strict Individual <-> Partner pairing
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS account_type TEXT DEFAULT 'individual';

ALTER TABLE public.partner_pairings
  ADD COLUMN IF NOT EXISTS creator_role TEXT DEFAULT 'individual';
