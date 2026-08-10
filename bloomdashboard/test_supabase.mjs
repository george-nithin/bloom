import { createClient } from '@supabase/supabase-js';
const supabase = createClient('https://mzlrqjlcoyczztpkqikb.supabase.co', 'sb_publishable_nS7kHLRfO3uhncsx1jyq4g_RGD__G4I');
async function run() {
  const { data, error } = await supabase.from('insight_category').select('*');
  console.log(data);
}
run();
