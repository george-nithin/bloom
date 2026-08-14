'use client';
import React, { useState, useEffect, useRef, useCallback, useMemo } from 'react';
import { Plus, Edit2, Trash2, X, UploadCloud, Link2, Eye } from 'lucide-react';

const PHASES = [
  { key: 'menstrual', label: 'Menstrual', emoji: '🩸', color: '#FC5C82' },
  { key: 'pregnancy', label: 'Pregnancy', emoji: '🤰', color: '#FFA751' },
  { key: 'postpartum', label: 'Postpartum', emoji: '👶', color: '#7ED3A0' },
];

function PhaseBadge({ phase }) {
  const p = PHASES.find(x => x.key === phase);
  if (!p) return null;
  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 3,
      padding: '2px 8px', borderRadius: 99, fontSize: 11, fontWeight: 600,
      background: p.color + '22', color: p.color, marginRight: 4,
    }}>
      {p.emoji} {p.label}
    </span>
  );
}

function PhaseSelector({ value = [], onChange }) {
  const toggle = (key) => {
    const next = value.includes(key) ? value.filter(k => k !== key) : [...value, key];
    onChange(next);
  };
  return (
    <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
      {PHASES.map(p => (
        <label key={p.key} style={{
          display: 'flex', alignItems: 'center', gap: 6, cursor: 'pointer',
          padding: '6px 12px', borderRadius: 99, fontSize: 13, fontWeight: 500,
          border: `2px solid ${value.includes(p.key) ? p.color : '#e0e0e0'}`,
          background: value.includes(p.key) ? p.color + '18' : 'transparent',
          color: value.includes(p.key) ? p.color : 'var(--text-secondary)',
          transition: 'all 0.15s',
        }}>
          <input
            type="checkbox"
            checked={value.includes(p.key)}
            onChange={() => toggle(p.key)}
            style={{ display: 'none' }}
          />
          {p.emoji} {p.label}
        </label>
      ))}
    </div>
  );
}

const PRESET_COLORS = [
  '#FF7B8B','#FFA66E','#FFD56F','#7ED3A0','#6EC6FF',
  '#B39DDB','#F48FB1','#80DEEA','#FFCC80','#A5D6A7',
  '#EF9A9A','#CE93D8','#90CAF9','#F8BBD0','#DCEDC8',
];

/* ─── AI Generate Panel ──────────────────────────────────────────── */
function AIGeneratePanel({ type, onGenerate, onOpenBulk }) {
  const [topic, setTopic] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [provider, setProvider] = useState('');
  const [panelOpen, setPanelOpen] = useState(false);

  const generate = async () => {
    if (!topic.trim()) return;
    setLoading(true); setError(''); setProvider('');
    try {
      const res = await fetch('/api/generate-content', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ topic: topic.trim(), type }),
      });
      const json = await res.json();
      if (!res.ok || !json.success) throw new Error(json.error || 'Generation failed');
      setProvider(json.provider);
      onGenerate(json.data);
      setPanelOpen(false);
      setTopic('');
    } catch (e) {
      setError(e.message);
    } finally {
      setLoading(false);
    }
  };

  if (!panelOpen) {
    return (
      <div style={{ display: 'flex', gap: 8, width: '100%' }}>
        <button
          type="button"
          onClick={() => setPanelOpen(true)}
          style={{
            display: 'flex', alignItems: 'center', gap: 8, flex: 1,
            padding: '11px 16px', borderRadius: 12, cursor: 'pointer',
            background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
            border: 'none', color: '#fff', fontWeight: 700, fontSize: 13,
            justifyContent: 'center',
            boxShadow: '0 4px 15px rgba(102,126,234,0.35)',
            transition: 'opacity 0.15s',
          }}
        >
          ✨ Generate Content with AI
        </button>
        <button
          type="button"
          onClick={onOpenBulk}
          style={{
            display: 'flex', alignItems: 'center', gap: 8, flex: 1,
            padding: '11px 16px', borderRadius: 12, cursor: 'pointer',
            background: 'linear-gradient(135deg, #38bdf8 0%, #0284c7 100%)',
            border: 'none', color: '#fff', fontWeight: 700, fontSize: 13,
            justifyContent: 'center',
            boxShadow: '0 4px 15px rgba(56,189,248,0.35)',
            transition: 'opacity 0.15s',
          }}
        >
          🚀 Bulk Generate Topics
        </button>
      </div>
    );
  }

  return (
    <div style={{
      background: 'linear-gradient(135deg, #f5f3ff 0%, #ede9fe 100%)',
      border: '1.5px solid #c4b5fd', borderRadius: 16, padding: 20,
    }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 12 }}>
        <div style={{ fontWeight: 700, fontSize: 14, color: '#5b21b6' }}>✨ AI Content Generator</div>
        <button type="button" onClick={() => setPanelOpen(false)} style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#7c3aed', padding: 4 }}>
          <X size={16}/>
        </button>
      </div>
      <p style={{ fontSize: 12, color: '#6d28d9', marginBottom: 12, lineHeight: 1.5 }}>
        Describe the topic and AI will generate a complete {type === 'photo_card' ? 'photo card' : 'article'} with all blocks filled in. You can edit anything afterwards.
      </p>
      <div style={{ display: 'flex', gap: 8 }}>
        <input
          type="text"
          className="form-input"
          value={topic}
          onChange={e => setTopic(e.target.value)}
          onKeyDown={e => e.key === 'Enter' && (e.preventDefault(), generate())}
          placeholder={type === 'photo_card' ? 'e.g. Managing period cramps naturally' : 'e.g. Why Are My Periods Irregular?'}
          style={{ flex: 1, borderColor: '#a78bfa' }}
          disabled={loading}
          autoFocus
        />
        <button
          type="button"
          onClick={generate}
          disabled={loading || !topic.trim()}
          style={{
            padding: '0 18px', borderRadius: 10, border: 'none', cursor: loading ? 'not-allowed' : 'pointer',
            background: (loading || !topic.trim()) ? '#a78bfa' : 'linear-gradient(135deg, #7c3aed, #5b21b6)',
            color: '#fff', fontWeight: 700, fontSize: 13, whiteSpace: 'nowrap',
            display: 'flex', alignItems: 'center', gap: 6,
          }}
        >
          {loading ? '⏳ Writing…' : '→ Generate'}
        </button>
      </div>
      {error && (
        <div style={{ marginTop: 10, padding: '8px 12px', background: '#fee2e2', borderRadius: 8, color: '#b91c1c', fontSize: 12 }}>
          ⚠️ {error}
        </div>
      )}
      {loading && (
        <div style={{ marginTop: 10, fontSize: 12, color: '#7c3aed', display: 'flex', alignItems: 'center', gap: 6 }}>
          <span style={{ display: 'inline-block', animation: 'spin 1s linear infinite' }}>⏳</span>
          AI is researching and writing your content… this takes 10-30 seconds.
        </div>
      )}
      {provider && !loading && (
        <div style={{ marginTop: 8, fontSize: 11, color: '#059669', fontWeight: 600 }}>✓ Generated via {provider} — form filled above!</div>
      )}
    </div>
  );
}

