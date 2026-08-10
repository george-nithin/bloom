'use client';
import React, { useState, useEffect } from 'react';
import { supabase } from '../lib/supabase';
import * as Icon from 'lucide-react';

export default function ClientDetails({ client, onClose }) {
  const [activeTab, setActiveTab] = useState('overview');
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState({
    profile: null,
    partner: null,
    journalsCount: 0,
    yogaStreak: 0,
    labReports: [],
    biomarkers: [],
    assessments: [],
    reminders: 0,
    savedProducts: [],
    periodLogs: [],
    cycleDays: [],
    moodLogs: [],
    medicineLogs: [],
    pregnancySessions: [],
    partnerCravings: [],
    partnerAppointments: [],
    partnerGifts: []
  });

  useEffect(() => {
    async function fetchData() {
      setLoading(true);
      try {
        const clientId = client.id;
        if (!clientId) return;

        // 1. Core Profile
        const { data: p } = await supabase.from('profiles').select('*').eq('id', clientId).single();
        
        // 2. Partner Connection
        const { data: conn } = await supabase.from('partner_pairings').select('*').or(`user_id.eq.${clientId},partner_id.eq.${clientId}`).limit(1);
        
        // 3. Activity Counts
        const { count: jCount } = await supabase.from('daily_logs').select('*', { count: 'exact', head: true }).eq('user_id', clientId).not('notes', 'is', null);
        const { count: yCount } = await supabase.from('yoga_session_logs').select('*', { count: 'exact', head: true }).eq('user_id', clientId);
        const { count: rCount } = await supabase.from('reminders_v2').select('*', { count: 'exact', head: true }).eq('user_id', clientId);
        
        // 4. Products & Assessments
        const { data: products } = await supabase.from('saved_products').select('*').eq('user_id', clientId).limit(5);
        const { data: aData } = await supabase.from('assessment_results').select('*').eq('user_id', clientId).limit(5);
        
        // 5. Medical & Labs
        const { data: lr } = await supabase.from('lab_report').select('*').eq('user_id', clientId).limit(5);
        const { data: lb } = await supabase.from('lab_biomarker').select('*').eq('user_id', clientId).limit(10);
        
        // 6. Cycle & Health Tracking
        const { data: periods } = await supabase.from('period_logs').select('*').eq('user_id', clientId).order('created_at', { ascending: false }).limit(5);
        const { data: dailyLogsData } = await supabase.from('daily_logs').select('*').eq('user_id', clientId).order('date', { ascending: false }).limit(20);
        const { data: journalsData } = await supabase.from('journals').select('*').eq('user_id', clientId).order('created_at', { ascending: false }).limit(10);
        const { data: cycles } = await supabase.from('cycle_days').select('*').eq('user_id', clientId).order('created_at', { ascending: false }).limit(5);
        const { data: meds } = await supabase.from('medicine_logs').select('*').eq('user_id', clientId).order('created_at', { ascending: false }).limit(5);
        
        // 7. Pregnancy
        const { data: preg } = await supabase.from('pregnancy_chapters').select('*').eq('user_id', clientId).order('created_at', { ascending: false }).limit(5);

        // 8. Partner Data
        let pCravings = [];
        let pAppointments = [];
        let pGifts = [];
        const partnerConnected = conn?.[0];
        
        if (partnerConnected) {
          // fetch cravings, appointments, gifts
          const { data: crav } = await supabase.from('partner_craving').select('*').eq('user_id', clientId).order('added_at', { ascending: false }).limit(5);
          const { data: apts } = await supabase.from('partner_appointment').select('*').eq('user_id', clientId).order('date_time', { ascending: false }).limit(5);
          const { data: gifts } = await supabase.from('sent_partner_gift').select('*').eq('user_id', clientId).order('sent_at', { ascending: false }).limit(5);
          
          pCravings = crav || [];
          pAppointments = apts || [];
          pGifts = gifts || [];
        }

        setData({
          profile: p || null,
          partner: partnerConnected || null,
          journalsCount: jCount || 0,
          yogaStreak: yCount || 0,
          reminders: rCount || 0,
          savedProducts: products || [],
          assessments: aData || [],
          labReports: lr || [],
          biomarkers: lb || [],
          periodLogs: periods || [],
          dailyLogs: dailyLogsData || [],
          journals: journalsData || [],
          cycleDays: cycles || [],
          medicineLogs: meds || [],
          pregnancySessions: preg || [],
          partnerCravings: pCravings,
          partnerAppointments: pAppointments,
          partnerGifts: pGifts
        });
      } catch (err) {
        console.error("Error fetching client details:", err);
      } finally {
        setLoading(false);
      }
    }
    fetchData();
  }, [client]);

  return (
    <div className="client-details-overlay">
      <div className="client-details-container">
        
        {/* Sidebar */}
        <div className="cd-sidebar">
          <div className="cd-back-btn" onClick={onClose}>
            <Icon.ArrowLeft size={16} /> Back to Clients
          </div>
          
          <div className="cd-profile-card">
            <div className="cd-avatar">
              {client.name ? client.name.charAt(0).toUpperCase() : 'U'}
            </div>
            <h2>{client.name || 'Unnamed Client'}</h2>
            <p className="cd-email">{client.email}</p>
            
            <div className="cd-badges">
              {data.profile?.is_subscribed ? (
                <span className="badge badge-follicular">Premium Subscriber</span>
              ) : (
                <span className="badge" style={{background: 'var(--border-strong)', color: 'var(--text-secondary)'}}>Free User</span>
              )}
              {data.partner && (
                <span className="badge" style={{background: 'var(--color-danger-bg)', color: 'var(--color-danger)'}}>Partner Connected</span>
              )}
            </div>
          </div>
          
          <div className="cd-quick-stats">
            <div className="stat-row">
              <span className="stat-label">Cycle Phase</span>
              <span className="stat-value">{client.cycle_phase || client.cyclePhase || 'Unknown'}</span>
            </div>
            <div className="stat-row">
              <span className="stat-label">Joined</span>
              <span className="stat-value">{client.joined_date || client.joinedDate || 'Recently'}</span>
            </div>
          </div>
        </div>

        {/* Main Content */}
        <div className="cd-main">
          <div className="cd-tabs">
            <button className={`cd-tab ${activeTab === 'overview' ? 'active' : ''}`} onClick={() => setActiveTab('overview')}>Overview</button>
            <button className={`cd-tab ${activeTab === 'cycle' ? 'active' : ''}`} onClick={() => setActiveTab('cycle')}>Cycle & Health</button>
            <button className={`cd-tab ${activeTab === 'pregnancy' ? 'active' : ''}`} onClick={() => setActiveTab('pregnancy')}>Pregnancy</button>
            <button className={`cd-tab ${activeTab === 'medical' ? 'active' : ''}`} onClick={() => setActiveTab('medical')}>Medical & Labs</button>
            <button className={`cd-tab ${activeTab === 'partner' ? 'active' : ''}`} onClick={() => setActiveTab('partner')}>Partner Journey</button>
          </div>

          <div className="cd-content-scroll">
            {loading ? (
              <div className="cd-loading">
                <Icon.Loader className="spin" size={24} />
                <p>Loading comprehensive profile...</p>
              </div>
            ) : (
              <>
                {/* OVERVIEW TAB */}
                {activeTab === 'overview' && (
                  <div className="cd-tab-panel">
                    <h3 className="panel-title">App Activity & Overview</h3>
                    <div className="metrics-grid">
                      <div className="metric-card">
                        <div className="metric-icon"><Icon.BookOpen size={20} /></div>
                        <div className="metric-data">
                          <div className="metric-val">{data.journalsCount}</div>
                          <div className="metric-label">Journals Written</div>
                        </div>
                      </div>
                      <div className="metric-card">
                        <div className="metric-icon"><Icon.Activity size={20} /></div>
                        <div className="metric-data">
                          <div className="metric-val">{data.yogaStreak}</div>
                          <div className="metric-label">Yoga Sessions</div>
                        </div>
                      </div>
                      <div className="metric-card">
                        <div className="metric-icon"><Icon.CheckCircle size={20} /></div>
                        <div className="metric-data">
                          <div className="metric-val">{data.reminders}</div>
                          <div className="metric-label">Habits Completed</div>
                        </div>
                      </div>
                    </div>
                    
                    <div className="panel-section">
                      <h4>Saved Products</h4>
                      {data.savedProducts.length > 0 ? (
                        <div className="list-group">
                          {data.savedProducts.map((p, i) => (
                            <div key={i} className="list-item">
                              <Icon.ShoppingBag size={16} color="var(--text-muted)" />
                              <div style={{flex: 1}}>
                                <strong>{p.product_id || p.name || 'Product Item'}</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>Saved recently</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No products saved yet.</p>
                      )}
                    </div>

                    <div className="panel-section">
                      <h4>Recent Assessments</h4>
                      {data.assessments.length > 0 ? (
                        <div className="list-group">
                          {data.assessments.map((a, i) => (
                            <div key={i} className="list-item">
                              <Icon.Clipboard size={16} color="var(--color-success)" />
                              <div style={{flex: 1}}>
                                <strong>{a.assessment_type || 'Health Assessment'}</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>Score: {a.score || 'N/A'}</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No assessments completed yet.</p>
                      )}
                    </div>
                  </div>
                )}

                {/* CYCLE & HEALTH TAB */}
                {activeTab === 'cycle' && (
                  <div className="cd-tab-panel">
                    <h3 className="panel-title">Menstrual Cycle & Health Tracking</h3>
                    
                    <div className="panel-section">
                      <h4>Menstrual Logs</h4>
                      {data.periodLogs.length > 0 ? (
                        <div className="list-group">
                          {data.periodLogs.map((p, i) => (
                            <div key={i} className="list-item">
                              <Icon.Droplets size={16} color="var(--color-danger)" />
                              <div style={{flex: 1}}>
                                <strong>Period Logged</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>{new Date(p.created_at).toLocaleDateString()}</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No menstrual logs available.</p>
                      )}
                    </div>

                    <div className="panel-section">
                      <h4>Health, Mood & Journals</h4>
                      <div className="metrics-grid">
                        <div className="metric-card">
                          <div className="metric-icon"><Icon.Smile size={20} /></div>
                          <div className="metric-data">
                            <div className="metric-val">{data.dailyLogs.filter(l => l.mood).length}</div>
                            <div className="metric-label">Recent Moods</div>
                          </div>
                        </div>
                        <div className="metric-card">
                          <div className="metric-icon"><Icon.BookOpen size={20} /></div>
                          <div className="metric-data">
                            <div className="metric-val">{data.dailyLogs.filter(l => l.notes && l.notes.length > 0).length}</div>
                            <div className="metric-label">Recent Journals</div>
                          </div>
                        </div>
                        <div className="metric-card">
                          <div className="metric-icon"><Icon.Pill size={20} /></div>
                          <div className="metric-data">
                            <div className="metric-val">{data.medicineLogs.length}</div>
                            <div className="metric-label">Medicine Logs</div>
                          </div>
                        </div>
                        </div>
                      </div>

                    <div className="panel-section">
                      <h4>Journal Entries</h4>
                      {data.journals && data.journals.length > 0 ? (
                        <div className="list-group">
                          {data.journals.map((j, i) => (
                            <div key={i} className="list-item" style={{alignItems: 'flex-start'}}>
                              <Icon.BookOpen size={16} color="var(--accent-lavender)" style={{marginTop: '4px'}} />
                              <div style={{flex: 1}}>
                                <strong>{j.title || 'Untitled Journal'}</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)', marginBottom: '4px'}}>
                                  {j.log_date || new Date(j.created_at).toLocaleDateString()} &middot; Mood: {j.emotion || 'N/A'}
                                </div>
                                {j.description && (
                                  <div style={{fontSize: '13px', color: 'var(--text-main)', marginTop: '4px', whiteSpace: 'pre-wrap'}}>
                                    {j.description}
                                  </div>
                                )}
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No journals written yet.</p>
                      )}
                    </div>
                  </div>
                )}

                {/* PREGNANCY TAB */}
                {activeTab === 'pregnancy' && (
                  <div className="cd-tab-panel">
                    <h3 className="panel-title">Pregnancy Journey</h3>
                    <div className="panel-section">
                      <h4>Pregnancy Logs & Chapters</h4>
                      {data.pregnancySessions.length > 0 ? (
                        <div className="list-group">
                          {data.pregnancySessions.map((p, i) => (
                            <div key={i} className="list-item">
                              <Icon.Baby size={16} color="var(--accent-lavender)" />
                              <div style={{flex: 1}}>
                                <strong>Week {p.week_number || p.week || '?'} Log</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>{new Date(p.created_at).toLocaleDateString()}</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No pregnancy tracking data logged.</p>
                      )}
                    </div>
                  </div>
                )}

                {/* MEDICAL TAB */}
                {activeTab === 'medical' && (
                  <div className="cd-tab-panel">
                    <h3 className="panel-title">Medical & Labs</h3>
                    
                    <div className="panel-section">
                      <h4>Lab Reports</h4>
                      {data.labReports.length > 0 ? (
                        <div className="list-group">
                          {data.labReports.map((r, i) => (
                            <div key={i} className="list-item">
                              <Icon.FileText size={16} />
                              <div style={{flex: 1}}>
                                <strong>{r.report_name || r.title || 'Lab Report'}</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>Status: {r.status || 'Processed'}</div>
                              </div>
                              <button className="btn btn-secondary" style={{padding: '4px 8px', fontSize: '11px'}}>View</button>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No lab reports uploaded.</p>
                      )}
                    </div>

                    <div className="panel-section">
                      <h4>Biomarkers</h4>
                      {data.biomarkers.length > 0 ? (
                        <div className="list-group">
                          {data.biomarkers.map((b, i) => (
                            <div key={i} className="list-item">
                              <Icon.Droplet size={16} color="var(--color-danger)" />
                              <div style={{flex: 1}}>
                                <strong>{b.biomarker_name || b.name || 'Biomarker'}</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>Value: {b.value || 'N/A'} {b.unit || ''}</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No biomarker data available.</p>
                      )}
                    </div>
                  </div>
                )}
                
                {/* PARTNER TAB */}
                {activeTab === 'partner' && (
                  <div className="cd-tab-panel">
                    <h3 className="panel-title">Partner Journey</h3>
                    
                    <div className="panel-section">
                      <h4>Partner Connection</h4>
                      <div className="list-group">
                        {data.partner ? (
                          <div className="list-item">
                            <Icon.Users size={16} color="var(--color-danger)" />
                            <div style={{flex: 1}}>
                              <strong>{data.partner.status === 'pending' ? 'Waiting for Partner' : 'Paired Partner'}</strong>
                              <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>
                                {data.partner.status === 'pending' 
                                  ? 'Invitation sent, pending acceptance.'
                                  : `Connected on ${new Date(data.partner.created_at).toLocaleDateString()}`
                                }
                              </div>
                            </div>
                          </div>
                        ) : (
                          <p className="empty-state">No partner connection initiated.</p>
                        )}
                      </div>
                    </div>
                    
                    <div className="panel-section">
                      <h4>Cravings Sent to Partner</h4>
                      {data.partnerCravings.length > 0 ? (
                        <div className="list-group">
                          {data.partnerCravings.map((c, i) => (
                            <div key={i} className="list-item">
                              <Icon.Heart size={16} color="var(--color-danger)" />
                              <div style={{flex: 1}}>
                                <strong>Craving: {c.title || c.food_name || 'Craving'}</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>{new Date(c.created_at).toLocaleDateString()}</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No cravings sent.</p>
                      )}
                    </div>

                    <div className="panel-section">
                      <h4>Shared Appointments</h4>
                      {data.partnerAppointments.length > 0 ? (
                        <div className="list-group">
                          {data.partnerAppointments.map((a, i) => (
                            <div key={i} className="list-item">
                              <Icon.Calendar size={16} color="var(--accent-lavender)" />
                              <div style={{flex: 1}}>
                                <strong>{a.title || 'Doctor Appointment'}</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>{new Date(a.date || a.created_at).toLocaleDateString()}</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No shared appointments.</p>
                      )}
                    </div>
                    
                    <div className="panel-section">
                      <h4>Gifts Sent</h4>
                      {data.partnerGifts.length > 0 ? (
                        <div className="list-group">
                          {data.partnerGifts.map((g, i) => (
                            <div key={i} className="list-item">
                              <Icon.Gift size={16} color="var(--text-primary)" />
                              <div style={{flex: 1}}>
                                <strong>Gift Item Sent</strong>
                                <div style={{fontSize: '12px', color: 'var(--text-muted)'}}>{new Date(g.created_at).toLocaleDateString()}</div>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="empty-state">No gifts sent.</p>
                      )}
                    </div>
                  </div>
                )}
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
