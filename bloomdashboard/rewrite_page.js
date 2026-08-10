const fs = require('fs');
const file = '/Users/nithin/bloom/bloomdashboard/src/app/page.js';
let content = fs.readFileSync(file, 'utf8');

// 1. Replace Icons
const iconStart = content.indexOf('// Icons as SVG components');
const iconEnd = content.indexOf('// Whitelisted Admin Emails');
if (iconStart !== -1 && iconEnd !== -1) {
  const newIcons = `import { 
  LayoutDashboard, Users, ShoppingBag, BookOpen, CheckSquare, 
  Activity, ShieldAlert, HeartPulse, Search, Plus, Edit, Trash, X 
} from 'lucide-react';

const Icon = {
  Overview: () => <LayoutDashboard className="nav-icon-container" size={18} />,
  Client: () => <Users className="nav-icon-container" size={18} />,
  Product: () => <ShoppingBag className="nav-icon-container" size={18} />,
  Theme: () => <BookOpen className="nav-icon-container" size={18} />,
  Reminder: () => <CheckSquare className="nav-icon-container" size={18} />,
  Plus: () => <Plus size={14} />,
  Edit: () => <Edit size={14} />,
  Delete: () => <Trash size={14} />,
  Close: () => <X size={18} />,
  Search: () => <Search size={14} />,
  Pregnancy: () => <HeartPulse className="nav-icon-container" size={18} />,
  External: () => <Activity size={12} />
};

`;
  content = content.substring(0, iconStart) + newIcons + content.substring(iconEnd);
}

// 2. Rewrite Sidebar and Header
const layoutStart = content.indexOf('// Render Dashboard panel for Whitelisted Admins');
const layoutEnd = content.indexOf('{/* Tab 1: Overview Panel */}');

if (layoutStart !== -1 && layoutEnd !== -1) {
  const newLayout = `// Render Dashboard panel for Whitelisted Admins
  
  // Group Admin Config
  const groupedConfig = Object.values(adminConfig).reduce((acc, conf) => {
    const group = conf.group || 'Other';
    if (!acc[group]) acc[group] = [];
    acc[group].push(conf);
    return acc;
  }, {});

  return (
    <div className="dashboard-container">
      {/* Sidebar Navigation */}
      <aside className="sidebar-wrapper">
        <div className="sidebar-glass">
          <div className="sidebar-header">
            <span className="logo-text">Bloom</span>
            <span className="logo-badge">Admin</span>
          </div>
          
          <div className="nav-links-scroll">
            <div className="nav-group-label">Core App</div>
            
            <div className={\`nav-item \${activeTab === 'overview' ? 'active' : ''}\`} onClick={() => setActiveTab('overview')}>
              <Icon.Overview /> Overview
            </div>
            <div className={\`nav-item \${activeTab === 'clients' ? 'active' : ''}\`} onClick={() => setActiveTab('clients')}>
              <Icon.Client /> Client list
            </div>
            <div className={\`nav-item \${activeTab === 'products' ? 'active' : ''}\`} onClick={() => setActiveTab('products')}>
              <Icon.Product /> Product list
            </div>
            <div className={\`nav-item \${activeTab === 'themes' ? 'active' : ''}\`} onClick={() => setActiveTab('themes')}>
              <Icon.Theme /> Journal themes
            </div>
            <div className={\`nav-item \${activeTab === 'reminders' ? 'active' : ''}\`} onClick={() => setActiveTab('reminders')}>
              <Icon.Reminder /> Action Habits
            </div>
            <div className={\`nav-item \${activeTab === 'guides' ? 'active' : ''}\`} onClick={() => setActiveTab('guides')}>
              <Icon.Overview /> Educational Guides
            </div>
            <div className={\`nav-item \${activeTab === 'weekdetails' ? 'active' : ''}\`} onClick={() => setActiveTab('weekdetails')}>
              <Icon.Pregnancy /> Week Details
            </div>
            <div className={\`nav-item \${activeTab === 'articles' ? 'active' : ''}\`} onClick={() => setActiveTab('articles')}>
              <Icon.Product /> Articles
            </div>
            <div className={\`nav-item \${activeTab === 'yoga' ? 'active' : ''}\`} onClick={() => setActiveTab('yoga')}>
              <Icon.Reminder /> Yoga Sessions
            </div>
            <div className={\`nav-item \${activeTab === 'premium' ? 'active' : ''}\`} onClick={() => setActiveTab('premium')}>
              <Icon.Product /> Premium Sessions
            </div>
            <div className={\`nav-item \${activeTab === 'analytics' ? 'active' : ''}\`} onClick={() => setActiveTab('analytics')}>
              <Icon.Client /> Analytics
            </div>

            {Object.keys(groupedConfig).map(group => (
              <React.Fragment key={group}>
                <div className="nav-group-label">{group}</div>
                {groupedConfig[group].map((conf) => (
                  <div 
                    key={conf.tableName} 
                    className={\`nav-item \${activeTab === conf.tableName ? 'active' : ''}\`} 
                    onClick={() => setActiveTab(conf.tableName)}
                  >
                    <Activity className="nav-icon-container" size={16} /> {conf.title}
                  </div>
                ))}
              </React.Fragment>
            ))}
          </div>

          <div className="sidebar-footer">
            <div className="user-profile-btn" onClick={handleLogout}>
              <div className="user-avatar">{session.user.email.substring(0, 2).toUpperCase()}</div>
              <div className="user-info">
                <div className="user-name">{session.user.email}</div>
                <div className="user-role">Sign Out</div>
              </div>
            </div>
          </div>
        </div>
      </aside>

      {/* Main Panel Content */}
      <main className="main-content">
        <header className="top-header">
          <div className="breadcrumb">
            Admin / <span className="breadcrumb-active" style={{textTransform: 'capitalize'}}>{activeTab.replace('_', ' ')}</span>
          </div>
          <div className="header-actions">
             <div className="search-mockup">
                <Search size={14} />
                <span style={{flex: 1}}>Global Search...</span>
                <span className="cmd-k">⌘K</span>
             </div>
          </div>
        </header>

        <div className="page-container">
          {getCurrentScreenData() && (
            <div style={{ display: 'flex', justifyContent: 'flex-end', paddingBottom: '16px' }}>
              {renderScreenExportImport(getCurrentScreenData().tableName, getCurrentScreenData().dataArray)}
            </div>
          )}
          
          {/* Page Header */}
          <div className="page-header">
            <div className="page-title">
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
                  <h1>Habit Reminders</h1>
                  <p>Manage daily routines and tracking tasks.</p>
                </>
              )}
              {activeTab === 'guides' && (
                <>
                  <h1>Educational Guides</h1>
                  <p>Manage content like the Body Rhythm guide.</p>
                </>
              )}
              {activeTab === 'premium' && (
                <>
                  <h1>Premium Sessions</h1>
                  <p>Manage locked premium content and track conversion metrics.</p>
                </>
              )}
            </div>
            
            <div className="top-actions" style={{display: 'flex', gap: '8px'}}>
              {activeTab === 'clients' && (
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setActiveModal('client'); }}>
                  <Icon.Plus /> Add Client
                </button>
              )}
              {activeTab === 'products' && (
                <>
                  <div className="search-input-wrapper">
                    <span className="search-icon-inside"><Icon.Search /></span>
                    <input 
                      className="form-input"
                      style={{paddingLeft: '32px'}}
                      type="text" 
                      placeholder="Search product name/brand..." 
                      value={searchQuery}
                      onChange={(e) => setSearchQuery(e.target.value)}
                    />
                  </div>
                  <select className="form-select" value={phaseFilter} onChange={(e) => setPhaseFilter(e.target.value)}>
                    <option value="all">All Cycle Phases</option>
                    <option value="period">Period Era</option>
                    <option value="follicular">Follicular Phase</option>
                    <option value="ovulation">Ovulation Peak</option>
                    <option value="luteal">Luteal Phase</option>
                  </select>
                  <button className="btn btn-primary" onClick={() => { setEditItem(null); setActiveModal('product'); }}>
                    <Icon.Plus /> Upload Product
                  </button>
                </>
              )}
              {activeTab === 'themes' && (
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setActiveModal('theme'); }}>
                  <Icon.Plus /> Upload Theme
                </button>
              )}
              {activeTab === 'reminders' && (
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setActiveModal('reminder'); }}>
                  <Icon.Plus /> New Habit
                </button>
              )}
              {activeTab === 'guides' && (
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setActiveModal('guide'); }}>
                  <Icon.Plus /> New Guide
                </button>
              )}
              {activeTab === 'premium' && (
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setPremiumForm({ title: '', description: '', image_url: '', price: 0, is_active: true }); setActiveModal('premium'); }}>
                  <Icon.Plus /> New Premium Session
                </button>
              )}
            </div>
          </div>

          `;
  
  content = content.substring(0, layoutStart) + newLayout + content.substring(layoutEnd);
}