/* ─── Bulk AI Generation Modal ────────────────────────────── */
function BulkAIGenerateModal({ supabase, currentTab, onClose, onComplete }) {
  const [topicsText, setTopicsText] = useState('');
  const [categoryId, setCategoryId] = useState('');
  const [categories, setCategories] = useState([]);
  const [status, setStatus] = useState('idle'); // idle, generating, done
  const [progress, setProgress] = useState({ current: 0, total: 0, log: [] });
  const [targetType, setTargetType] = useState(currentTab === 'insight_photo_card' ? 'insight_photo_card' : 'insight_article');
  const [successTopics, setSuccessTopics] = useState([]);
  const [failedTopics, setFailedTopics] = useState([]);

  useEffect(() => {
    supabase.from('insight_category').select('id, title').order('title').then(({data}) => {
      if (data) setCategories(data);
    });
  }, [supabase]);

  const addLog = (msg, isError = false) => {
    setProgress(p => ({ ...p, log: [...p.log, { time: new Date().toLocaleTimeString(), msg, isError }] }));
  };

  const startBulkGeneration = async () => {
    const topics = topicsText.split('\n').map(t => t.trim()).filter(Boolean);
    if (!topics.length) return alert('Please enter at least one topic.');
    if (!categoryId) return alert('Please select a category.');

    setStatus('generating');
    setProgress({ current: 0, total: topics.length, log: [] });
    setSuccessTopics([]);
    setFailedTopics([]);
    addLog(`Started bulk generation of ${topics.length} items for ${targetType}...`);

    for (let i = 0; i < topics.length; i++) {
      const topic = topics[i];
      setProgress(p => ({ ...p, current: i + 1 }));
      addLog(`[${i+1}/${topics.length}] Generating: "${topic}"...`);

      let success = false;
      let attempt = 0;
      let lastErr = null;

      while (!success && attempt < 3) {
        attempt++;
        try {
          if (attempt > 1) {
            addLog(` [Retry ${attempt}/3] Retrying "${topic}" after a 10s cooldown...`);
            await new Promise(resolve => setTimeout(resolve, 10000));
          }

          const typeParam = targetType === 'insight_photo_card' ? 'photo_card' : 'article';
          const res = await fetch('/api/generate-content', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ topic, type: typeParam })
          });

          if (!res.ok) {
            const err = await res.json().catch(()=>({}));
            throw new Error(err.error || res.statusText || 'Failed to fetch');
          }

          const { data: aiData, provider } = await res.json();
          addLog(` ✓ Generated via ${provider}`);

          // Prepare payload
          const payload = { ...aiData, category_id: categoryId };
          if (targetType === 'insight_article') {
            payload.color = '#FF7B8B';
            if (!payload.content_blocks) payload.content_blocks = [];
          } else if (targetType === 'insight_photo_card') {
            payload.gradient = ['#FF7B8B', '#FFA66E'];
            if (!payload.content_blocks) payload.content_blocks = [];
          }

          const { error } = await supabase.from(targetType).insert([payload]);
          if (error) throw error;
          
          addLog(` ✓ Saved to database!`);
          setSuccessTopics(prev => [...prev, topic]);
          success = true;
        } catch (err) {
          lastErr = err;
          // If it fails on the last attempt, it will be logged below
        }
      }

      if (!success) {
        addLog(` ✗ Error on "${topic}": ${lastErr.message}`, true);
        setFailedTopics(prev => [...prev, topic]);
      }

      // Add a 3.5 second delay between requests to avoid free API rate limits and queue dropouts
      if (i < topics.length - 1) {
        await new Promise(resolve => setTimeout(resolve, 3500));
      }
    }

    setStatus('done');
    addLog(`🎉 Bulk generation complete!`);
    onComplete();
  };

  return (
    <div className="drawer-overlay" style={{ zIndex: 9999 }}>
      <div className="drawer-content" style={{ width: 600, maxWidth: '95vw', margin: '0 auto', alignSelf: 'center', height: '90vh', borderRadius: 16 }}>
        <div className="drawer-header">
          <h3 className="drawer-title">✨ Bulk AI Generation</h3>
          {status !== 'generating' && <button className="icon-btn" onClick={onClose}><X size={18}/></button>}
        </div>
        <div className="drawer-body" style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          
          <div className="form-group">
            <label className="form-label">Target Content Type</label>
            <select className="form-input" value={targetType} onChange={e=>setTargetType(e.target.value)} disabled={status !== 'idle'}>
              <option value="insight_article">Articles</option>
              <option value="insight_photo_card">Photo Cards</option>
            </select>
          </div>

          <div className="form-group">
            <label className="form-label">Assign to Category</label>
            <select className="form-input" value={categoryId} onChange={e=>setCategoryId(e.target.value)} disabled={status !== 'idle'}>
              <option value="">-- Select Category --</option>
              {categories.map(c => <option key={c.id} value={c.id}>{c.title}</option>)}
            </select>
          </div>

          <div className="form-group" style={{ flex: 1, display: 'flex', flexDirection: 'column' }}>
            <label className="form-label">Topics (One per line)</label>
            <textarea 
              className="form-input" 
              style={{ flex: 1, minHeight: 150, resize: 'none' }}
              placeholder="Why Are My Periods Irregular?&#10;What is PCOS?&#10;Foods that help with cramps"
              value={topicsText}
              onChange={e=>setTopicsText(e.target.value)}
              disabled={status !== 'idle'}
            />
          </div>

          {status !== 'idle' && (
            <div style={{ background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: 8, padding: 12, flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ fontWeight: 600, fontSize: 13, marginBottom: 8, color: '#0f172a' }}>
                Progress: {progress.current} / {progress.total}
              </div>
              {progress.log.map((l, i) => (
                <div key={i} style={{ fontSize: 12, color: l.isError ? '#ef4444' : '#475569', fontFamily: 'monospace' }}>
                  <span style={{ opacity: 0.5 }}>[{l.time}]</span> {l.msg}
                </div>
              ))}
              {status === 'generating' && (
                <div style={{ fontSize: 12, color: '#8b5cf6', display: 'flex', alignItems: 'center', gap: 6, marginTop: 4 }}>
                  <span style={{ animation: 'spin 1s linear infinite' }}>⏳</span> Generating next...
                </div>
              )}
              {status === 'done' && (
                <div style={{ marginTop: 12, paddingTop: 12, borderTop: '1px solid #e2e8f0' }}>
                  <h4 style={{ margin: '0 0 8px 0', fontSize: 14 }}>Generation Summary</h4>
                  {successTopics.length > 0 && (
                    <div style={{ marginBottom: 8 }}>
                      <strong style={{ color: '#10b981', fontSize: 13 }}>✅ Successfully Generated ({successTopics.length}):</strong>
                      <ul style={{ margin: '4px 0', paddingLeft: 20, fontSize: 12, color: '#475569' }}>
                        {successTopics.map((t, i) => <li key={i}>{t}</li>)}
                      </ul>
                    </div>
                  )}
                  {failedTopics.length > 0 && (
                    <div>
                      <strong style={{ color: '#ef4444', fontSize: 13 }}>❌ Failed to Generate ({failedTopics.length}):</strong>
                      <ul style={{ margin: '4px 0', paddingLeft: 20, fontSize: 12, color: '#475569' }}>
                        {failedTopics.map((t, i) => <li key={i}>{t}</li>)}
                      </ul>
                    </div>
                  )}
                </div>
              )}
            </div>
          )}

        </div>
        <div className="drawer-footer">
          {status === 'idle' && (
            <button className="btn btn-primary" onClick={startBulkGeneration} disabled={!topicsText.trim() || !categoryId}>
              🚀 Start Bulk Generation
            </button>
          )}
          {status === 'done' && (
            <button className="btn btn-secondary" onClick={onClose}>
              Close
            </button>
          )}
        </div>
      </div>
    </div>
  );
}

