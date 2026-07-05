import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || 'https://mzlrqjlcoyczztpkqikb.supabase.co';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || 'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I';

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
