const fs = require('fs');
const file = 'src/app/page.js';
let content = fs.readFileSync(file, 'utf8');

// 1. Fix the main yogaSession
content = content.replace(
  /<td style=\{\{ textAlign: 'right' \}\}>\s*<button className=\"btn-icon\" onClick=\{([\s\S]*?)\}>Edit<\/button>\s*<button className=\"action-icon-btn delete\" onClick=\{\}><Icon\.Delete \/><\/button>\s*<\/td>/,
  '<td><div className="actions-cell">\n<button className="action-icon-btn edit" onClick={$1}><Icon.Edit /></button>\n<button className="action-icon-btn delete" onClick={() => handleDeleteYoga(session.id, session.name)}><Icon.Delete /></button>\n</div></td>'
);

// Array of replacements for the other 10 sections
const replacements = [
  {
    find: 'yogaCategories',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(cat); setYogaCategoryForm({ title: cat.title, description: cat.description, illustration: cat.illustration, benefits: cat.benefits }); setActiveModal('yogaCategory'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={() => handleDeleteYogaCategory(cat.id, cat.title)}><Icon.Delete /></button>`
  },
  {
    find: 'yogaDailyPlans',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(plan); setYogaDailyPlanForm({ target_date: plan.target_date, session_id: plan.session_id }); setActiveModal('yogaDailyPlan'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={() => handleDeleteYogaDailyPlan(plan.id, plan.target_date)}><Icon.Delete /></button>`
  },
  {
    find: 'yogaWeeklyChallenges',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(wc); setYogaWeeklyChallengeForm({ week_number: wc.week_number, day_number: wc.day_number, day_name: wc.day_name, title: wc.title, session_id: wc.session_id || '', duration_minutes: wc.duration_minutes, calories: wc.calories, xp: wc.xp }); setActiveModal('yogaWeeklyChallenge'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={() => handleDeleteYogaWeeklyChallenge(wc.id, wc.title)}><Icon.Delete /></button>`
  },
  {
    find: 'pregnancyYogaWeeks',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(pw); setPregnancyYogaWeekForm({ week_number: pw.week_number, title: pw.title, baby_development: pw.baby_development, mother_tips: pw.mother_tips, safety_notice: pw.safety_notice, illustration: pw.illustration, session_id: pw.session_id || '' }); setActiveModal('pregnancyYogaWeek'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={() => handleDeletePregnancyYogaWeek(pw.week_number)}><Icon.Delete /></button>`
  },
  {
    find: 'yogaPoses',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(p); setYogaPoseForm(p); setActiveModal('yogaPose'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={async () => { if (confirm(\`Delete "\${p.name}"?\`)) { await supabase.from('yoga_poses').delete().eq('id', p.id); setYogaPoses(prev => prev.filter(x => x.id !== p.id)); } }}><Icon.Delete /></button>`
  },
  {
    find: 'yogaRoutines',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(r); setYogaRoutineForm(r); setActiveModal('yogaRoutine'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={async () => { if (confirm(\`Delete "\${r.title}"?\`)) { await supabase.from('yoga_routines').delete().eq('id', r.id); setYogaRoutines(prev => prev.filter(x => x.id !== r.id)); } }}><Icon.Delete /></button>`
  },
  {
    find: 'yogaGoals',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(g); setYogaGoalForm(g); setActiveModal('yogaGoal'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={async () => { if (confirm(\`Delete "\${g.name}"?\`)) { await supabase.from('yoga_goals').delete().eq('id', g.id); setYogaGoals(prev => prev.filter(x => x.id !== g.id)); } }}><Icon.Delete /></button>`
  },
  {
    find: 'yogaSymptoms',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(s); setYogaSymptomForm(s); setActiveModal('yogaSymptom'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={async () => { if (confirm(\`Delete "\${s.name}"?\`)) { await supabase.from('yoga_symptoms').delete().eq('id', s.id); setYogaSymptoms(prev => prev.filter(x => x.id !== s.id)); } }}><Icon.Delete /></button>`
  },
  {
    find: 'yogaPhaseCollections',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(p); setYogaPhaseForm(p); setActiveModal('yogaPhase'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={async () => { if (confirm(\`Delete "\${p.phase_name}" collection?\`)) { await supabase.from('yoga_phase_collections').delete().eq('id', p.id); setYogaPhaseCollections(prev => prev.filter(x => x.id !== p.id)); } }}><Icon.Delete /></button>`
  },
  {
    find: 'yogaFeaturedCollections',
    edit: `<button className="action-icon-btn edit" onClick={() => { setEditItem(f); setYogaFeaturedForm(f); setActiveModal('yogaFeatured'); }}><Icon.Edit /></button>`,
    del: `<button className="action-icon-btn delete" onClick={async () => { if (confirm(\`Delete "\${f.title}"?\`)) { await supabase.from('yoga_featured_collections').delete().eq('id', f.id); setYogaFeaturedCollections(prev => prev.filter(x => x.id !== f.id)); } }}><Icon.Delete /></button>`
  }
];

// Instead of string replacing blindly, we can iterate over these 10 empty actions-cells
// Since they appear in the exact order in the file as our array, we can use a stateful replace
let replaceIndex = 0;
content = content.replace(/<td><div className="actions-cell">\n\n\n<\/div><\/td>/g, (match) => {
  if (replaceIndex < replacements.length) {
    const r = replacements[replaceIndex++];
    return `<td><div className="actions-cell">\n${r.edit}\n${r.del}\n</div></td>`;
  }
  return match;
});

fs.writeFileSync(file, content);
console.log('Fixed Yoga tables!');