/* ─── Preview Modal ───────────────────────────────────────── */
function PreviewModal({ item, onClose }) {
  if (!item) return null;
  return (
    <div className="drawer-overlay" style={{ zIndex: 9999 }}>
      <div className="drawer-content" style={{ width: 500, maxWidth: '95vw', margin: '0 auto', alignSelf: 'center', height: '80vh', borderRadius: 16 }}>
        <div className="drawer-header">
          <h3 className="drawer-title" style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            {item.icon_name && <span>{item.icon_name}</span>}
            Preview
          </h3>
          <button className="icon-btn" onClick={onClose}><X size={18}/></button>
        </div>
        <div className="drawer-body" style={{ background: '#f8fafc', padding: 24, overflowY: 'auto' }}>
          {item.featured_image && (
            <img src={item.featured_image} alt="Featured" style={{ width: '100%', height: 200, objectFit: 'cover', borderRadius: 12, marginBottom: 16 }} />
          )}
          <h1 style={{ fontSize: 24, fontWeight: 800, color: '#0f172a', marginBottom: 8, lineHeight: 1.3 }}>
            {item.title}
          </h1>
          {item.subtitle && (
            <p style={{ fontSize: 15, color: '#475569', marginBottom: 24, lineHeight: 1.5 }}>
              {item.subtitle}
            </p>
          )}

          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            {(item.content_blocks || []).map((b, i) => (
              <div key={i} style={{ background: '#fff', padding: 16, borderRadius: 12, boxShadow: '0 1px 3px rgba(0,0,0,0.05)' }}>
                {b.image && <img src={b.image} alt={b.heading} style={{ width: '100%', height: 140, objectFit: 'cover', borderRadius: 8, marginBottom: 12 }} />}
                {b.heading && <h3 style={{ fontSize: 16, fontWeight: 700, color: '#1e293b', marginBottom: 6 }}>{b.heading}</h3>}
                {b.description && <p style={{ fontSize: 14, color: '#475569', lineHeight: 1.6, whiteSpace: 'pre-wrap' }}>{b.description}</p>}
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

/* ─── Tag Chip Input ─────────────────────────────────────── */
function TagInput({ value = [], onChange }) {
  const [input, setInput] = useState('');
  const addTag = (tag) => {
    const c = tag.trim().toLowerCase();
    if (c && !value.includes(c)) onChange([...value, c]);
    setInput('');
  };
  const handleKey = (e) => {
    if (e.key === 'Enter' || e.key === ',') { e.preventDefault(); addTag(input); }
    else if (e.key === 'Backspace' && !input && value.length > 0) onChange(value.slice(0,-1));
  };
  return (
    <div className="tag-input-wrapper">
      {value.map(tag => (
        <span key={tag} className="tag-chip">
          {tag}
          <button type="button" className="tag-remove" onClick={() => onChange(value.filter(t=>t!==tag))}><X size={10}/></button>
        </span>
      ))}
      <input
        className="tag-input-field"
        value={input}
        onChange={e => setInput(e.target.value)}
        onKeyDown={handleKey}
        onBlur={() => { if (input.trim()) addTag(input); }}
        placeholder={value.length === 0 ? 'Type tag, press comma or Enter…' : ''}
      />
    </div>
  );
}

/* ─── Gradient Picker ────────────────────────────────────── */
function GradientPicker({ value = ['#FF7B8B','#FFA66E'], onChange }) {
  const colors = Array.isArray(value) && value.length >= 2 ? value : ['#FF7B8B','#FFA66E'];
  return (
    <div className="gradient-picker-wrapper">
      <div className="gradient-preview-strip" style={{ background: `linear-gradient(135deg, ${colors[0]}, ${colors[1]})` }}/>
      <div className="gradient-color-pickers">
        {[0,1].map(idx => (
          <div key={idx} className="gradient-color-slot">
            <label>{idx === 0 ? 'Start' : 'End'} Color</label>
            <div className="color-picker-row">
              <input type="color" value={colors[idx]} onChange={e => { const n=[...colors]; n[idx]=e.target.value; onChange(n); }}/>
              <span className="color-hex">{colors[idx]}</span>
            </div>
            <div className="color-presets">
              {PRESET_COLORS.map(c => (
                <button key={c} type="button" className="color-preset-dot"
                  style={{ background: c, outline: colors[idx]===c ? '2px solid #333' : 'none' }}
                  onClick={() => { const n=[...colors]; n[idx]=c; onChange(n); }} title={c}/>
              ))}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

/* ─── Single Color Picker ────────────────────────────────── */
function ColorPicker({ value = '#FF7B8B', onChange }) {
  return (
    <div className="single-color-picker">
      <div className="color-picker-row">
        <input type="color" value={value||'#FF7B8B'} onChange={e=>onChange(e.target.value)}/>
        <span className="color-hex">{value||'#FF7B8B'}</span>
        <div className="color-swatch" style={{ background: value||'#FF7B8B' }}/>
      </div>
      <div className="color-presets" style={{ marginTop:8 }}>
        {PRESET_COLORS.map(c => (
          <button key={c} type="button" className="color-preset-dot"
            style={{ background: c, outline: value===c ? '2px solid #333' : 'none' }}
            onClick={() => onChange(c)} title={c}/>
        ))}
      </div>
    </div>
  );
}

/* ─── Image Input ─────────────────────────────────────────── */
function ImageInput({ value, onChange, supabase, bucket='article-images' }) {
  const [mode, setMode] = useState('url');
  const [uploading, setUploading] = useState(false);
  const fileRef = useRef();
  const handleUpload = async (e) => {
    const file = e.target.files[0];
    if (!file) return;
    setUploading(true);
    try {
      const ext = file.name.split('.').pop();
      const path = `${Date.now()}_${Math.random().toString(36).slice(2)}.${ext}`;
      const { error } = await supabase.storage.from(bucket).upload(path, file, { upsert: true });
      if (error) throw error;
      const { data } = supabase.storage.from(bucket).getPublicUrl(path);
      onChange(data.publicUrl);
    } catch(err) { alert('Upload failed: '+err.message); }
    finally { setUploading(false); }
  };
  return (
    <div className="image-input-wrapper">
      <div className="image-mode-toggle">
        <button type="button" className={`mode-btn ${mode==='url'?'active':''}`} onClick={()=>setMode('url')}><Link2 size={13}/> URL</button>
        <button type="button" className={`mode-btn ${mode==='upload'?'active':''}`} onClick={()=>setMode('upload')}><UploadCloud size={13}/> Upload</button>
      </div>
      {mode === 'url' ? (
        <input type="url" className="form-input" value={value||''} onChange={e=>onChange(e.target.value)} placeholder="https://example.com/image.jpg"/>
      ) : (
        <div className="upload-dropzone" onClick={()=>fileRef.current?.click()}>
          <input ref={fileRef} type="file" accept="image/*" style={{display:'none'}} onChange={handleUpload}/>
          {uploading ? <span>Uploading…</span> : value ? <span>✓ Image uploaded — click to replace</span> : <><UploadCloud size={24}/><span>Click to select image</span></>}
        </div>
      )}
      {value && (
        <div className="image-preview-row">
          <img src={value} alt="preview" className="image-preview-thumb"/>
          <button type="button" className="tag-remove" style={{alignSelf:'flex-start'}} onClick={()=>onChange('')}><X size={12}/></button>
        </div>
      )}
    </div>
  );
}

/* ─── Content Block Builder ──────────────────────────────── */
function ContentBlockBuilder({ blocks=[], onChange, supabase }) {
  const addBlock = () => onChange([...blocks, { image:'', heading:'', description:'' }]);
  const update = (i,k,v) => onChange(blocks.map((b,idx)=>idx===i?{...b,[k]:v}:b));
  const remove = (i) => onChange(blocks.filter((_,idx)=>idx!==i));
  return (
    <div className="block-builder">
      <div className="block-builder-header">
        <span className="block-builder-title">Content Blocks</span>
        <button type="button" className="btn btn-secondary btn-sm" onClick={addBlock}><Plus size={13}/> Add Block</button>
      </div>
      {blocks.length===0 && (
        <div className="block-empty-state">
          <p>No blocks yet. Add blocks to build a rich article layout — each block can have an image, heading, and body text.</p>
        </div>
      )}
      {blocks.map((block,i) => (
        <div key={i} className="content-block-card">
          <div className="block-card-header">
            <span className="block-number">Block {i+1}</span>
            <button type="button" className="tag-remove" onClick={()=>remove(i)}><X size={12}/></button>
          </div>
          <div className="block-card-body">
            <div className="form-group form-group-full">
              <label className="form-label">Block Image <span style={{color:'var(--text-muted)',fontWeight:400}}>(optional)</span></label>
              <ImageInput value={block.image} onChange={v=>update(i,'image',v)} supabase={supabase}/>
            </div>
            <div className="form-group form-group-full">
              <label className="form-label">Heading</label>
              <input type="text" className="form-input" value={block.heading||''} onChange={e=>update(i,'heading',e.target.value)} placeholder="Block heading…"/>
            </div>
            <div className="form-group form-group-full">
              <label className="form-label">Body Text <span style={{color:'var(--text-muted)',fontWeight:400}}>(optional)</span></label>
              <textarea className="form-textarea" rows={3} value={block.description||''} onChange={e=>update(i,'description',e.target.value)} placeholder="Supporting paragraph for this block…"/>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}

/* ─── Category Select ────────────────────────────────────── */
function CategorySelect({ value, onChange, supabase }) {
  const [cats, setCats] = useState([]);
  const [show, setShow] = useState(false);
  const [newTitle, setNewTitle] = useState('');
  const [newType, setNewType] = useState('photo_cards');

  useEffect(() => {
    supabase.from('insight_category').select('id,title,section_type').order('title').then(({data})=>setCats(data||[]));
  }, [supabase]);

  const create = async () => {
    if (!newTitle.trim()) return;
    const {data, error} = await supabase.from('insight_category').insert([{title:newTitle.trim(),section_type:newType,order_index:0}]).select().single();
    if (error) { alert(error.message); return; }
    setCats([...cats, data]);
    onChange(data.id);
    setShow(false); setNewTitle('');
  };

  return (
    <div className="category-select-wrapper">
      <div className="category-select-row">
        <select className="form-select" value={value||''} onChange={e=>onChange(e.target.value)} style={{flex:1}}>
          <option value="">— Select a category —</option>
          {cats.map(c=><option key={c.id} value={c.id}>{c.title} ({c.section_type})</option>)}
        </select>
        <button type="button" className="btn btn-secondary btn-sm" onClick={()=>setShow(!show)} style={{whiteSpace:'nowrap'}}><Plus size={13}/> New</button>
      </div>
      {show && (
        <div className="inline-create-category">
          <div className="form-group">
            <label className="form-label">Category Name</label>
            <input type="text" className="form-input" value={newTitle} onChange={e=>setNewTitle(e.target.value)} placeholder="e.g. Hormones & Mood"/>
          </div>
          <div className="form-group">
            <label className="form-label">Section Type</label>
            <select className="form-select" value={newType} onChange={e=>setNewType(e.target.value)}>
              <option value="photo_cards">Photo Cards</option>
              <option value="articles">Articles</option>
              <option value="community">Community</option>
              <option value="doctor_qna">Doctor Q&A</option>
            </select>
          </div>
          <div style={{display:'flex',gap:8}}>
            <button type="button" className="btn btn-primary btn-sm" onClick={create}>Create & Select</button>
            <button type="button" className="btn btn-secondary btn-sm" onClick={()=>setShow(false)}>Cancel</button>
          </div>
        </div>
      )}
    </div>
  );
}

/* ─── Main InsightsManager ───────────────────────────────── */
const TABS = [
  {key:'insight_category',label:'Categories',icon:'🗂️'},
  {key:'community_insight',label:'Community',icon:'💬'},
  {key:'insight_photo_card',label:'Photo Cards',icon:'🖼️'},
  {key:'insight_article',label:'Articles',icon:'📝'},
  {key:'doctor_qna',label:'Doctor Q&A',icon:'👩‍⚕️'},
];

export default function InsightsManager({ supabase, initialTab }) {
  const [tab, setTab] = useState(TABS.find(t=>t.key===initialTab)?.key||'insight_category');
  const [data, setData] = useState([]);
  const [selectedItems, setSelectedItems] = useState([]);
  const [loading, setLoading] = useState(false);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [bulkModalOpen, setBulkModalOpen] = useState(false);
  const [viewing, setViewing] = useState(null);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState({});
  const [globalCategories, setGlobalCategories] = useState({});
  const [globalArticles, setGlobalArticles] = useState([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('');

  useEffect(() => {
    if (initialTab && TABS.find(t=>t.key===initialTab)) setTab(initialTab);
  }, [initialTab]);

  useEffect(() => {
    // Fetch categories for tags
    supabase.from('insight_category').select('id, title').then(({data}) => {
      if (data) {
        const catMap = {};
        data.forEach(c => catMap[c.id] = c.title);
        setGlobalCategories(catMap);
      }
    });
    // Fetch articles for category nested view
    supabase.from('insight_article').select('id, title, category_id, created_at').order('created_at', {ascending: false}).then(({data}) => {
      if (data) setGlobalArticles(data);
    });
  }, [supabase]);

  const load = useCallback(async () => {
    setLoading(true);
    const {data:res} = await supabase.from(tab).select('*').order('created_at',{ascending:false}).limit(100);
    setData(res||[]);
    setLoading(false);
  }, [tab, supabase]);

  useEffect(() => { load(); }, [load]);

  const filteredData = useMemo(() => {
    let result = data;
    if (searchQuery) {
      const q = searchQuery.toLowerCase();
      result = result.filter(item => (item.title || item.name || item.doctor_name || '').toLowerCase().includes(q));
    }
    if (selectedCategory && (tab === 'insight_article' || tab === 'insight_photo_card')) {
      result = result.filter(item => item.category_id === selectedCategory);
    }
    return result;
  }, [data, searchQuery, selectedCategory, tab]);

  const open = (item=null) => { 
    setEditing(item); 
    setForm(item ? {...item} : { is_published: true }); 
    setDrawerOpen(true); 
  };
  const close = () => { setDrawerOpen(false); setEditing(null); setForm({}); };
  const set = (k,v) => setForm(p=>({...p,[k]:v}));

  const handleAIGenerate = (data) => {
    // Merge AI-generated fields into the form
    setForm(prev => ({
      ...prev,
      ...(data.title && { title: data.title }),
      ...(data.subtitle && { subtitle: data.subtitle }),
      ...(data.icon_name && { icon_name: data.icon_name }),
      ...(data.content_blocks && { content_blocks: data.content_blocks }),
    }));
  };

  const submit = async (e) => {
    e.preventDefault();
    const payload = {...form};
    
    // Inject defaults for fields that might not have triggered onChange
    if (tab === 'insight_category') {
      if (!payload.section_type) payload.section_type = 'photo_cards';
      if (payload.order_index === undefined) payload.order_index = 0;
    }
    if (tab === 'community_insight') {
      if (!payload.tags) payload.tags = [];
      if (!payload.gradient) payload.gradient = ['#FF7B8B','#FFA66E'];
    }
    if (tab === 'insight_photo_card') {
      if (!payload.gradient) payload.gradient = ['#FF7B8B','#FFA66E'];
      if (!payload.content_blocks) payload.content_blocks = [];
    }
    if (tab === 'insight_article') {
      if (!payload.color) payload.color = '#FF7B8B';
      if (!payload.content_blocks) payload.content_blocks = [];
    }

    Object.keys(payload).forEach(k=>{ if(payload[k]===undefined) delete payload[k]; });
    try {
      if (editing) {
        const {error} = await supabase.from(tab).update(payload).eq('id',editing.id);
        if (error) throw error;
      } else {
        const {error} = await supabase.from(tab).insert([payload]);
        if (error) throw error;
      }
      close(); load();
    } catch(err) { alert('Error: '+err.message); }
  };

  const del = async (id) => {
    if (!confirm('Delete this record?')) return;
    await supabase.from(tab).delete().eq('id',id);
    load();
  };

  const handleExport = () => {
    const blob = new Blob([JSON.stringify(data, null, 2)], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = `${tab}_export_${Date.now()}.json`;
    link.click();
  };

  const handleImport = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = async (event) => {
      try {
        const jsonData = JSON.parse(event.target.result);
        if (Array.isArray(jsonData) && jsonData.length > 0) {
          const { error } = await supabase.from(tab).upsert(jsonData);
          if (error) throw new Error(error.message);
          alert(`Successfully imported ${jsonData.length} records into ${tab}.`);
          load();
        }
      } catch (err) {
        alert(`Import failed: ${err.message}`);
      }
    };
    reader.readAsText(file);
    e.target.value = '';
  };

  const cur = TABS.find(t=>t.key===tab);

  const toggleSelection = (id) => {
    setSelectedItems(prev => prev.includes(id) ? prev.filter(x => x !== id) : [...prev, id]);
  };

  const toggleSelectAll = () => {
    if (selectedItems.length === filteredData.length && filteredData.length > 0) {
      setSelectedItems([]);
    } else {
      setSelectedItems(filteredData.map(item => item.id));
    }
  };

  const handleBulkDelete = async () => {
    if (selectedItems.length === 0) return;
    if (!confirm(`Are you sure you want to delete ${selectedItems.length} selected items?`)) return;
    try {
      const { error } = await supabase.from(tab).delete().in('id', selectedItems);
      if (error) throw error;
      setSelectedItems([]);
      load();
    } catch (err) {
      alert(`Bulk delete failed: ${err.message}`);
    }
  };

  return (
    <div className="insights-manager">
      {/* Sub-tabs */}
      <div className="insights-sub-tabs">
        {TABS.map(t=>(
          <button key={t.key} className={`insights-sub-tab ${tab===t.key?'active':''}`} onClick={()=>{setTab(t.key); setSelectedItems([]);}}>
            {t.icon} {t.label}
          </button>
        ))}
      </div>

      {/* Table */}
      <div className="premium-table-container" style={{marginTop:0,borderRadius:'0 16px 16px 16px'}}>
        <div className="table-toolbar">
          <div className="table-toolbar-left">
            <h2 style={{fontSize:16,fontWeight:600,color:'var(--text-primary)',margin:0}}>{cur?.icon} {cur?.label}</h2>
          </div>
          <div className="table-toolbar-right" style={{display:'flex', gap:'8px', alignItems:'center'}}>
            {selectedItems.length > 0 && (
              <button className="btn" style={{ background: '#ef4444', color: 'white', padding: '6px 12px', fontSize: '12px', fontWeight: 600, border: 'none', borderRadius: '6px', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: 6 }} onClick={handleBulkDelete}>
                <Trash2 size={14}/> Delete {selectedItems.length}
              </button>
            )}
            <button className="btn" style={{ background: 'transparent', border: '1px solid #e2e8f0', color: '#475569', padding: '6px 12px', fontSize: '12px', fontWeight: 600, borderRadius: '6px', cursor: 'pointer' }} onClick={toggleSelectAll}>
              {selectedItems.length === filteredData.length && filteredData.length > 0 ? 'Deselect All' : 'Select All'}
            </button>
            <button className="btn" style={{ background: 'var(--accent)', color: 'white', padding: '6px 12px', fontSize: '12px', fontWeight: 600, border: 'none', borderRadius: '6px', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: 6 }} onClick={() => setBulkModalOpen(true)}>
              ✨ Bulk AI Generate
            </button>
            <button className="export-btn" style={{ margin: 0, padding: '6px 12px', fontSize: '12px' }} onClick={handleExport}>
              Export JSON
            </button>
            <label className="import-btn" style={{ margin: 0, padding: '6px 12px', fontSize: '12px', cursor: 'pointer' }}>
              Import JSON
              <input type="file" accept=".json" onChange={handleImport} style={{ display: 'none' }} />
            </label>
            <button className="btn btn-primary" onClick={()=>open()}>
              <Plus size={16}/> Add {cur?.label?.replace(/s$/,'')}
            </button>
          </div>
        </div>
        
        {(tab === 'insight_article' || tab === 'insight_photo_card') && (
          <div className="filter-bar" style={{ padding: '0 24px 16px', display: 'flex', flexDirection: 'column', gap: 16, borderBottom: '1px solid #f1f5f9' }}>
            <div style={{ display: 'flex', gap: 12 }}>
              <input 
                type="text" 
                placeholder={`Search ${cur?.label}...`}
                value={searchQuery}
                onChange={e => setSearchQuery(e.target.value)}
                style={{ flex: 1, padding: '10px 16px', borderRadius: 8, border: '1px solid #e2e8f0', fontSize: 14 }}
              />
            </div>
            <div style={{ display: 'flex', gap: 8, overflowX: 'auto', paddingBottom: 4 }}>
              <button 
                onClick={() => setSelectedCategory('')} 
                style={{ padding: '6px 14px', borderRadius: 20, fontSize: 13, fontWeight: 600, border: 'none', cursor: 'pointer', background: selectedCategory === '' ? '#0f172a' : '#f1f5f9', color: selectedCategory === '' ? '#fff' : '#475569' }}
              >
                All
              </button>
              {Object.entries(globalCategories).map(([id, title]) => (
                <button 
                  key={id} 
                  onClick={() => setSelectedCategory(id)}
                  style={{ padding: '6px 14px', borderRadius: 20, fontSize: 13, fontWeight: 600, border: 'none', cursor: 'pointer', whiteSpace: 'nowrap', background: selectedCategory === id ? '#0f172a' : '#f1f5f9', color: selectedCategory === id ? '#fff' : '#475569' }}
                >
                  {title}
                </button>
              ))}
            </div>
          </div>
        )}

        {bulkModalOpen && (
          <BulkAIGenerateModal 
            supabase={supabase} 
            currentTab={tab} 
            onClose={() => setBulkModalOpen(false)} 
            onComplete={() => load()} 
          />
        )}

        <PreviewModal item={viewing} onClose={() => setViewing(null)} />

        <div className="premium-table-wrapper">
          {loading ? (
            <div className="empty-state"><p>Loading…</p></div>
          ) : data.length===0 ? (
            <div className="empty-state">
              <div className="empty-icon" style={{fontSize:36}}>{cur?.icon}</div>
              <h3 className="empty-title">No {cur?.label} yet</h3>
              <p className="empty-desc">Create your first record and it will appear here instantly.</p>
              <button className="btn btn-primary" onClick={()=>open()}><Plus size={16}/> Add {cur?.label?.replace(/s$/,'')}</button>
            </div>
          ) : (
            <div className="premium-grid">
              {filteredData.map(item=>(
                <div key={item.id} className="insight-card" onClick={(e) => {
                  if (e.target.closest('.action-icon-btn') || e.target.tagName === 'INPUT') return;
                  open(item);
                }}>
                  <div className="insight-card-header">
                    <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                      <input 
                        type="checkbox" 
                        checked={selectedItems.includes(item.id)} 
                        onChange={(e) => { e.stopPropagation(); toggleSelection(item.id); }} 
                        onClick={(e) => e.stopPropagation()}
                        style={{ width: 16, height: 16, cursor: 'pointer' }} 
                      />
                      <div className="insight-card-icon">
                        {item.icon_name || (tab === 'insight_category' ? '🗂️' : cur?.icon)}
                      </div>
                    </div>
                    <div className="insight-card-actions">
                      <button className="action-icon-btn view" style={{ color: 'var(--accent-blue)' }} title="View Details" onClick={(e)=>{e.stopPropagation();setViewing(item)}}><Eye size={14}/></button>
                      <button className="action-icon-btn edit" title="Edit" onClick={(e)=>{e.stopPropagation();open(item)}}><Edit2 size={14}/></button>
                      <button className="action-icon-btn delete" title="Delete" onClick={(e)=>{e.stopPropagation();del(item.id)}}><Trash2 size={14}/></button>
                    </div>
                  </div>
                  
                  <h4 className="insight-card-title">
                    {item.title || item.name || item.doctor_name || '—'}
                    {item.is_published === false && (
                      <span style={{ marginLeft: 8, padding: '2px 6px', borderRadius: 4, background: '#fef08a', color: '#854d0e', fontSize: 10, fontWeight: 700, verticalAlign: 'middle' }}>DRAFT</span>
                    )}
                  </h4>
                  
                  {item.subtitle && (
                    <p className="insight-card-desc">{item.subtitle}</p>
                  )}

                  {tab === 'insight_category' && (
                    <div className="category-card-article-list">
                      {globalArticles.filter(a => a.category_id === item.id).length > 0 ? (
                        globalArticles.filter(a => a.category_id === item.id).slice(0, 3).map(a => (
                          <div key={a.id} className="category-card-article-item">{a.title}</div>
                        ))
                      ) : (
                        <div className="category-card-article-item" style={{color:'#94a3b8'}}>No articles yet</div>
                      )}
                      {globalArticles.filter(a => a.category_id === item.id).length > 3 && (
                        <div className="category-card-article-item" style={{fontWeight:600}}>+ {globalArticles.filter(a => a.category_id === item.id).length - 3} more</div>
                      )}
                    </div>
                  )}

                  <div className="insight-card-footer">
                    {item.category_id && globalCategories[item.category_id] ? (
                      <span className="insight-category-tag">{globalCategories[item.category_id]}</span>
                    ) : (tab === 'insight_category' ? (
                      <span className="insight-category-tag">{(item.phases || []).length > 0 ? `${item.phases.length} Phases` : 'All Phases'}</span>
                    ) : (
                      <span className="insight-category-tag" style={{background:'transparent'}} />
                    ))}
                    
                    <span style={{fontSize:11, color:'#94a3b8', fontWeight:500}}>
                      {item.created_at ? new Date(item.created_at).toLocaleDateString(undefined, {month:'short', day:'numeric', year:'numeric'}) : ''}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>

      {/* Drawer / Full-Screen Editor */}
      {drawerOpen && (
        <div className="drawer-overlay" style={{ zIndex: 9999 }}>
          <div className={tab === 'insight_article' || tab === 'insight_photo_card' ? 'full-screen-editor' : 'drawer-content'} style={tab === 'insight_article' || tab === 'insight_photo_card' ? {} : {width:560,maxWidth:'95vw'}}>
            <div className="drawer-header" style={tab === 'insight_article' || tab === 'insight_photo_card' ? {borderBottom:'1px solid #f1f5f9', padding:'16px 40px', background:'#fff'} : {}}>
              <h3 className="drawer-title" style={tab === 'insight_article' || tab === 'insight_photo_card' ? {fontSize: 20} : {}}>{editing?'Edit':'Add'} {cur?.label?.replace(/s$/,'')}</h3>
              <div style={{display:'flex', gap:12}}>
                {tab === 'insight_article' || tab === 'insight_photo_card' ? (
                  <button type="button" className="btn btn-primary" onClick={submit}>{editing?'Save Changes':`Publish ${cur?.label?.replace(/s$/,'')}`}</button>
                ) : null}
                <button className="icon-btn" onClick={close}><X size={18}/></button>
              </div>
            </div>
            <form onSubmit={submit} style={{display:'flex',flexDirection:'column',flex:1,overflow:'auto', background: tab === 'insight_article' || tab === 'insight_photo_card' ? '#f8fafc' : '#fff'}}>
              <div className={tab === 'insight_article' || tab === 'insight_photo_card' ? 'editor-container' : 'drawer-body'} style={tab === 'insight_article' || tab === 'insight_photo_card' ? {background:'#fff', borderRadius:16, boxShadow:'0 4px 20px rgba(0,0,0,0.03)', margin:'40px auto'} : {}}>

                {/* CATEGORY */}
                {tab==='insight_category' && (
                  <div className="form-grid">
                    <div className="form-group form-group-full">
                      <label className="form-label">Title *</label>
                      <input type="text" className="form-input" required value={form.title||''} onChange={e=>set('title',e.target.value)} placeholder="e.g. Hormones & Mood"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Subtitle <span style={{color:'var(--text-muted)',fontWeight:400}}>(shown below title in app)</span></label>
                      <input type="text" className="form-input" value={form.subtitle||''} onChange={e=>set('subtitle',e.target.value)} placeholder="A short tagline…"/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Section Type *</label>
                      <select className="form-select" required value={form.section_type||'photo_cards'} onChange={e=>set('section_type',e.target.value)}>
                        <option value="photo_cards">Photo Cards</option>
                        <option value="articles">Articles</option>
                        <option value="community">Community</option>
                        <option value="doctor_qna">Doctor Q&A</option>
                      </select>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Order Index <span style={{color:'var(--text-muted)',fontWeight:400}}>(lower = first)</span></label>
                      <input type="number" className="form-input" value={form.order_index??0} onChange={e=>set('order_index',Number(e.target.value))}/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Phases <span style={{color:'var(--text-muted)',fontWeight:400}}>(select all that apply — categories only show to users in these phases)</span></label>
                      <PhaseSelector
                        value={Array.isArray(form.phases) ? form.phases : ['menstrual','pregnancy','postpartum']}
                        onChange={v=>set('phases',v)}
                      />
                      {(Array.isArray(form.phases) ? form.phases : []).length === 0 && (
                        <p style={{fontSize:12,color:'var(--text-muted)',marginTop:6}}>⚠️ No phases selected — this category will not appear for any user.</p>
                      )}
                    </div>
                  </div>
                )}

                {/* COMMUNITY INSIGHT */}
                {tab==='community_insight' && (
                  <div className="form-grid">
                    <div className="form-group">
                      <label className="form-label">Name *</label>
                      <input type="text" className="form-input" required value={form.name||''} onChange={e=>set('name',e.target.value)} placeholder="e.g. Priya S."/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Role *</label>
                      <input type="text" className="form-input" required value={form.role||''} onChange={e=>set('role',e.target.value)} placeholder="e.g. Community Member"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Question *</label>
                      <textarea className="form-textarea" required rows={3} value={form.question||''} onChange={e=>set('question',e.target.value)} placeholder="What question did they ask?"/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Answers Count</label>
                      <input type="text" className="form-input" value={form.answers_count||''} onChange={e=>set('answers_count',e.target.value)} placeholder="e.g. 12"/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Views Count</label>
                      <input type="text" className="form-input" value={form.views_count||''} onChange={e=>set('views_count',e.target.value)} placeholder="e.g. 248"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Category</label>
                      <CategorySelect value={form.category_id} onChange={v=>set('category_id',v)} supabase={supabase}/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Tags <span style={{color:'var(--text-muted)',fontWeight:400}}>(type, press comma or Enter)</span></label>
                      <TagInput value={Array.isArray(form.tags)?form.tags:[]} onChange={v=>set('tags',v)}/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Gradient</label>
                      <GradientPicker value={Array.isArray(form.gradient)?form.gradient:['#FF7B8B','#FFA66E']} onChange={v=>set('gradient',v)}/>
                    </div>
                  </div>
                )}

                {/* PHOTO CARD */}
                {tab==='insight_photo_card' && (
                  <div className="form-grid">
                    <div className="form-group form-group-full">
                      <AIGeneratePanel type="photo_card" onGenerate={handleAIGenerate} onOpenBulk={() => setBulkModalOpen(true)} />
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Title *</label>
                      <input type="text" className="form-input" required value={form.title||''} onChange={e=>set('title',e.target.value)} placeholder="e.g. Understanding Cortisol"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label" style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                        <input type="checkbox" checked={form.is_published !== false} onChange={e=>set('is_published', e.target.checked)} style={{ width: 16, height: 16 }} />
                        Published (visible in app)
                      </label>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Featured Image</label>
                      <ImageInput value={form.featured_image||''} onChange={v=>set('featured_image',v)} supabase={supabase}/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Icon Name <span style={{color:'var(--text-muted)',fontWeight:400}}>(emoji or SF Symbol name)</span></label>
                      <input type="text" className="form-input" value={form.icon_name||''} onChange={e=>set('icon_name',e.target.value)} placeholder="e.g. 🧠"/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Category</label>
                      <CategorySelect value={form.category_id} onChange={v=>set('category_id',v)} supabase={supabase}/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Gradient</label>
                      <GradientPicker value={Array.isArray(form.gradient)?form.gradient:['#FF7B8B','#FFA66E']} onChange={v=>set('gradient',v)}/>
                    </div>
                    <div className="form-group form-group-full">
                      <ContentBlockBuilder blocks={Array.isArray(form.content_blocks)?form.content_blocks:[]} onChange={v=>set('content_blocks',v)} supabase={supabase}/>
                    </div>
                  </div>
                )}

                {/* ARTICLE */}
                {tab==='insight_article' && (
                  <div className="form-grid">
                    <div className="form-group form-group-full">
                      <AIGeneratePanel type="article" onGenerate={handleAIGenerate} onOpenBulk={() => setBulkModalOpen(true)} />
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Title *</label>
                      <input type="text" className="form-input" required value={form.title||''} onChange={e=>set('title',e.target.value)} placeholder="e.g. How Progesterone Affects Sleep"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label" style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                        <input type="checkbox" checked={form.is_published !== false} onChange={e=>set('is_published', e.target.checked)} style={{ width: 16, height: 16 }} />
                        Published (visible in app)
                      </label>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Subtitle</label>
                      <input type="text" className="form-input" value={form.subtitle||''} onChange={e=>set('subtitle',e.target.value)} placeholder="Supporting tagline…"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Featured Image</label>
                      <ImageInput value={form.featured_image||''} onChange={v=>set('featured_image',v)} supabase={supabase}/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Icon Name <span style={{color:'var(--text-muted)',fontWeight:400}}>(emoji or SF Symbol name)</span></label>
                      <input type="text" className="form-input" value={form.icon_name||''} onChange={e=>set('icon_name',e.target.value)} placeholder="e.g. 💤"/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Category</label>
                      <CategorySelect value={form.category_id} onChange={v=>set('category_id',v)} supabase={supabase}/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Accent Color</label>
                      <ColorPicker value={form.color||'#FF7B8B'} onChange={v=>set('color',v)}/>
                    </div>
                    <div className="form-group form-group-full">
                      <ContentBlockBuilder blocks={Array.isArray(form.content_blocks)?form.content_blocks:[]} onChange={v=>set('content_blocks',v)} supabase={supabase}/>
                    </div>
                  </div>
                )}

                {/* DOCTOR Q&A */}
                {tab==='doctor_qna' && (
                  <div className="form-grid">
                    <div className="form-group">
                      <label className="form-label">Doctor Name *</label>
                      <input type="text" className="form-input" required value={form.doctor_name||''} onChange={e=>set('doctor_name',e.target.value)} placeholder="e.g. Dr. Ananya Rao"/>
                    </div>
                    <div className="form-group">
                      <label className="form-label">Specialty *</label>
                      <input type="text" className="form-input" required value={form.specialty||''} onChange={e=>set('specialty',e.target.value)} placeholder="e.g. Gynaecologist"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Question *</label>
                      <textarea className="form-textarea" required rows={3} value={form.question||''} onChange={e=>set('question',e.target.value)} placeholder="What does the community ask?"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Snippet / Answer</label>
                      <textarea className="form-textarea" rows={4} value={form.snippet||''} onChange={e=>set('snippet',e.target.value)} placeholder="A short expert answer or summary…"/>
                    </div>
                    <div className="form-group form-group-full">
                      <label className="form-label">Category</label>
                      <CategorySelect value={form.category_id} onChange={v=>set('category_id',v)} supabase={supabase}/>
                    </div>
                  </div>
                )}

              </div>
              {tab !== 'insight_article' && tab !== 'insight_photo_card' && (
                <div className="drawer-footer">
                  <button type="button" className="btn btn-secondary" onClick={close}>Cancel</button>
                  <button type="submit" className="btn btn-primary">{editing?'Save Changes':`Add ${cur?.label?.replace(/s$/,'')}`}</button>
                </div>
              )}
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
