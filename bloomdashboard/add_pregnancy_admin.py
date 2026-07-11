import re
import os

file_path = "src/app/page.js"

with open(file_path, "r") as f:
    content = f.read()

# 1. Add SVG Icon
icon_code = """  Pregnancy: () => (
    <svg className="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 2a10 10 0 1 0 10 10A10 10 0 0 0 12 2Z" />
      <path d="M12 8v4l3 3" />
    </svg>
  ),
  External: () => ("""
content = content.replace('  External: () => (', icon_code)

# 2. Add State
state_code = """  const [reminders, setReminders] = useState([]);
  const [pregnancySessions, setPregnancySessions] = useState([]);
  const [pregnancyChapters, setPregnancyChapters] = useState([]);"""
content = content.replace('  const [reminders, setReminders] = useState([]);', state_code)

# 3. Fetch data
fetch_code = """      const { data: remData, error: remErr } = await supabase
        .from('reminders')
        .select('*');
      if (remErr) throw remErr;
      setReminders(remData || []);

      const { data: sessData, error: sessErr } = await supabase
        .from('pregnancy_sessions')
        .select('*');
      if (!sessErr) setPregnancySessions(sessData || []);

      const { data: chapData, error: chapErr } = await supabase
        .from('pregnancy_chapters')
        .select('*');
      if (!chapErr) setPregnancyChapters(chapData || []);"""
content = content.replace("""      const { data: remData, error: remErr } = await supabase
        .from('reminders')
        .select('*');
      if (remErr) throw remErr;
      setReminders(remData || []);""", fetch_code)

# 4. Add Tab Button
nav_button = """          <button onClick={() => setActiveTab('reminders')} className={`nav-item ${activeTab === 'reminders' ? 'active' : ''}`}>
            <Icon.Reminder /> Defaults
          </button>
          <button onClick={() => setActiveTab('pregnancy')} className={`nav-item ${activeTab === 'pregnancy' ? 'active' : ''}`}>
            <Icon.Pregnancy /> Pregnancy
          </button>"""
content = content.replace("""          <button onClick={() => setActiveTab('reminders')} className={`nav-item ${activeTab === 'reminders' ? 'active' : ''}`}>
            <Icon.Reminder /> Defaults
          </button>""", nav_button)

# 5. Add Tab Content
render_tab = """        {activeTab === 'reminders' && (
          <div className="tab-pane active fade-in">"""
render_pregnancy = """        {activeTab === 'pregnancy' && (
          <div className="tab-pane active fade-in">
            <div className="tab-header">
              <div>
                <h2>Pregnancy Knowledge Hub</h2>
                <p>Manage categories (sessions) and their chapters.</p>
              </div>
              <button className="primary-btn" onClick={() => { setEditItem(null); setActiveModal('pregnancySession'); }}>
                <Icon.Plus /> Add Session
              </button>
            </div>
            <div className="table-container">
              <table className="admin-table">
                <thead>
                  <tr>
                    <th>ID</th>
                    <th>Title</th>
                    <th>Category</th>
                    <th>Chapters Count</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {pregnancySessions.length === 0 && (
                    <tr><td colSpan="5" style={{textAlign:'center'}}>No sessions found.</td></tr>
                  )}
                  {pregnancySessions.map(sess => {
                    const count = pregnancyChapters.filter(c => c.session_id === sess.id).length;
                    return (
                      <tr key={sess.id}>
                        <td>{sess.id.substring(0, 8)}...</td>
                        <td className="font-medium">{sess.title}</td>
                        <td><span className="badge">{sess.category || 'General'}</span></td>
                        <td>{count} chapters</td>
                        <td>
                          <div className="action-buttons">
                            <button className="icon-btn edit" title="Edit Session" onClick={() => { setEditItem(sess); setActiveModal('pregnancySession'); }}>
                              <Icon.Edit />
                            </button>
                            <button className="icon-btn delete" title="Delete Session" onClick={async () => {
                              if(confirm('Delete session?')) {
                                await supabase.from('pregnancy_sessions').delete().eq('id', sess.id);
                                fetchSupabaseData();
                              }
                            }}>
                              <Icon.Delete />
                            </button>
                          </div>
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          </div>
        )}
        {activeTab === 'reminders' && ("""
content = content.replace(render_tab, render_pregnancy)

# 6. Add Modal
modal_code = """      {/* Pregnancy Session Modal */}
      {activeModal === 'pregnancySession' && (
        <div className="modal-overlay">
          <div className="modal-content fade-in">
            <div className="modal-header">
              <h2>{editItem ? 'Edit Session' : 'New Pregnancy Session'}</h2>
              <button className="icon-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <div className="modal-body form-grid">
              <div className="form-group">
                <label>Title</label>
                <input type="text" id="p_title" defaultValue={editItem?.title || ''} placeholder="e.g. First Trimester" />
              </div>
              <div className="form-group">
                <label>Category</label>
                <input type="text" id="p_category" defaultValue={editItem?.category || ''} placeholder="e.g. Guide" />
              </div>
              <div className="form-group" style={{gridColumn: '1 / -1'}}>
                <label>Description</label>
                <textarea id="p_desc" rows="3" defaultValue={editItem?.description || ''}></textarea>
              </div>
            </div>
            <div className="modal-footer">
              <button className="secondary-btn" onClick={() => setActiveModal(null)}>Cancel</button>
              <button className="primary-btn" onClick={async () => {
                const title = document.getElementById('p_title').value;
                const category = document.getElementById('p_category').value;
                const description = document.getElementById('p_desc').value;
                const payload = { title, category, description };
                
                if (editItem) {
                  await supabase.from('pregnancy_sessions').update(payload).eq('id', editItem.id);
                  addLog(`[DB] Updated pregnancy session: ${title}`);
                } else {
                  await supabase.from('pregnancy_sessions').insert(payload);
                  addLog(`[DB] Added pregnancy session: ${title}`);
                }
                setActiveModal(null);
                fetchSupabaseData();
              }}>
                {editItem ? 'Update Session' : 'Save Session'}
              </button>
            </div>
          </div>
        </div>
      )}"""
content = content.replace('{activeModal === \'reminder\' && (', modal_code + '\n      {activeModal === \'reminder\' && (')

with open(file_path, "w") as f:
    f.write(content)

print("Modification complete.")
