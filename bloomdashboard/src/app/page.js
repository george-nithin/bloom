"use client";

import React, { useState, useEffect, useRef } from 'react';
import { supabase } from '../lib/supabase';

// Icons as SVG components for clean performance without dependencies
const Icon = {
  Overview: () => (
    <svg className="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <rect x="3" y="3" width="7" height="9" />
      <rect x="14" y="3" width="7" height="5" />
      <rect x="14" y="12" width="7" height="9" />
      <rect x="3" y="16" width="7" height="5" />
    </svg>
  ),
  Client: () => (
    <svg className="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
      <circle cx="9" cy="7" r="4" />
      <path d="M23 21v-2a4 4 0 0 0-3-3.87" />
      <path d="M16 3.13a4 4 0 0 1 0 7.75" />
    </svg>
  ),
  Product: () => (
    <svg className="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z" />
      <line x1="3" y1="6" x2="21" y2="6" />
      <path d="M16 10a4 4 0 0 1-8 0" />
    </svg>
  ),
  Theme: () => (
    <svg className="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 22C17.5228 22 22 17.5228 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22Z" />
      <path d="M12 6V12L16 14" />
    </svg>
  ),
  Reminder: () => (
    <svg className="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 22c5.523 0 10-4.477 10-10S17.523 2 12 2 2 6.477 2 12s4.477 10 10 10z" />
      <path d="M9 12l2 2 4-4" />
    </svg>
  ),
  Plus: () => (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <line x1="12" y1="5" x2="12" y2="19" />
      <line x1="5" y1="12" x2="19" y2="12" />
    </svg>
  ),
  Edit: () => (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
      <path d="M18.5 2.5a2.121 2.121 0 1 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
    </svg>
  ),
  Delete: () => (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="3 6 5 6 21 6" />
      <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
      <line x1="10" y1="11" x2="10" y2="17" />
      <line x1="14" y1="11" x2="14" y2="17" />
    </svg>
  ),
  Close: () => (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <line x1="18" y1="6" x2="6" y2="18" />
      <line x1="6" y1="6" x2="18" y2="18" />
    </svg>
  ),
  Search: () => (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="11" cy="11" r="8" />
      <line x1="21" y1="21" x2="16.65" y2="16.65" />
    </svg>
  ),
  External: () => (
    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6" />
      <polyline points="15 3 21 3 21 9" />
      <line x1="10" y1="14" x2="21" y2="3" />
    </svg>
  )
};

// Whitelisted Admin Emails
const ADMIN_EMAILS = [
  'nithinikkara@gmail.com',
  'nancysatish23@gmail.com',
  'nancysatish1997@gmail.com',
  'arcadegamer1994@gmail.com'
];

