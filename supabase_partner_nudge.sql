-- Add miss_you_count to track nudges between partners
ALTER TABLE public.partner_pairings 
ADD COLUMN IF NOT EXISTS miss_you_count INTEGER DEFAULT 0;
