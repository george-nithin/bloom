require('dotenv').config({path: '.env.local'});
const { createClient } = require('@supabase/supabase-js');
const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);
async function run() {
  const { data, error } = await supabase.from('daily_stories').select('*');
  if (error) {
    console.error("Error:", error.message);
  } else {
    console.log("Found daily_stories, count:", data.length);
  }
}
run();