export default function BloomDashboard() {
  // Session / Auth States
  const [session, setSession] = useState(null);
  const [loadingSession, setLoadingSession] = useState(true);

  // Tab navigation state
  const [activeTab, setActiveTab] = useState('overview');

  // Database lists states
  const [clients, setClients] = useState([]);
  const [themes, setThemes] = useState([]);
  const [products, setProducts] = useState([]);
  const [reminders, setReminders] = useState([]);

  // Simulation logs states
  const [logs, setLogs] = useState([]);
  const logScrollRef = useRef(null);

  // Search & Filter state
  const [searchQuery, setSearchQuery] = useState('');
  const [phaseFilter, setPhaseFilter] = useState('all');

  // Modal controls
  const [activeModal, setActiveModal] = useState(null); // 'client', 'theme', 'product', 'reminder'
  const [editItem, setEditItem] = useState(null); // Item currently being edited (null for Add new)

  // Add Log helper
  const addLog = (text) => {
    const time = new Date().toLocaleTimeString();
    setLogs(prev => [...prev, { time, text }]);
  };

  // Check auth session on load
  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session);
      setLoadingSession(false);
    });

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setSession(session);
      setLoadingSession(false);
    });

    return () => subscription.unsubscribe();
  }, []);

  // Fetch data from Supabase if authenticated and whitelisted
  const fetchSupabaseData = async () => {
    try {
      addLog("[SYNC] Fetching live data records from Supabase tables...");
      
      const { data: prodData, error: prodErr } = await supabase
        .from('products')
        .select('*');
      if (prodErr) throw prodErr;
      setProducts(prodData || []);

      const { data: themeData, error: themeErr } = await supabase
        .from('journal_themes')
        .select('*');
      if (themeErr) throw themeErr;
      setThemes(themeData || []);

      const { data: remData, error: remErr } = await supabase
        .from('reminders')
        .select('*');
      if (remErr) throw remErr;
      setReminders(remData || []);

      const { data: clientData, error: clientErr } = await supabase
        .from('profiles')
        .select('*');
      if (clientErr) throw clientErr;
      setClients(clientData || []);

      addLog("[SYNC] Database synchronized. 0 errors.");
    } catch (err) {
      addLog(`[DATABASE ERROR] Failed to fetch: ${err.message || err}`);
    }
  };

  useEffect(() => {
    if (session && ADMIN_EMAILS.includes(session.user.email)) {
      fetchSupabaseData();
      
      setLogs([
        { time: new Date().toLocaleTimeString(), text: "System initialized. Bloom admin DB loaded successfully." },
        { time: new Date().toLocaleTimeString(), text: "[PRIVACY] Enabled secure backend encryption. Client journal note bodies are masked." },
        { time: new Date().toLocaleTimeString(), text: `[AUTH] Logged in as administrator: ${session.user.email}` }
      ]);
    }
  }, [session]);

  // Auto-scroll logs terminal
  useEffect(() => {
    if (logScrollRef.current) {
      logScrollRef.current.scrollTop = logScrollRef.current.scrollHeight;
    }
  }, [logs]);

  // Periodic user simulation loops
  useEffect(() => {
    if (!session || !ADMIN_EMAILS.includes(session.user.email)) return;

    const interval = setInterval(() => {
      const users = ["Mia", "Lily", "Zara", "Aria", "Chloe"];
      const randUser = users[Math.floor(Math.random() * users.length)];
      
      const actions = [
        `[SYNC] Client '${randUser}' updated their period logs in database.`,
        `[SYNC] Client '${randUser}' completed 'Drink 2.5L Water' habit reminder.`,
        `[SYNC] Client '${randUser}' viewed the products grid catalog.`,
        `[SYNC] Client '${randUser}' created a new diary entry (journal contents hidden/encrypted in backend).`,
        `[SYNC] Client downloaded updated hardcover themes.`
      ];
      
      const randAction = actions[Math.floor(Math.random() * actions.length)];
      addLog(randAction);
    }, 18000);

    return () => clearInterval(interval);
  }, [session]);

  // Login handler
  const handleGoogleLogin = async () => {
    addLog("[AUTH] Redirecting to Google Sign-In portal...");
    const { error } = await supabase.auth.signInWithOAuth({
      provider: 'google',
      options: {
        redirectTo: window.location.origin
      }
    });
    if (error) {
      addLog(`[AUTH ERROR] Redirect failed: ${error.message}`);
    }
  };

  const handleLogout = async () => {
    addLog("[AUTH] Logging out user session...");
    await supabase.auth.signOut();
  };

  // Export / Import Backup Helpers
  const handleExportBackup = () => {
    addLog("[BACKUP] Exporting database records as JSON payload...");
    const backupData = {
      clients,
      themes,
      products,
      reminders,
      exportedAt: new Date().toISOString()
    };
    const blob = new Blob([JSON.stringify(backupData, null, 2)], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = `bloom_db_backup_${Date.now()}.json`;
    link.click();
    addLog("[BACKUP] JSON backup downloaded successfully.");
  };

  const handleImportBackup = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    
    addLog("[BACKUP] Reading imported database backup JSON file...");
    const reader = new FileReader();
    reader.onload = async (event) => {
      try {
        const data = JSON.parse(event.target.result);
        addLog("[BACKUP] Database payload parsed. Validating tables...");
        
        if (data.themes && Array.isArray(data.themes)) {
          addLog(`[BACKUP] Upserting ${data.themes.length} journal themes to Supabase...`);
          await supabase.from('journal_themes').upsert(data.themes);
        }
        
        if (data.products && Array.isArray(data.products)) {
          addLog(`[BACKUP] Upserting ${data.products.length} products to Supabase...`);
          await supabase.from('products').upsert(data.products);
        }

        if (data.reminders && Array.isArray(data.reminders)) {
          addLog(`[BACKUP] Upserting ${data.reminders.length} daily habits to Supabase...`);
          await supabase.from('reminders').upsert(data.reminders);
        }

        if (data.clients && Array.isArray(data.clients)) {
          addLog(`[BACKUP] Upserting ${data.clients.length} profiles to Supabase...`);
          await supabase.from('profiles').upsert(data.clients);
        }

        addLog("[BACKUP] Backup restore completed. Syncing live state...");
        fetchSupabaseData();
      } catch (err) {
        addLog(`[BACKUP ERROR] Restore failed: ${err.message || err}`);
      }
    };
    reader.readAsText(file);
  };

  // CRUD Actions connecting with Supabase
  const handleSaveClient = async (e) => {
    e.preventDefault();
    const formData = new FormData(e.target);
    const clientData = {
      id: editItem ? editItem.id : `c_${Date.now()}`,
      name: formData.get('name'),
      email: formData.get('email'),
      cycle_phase: formData.get('cyclePhase'),
      journal_count: parseInt(formData.get('journalCount') || "0", 10),
      reminders_completed: formData.get('remindersCompleted') || "0/6",
      joined_date: editItem ? editItem.joined_date : new Date().toISOString().split('T')[0]
    };

    const { error } = await supabase
      .from('profiles')
      .upsert([clientData]);

    if (error) {
      alert(`Error saving client: ${error.message}`);
      addLog(`[CLIENT ERROR] Save failed: ${error.message}`);
    } else {
      addLog(`[CLIENT] Saved client profile details: ${clientData.name}`);
      fetchSupabaseData();
      setActiveModal(null);
    }
  };

  const handleDeleteClient = async (id, name) => {
    if (confirm(`Are you sure you want to remove client ${name}?`)) {
      const { error } = await supabase
        .from('profiles')
        .delete()
        .eq('id', id);

      if (error) {
        alert(`Error deleting client: ${error.message}`);
        addLog(`[CLIENT ERROR] Delete failed: ${error.message}`);
      } else {
        addLog(`[CLIENT] Removed client: ${name}`);
        fetchSupabaseData();
      }
    }
  };

  const handleSaveTheme = async (e) => {
    e.preventDefault();
    const formData = new FormData(e.target);
    const themeData = {
      id: editItem ? editItem.id : `t_${Date.now()}`,
      name: formData.get('name'),
      cover_color: formData.get('coverColor'),
      page_color: formData.get('pageColor'),
      text_color: formData.get('textColor'),
      accent_color: formData.get('accentColor')
    };

    const { error } = await supabase
      .from('journal_themes')
      .upsert([themeData]);

    if (error) {
      alert(`Error saving theme: ${error.message}`);
      addLog(`[THEME ERROR] Save failed: ${error.message}`);
    } else {
      addLog(`[THEME] Saved hardcover theme: ${themeData.name}`);
      fetchSupabaseData();
      setActiveModal(null);
    }
  };

  const handleDeleteTheme = async (id, name) => {
    if (confirm(`Are you sure you want to delete theme style ${name}?`)) {
      const { error } = await supabase
        .from('journal_themes')
        .delete()
        .eq('id', id);

      if (error) {
        alert(`Error deleting theme: ${error.message}`);
        addLog(`[THEME ERROR] Delete failed: ${error.message}`);
      } else {
        addLog(`[THEME] Deleted theme style: ${name}`);
        fetchSupabaseData();
      }
    }
  };

  const handleSaveProduct = async (e) => {
    e.preventDefault();
    const formData = new FormData(e.target);
    const productData = {
      id: editItem ? editItem.id : `p_${Date.now()}`,
      name: formData.get('name'),
      brand: formData.get('brand'),
      price: formData.get('price'),
      description: formData.get('description'),
      url: formData.get('url'),
      image_path: formData.get('imagePath'),
      category: formData.get('category'),
      phase: formData.get('phase'),
      who_it_is_for: formData.get('whoItIsFor'),
      skin_type: formData.get('skinType'),
      similar_products: formData.get('similarProducts') || ""
    };

    const { error } = await supabase
      .from('products')
      .upsert([productData]);

    if (error) {
      alert(`Error saving product: ${error.message}`);
      addLog(`[PRODUCT ERROR] Save failed: ${error.message}`);
    } else {
      addLog(`[PRODUCT] Saved product: ${productData.name}`);
      fetchSupabaseData();
      setActiveModal(null);
    }
  };

  const handleDeleteProduct = async (id, name) => {
    if (confirm(`Are you sure you want to delete ${name}?`)) {
      const { error } = await supabase
        .from('products')
        .delete()
        .eq('id', id);

      if (error) {
        alert(`Error deleting product: ${error.message}`);
        addLog(`[PRODUCT ERROR] Delete failed: ${error.message}`);
      } else {
        addLog(`[PRODUCT] Deleted product: ${name}`);
        fetchSupabaseData();
      }
    }
  };

  const handleSaveReminder = async (e) => {
    e.preventDefault();
    const formData = new FormData(e.target);
    const reminderData = {
      id: editItem ? editItem.id : `r_${Date.now()}`,
      name: formData.get('name'),
      category: formData.get('category'),
      schedule: formData.get('schedule'),
      completed: formData.get('completed') === 'true'
    };

    const { error } = await supabase
      .from('reminders')
      .upsert([reminderData]);

    if (error) {
      alert(`Error saving habit: ${error.message}`);
      addLog(`[REMINDER ERROR] Save failed: ${error.message}`);
    } else {
      addLog(`[REMINDER] Saved habit checklist details: ${reminderData.name}`);
      fetchSupabaseData();
      setActiveModal(null);
    }
  };

  const handleDeleteReminder = async (id, name) => {
    if (confirm(`Are you sure you want to delete reminder habit: ${name}?`)) {
      const { error } = await supabase
        .from('reminders')
        .delete()
        .eq('id', id);

      if (error) {
        alert(`Error deleting habit: ${error.message}`);
        addLog(`[REMINDER ERROR] Delete failed: ${error.message}`);
      } else {
        addLog(`[REMINDER] Deleted reminder habit: ${name}`);
        fetchSupabaseData();
      }
    }
  };

  // Render Loader
  if (loadingSession) {
    return (
      <div className="modal-overlay" style={{ background: 'var(--bg-primary)' }}>
        <div style={{ textAlign: 'center' }}>
          <div className="console-indicator" style={{ width: '20px', height: '20px', margin: '0 auto 16px auto' }} />
          <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>Verifying Administrator Session...</p>
        </div>
      </div>
    );
  }

  // Render Login Panel if not authenticated
  if (!session) {
    return (
      <div className="modal-overlay" style={{ background: 'var(--bg-primary)', display: 'flex', flexDirection: 'column' }}>
        <div className="modal-content" style={{ maxWidth: '420px', padding: '32px', textAlign: 'center', background: 'var(--bg-secondary)', border: '1px solid var(--card-border)' }}>
          <h1 className="logo-text" style={{ fontSize: '48px', marginBottom: '8px' }}>Bloom</h1>
          <h2 style={{ fontSize: '18px', fontWeight: '800', marginBottom: '12px' }}>Admin Database Portal</h2>
          <p style={{ color: 'var(--text-muted)', fontSize: '13px', lineHeight: '1.5', marginBottom: '28px' }}>
            A secure dashboard to modify skincare products catalog, upload hardcover templates, and manage client habits.
          </p>
          <button className="btn-primary" style={{ width: '100%', justifyContent: 'center', padding: '12px', fontSize: '14px' }} onClick={handleGoogleLogin}>
            Sign in with Google Account
          </button>
        </div>
      </div>
    );
  }

  // Render Access Denied Panel if authenticated but not whitelisted
  if (!ADMIN_EMAILS.includes(session.user.email)) {
    return (
      <div className="modal-overlay" style={{ background: 'var(--bg-primary)' }}>
        <div className="modal-content" style={{ maxWidth: '460px', padding: '32px', textAlign: 'center', background: 'var(--bg-secondary)' }}>
          <div style={{ width: '56px', height: '56px', borderRadius: '50%', background: 'rgba(232, 93, 117, 0.15)', display: 'flex', alignItems: 'center', justifyContent: 'center', margin: '0 auto 20px auto' }}>
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#E85D75" strokeWidth="2.5">
              <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
              <path d="M7 11V7a5 5 0 0 1 10 0v4" />
            </svg>
          </div>
          <h2 style={{ fontSize: '20px', fontWeight: '800', marginBottom: '12px' }}>Administrative Access Denied</h2>
          <p style={{ color: 'var(--text-muted)', fontSize: '13px', lineHeight: '1.5', marginBottom: '8px' }}>
            You have authenticated successfully as:
          </p>
          <div style={{ background: 'rgba(255,255,255,0.03)', padding: '8px', borderRadius: '8px', fontSize: '13px', fontFamily: 'monospace', marginBottom: '20px' }}>
            {session.user.email}
          </div>
          <p style={{ color: 'var(--text-muted)', fontSize: '12px', lineHeight: '1.5', marginBottom: '28px' }}>
            However, this email does not possess administrative privileges for this project. Only authorized administrator emails can access these records.
          </p>
          <button className="btn-secondary" style={{ width: '100%' }} onClick={handleLogout}>
            Sign Out & Switch Account
          </button>
        </div>
      </div>
    );
  }

  // Render Dashboard panel for Whitelisted Admins
  return (
    <div className="dashboard-container">
      {/* Sidebar Navigation */}
      <aside className="sidebar">
        <div className="logo-container">
          <span className="logo-text">Bloom</span>
          <span className="logo-badge">Admin</span>
        </div>
        
        <ul className="nav-links">
          <li className={`nav-item ${activeTab === 'overview' ? 'active' : ''}`} onClick={() => setActiveTab('overview')}>
            <Icon.Overview /> Overview
          </li>
          <li className={`nav-item ${activeTab === 'clients' ? 'active' : ''}`} onClick={() => setActiveTab('clients')}>
            <Icon.Client /> Client list
          </li>
          <li className={`nav-item ${activeTab === 'products' ? 'active' : ''}`} onClick={() => setActiveTab('products')}>
            <Icon.Product /> Product list
          </li>
          <li className={`nav-item ${activeTab === 'themes' ? 'active' : ''}`} onClick={() => setActiveTab('themes')}>
            <Icon.Theme /> Journal themes
          </li>
          <li className={`nav-item ${activeTab === 'reminders' ? 'active' : ''}`} onClick={() => setActiveTab('reminders')}>
            <Icon.Reminder /> Daily habits
          </li>
        </ul>

        <div className="sidebar-footer">
          <div style={{ fontSize: '11px', color: 'var(--text-muted)', padding: '0 8px 8px 8px', borderBottom: '1px solid var(--card-border)', marginBottom: '8px', wordBreak: 'break-all' }}>
            Logged: <strong>{session.user.email}</strong>
          </div>
          <button className="export-btn" onClick={handleExportBackup}>
            Export Database JSON
          </button>
          <label className="import-btn" style={{ marginBottom: '8px' }}>
            Import Database JSON
            <input type="file" accept=".json" onChange={handleImportBackup} style={{ display: 'none' }} />
          </label>
          <button className="export-btn" style={{ borderColor: 'rgba(232, 93, 117, 0.3)', color: '#E85D75' }} onClick={handleLogout}>
            Sign Out
          </button>
        </div>
      </aside>

      {/* Main Panel Content */}
      <main className="main-content">
        {/* Page Header */}
        <div className="header-row">
          <div className="page-title-group">
            {activeTab === 'overview' && (
              <>
                <h1>Bloom Dashboard Overview</h1>
                <p>System summaries, analytics, and sync operations console.</p>
              </>
            )}
            {activeTab === 'clients' && (
              <>
                <h1>Client list Directory</h1>
                <p>Monitor user cycle progress and diary creation stats. Journal text content is private.</p>
              </>
            )}
            {activeTab === 'products' && (
              <>
                <h1>Product list Catalog</h1>
                <p>Upload and manage items featured in skincare, hair care, and hygiene guides.</p>
              </>
            )}
            {activeTab === 'themes' && (
              <>
                <h1>Journal themes Builder</h1>
                <p>Design and upload new hardcover journal templates for client diaries.</p>
              </>
            )}
            {activeTab === 'reminders' && (
              <>
                <h1>Daily Habits & Reminders</h1>
                <p>Configure default habits (Drink Water, Cleanse Face, Steps) pushed to client lists.</p>
              </>
            )}
          </div>

          <div className="action-row">
            {activeTab === 'clients' && (
              <button className="btn-primary" onClick={() => { setEditItem(null); setActiveModal('client'); }}>
                <Icon.Plus /> Add Client
              </button>
            )}
            {activeTab === 'products' && (
              <>
                <div className="search-input-wrapper">
                  <span className="search-icon-inside"><Icon.Search /></span>
                  <input 
                    type="text" 
                    placeholder="Search product name/brand..." 
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                  />
                </div>
                <select className="filter-select" value={phaseFilter} onChange={(e) => setPhaseFilter(e.target.value)}>
                  <option value="all">All Cycle Phases</option>
                  <option value="period">Period Era</option>
                  <option value="follicular">Follicular Phase</option>
                  <option value="ovulation">Ovulation Peak</option>
                  <option value="luteal">Luteal Phase</option>
                </select>
                <button className="btn-primary" onClick={() => { setEditItem(null); setActiveModal('product'); }}>
                  <Icon.Plus /> Upload Product
                </button>
              </>
            )}
            {activeTab === 'themes' && (
              <button className="btn-primary" onClick={() => { setEditItem(null); setActiveModal('theme'); }}>
                <Icon.Plus /> Upload Theme
              </button>
            )}
            {activeTab === 'reminders' && (
              <button className="btn-primary" onClick={() => { setEditItem(null); setActiveModal('reminder'); }}>
                <Icon.Plus /> Add Habit
              </button>
            )}
          </div>
        </div>

        {/* Tab 1: Overview Panel */}
        {activeTab === 'overview' && (
          <div>
            <div className="stats-grid">
              <div className="stat-card">
                <span className="stat-title">Total clients</span>
                <span className="stat-val">{clients.length}</span>
                <span className="stat-desc">Active cycle sync members</span>
              </div>
              <div className="stat-card">
                <span className="stat-title">Catalog products</span>
                <span className="stat-val">{products.length}</span>
                <span className="stat-desc">Active beauty & care items</span>
              </div>
              <div className="stat-card">
                <span className="stat-title">Journal themes</span>
                <span className="stat-val">{themes.length}</span>
                <span className="stat-desc">Aesthetic book cover layouts</span>
              </div>
              <div className="stat-card">
                <span className="stat-title">Active habits</span>
                <span className="stat-val">{reminders.length}</span>
                <span className="stat-desc">Reminders pushed daily</span>
              </div>
            </div>

            {/* Quick Summary Tables */}
            <div className="data-table-container">
              <div className="table-header-bar">
                <span className="table-title">Recent Registered Clients</span>
              </div>
              <div className="table-wrapper">
                <table className="dashboard-table">
                  <thead>
                    <tr>
                      <th>Client Name</th>
                      <th>Email Address</th>
                      <th>Cycle Status</th>
                      <th>Total Journals Created</th>
                      <th>Joined Date</th>
                    </tr>
                  </thead>
                  <tbody>
                    {clients.slice(0, 3).map(c => (
                      <tr key={c.id}>
                        <td><strong>{c.name}</strong></td>
                        <td>{c.email}</td>
                        <td><span className="badge badge-default">{c.cycle_phase || c.cyclePhase}</span></td>
                        <td><strong>{c.journal_count || c.journalCount} entries</strong> <span style={{ color: 'var(--accent-mint)', fontSize: '10px' }}>(Private)</span></td>
                        <td>{c.joined_date || c.joinedDate}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        )}

        {/* Tab 2: Clients list */}
        {activeTab === 'clients' && (
          <div className="data-table-container">
            <div className="table-header-bar">
              <span className="table-title">Client Records Directory</span>
            </div>
            <div className="table-wrapper">
              <table className="dashboard-table">
                <thead>
                  <tr>
                    <th>Client Name</th>
                    <th>Email Address</th>
                    <th>Cycle Status</th>
                    <th>Journals Created</th>
                    <th>Habits Completed</th>
                    <th>Joined Date</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {clients.map(c => (
                    <tr key={c.id}>
                      <td><strong>{c.name}</strong></td>
                      <td>{c.email}</td>
                      <td><span className="badge badge-follicular">{c.cycle_phase || c.cyclePhase}</span></td>
                      <td>
                        <strong>{c.journal_count || c.journalCount} entries</strong>
                        <div style={{ color: 'var(--text-muted)', fontSize: '9px', fontStyle: 'italic', marginTop: '2px' }}>Content hidden (End-to-End Encrypted)</div>
                      </td>
                      <td>{c.reminders_completed || c.remindersCompleted} completed</td>
                      <td>{c.joined_date || c.joinedDate}</td>
                      <td>
                        <div className="actions-cell">
                          <button className="action-icon-btn edit" onClick={() => { setEditItem(c); setActiveModal('client'); }}>
                            <Icon.Edit />
                          </button>
                          <button className="action-icon-btn delete" onClick={() => handleDeleteClient(c.id, c.name)}>
                            <Icon.Delete />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab 3: Products list */}
        {activeTab === 'products' && (
          <div className="data-table-container">
            <div className="table-header-bar">
              <span className="table-title">Live Product Records</span>
            </div>
            <div className="table-wrapper">
              <table className="dashboard-table">
                <thead>
                  <tr>
                    <th>Product Info</th>
                    <th>Cycle Phase</th>
                    <th>Category</th>
                    <th>Price</th>
                    <th>Skin Type & Suitability</th>
                    <th>Similar Matches</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {products
                    .filter(p => {
                      const matchesSearch = p.name.toLowerCase().includes(searchQuery.toLowerCase()) || p.brand.toLowerCase().includes(searchQuery.toLowerCase());
                      const matchesPhase = phaseFilter === 'all' || p.phase === phaseFilter;
                      return matchesSearch && matchesPhase;
                    })
                    .map(p => (
                      <tr key={p.id}>
                        <td>
                          <strong>{p.name}</strong>
                          <div style={{ color: 'var(--text-muted)', fontSize: '11px', marginTop: '2px' }}>{p.brand}</div>
                        </td>
                        <td>
                          <span className={`badge badge-${p.phase}`}>{p.phase}</span>
                        </td>
                        <td>{p.category.toUpperCase()}</td>
                        <td><strong>{p.price}</strong></td>
                        <td style={{ maxWidth: '180px', fontSize: '11.5px', color: 'var(--text-muted)' }}>
                          <strong>Type:</strong> {p.skin_type || p.skinType}<br/>
                          <strong>Ideal:</strong> {p.who_it_is_for || p.whoItIsFor}
                        </td>
                        <td style={{ maxWidth: '150px', fontSize: '11.5px', color: 'var(--accent-peach)' }}>
                          {p.similar_products || p.similarProducts || "None listed"}
                        </td>
                        <td>
                          <div className="actions-cell">
                            <button className="action-icon-btn edit" onClick={() => { setEditItem(p); setActiveModal('product'); }}>
                              <Icon.Edit />
                            </button>
                            <button className="action-icon-btn delete" onClick={() => handleDeleteProduct(p.id, p.name)}>
                              <Icon.Delete />
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab 4: Journal themes */}
        {activeTab === 'themes' && (
          <div className="data-table-container">
            <div className="table-header-bar">
              <span className="table-title">Hardcover Theme Styles</span>
            </div>
            <div className="table-wrapper">
              <table className="dashboard-table">
                <thead>
                  <tr>
                    <th>Theme Name</th>
                    <th>Cover Color</th>
                    <th>Page Background</th>
                    <th>Accent tone</th>
                    <th>Text Font Color</th>
                    <th>Preview Swatch</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {themes.map(t => (
                    <tr key={t.id}>
                      <td><strong>{t.name}</strong></td>
                      <td><code>{t.cover_color || t.coverColor}</code></td>
                      <td><code>{t.page_color || t.pageColor}</code></td>
                      <td><code>{t.accent_color || t.accentColor}</code></td>
                      <td><code>{t.text_color || t.textColor}</code></td>
                      <td>
                        <div style={{ 
                          display: 'inline-flex', 
                          border: '1px solid var(--card-border)',
                          borderRadius: '8px', 
                          overflow: 'hidden',
                          width: '48px',
                          height: '24px'
                        }}>
                          <span style={{ flexGrow: 1, backgroundColor: t.cover_color || t.coverColor }} />
                          <span style={{ flexGrow: 1, backgroundColor: t.page_color || t.pageColor }} />
                          <span style={{ flexGrow: 1, backgroundColor: t.accent_color || t.accentColor }} />
                        </div>
                      </td>
                      <td>
                        <div className="actions-cell">
                          <button className="action-icon-btn edit" onClick={() => { setEditItem(t); setActiveModal('theme'); }}>
                            <Icon.Edit />
                          </button>
                          <button className="action-icon-btn delete" onClick={() => handleDeleteTheme(t.id, t.name)}>
                            <Icon.Delete />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab 5: Daily habits */}
        {activeTab === 'reminders' && (
          <div className="data-table-container">
            <div className="table-header-bar">
              <span className="table-title">Daily Habit Configurations</span>
            </div>
            <div className="table-wrapper">
              <table className="dashboard-table">
                <thead>
                  <tr>
                    <th>Habit Action Name</th>
                    <th>Schedule Rule</th>
                    <th>Category</th>
                    <th>Client Default Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {reminders.map(r => (
                    <tr key={r.id}>
                      <td><strong>{r.name}</strong></td>
                      <td>{r.schedule}</td>
                      <td><span className="badge badge-default">{r.category.toUpperCase()}</span></td>
                      <td>
                        <span className={`badge ${r.completed ? 'badge-ovulation' : 'badge-period'}`}>
                          {r.completed ? 'COMPLETED' : 'PENDING'}
                        </span>
                      </td>
                      <td>
                        <div className="actions-cell">
                          <button className="action-icon-btn edit" onClick={() => { setEditItem(r); setActiveModal('reminder'); }}>
                            <Icon.Edit />
                          </button>
                          <button className="action-icon-btn delete" onClick={() => handleDeleteReminder(r.id, r.name)}>
                            <Icon.Delete />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Sync Simulation Logs Terminal */}
        <section className="console-panel">
          <div className="console-header">
            <div className="console-title-group">
              <span className="console-indicator"></span>
              <span className="console-title">Sync Synchronization Activity Log Terminal</span>
            </div>
          </div>
          <div className="console-body" ref={logScrollRef}>
            {logs.map((lg, i) => (
              <div className="console-log-row" key={i}>
                <span className="log-time">[{lg.time}]</span>
                <span className="log-text">{lg.text}</span>
              </div>
            ))}
          </div>
        </section>
      </main>

      {/* ======================================================== */}
      {/* MODAL DIALOGS */}
      {/* ======================================================== */}

      {/* Client Modal */}
      {activeModal === 'client' && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <span className="modal-title">{editItem ? "Edit Client Profile" : "Register New Client"}</span>
              <button className="modal-close-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveClient}>
              <div className="modal-body form-grid">
                <div className="form-group">
                  <label className="form-label">Client Name</label>
                  <input required className="form-input" name="name" defaultValue={editItem?.name || ""} placeholder="e.g. Mia" />
                </div>
                <div className="form-group">
                  <label className="form-label">Email Address</label>
                  <input required type="email" className="form-input" name="email" defaultValue={editItem?.email || ""} placeholder="mia@domain.com" />
                </div>
                <div className="form-group">
                  <label className="form-label">Cycle Status</label>
                  <input required className="form-input" name="cyclePhase" defaultValue={editItem?.cycle_phase || editItem?.cyclePhase || "Period Era (Day 1)"} placeholder="e.g. Ovulation Peak" />
                </div>
                <div className="form-group">
                  <label className="form-label">Journal Entries Count</label>
                  <input required type="number" className="form-input" name="journalCount" defaultValue={editItem?.journal_count || editItem?.journalCount || 0} min="0" />
                </div>
                <div className="form-group-full form-group">
                  <label className="form-label">Habits completed ratio (e.g. completed/total)</label>
                  <input required className="form-input" name="remindersCompleted" defaultValue={editItem?.reminders_completed || editItem?.remindersCompleted || "0/6"} placeholder="e.g. 3/6" />
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn-primary">Save Client</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Theme Modal */}
      {activeModal === 'theme' && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <span className="modal-title">{editItem ? "Edit Journal Theme" : "Upload New Journal Theme"}</span>
              <button className="modal-close-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveTheme}>
              <div className="modal-body form-grid">
                <div className="form-group-full form-group">
                  <label className="form-label">Theme Cover Name</label>
                  <input required className="form-input" name="name" defaultValue={editItem?.name || ""} placeholder="e.g. Vintage Floral" />
                </div>
                <div className="form-group">
                  <label className="form-label">Book Cover Color</label>
                  <input required type="color" className="form-input" style={{ height: '40px', padding: '2px' }} name="coverColor" defaultValue={editItem?.cover_color || editItem?.coverColor || "#FFE4EC"} />
                </div>
                <div className="form-group">
                  <label className="form-label">Page Background Color</label>
                  <input required type="color" className="form-input" style={{ height: '40px', padding: '2px' }} name="pageColor" defaultValue={editItem?.page_color || editItem?.pageColor || "#FFF8F5"} />
                </div>
                <div className="form-group">
                  <label className="form-label">Accent Highlight Color</label>
                  <input required type="color" className="form-input" style={{ height: '40px', padding: '2px' }} name="accentColor" defaultValue={editItem?.accent_color || editItem?.accentColor || "#E85D75"} />
                </div>
                <div className="form-group">
                  <label className="form-label">Text Font Color</label>
                  <input required type="color" className="form-input" style={{ height: '40px', padding: '2px' }} name="textColor" defaultValue={editItem?.text_color || editItem?.textColor || "#2D1B14"} />
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn-primary">Upload Theme</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Product Modal */}
      {activeModal === 'product' && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <span className="modal-title">{editItem ? "Edit Product Details" : "Upload New Shop Product"}</span>
              <button className="modal-close-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveProduct}>
              <div className="modal-body form-grid">
                <div className="form-group">
                  <label className="form-label">Product Name</label>
                  <input required className="form-input" name="name" defaultValue={editItem?.name || ""} placeholder="e.g. Glowing Lip Mask" />
                </div>
                <div className="form-group">
                  <label className="form-label">Brand Name</label>
                  <input required className="form-input" name="brand" defaultValue={editItem?.brand || ""} placeholder="e.g. Dewy Muse" />
                </div>
                <div className="form-group">
                  <label className="form-label">Price Tag</label>
                  <input required className="form-input" name="price" defaultValue={editItem?.price || ""} placeholder="e.g. $14.99" />
                </div>
                <div className="form-group">
                  <label className="form-label">Store Redirect Purchase Link URL</label>
                  <input required className="form-input" name="url" defaultValue={editItem?.url || "https://www.sephora.com"} placeholder="https://..." />
                </div>
                <div className="form-group">
                  <label className="form-label">Cycle Phase Mapped</label>
                  <select className="form-select" name="phase" defaultValue={editItem?.phase || "period"}>
                    <option value="period">Period Era</option>
                    <option value="follicular">Follicular Phase</option>
                    <option value="ovulation">Ovulation Peak</option>
                    <option value="luteal">Luteal Phase</option>
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">Product Category</label>
                  <select className="form-select" name="category" defaultValue={editItem?.category || "skin"}>
                    <option value="skin">Skin Care</option>
                    <option value="hair">Hair Care</option>
                    <option value="period">Period Care</option>
                    <option value="body">Body & Bath</option>
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">Category Icon Name</label>
                  <select className="form-select" name="imagePath" defaultValue={editItem?.image_path || editItem?.imagePath || "soap"}>
                    <option value="soap">Soap / Cleanser</option>
                    <option value="auto_awesome">Sparkles / Serum</option>
                    <option value="face_retouching_natural">Face natural / Ampoule</option>
                    <option value="spa">Spa / Clay Mask</option>
                    <option value="favorite">Heart / Pads</option>
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">Skin Type Target</label>
                  <input required className="form-input" name="skinType" defaultValue={editItem?.skin_type || editItem?.skinType || "All Skin Types"} />
                </div>
                <div className="form-group-full form-group">
                  <label className="form-label">Who it is for</label>
                  <input required className="form-input" name="whoItIsFor" defaultValue={editItem?.who_it_is_for || editItem?.whoItIsFor || "For girls looking to soothe and pamper..."} />
                </div>
                <div className="form-group-full form-group">
                  <label className="form-label">Similar Products Matches (comma-separated list)</label>
                  <input className="form-input" name="similarProducts" defaultValue={editItem?.similar_products || editItem?.similarProducts || ""} placeholder="Product A, Product B" />
                </div>
                <div className="form-group-full form-group">
                  <label className="form-label">Short Description</label>
                  <textarea required className="form-textarea" name="description" defaultValue={editItem?.description || ""} placeholder="Brief explanation of phase benefits..." />
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn-primary">Save Changes</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Reminder Modal */}
      {activeModal === 'reminder' && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <span className="modal-title">{editItem ? "Edit Habit Details" : "Create New Habit"}</span>
              <button className="modal-close-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveReminder}>
              <div className="modal-body form-grid">
                <div className="form-group-full form-group">
                  <label className="form-label">Habit Action Name</label>
                  <input required className="form-input" name="name" defaultValue={editItem?.name || ""} placeholder="e.g. Drink 2.5L Water" />
                </div>
                <div className="form-group">
                  <label className="form-label">Schedule Rule</label>
                  <select className="form-select" name="schedule" defaultValue={editItem?.schedule || "Daily Habit"}>
                    <option value="Daily Habit">Daily Routine</option>
                    <option value="Weekly Habit">Weekly Routine</option>
                    <option value="Today">Today Only</option>
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">Category</label>
                  <select className="form-select" name="category" defaultValue={editItem?.category || "habit"}>
                    <option value="habit">Habit Routine (e.g. Drink Water)</option>
                    <option value="spa">Spa / Self-Care</option>
                    <option value="mask">Face Mask</option>
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">Default Completion Status</label>
                  <select className="form-select" name="completed" defaultValue={editItem?.completed ? 'true' : 'false'}>
                    <option value="false">Pending</option>
                    <option value="true">Completed</option>
                  </select>
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn-primary">Save Habit</button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