// 3. Overview Grid Cards
const overviewStart = content.indexOf('<div className="stats-grid">');
const overviewEnd = content.indexOf('{/* Quick Summary Tables */}');
if (overviewStart !== -1 && overviewEnd !== -1) {
  const newOverview = `<div className="stats-grid">
              <div className="premium-stat-card">
                <div className="stat-header">
                  <span className="stat-title">Total clients</span>
                  <div className="stat-icon"><Users size={18} /></div>
                </div>
                <span className="stat-val">{clients.length}</span>
                <div className="stat-footer">
                  <span className="trend-badge trend-up">+12%</span>
                  <span className="stat-desc">Active cycle sync members</span>
                </div>
              </div>
              
              <div className="premium-stat-card">
                <div className="stat-header">
                  <span className="stat-title">Catalog products</span>
                  <div className="stat-icon"><ShoppingBag size={18} /></div>
                </div>
                <span className="stat-val">{products.length}</span>
                <div className="stat-footer">
                  <span className="trend-badge trend-up">+5%</span>
                  <span className="stat-desc">Active beauty items</span>
                </div>
              </div>
              
              <div className="premium-stat-card">
                <div className="stat-header">
                  <span className="stat-title">Journal themes</span>
                  <div className="stat-icon"><BookOpen size={18} /></div>
                </div>
                <span className="stat-val">{themes.length}</span>
                <div className="stat-footer">
                  <span className="trend-badge trend-down">-2%</span>
                  <span className="stat-desc">Book cover layouts</span>
                </div>
              </div>
              
              <div className="premium-stat-card">
                <div className="stat-header">
                  <span className="stat-title">Active habits</span>
                  <div className="stat-icon"><CheckSquare size={18} /></div>
                </div>
                <span className="stat-val">{reminders.length}</span>
                <div className="stat-footer">
                  <span className="trend-badge trend-up">+24%</span>
                  <span className="stat-desc">Reminders pushed daily</span>
                </div>
              </div>
            </div>

            `;
  content = content.substring(0, overviewStart) + newOverview + content.substring(overviewEnd);
}

fs.writeFileSync(file, content);
console.log('Successfully updated page.js');
