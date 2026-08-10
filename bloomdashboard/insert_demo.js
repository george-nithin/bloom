const { createClient } = require('@supabase/supabase-js');
require('dotenv').config({ path: '.env.local' });
const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_SERVICE_ROLE_KEY);

async function run() {
  console.log("Seeding data...");
  const catRes = await supabase.from('insight_category').insert([
    { title: 'Menstruation & Cycles', subtitle: 'Understand your body', section_type: 'articles', order_index: 1 },
    { title: 'Pregnancy Journey', subtitle: 'Conception to birth', section_type: 'articles', order_index: 2 },
    { title: 'Community Insights', subtitle: 'Real stories', section_type: 'community', order_index: 3 },
    { title: 'Explore Photos', subtitle: '', section_type: 'photo_cards', order_index: 4 },
  ]).select();
  const cats = catRes.data;
  if (!cats) return console.error("Failed to insert cats", catRes.error);
  
  const articlesCat = cats.find(c => c.title === 'Menstruation & Cycles');
  const photosCat = cats.find(c => c.title === 'Explore Photos');

  if (articlesCat) {
    await supabase.from('insight_article').insert([
      { category_id: articlesCat.id, title: 'Phases of the Menstrual Cycle', subtitle: 'Learn the basics', icon_name: 'water_drop', color: '#FC5C82' },
      { category_id: articlesCat.id, title: 'Managing Cramps', subtitle: 'Natural ways', icon_name: 'healing', color: '#FC5C82' }
    ]);
  }

  if (photosCat) {
    await supabase.from('insight_photo_card').insert([
      { category_id: photosCat.id, title: 'Post C-Section', icon_name: 'pregnant_woman_rounded', gradient: ['#E0B49A', '#F3D3BC'], featured_image: 'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?q=80&w=1400&auto=format&fit=crop' },
      { category_id: photosCat.id, title: 'Iron Rich Foods', icon_name: 'local_florist_rounded', gradient: ['#E0C79A', '#F0DFC0'], featured_image: 'https://images.unsplash.com/photo-1519689680058-324335c77eba?q=80&w=1400&auto=format&fit=crop' }
    ]);
  }
  
  await supabase.from('community_insight').insert([
    { name: 'Sarah', role: 'Mother', question: 'How do you handle sleep training?', answers_count: '23', views_count: '1.2k', tags: ['sleep', 'baby'], gradient: ['#EAF6F1', '#DDEFE8'] }
  ]);

  await supabase.from('doctor_qna').insert([
    { doctor_name: 'Dr. Jane Smith', specialty: 'Pediatrics', question: 'When should I start solid foods?', snippet: 'Around 6 months is the ideal time.' }
  ]);

  console.log("Done.");
}
run();
