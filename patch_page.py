import re

with open('bloomdashboard/src/app/page.js', 'r') as f:
    content = f.read()

# 1. State Variables
state_vars = """  const [educationalGuides, setEducationalGuides] = useState([]);
  const [yogaSessions, setYogaSessions] = useState([]);
  const [yogaForm, setYogaForm] = useState({ name: '', description: '', media_url: '', audio_url: '', timer: 15, phases: [], category: '' });
  const [yogaSaving, setYogaSaving] = useState(false);"""
content = content.replace("  const [educationalGuides, setEducationalGuides] = useState([]);", state_vars)

# 2. Fetch data
fetch_call = """      const { data: guideData, error: guideErr } = await supabase
        .from('educational_guides')
        .select('*');
      if (!guideErr) setEducationalGuides(guideData || []);

      const { data: yogaData, error: yogaErr } = await supabase
        .from('yoga_sessions')
        .select('*');
      if (!yogaErr) setYogaSessions(yogaData || []);"""
content = content.replace("      const { data: guideData, error: guideErr } = await supabase\n        .from('educational_guides')\n        .select('*');\n      if (!guideErr) setEducationalGuides(guideData || []);", fetch_call)

# 3. Nav Tab
nav_tab = """          <li className={`nav-item ${activeTab === 'articles' ? 'active' : ''}`} onClick={() => setActiveTab('articles')}>
            <Icon.Overview /> Articles
          </li>
          <li className={`nav-item ${activeTab === 'yoga' ? 'active' : ''}`} onClick={() => setActiveTab('yoga')}>
            <Icon.Overview /> Yoga
          </li>"""
content = content.replace("          <li className={`nav-item ${activeTab === 'articles' ? 'active' : ''}`} onClick={() => setActiveTab('articles')}>\n            <Icon.Overview /> Articles\n          </li>", nav_tab)

# 4. Tab Content
tab_content = """        {/* YOGA SESSIONS TAB */}
        {activeTab === 'yoga' && (
          <div className="tab-pane">
            <div className="header-row">
              <h2 className="section-title">Yoga Sessions ({yogaSessions.length})</h2>
              <button className="btn-primary" onClick={() => {
                setEditItem(null);
                setYogaForm({
                  name: '', description: '', media_url: '', audio_url: '', timer: 15,
                  phases: [], category: ''
                });
                setActiveModal('yoga');
              }}>
                <Icon.Add /> Add Session
              </button>
            </div>
            <div className="table-responsive">
              <table className="admin-table">
                <thead>
                  <tr>
                    <th>Name</th>
                    <th>Category</th>
                    <th>Timer</th>
                    <th>Phases</th>
                    <th style={{ textAlign: 'right' }}>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {yogaSessions.map(session => (
                    <tr key={session.id}>
                      <td><strong>{session.name}</strong></td>
                      <td>{session.category || '-'}</td>
                      <td>{session.timer} min</td>
                      <td>{session.phases?.join(', ') || '-'}</td>
                      <td style={{ textAlign: 'right' }}>
                        <button className="btn-icon" onClick={() => {
                          setEditItem(session);
                          setYogaForm({
                            name: session.name || '',
                            description: session.description || '',
                            media_url: session.media_url || '',
                            audio_url: session.audio_url || '',
                            timer: session.timer || 15,
                            phases: session.phases || [],
                            category: session.category || ''
                          });
                          setActiveModal('yoga');
                        }}>Edit</button>
                        <button className="btn-icon text-danger" onClick={async () => {
                          if (confirm(`Delete ${session.name}?`)) {
                            await supabase.from('yoga_sessions').delete().eq('id', session.id);
                            fetchSupabaseData();
                          }
                        }}>Delete</button>
                      </td>
                    </tr>
                  ))}
                  {yogaSessions.length === 0 && (
                    <tr><td colSpan="5" style={{ textAlign: 'center', padding: '32px' }}>No yoga sessions found.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}
"""
content = content.replace("        {activeTab === 'articles' && (", tab_content + "\n        {activeTab === 'articles' && (")

# 5. Modal
modal_content = """      {/* YOGA MODAL */}
      {activeModal === 'yoga' && (
        <div className="modal-overlay">
          <div className="modal-content" style={{ maxWidth: '600px' }}>
            <button className="modal-close-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            <h3 className="modal-title">{editItem ? 'Edit Yoga Session' : 'Add Yoga Session'}</h3>
            <form onSubmit={async (e) => {
              e.preventDefault();
              setYogaSaving(true);
              try {
                const payload = { ...yogaForm };
                if (editItem) {
                  await supabase.from('yoga_sessions').update(payload).eq('id', editItem.id);
                } else {
                  await supabase.from('yoga_sessions').insert(payload);
                }
                fetchSupabaseData();
                setActiveModal(null);
              } catch (err) {
                alert(`Error: ${err.message}`);
              } finally {
                setYogaSaving(false);
              }
            }}>
              <div className="form-group">
                <label className="form-label">Name</label>
                <input className="form-input" required value={yogaForm.name} onChange={e => setYogaForm({...yogaForm, name: e.target.value})} />
              </div>
              <div className="form-group">
                <label className="form-label">Description</label>
                <textarea className="form-input" rows="3" value={yogaForm.description} onChange={e => setYogaForm({...yogaForm, description: e.target.value})} />
              </div>
              <div className="form-row">
                <div className="form-group">
                  <label className="form-label">Category</label>
                  <input className="form-input" placeholder="e.g., Morning Flow, Sleep" value={yogaForm.category} onChange={e => setYogaForm({...yogaForm, category: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="form-label">Timer (minutes)</label>
                  <input className="form-input" type="number" required value={yogaForm.timer} onChange={e => setYogaForm({...yogaForm, timer: parseInt(e.target.value) || 0})} />
                </div>
              </div>
              <div className="form-group">
                <label className="form-label">Media URL (Image/Video)</label>
                <input className="form-input" type="url" value={yogaForm.media_url} onChange={e => setYogaForm({...yogaForm, media_url: e.target.value})} />
              </div>
              <div className="form-group">
                <label className="form-label">Audio URL (Optional)</label>
                <input className="form-input" type="url" value={yogaForm.audio_url} onChange={e => setYogaForm({...yogaForm, audio_url: e.target.value})} />
              </div>
              <div className="form-group">
                <label className="form-label">Phases (Comma separated)</label>
                <input className="form-input" placeholder="Menstruation, Ovulation, General" value={yogaForm.phases.join(', ')} onChange={e => setYogaForm({...yogaForm, phases: e.target.value.split(',').map(s => s.trim()).filter(Boolean)})} />
              </div>
              
              <div className="modal-actions">
                <button type="button" className="btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn-primary" disabled={yogaSaving}>
                  {yogaSaving ? 'Saving...' : 'Save Session'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
"""
content = content.replace("      {/* ARTICLE MODAL */}", modal_content + "\n      {/* ARTICLE MODAL */}")

with open('bloomdashboard/src/app/page.js', 'w') as f:
    f.write(content)

