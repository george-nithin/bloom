"use client";

import React, { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import { supabase } from '../lib/supabase';
import { adminFetchJson } from '../lib/adminClient';
import ClientDetails from '../components/ClientDetails';
import { adminConfig } from '../components/adminConfig';
import DynamicAdminView from '../components/DynamicAdminView';
import InsightsManager from '../components/InsightsManager';

import { 
  LayoutDashboard, Users, ShoppingBag, BookOpen, CheckSquare, 
  Activity, ShieldAlert, HeartPulse, Search, Plus, Edit, Trash, X, Eye 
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
  External: () => <Activity size={12} />,
  Eye: () => <Eye size={14} />
};

// Whitelisted Admin Emails
const ADMIN_EMAILS = [
  'nithinikkara@gmail.com',
  'nancysatish23@gmail.com',
  'arcadegamer1994@gmail.com',
  'nancysatish1997@gmail.com',
  'rupyaapp@gmail.com'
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
  const [pregnancySessions, setPregnancySessions] = useState([]);
  const [weekDetails, setWeekDetails] = useState([]);
  const [weekDetailForm, setWeekDetailForm] = useState({
    week_number: '', fruit_size_name: '', fruit_emoji: '', baby_length_cm: '', baby_weight_g: '',
    overview: '', baby_development: '', mothers_body: '', hormones: '', nutrition: '',
    exercise: '', sleep: '', mental_health: '', sex_and_intimacy: '', lifestyle: '',
    medical_care: '', special_conditions: '', partner_tips: '',
    symptoms: '', checklist: '', shopping: '', red_flags: '', faq: '', myth_vs_fact: '', references: ''
  });
  const [weekDetailSaving, setWeekDetailSaving] = useState(false);
  const [articles, setArticles] = useState([]);
  const [articleModal, setArticleModal] = useState(false);
  const [editArticle, setEditArticle] = useState(null);
  const [articleForm, setArticleForm] = useState({
    title: '', description: '', content: '', hero_image_url: '',
    extra_images: '', category: '', is_published: false, order_index: 0,
    phase_pregnancy: false, phase_period: false, phase_postpartum: false, phase_general: true,
    products: []
  });
  const [articleSaving, setArticleSaving] = useState(false);
  const [pregnancyChapters, setPregnancyChapters] = useState([]);
  const [educationalGuides, setEducationalGuides] = useState([]);
  const [yogaSessions, setYogaSessions] = useState([]);
  const [yogaForm, setYogaForm] = useState({ name: '', description: '', media_url: '', audio_url: '', image_url: '', timer: 15, phases: [], category: '' });
  const [yogaSaving, setYogaSaving] = useState(false);

  const [premiumSessions, setPremiumSessions] = useState([]);
  const [premiumForm, setPremiumForm] = useState({ title: '', description: '', image_url: '', price: 0, is_active: true });
  const [activeAnalyticsClient, setActiveAnalyticsClient] = useState(null);
  const [clientAnalyticsData, setClientAnalyticsData] = useState(null);

  // New Yoga Expanded States
  const [yogaCategories, setYogaCategories] = useState([]);
  const [yogaCategoryForm, setYogaCategoryForm] = useState({ title: '', description: '', illustration: '', benefits: '' });
  const [yogaDailyPlans, setYogaDailyPlans] = useState([]);
  const [yogaDailyPlanForm, setYogaDailyPlanForm] = useState({ target_date: '', session_id: '' });
  const [yogaWeeklyChallenges, setYogaWeeklyChallenges] = useState([]);
  const [yogaWeeklyChallengeForm, setYogaWeeklyChallengeForm] = useState({ week_number: 1, day_number: 1, day_name: '', title: '', session_id: '', duration_minutes: 15, calories: 50, xp: 50 });
  const [pregnancyYogaWeeks, setPregnancyYogaWeeks] = useState([]);
  const [pregnancyYogaWeekForm, setPregnancyYogaWeekForm] = useState({ week_number: 1, title: '', baby_development: '', mother_tips: '', safety_notice: '', illustration: '', session_id: '' });
  
  // Tab for Yoga section
  const [activeYogaTab, setActiveYogaTab] = useState('sessions'); // sessions, categories, daily, weekly, pregnancy, poses, routines, goals, symptoms, phases, featured

  // Yoga V2 — new tables
  const [yogaPoses, setYogaPoses] = useState([]);
  const [yogaRoutines, setYogaRoutines] = useState([]);
  const [yogaGoals, setYogaGoals] = useState([]);
  const [yogaSymptoms, setYogaSymptoms] = useState([]);
  const [yogaPhaseCollections, setYogaPhaseCollections] = useState([]);
  const [yogaFeaturedCollections, setYogaFeaturedCollections] = useState([]);
  const [yogaPoseForm, setYogaPoseForm] = useState({ name: '', sanskrit: '', emoji: '🧘', difficulty: 'Beginner', duration_seconds: 60, category: '', body_focus: [], best_phase: [], benefits: [], avoid_if: [], steps: [], breathing: '', tips: '', modification: '', is_pregnancy_safe: false, is_period_safe: true });
  const [yogaRoutineForm, setYogaRoutineForm] = useState({ title: '', description: '', emoji: '🌿', duration_minutes: 10, difficulty: 'Beginner', best_phase: [], goal: '', category: '', is_pregnancy_safe: false, is_period_safe: true, is_featured: false });
  const [yogaGoalForm, setYogaGoalForm] = useState({ name: '', description: '', emoji: '🎯', category: 'wellness' });
  const [yogaSymptomForm, setYogaSymptomForm] = useState({ name: '', description: '', emoji: '💊', recommended_pose_ids: [], cycle_phases: [] });
  const [yogaPhaseForm, setYogaPhaseForm] = useState({ phase_name: '', title: '', subtitle: '', description: '', emoji: '🌙', color_hex: '#FF6B6B', goals: [], recommended_pose_ids: [], routine_ids: [] });
  const [yogaFeaturedForm, setYogaFeaturedForm] = useState({ title: '', subtitle: '', emoji: '⭐', color_hex: '#9D88E3', routine_ids: [], pose_ids: [], sort_order: 0 });


  // Simulation logs states
  const [analyticsEvents, setAnalyticsEvents] = useState([]);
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

  const handleExportScreenJson = (tableName, dataArray) => {
    addLog(`[EXPORT] Exporting ${tableName} records as JSON...`);
    const blob = new Blob([JSON.stringify(dataArray, null, 2)], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    // eslint-disable-next-line react-hooks/purity
    link.download = `${tableName}_export_${Date.now()}.json`;
    link.click();
    addLog(`[EXPORT] ${tableName} JSON downloaded successfully.`);
  };

  const handleImportScreenJson = async (e, tableName) => {
    const file = e.target.files?.[0];
    if (!file) return;
    addLog(`[IMPORT] Reading ${tableName} JSON file...`);
    const reader = new FileReader();
    reader.onload = async (event) => {
      try {
        const data = JSON.parse(event.target.result);
        if (Array.isArray(data) && data.length > 0) {
          addLog(`[IMPORT] Upserting ${data.length} records into ${tableName}...`);
          const { error } = await supabase.from(tableName).upsert(data);
          if (error) throw new Error(error.message);
          addLog(`[IMPORT] Successfully imported ${tableName}.`);
          fetchSupabaseData();
        }
      } catch (err) {
        addLog(`[IMPORT ERROR] Failed to import ${tableName}: ${err.message}`);
      }
    };
    reader.readAsText(file);
    e.target.value = ''; // reset input
  };

  const renderScreenExportImport = (tableName, dataArray) => (
    <div style={{ display: 'flex', gap: '8px', alignItems: 'center' }}>
      <button className="export-btn" style={{ margin: 0, padding: '6px 12px', fontSize: '12px' }} onClick={() => handleExportScreenJson(tableName, dataArray)}>Export JSON</button>
      <label className="import-btn" style={{ margin: 0, padding: '6px 12px', fontSize: '12px', cursor: 'pointer' }}>
        Import JSON
        <input type="file" accept=".json" onChange={(e) => handleImportScreenJson(e, tableName)} style={{ display: 'none' }} />
      </label>
    </div>
  );

  const getCurrentScreenData = () => {
    switch (activeTab) {
      case 'clients': return { tableName: 'profiles', dataArray: clients };
      case 'products': return { tableName: 'products', dataArray: products };
      case 'themes': return { tableName: 'journal_themes', dataArray: themes };
      case 'reminders': return { tableName: 'reminders', dataArray: reminders };
      case 'guides': return { tableName: 'educational_guides', dataArray: educationalGuides };
      case 'articles': return { tableName: 'articles', dataArray: articles };
      case 'weekdetails': return { tableName: 'pregnancy_week_details', dataArray: weekDetails };
      case 'pregnancyChapters': return { tableName: 'pregnancy_chapters', dataArray: pregnancyChapters };
      case 'premium': return { tableName: 'premium_sessions', dataArray: premiumSessions };
      case 'yoga':
        switch (activeYogaTab) {
          case 'sessions': return { tableName: 'yoga_sessions', dataArray: yogaSessions };
          case 'categories': return { tableName: 'yoga_categories', dataArray: yogaCategories };
          case 'daily': return { tableName: 'yoga_daily_plans', dataArray: yogaDailyPlans };
          case 'weekly': return { tableName: 'yoga_weekly_challenges', dataArray: yogaWeeklyChallenges };
          case 'pregnancy': return { tableName: 'pregnancy_yoga_weeks', dataArray: pregnancyYogaWeeks };
          default: return null;
        }
      default: return null;
    }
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

      const { data: pSessionsData, error: pSessionsErr } = await supabase
        .from('premium_sessions')
        .select('*');
      if (!pSessionsErr) setPremiumSessions(pSessionsData || []);

      const { data: sessData, error: sessErr } = await supabase
        .from('pregnancy_sessions')
        .select('*');
      if (!sessErr) setPregnancySessions(sessData || []);

      const { data: chapData, error: chapErr } = await supabase
        .from('pregnancy_chapters')
        .select('*');
      if (!chapErr) setPregnancyChapters(chapData || []);

      const { data: wdData, error: wdErr } = await supabase.from('pregnancy_week_details').select('*').order('week_number');
      if (!wdErr) setWeekDetails(wdData || []);

      const { data: artData, error: artErr } = await supabase.from('articles').select('*').order('order_index').order('created_at', { ascending: false });
      if (!artErr) setArticles(artData || []);

      const { data: guideData, error: guideErr } = await supabase
        .from('educational_guides')
        .select('*');
      if (!guideErr) setEducationalGuides(guideData || []);

      const { data: yogaData, error: yogaErr } = await supabase
        .from('yoga_sessions')
        .select('*');
      if (!yogaErr) setYogaSessions(yogaData || []);

      const { data: yCat, error: yCatErr } = await supabase.from('yoga_categories').select('*');
      if (!yCatErr) setYogaCategories(yCat || []);

      const { data: yDaily, error: yDailyErr } = await supabase.from('yoga_daily_plans').select('*').order('target_date', { ascending: false });
      if (!yDailyErr) setYogaDailyPlans(yDaily || []);

      const { data: yWeekly, error: yWeeklyErr } = await supabase.from('yoga_weekly_challenges').select('*').order('week_number').order('day_number');
      if (!yWeeklyErr) setYogaWeeklyChallenges(yWeekly || []);

      const { data: yPreg, error: yPregErr } = await supabase.from('pregnancy_yoga_weeks').select('*').order('week_number');
      if (!yPregErr) setPregnancyYogaWeeks(yPreg || []);

      // Yoga V2 — new tables (only fetch if tables exist, fail silently)
      const [posesRes, routinesRes, goalsRes, symptomsRes, phasesRes, featuredRes] = await Promise.allSettled([
        supabase.from('yoga_poses').select('*').order('name'),
        supabase.from('yoga_routines').select('*').order('title'),
        supabase.from('yoga_goals').select('*').order('sort_order'),
        supabase.from('yoga_symptoms').select('*').order('sort_order'),
        supabase.from('yoga_phase_collections').select('*').order('sort_order'),
        supabase.from('yoga_featured_collections').select('*').order('sort_order'),
      ]);
      if (posesRes.status === 'fulfilled' && !posesRes.value.error) setYogaPoses(posesRes.value.data || []);
      if (routinesRes.status === 'fulfilled' && !routinesRes.value.error) setYogaRoutines(routinesRes.value.data || []);
      if (goalsRes.status === 'fulfilled' && !goalsRes.value.error) setYogaGoals(goalsRes.value.data || []);
      if (symptomsRes.status === 'fulfilled' && !symptomsRes.value.error) setYogaSymptoms(symptomsRes.value.data || []);
      if (phasesRes.status === 'fulfilled' && !phasesRes.value.error) setYogaPhaseCollections(phasesRes.value.data || []);
      if (featuredRes.status === 'fulfilled' && !featuredRes.value.error) setYogaFeaturedCollections(featuredRes.value.data || []);

      const clientData = await adminFetchJson('/api/clients');
      setClients(clientData || []);

      const { data: anData, error: anErr } = await supabase
        .from('user_analytics')
        .select('*')
        .order('created_at', { ascending: false });
      if (!anErr) setAnalyticsEvents(anData || []);

      addLog(`[SYNC] Success. Products: ${prodData?.length}, Themes: ${themeData?.length}, Sessions: ${sessData?.length}, Analytics: ${anData?.length}`);
    } catch (err) {
      addLog(`[DATABASE ERROR] Failed to fetch: ${err.message || err}`);
    }
  };

  useEffect(() => {
    if (session && ADMIN_EMAILS.includes(session.user.email)) {
      fetchSupabaseData();
      
      // eslint-disable-next-line react-hooks/set-state-in-effect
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

  // Periodic user simulation loops removed (now using real data)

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
      weekDetails,
      articles,
      pregnancyChapters,
      educationalGuides,
      yogaSessions,
      yogaCategories,
      yogaDailyPlans,
      yogaWeeklyChallenges,
      pregnancyYogaWeeks,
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
        
        const upsertHelper = async (tableName, tableData, name) => {
          if (tableData && Array.isArray(tableData) && tableData.length > 0) {
            addLog(`[BACKUP] Upserting ${tableData.length} ${name} to Supabase...`);
            const { error } = await supabase.from(tableName).upsert(tableData);
            if (error) throw new Error(`Error upserting ${name}: ${error.message}`);
          }
        };

        await upsertHelper('journal_themes', data.themes, 'journal themes');
        await upsertHelper('products', data.products, 'products');
        await upsertHelper('reminders', data.reminders, 'daily habits');
        await upsertHelper('profiles', data.clients, 'profiles');
        await upsertHelper('pregnancy_week_details', data.weekDetails, 'pregnancy weeks');
        await upsertHelper('articles', data.articles, 'articles');
        await upsertHelper('pregnancy_chapters', data.pregnancyChapters, 'pregnancy chapters');
        await upsertHelper('educational_guides', data.educationalGuides, 'educational guides');
        await upsertHelper('yoga_categories', data.yogaCategories, 'yoga categories');
        await upsertHelper('yoga_sessions', data.yogaSessions, 'yoga sessions');
        await upsertHelper('yoga_daily_plans', data.yogaDailyPlans, 'yoga daily plans');
        await upsertHelper('yoga_weekly_challenges', data.yogaWeeklyChallenges, 'yoga weekly challenges');
        await upsertHelper('pregnancy_yoga_weeks', data.pregnancyYogaWeeks, 'pregnancy yoga weeks');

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

  const handleSaveYoga = async (e) => {
    e.preventDefault();
    setYogaSaving(true);
    try {
      const payload = {
        name: yogaForm.name,
        description: yogaForm.description || null,
        media_url: yogaForm.media_url || null,
        audio_url: yogaForm.audio_url || null,
        image_url: yogaForm.image_url || null,
        timer: parseInt(yogaForm.timer) || 15,
        phases: yogaForm.phases,
        category: yogaForm.category || 'General'
      };

      if (editItem) {
        const { error } = await supabase.from('yoga_sessions').update(payload).eq('id', editItem.id);
        if (error) throw error;
        addLog(`[DB] Updated Yoga Session: ${payload.name}`);
      } else {
        const { error } = await supabase.from('yoga_sessions').insert(payload);
        if (error) throw error;
        addLog(`[DB] Added Yoga Session: ${payload.name}`);
      }
      setActiveModal(null);
      fetchSupabaseData();
    } catch (err) {
      addLog(`[DB ERROR] Failed to save yoga session: ${err.message}`);
      alert(`Failed to save: ${err.message}`);
    } finally {
      setYogaSaving(false);
    }
  };

  const handleDeleteYoga = async (id, name) => {
    if (confirm(`Are you sure you want to delete yoga session: ${name}?`)) {
      const { error } = await supabase.from('yoga_sessions').delete().eq('id', id);
      if (error) {
        alert(`Error: ${error.message}`);
      } else {
        addLog(`[DB] Deleted Yoga Session: ${name}`);
        fetchSupabaseData();
      }
    }
  };

  const handleSaveYogaCategory = async (e) => {
    e.preventDefault();
    try {
      if (editItem) {
        const { error } = await supabase.from('yoga_categories').update(yogaCategoryForm).eq('id', editItem.id);
        if (error) throw error;
        addLog(`[DB] Updated Yoga Category: ${yogaCategoryForm.title}`);
      } else {
        const { error } = await supabase.from('yoga_categories').insert(yogaCategoryForm);
        if (error) throw error;
        addLog(`[DB] Added Yoga Category: ${yogaCategoryForm.title}`);
      }
      setActiveModal(null);
      fetchSupabaseData();
    } catch (err) {
      alert(`Failed to save: ${err.message}`);
    }
  };

  const handleDeleteYogaCategory = async (id, name) => {
    if (confirm(`Delete category: ${name}?`)) {
      const { error } = await supabase.from('yoga_categories').delete().eq('id', id);
      if (!error) { addLog(`[DB] Deleted Category: ${name}`); fetchSupabaseData(); }
    }
  };

  const handleSaveYogaDailyPlan = async (e) => {
    e.preventDefault();
    try {
      if (editItem) {
        const { error } = await supabase.from('yoga_daily_plans').update(yogaDailyPlanForm).eq('id', editItem.id);
        if (error) throw error;
        addLog(`[DB] Updated Daily Plan for: ${yogaDailyPlanForm.target_date}`);
      } else {
        const { error } = await supabase.from('yoga_daily_plans').insert(yogaDailyPlanForm);
        if (error) throw error;
        addLog(`[DB] Added Daily Plan for: ${yogaDailyPlanForm.target_date}`);
      }
      setActiveModal(null);
      fetchSupabaseData();
    } catch (err) {
      alert(`Failed to save: ${err.message}`);
    }
  };

  const handleDeleteYogaDailyPlan = async (id, date) => {
    if (confirm(`Delete daily plan for: ${date}?`)) {
      const { error } = await supabase.from('yoga_daily_plans').delete().eq('id', id);
      if (!error) { addLog(`[DB] Deleted Daily Plan: ${date}`); fetchSupabaseData(); }
    }
  };

  const handleSaveYogaWeeklyChallenge = async (e) => {
    e.preventDefault();
    try {
      if (editItem) {
        const { error } = await supabase.from('yoga_weekly_challenges').update(yogaWeeklyChallengeForm).eq('id', editItem.id);
        if (error) throw error;
        addLog(`[DB] Updated Weekly Challenge Day: ${yogaWeeklyChallengeForm.day_name}`);
      } else {
        const { error } = await supabase.from('yoga_weekly_challenges').insert(yogaWeeklyChallengeForm);
        if (error) throw error;
        addLog(`[DB] Added Weekly Challenge Day: ${yogaWeeklyChallengeForm.day_name}`);
      }
      setActiveModal(null);
      fetchSupabaseData();
    } catch (err) {
      alert(`Failed to save: ${err.message}`);
    }
  };

  const handleDeleteYogaWeeklyChallenge = async (id, title) => {
    if (confirm(`Delete challenge day: ${title}?`)) {
      const { error } = await supabase.from('yoga_weekly_challenges').delete().eq('id', id);
      if (!error) { addLog(`[DB] Deleted Challenge Day: ${title}`); fetchSupabaseData(); }
    }
  };

  const handleSavePregnancyYogaWeek = async (e) => {
    e.preventDefault();
    try {
      if (editItem) {
        const { error } = await supabase.from('pregnancy_yoga_weeks').update(pregnancyYogaWeekForm).eq('week_number', editItem.week_number);
        if (error) throw error;
        addLog(`[DB] Updated Pregnancy Week: ${pregnancyYogaWeekForm.week_number}`);
      } else {
        const { error } = await supabase.from('pregnancy_yoga_weeks').insert(pregnancyYogaWeekForm);
        if (error) throw error;
        addLog(`[DB] Added Pregnancy Week: ${pregnancyYogaWeekForm.week_number}`);
      }
      setActiveModal(null);
      fetchSupabaseData();
    } catch (err) {
      alert(`Failed to save: ${err.message}`);
    }
  };

  const handleDeletePregnancyYogaWeek = async (weekNum) => {
    if (confirm(`Delete pregnancy week ${weekNum}?`)) {
      const { error } = await supabase.from('pregnancy_yoga_weeks').delete().eq('week_number', weekNum);
      if (!error) { addLog(`[DB] Deleted Pregnancy Week: ${weekNum}`); fetchSupabaseData(); }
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

  const handleSavePremium = async (e) => {
    e.preventDefault();
    try {
      if (editItem) {
        await supabase.from('premium_sessions').update(premiumForm).eq('id', editItem.id);
        addLog(`[DB] Updated premium session: ${premiumForm.title}`);
      } else {
        await supabase.from('premium_sessions').insert(premiumForm);
        addLog(`[DB] Added premium session: ${premiumForm.title}`);
      }
      setActiveModal(null);
      fetchSupabaseData();
    } catch (err) {
      alert(`Error saving premium session: ${err.message}`);
    }
  };

  const handleDeletePremium = async (id, title) => {
    if (confirm(`Delete premium session "${title}"?`)) {
      const { error } = await supabase.from('premium_sessions').delete().eq('id', id);
      if (!error) { addLog(`[DB] Deleted premium session: ${title}`); fetchSupabaseData(); }
    }
  };

  const fetchClientAnalytics = async (client) => {
    setActiveAnalyticsClient(client);
    setClientAnalyticsData(null); // Loading state
    try {
      const [saved, purchased, journals, periods, pregnancies] = await Promise.all([
        supabase.from('saved_products').select('*, products(name, brand)').eq('user_id', client.id),
        supabase.from('purchased_products').select('*, products(name, brand)').eq('user_id', client.id),
        supabase.from('journals').select('id', { count: 'exact' }).eq('user_id', client.id),
        supabase.from('period_logs').select('id', { count: 'exact' }).eq('user_id', client.id),
        supabase.from('pregnancy_symptoms').select('id', { count: 'exact' }).eq('user_id', client.id)
      ]);
      setClientAnalyticsData({
        saved: saved.data || [],
        purchased: purchased.data || [],
        journals: journals.count || 0,
        periods: periods.count || 0,
        pregnancies: pregnancies.count || 0
      });
      setActiveTab('clientAnalytics');
    } catch (e) {
      console.error(e);
      setClientAnalyticsData({ error: e.message });
      setActiveTab('clientAnalytics');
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
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 16, marginBottom: '8px' }}>
            <img src="/logo.svg" alt="Bloom Logo" style={{ width: 48, height: 48, borderRadius: 8 }} />
            <h1 className="logo-text" style={{ fontSize: '48px', margin: 0 }}>Bloom</h1>
          </div>
          <h2 style={{ fontSize: '18px', fontWeight: '800', marginBottom: '12px' }}>Admin Database Portal</h2>
          <p style={{ color: 'var(--text-muted)', fontSize: '13px', lineHeight: '1.5', marginBottom: '28px' }}>
            A secure dashboard to modify skincare products catalog, upload hardcover templates, and manage client habits.
          </p>
          <button className="btn btn-primary" style={{ width: '100%', justifyContent: 'center', padding: '12px', fontSize: '14px' }} onClick={handleGoogleLogin}>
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
          <button className="btn btn-secondary" style={{ width: '100%' }} onClick={handleLogout}>
            Sign Out & Switch Account
          </button>
        </div>
      </div>
    );
  }

  // Render Dashboard panel for Whitelisted Admins
  
  // Group Admin Config — skip tables marked hidden
  const HIDDEN_TABLES = ['partner_craving','partner_appointment','partner_data','partner_connection','partner_pairings','partner_gift_item','sent_partner_gift'];
  const groupedConfig = Object.values(adminConfig).reduce((acc, conf) => {
    if (HIDDEN_TABLES.includes(conf.tableName)) return acc; // skip partner user-data tables
    const group = conf.group;
    if (!group) return acc; // skip ungrouped items too
    if (!acc[group]) acc[group] = [];
    acc[group].push(conf);
    return acc;
  }, {});

  return (
    <div className="dashboard-container">
      {/* Sidebar Navigation */}
      <aside className="sidebar-wrapper">
        <div className="sidebar-glass">
          <div className="sidebar-header" style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <img src="/logo.svg" alt="Bloom Logo" style={{ width: 28, height: 28, borderRadius: 6 }} />
            <span className="logo-text">Bloom</span>
            <span className="logo-badge">Admin</span>
          </div>
          
          <div className="nav-links-scroll">
            <div className="nav-group-label">Core App</div>
            
            <div className={`nav-item ${activeTab === 'overview' ? 'active' : ''}`} onClick={() => setActiveTab('overview')}>
              <Icon.Overview /> Overview
            </div>
            <div className={`nav-item ${activeTab === 'clients' ? 'active' : ''}`} onClick={() => setActiveTab('clients')}>
              <Icon.Client /> Client list
            </div>
            <div className={`nav-item ${activeTab === 'products' ? 'active' : ''}`} onClick={() => setActiveTab('products')}>
              <Icon.Product /> Product list
            </div>
            <div className={`nav-item ${activeTab === 'themes' ? 'active' : ''}`} onClick={() => setActiveTab('themes')}>
              <Icon.Theme /> Journal themes
            </div>
            <div className={`nav-item ${activeTab === 'reminders' ? 'active' : ''}`} onClick={() => setActiveTab('reminders')}>
              <Icon.Reminder /> Action Habits
            </div>
            <div className={`nav-item ${activeTab === 'guides' ? 'active' : ''}`} onClick={() => setActiveTab('guides')}>
              <Icon.Overview /> Educational Guides
            </div>
            <div className={`nav-item ${activeTab === 'weekdetails' ? 'active' : ''}`} onClick={() => setActiveTab('weekdetails')}>
              <Icon.Pregnancy /> Week Details
            </div>
            <div className={`nav-item ${activeTab === 'articles' ? 'active' : ''}`} onClick={() => setActiveTab('articles')}>
              <Icon.Product /> Articles
            </div>
            <div className={`nav-item ${activeTab === 'yoga' ? 'active' : ''}`} onClick={() => setActiveTab('yoga')}>
              <Icon.Reminder /> Yoga Sessions
            </div>
            <div className={`nav-item ${activeTab === 'premium' ? 'active' : ''}`} onClick={() => setActiveTab('premium')}>
              <Icon.Product /> Premium Sessions
            </div>
            <Link href="/stories" style={{ textDecoration: 'none', color: 'inherit' }}>
              <div className="nav-item">
                <Icon.Overview /> Daily Stories
              </div>
            </Link>
            <div className={`nav-item ${activeTab === 'analytics' ? 'active' : ''}`} onClick={() => setActiveTab('analytics')}>
              <Icon.Client /> Analytics
            </div>

            {Object.keys(groupedConfig).map(group => (
              <React.Fragment key={group}>
                <div className="nav-group-label">{group}</div>
                {groupedConfig[group].map((conf) => (
                  <div 
                    key={conf.tableName} 
                    className={`nav-item ${activeTab === conf.tableName ? 'active' : ''}`} 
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

          {/* Tab 1: Overview Panel */}
        {activeTab === 'overview' && (
          <div>
            <div className="stats-grid">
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

            {/* Quick Summary Tables */}
            <div className="premium-table-container">
              <div className="table-toolbar">
                <span style={{ fontSize: '14px', fontWeight: 600, color: 'var(--text-primary)' }}>Recent Registered Clients</span>
              </div>
              <div className="premium-table-wrapper">
                <table className="premium-table">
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
                        <td><strong>{c.journal_count || c.journalCount || 0} entries</strong> <span style={{ color: 'var(--accent-mint)', fontSize: '10px' }}>(Private)</span></td>
                        <td>{c.joined_date || c.joinedDate}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        )}

        {/* Tab Premium: Premium Sessions */}
        {activeTab === 'premium' && (
          <div className="premium-table-container">
            <div className="table-toolbar">
              <span style={{ fontSize: '14px', fontWeight: 600, color: 'var(--text-primary)' }}>Premium Sessions</span>
            </div>
            <div className="premium-table-wrapper">
              <table className="premium-table">
                <thead>
                  <tr>
                    <th>Cover</th>
                    <th>Title & Description</th>
                    <th>Price</th>
                    <th>Metrics</th>
                    <th>Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {premiumSessions.map(sess => (
                    <tr key={sess.id}>
                      <td>
                        {sess.image_url ? <img src={sess.image_url} alt="cover" style={{ width: 60, height: 60, borderRadius: 8, objectFit: 'cover' }} /> : <div style={{ width: 60, height: 60, background: '#eee', borderRadius: 8 }} />}
                      </td>
                      <td>
                        <strong>{sess.title}</strong>
                        <div style={{ color: 'var(--text-muted)', fontSize: '12px' }}>{sess.description?.substring(0, 50)}...</div>
                      </td>
                      <td>${sess.price}</td>
                      <td>
                        <div style={{ fontSize: '12px' }}>Clicks: {sess.page_clicks}</div>
                        <div style={{ fontSize: '12px' }}>Purchases: {sess.purchases}</div>
                      </td>
                      <td><span className={`badge ${sess.is_active ? 'badge-follicular' : 'badge-menstrual'}`}>{sess.is_active ? 'Active' : 'Inactive'}</span></td>
                      <td>
                        <div className="actions-cell">
                          <button className="action-icon-btn edit" onClick={() => { setEditItem(sess); setPremiumForm(sess); setActiveModal('premium'); }}>
                            <Icon.Edit />
                          </button>
                          <button className="action-icon-btn delete" onClick={() => handleDeletePremium(sess.id, sess.title)}>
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

        {/* Tab: Client Analytics Full Page */}
        {activeTab === 'clientAnalytics' && activeAnalyticsClient && (
          <div className="premium-table-container">
            <div className="table-toolbar" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <span style={{ fontSize: '14px', fontWeight: 600, color: 'var(--text-primary)' }}>Client Analytics: {activeAnalyticsClient.name}</span>
              <button className="btn btn-secondary" style={{ display: 'flex', alignItems: 'center', gap: '4px', padding: '4px 8px', fontSize: '12px' }} onClick={() => setActiveTab('clients')}>
                &larr; Back to Clients
              </button>
            </div>
            <div className="premium-table-wrapper" style={{ padding: '24px' }}>
              <div style={{ marginBottom: '24px', padding: '16px', background: 'var(--card-bg)', borderRadius: '8px', border: '1px solid var(--card-border)' }}>
                <h3 style={{ fontSize: '14px', marginBottom: '8px', color: 'var(--text-primary)' }}>Account Details</h3>
                <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '8px', fontSize: '13px', color: 'var(--text-muted)' }}>
                  <div><strong>Email:</strong> {activeAnalyticsClient.email}</div>
                  <div><strong>Joined Date:</strong> {activeAnalyticsClient.joined_date || activeAnalyticsClient.joinedDate}</div>
                  <div><strong>Cycle Phase:</strong> <span className="badge badge-follicular">{activeAnalyticsClient.cycle_phase || activeAnalyticsClient.cyclePhase}</span></div>
                  <div><strong>Reminders Completed:</strong> {activeAnalyticsClient.reminders_completed || activeAnalyticsClient.remindersCompleted}</div>
                </div>
              </div>

              {!clientAnalyticsData ? (
                <div style={{ textAlign: 'center', padding: '40px' }}>Loading analytics...</div>
              ) : clientAnalyticsData.error ? (
                <div style={{ color: 'red', textAlign: 'center', padding: '20px' }}>Error: {clientAnalyticsData.error}</div>
              ) : (
                <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: '16px' }}>
                  <div style={{ background: 'var(--card-bg)', padding: '16px', borderRadius: '8px', border: '1px solid var(--card-border)' }}>
                    <h3 style={{ fontSize: '14px', marginBottom: '12px', borderBottom: '1px solid var(--card-border)', paddingBottom: '8px' }}>Health Tracking</h3>
                    <div style={{ fontSize: '13px', marginBottom: '8px' }}><strong>Menstrual Logs:</strong> {clientAnalyticsData.periods}</div>
                    <div style={{ fontSize: '13px', marginBottom: '8px' }}><strong>Pregnancy Logs:</strong> {clientAnalyticsData.pregnancies}</div>
                    <div style={{ fontSize: '13px', marginBottom: '8px' }}><strong>Journals Created:</strong> {clientAnalyticsData.journals}</div>
                  </div>

                  <div style={{ background: 'var(--card-bg)', padding: '16px', borderRadius: '8px', border: '1px solid var(--card-border)' }}>
                    <h3 style={{ fontSize: '14px', marginBottom: '12px', borderBottom: '1px solid var(--card-border)', paddingBottom: '8px' }}>Purchased Products ({clientAnalyticsData.purchased.length})</h3>
                    {clientAnalyticsData.purchased.length === 0 ? <div style={{ fontSize: '12px', color: 'var(--text-muted)' }}>No purchases yet.</div> : (
                      <ul style={{ paddingLeft: '16px', fontSize: '13px', margin: 0, color: 'var(--text-muted)' }}>
                        {clientAnalyticsData.purchased.map(p => (
                          <li key={p.id}>{p.products?.name} ({p.products?.brand}) - ${p.price_at_purchase}</li>
                        ))}
                      </ul>
                    )}
                  </div>

                  <div style={{ background: 'var(--card-bg)', padding: '16px', borderRadius: '8px', border: '1px solid var(--card-border)', gridColumn: '1 / -1' }}>
                    <h3 style={{ fontSize: '14px', marginBottom: '12px', borderBottom: '1px solid var(--card-border)', paddingBottom: '8px' }}>Saved Products ({clientAnalyticsData.saved.length})</h3>
                    {clientAnalyticsData.saved.length === 0 ? <div style={{ fontSize: '12px', color: 'var(--text-muted)' }}>No saved products.</div> : (
                      <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
                        {clientAnalyticsData.saved.map(s => (
                          <span key={s.id} className="badge" style={{ background: 'rgba(255,107,107,0.1)', color: 'var(--accent-red)' }}>{s.products?.name}</span>
                        ))}
                      </div>
                    )}
                  </div>
                </div>
              )}
            </div>
          </div>
        )}

        {/* Tab 2: Clients list */}
        {activeTab === 'clients' && (
          <div className="premium-table-container">
            <div className="table-toolbar">
              <span style={{ fontSize: '14px', fontWeight: 600, color: 'var(--text-primary)' }}>Client Records Directory</span>
            </div>
            <div className="premium-table-wrapper">
              <table className="premium-table">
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
                        <strong>{c.journal_count || c.journalCount || 0} entries</strong>
                        <div style={{ color: 'var(--text-muted)', fontSize: '9px', fontStyle: 'italic', marginTop: '2px' }}>Content hidden (End-to-End Encrypted)</div>
                      </td>
                      <td>{c.reminders_completed || c.remindersCompleted} completed</td>
                      <td>{c.joined_date || c.joinedDate}</td>
                      <td>
                        <div className="actions-cell">
                          <button className="action-icon-btn" onClick={() => fetchClientAnalytics(c)} title="View Analytics">
                            <Icon.Overview />
                          </button>
                          <button className="action-icon-btn" onClick={() => { setEditItem(c); setActiveModal('clientDetails'); }} title="View Profile">
                            <Icon.Eye />
                          </button>
                          <button className="action-icon-btn edit" onClick={() => { setEditItem(c); setActiveModal('client'); }} title="Edit Client">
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
          <div className="premium-table-container">
            <div className="table-toolbar">
              <span style={{ fontSize: '14px', fontWeight: 600, color: 'var(--text-primary)' }}>Live Product Records</span>
            </div>
            <div className="premium-table-wrapper">
              <table className="premium-table">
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
          <div className="premium-table-container">
            <div className="table-toolbar">
              <span style={{ fontSize: '14px', fontWeight: 600, color: 'var(--text-primary)' }}>Hardcover Theme Styles</span>
            </div>
            <div className="premium-table-wrapper">
              <table className="premium-table">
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
          <div className="premium-table-container">
            <div className="table-toolbar">
              <span style={{ fontSize: '14px', fontWeight: 600, color: 'var(--text-primary)' }}>Daily Habit Configurations</span>
            </div>
            <div className="premium-table-wrapper">
              <table className="premium-table">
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

        {/* GUIDES TAB */}
        {activeTab === 'guides' && (
          <div className="premium-table-container fade-in">
            <div className="premium-table-wrapper">
              <table className="premium-table">
                <thead>
                  <tr>
                    <th>Title</th>
                    <th>Category</th>
                    <th>Created At</th>
                    <th className="text-right">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {educationalGuides.length === 0 ? (
                    <tr><td colSpan="4" className="text-center" style={{padding: '2rem', color: '#888'}}>No educational guides found</td></tr>
                  ) : (
                    educationalGuides.filter(g => g.title?.toLowerCase().includes(searchQuery.toLowerCase())).map(guide => (
                      <tr key={guide.id}>
                        <td className="font-medium" style={{fontWeight: 600}}>{guide.title}</td>
                        <td><span className="badge badge-blue">{guide.category}</span></td>
                        <td className="text-secondary">{new Date(guide.created_at).toLocaleDateString()}</td>
                        <td>
                          <div className="actions-cell">
                            <button className="action-icon-btn edit" onClick={() => { setEditItem(guide); setActiveModal('guide'); }}>
                              <Icon.Edit />
                            </button>
                            <button className="action-icon-btn delete" onClick={async () => {
                              if(confirm('Delete this guide?')) {
                                await supabase.from('educational_guides').delete().eq('id', guide.id);
                                addLog(`[DB] Deleted guide: ${guide.title}`);
                                fetchSupabaseData();
                              }
                            }}>
                              <Icon.Delete />
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* PREGNANCY WEEK DETAILS TAB */}
        {activeTab === 'weekdetails' && (
          <div className="premium-table-container fade-in">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px' }}>
              <h2 style={{ margin: 0, fontSize: '18px' }}>🍼 Pregnancy Week Details</h2>
              <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>{weekDetails.length} weeks with data</span>
            </div>

            {/* Week selector + quick status */}
            <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', marginBottom: '24px' }}>
              {Array.from({ length: 42 }, (_, i) => i + 1).map(w => {
                const hasData = weekDetails.some(d => d.week_number === w);
                const isSelected = parseInt(weekDetailForm.week_number) === w;
                return (
                  <button key={w} onClick={() => {
                    const existing = weekDetails.find(d => d.week_number === w);
                    if (existing) {
                      setWeekDetailForm({
                        week_number: String(w),
                        fruit_size_name: existing.fruit_size_name || '',
                        fruit_emoji: existing.fruit_emoji || '',
                        baby_length_cm: String(existing.baby_length_cm || ''),
                        baby_weight_g: String(existing.baby_weight_g || ''),
                        overview: existing.overview || '',
                        baby_development: existing.baby_development || '',
                        mothers_body: existing.mothers_body || '',
                        hormones: existing.hormones || '',
                        nutrition: existing.nutrition || '',
                        exercise: existing.exercise || '',
                        sleep: existing.sleep || '',
                        mental_health: existing.mental_health || '',
                        sex_and_intimacy: existing.sex_and_intimacy || '',
                        lifestyle: existing.lifestyle || '',
                        medical_care: existing.medical_care || '',
                        special_conditions: existing.special_conditions || '',
                        partner_tips: existing.partner_tips || '',
                        symptoms: JSON.stringify(existing.symptoms || [], null, 2),
                        checklist: JSON.stringify(existing.checklist || [], null, 2),
                        shopping: JSON.stringify(existing.shopping || [], null, 2),
                        red_flags: JSON.stringify(existing.red_flags || [], null, 2),
                        faq: JSON.stringify(existing.faq || [], null, 2),
                        myth_vs_fact: JSON.stringify(existing.myth_vs_fact || [], null, 2),
                        references: JSON.stringify(existing.references || [], null, 2),
                      });
                    } else {
                      setWeekDetailForm(prev => ({ ...prev, week_number: String(w), }));
                    }
                  }} style={{
                    padding: '6px 10px', borderRadius: '8px', border: `2px solid ${isSelected ? '#B07FD4' : hasData ? '#6BCB9B' : 'var(--card-border)'}`,
                    background: isSelected ? '#B07FD4' : hasData ? '#F0FFF6' : 'white',
                    color: isSelected ? 'white' : hasData ? '#2d7a2d' : 'var(--text-muted)',
                    cursor: 'pointer', fontSize: '12px', fontWeight: '600'
                  }}>
                    W{w}
                  </button>
                );
              })}
            </div>

            {/* Form */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px', marginBottom: '20px' }}>
              {[
                { key: 'week_number', label: 'Week Number (1-42)', type: 'number' },
                { key: 'fruit_size_name', label: 'Fruit Name (e.g. Avocado)' },
                { key: 'fruit_emoji', label: 'Fruit Emoji (e.g. 🥑)' },
                { key: 'baby_length_cm', label: 'Baby Length (cm)', type: 'number' },
                { key: 'baby_weight_g', label: 'Baby Weight (g)', type: 'number' },
              ].map(({ key, label, type }) => (
                <div key={key} className="form-group">
                  <label className="form-label">{label}</label>
                  <input className="form-input" type={type || 'text'} value={weekDetailForm[key]}
                    onChange={e => setWeekDetailForm(prev => ({ ...prev, [key]: e.target.value }))} />
                </div>
              ))}
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px', marginBottom: '20px' }}>
              {[
                'overview', 'baby_development', 'mothers_body', 'hormones',
                'nutrition', 'exercise', 'sleep', 'mental_health',
                'sex_and_intimacy', 'lifestyle', 'medical_care', 'special_conditions', 'partner_tips'
              ].map(key => (
                <div key={key} className="form-group">
                  <label className="form-label" style={{ textTransform: 'capitalize' }}>{key.replace(/_/g, ' ')}</label>
                  <textarea className="form-input" rows="4" style={{ resize: 'vertical' }}
                    value={weekDetailForm[key]}
                    onChange={e => setWeekDetailForm(prev => ({ ...prev, [key]: e.target.value }))} />
                </div>
              ))}
            </div>

            <div style={{ background: '#FFF9F0', borderRadius: '12px', padding: '16px', marginBottom: '20px' }}>
              <p style={{ margin: '0 0 12px', fontSize: '13px', color: '#B07FD4', fontWeight: '600' }}>
                📋 JSON Fields — enter as JSON arrays
              </p>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px' }}>
                {[
                  { key: 'symptoms', hint: '["Backache", "Heartburn"]' },
                  { key: 'checklist', hint: '["Schedule scan", "Take vitamins"]' },
                  { key: 'shopping', hint: '["Maternity pillow", "Nursing bras"]' },
                  { key: 'red_flags', hint: '["Heavy bleeding", "Severe headache"]' },
                  { key: 'faq', hint: '[{"q":"Question?","a":"Answer."}]' },
                  { key: 'myth_vs_fact', hint: '[{"myth":"...","fact":"..."}]' },
                  { key: 'references', hint: '[{"title":"...","url":"..."}]' },
                ].map(({ key, hint }) => (
                  <div key={key} className="form-group">
                    <label className="form-label" style={{ textTransform: 'capitalize' }}>{key.replace(/_/g, ' ')}</label>
                    <textarea className="form-input" rows="4" style={{ resize: 'vertical', fontFamily: 'monospace', fontSize: '12px' }}
                      placeholder={hint}
                      value={weekDetailForm[key]}
                      onChange={e => setWeekDetailForm(prev => ({ ...prev, [key]: e.target.value }))} />
                  </div>
                ))}
              </div>
            </div>

            <button className="export-btn" style={{ background: '#B07FD4', color: 'white', border: 'none', padding: '12px 32px', borderRadius: '12px', fontSize: '15px', fontWeight: '700', cursor: 'pointer' }}
              disabled={weekDetailSaving || !weekDetailForm.week_number}
              onClick={async () => {
                setWeekDetailSaving(true);
                const parseJsonSafe = (str, fallback) => { try { return JSON.parse(str || '[]'); } catch { return fallback; } };
                const payload = {
                  week_number: parseInt(weekDetailForm.week_number),
                  fruit_size_name: weekDetailForm.fruit_size_name || null,
                  fruit_emoji: weekDetailForm.fruit_emoji || null,
                  baby_length_cm: weekDetailForm.baby_length_cm ? parseFloat(weekDetailForm.baby_length_cm) : null,
                  baby_weight_g: weekDetailForm.baby_weight_g ? parseFloat(weekDetailForm.baby_weight_g) : null,
                  overview: weekDetailForm.overview || null,
                  baby_development: weekDetailForm.baby_development || null,
                  mothers_body: weekDetailForm.mothers_body || null,
                  hormones: weekDetailForm.hormones || null,
                  nutrition: weekDetailForm.nutrition || null,
                  exercise: weekDetailForm.exercise || null,
                  sleep: weekDetailForm.sleep || null,
                  mental_health: weekDetailForm.mental_health || null,
                  sex_and_intimacy: weekDetailForm.sex_and_intimacy || null,
                  lifestyle: weekDetailForm.lifestyle || null,
                  medical_care: weekDetailForm.medical_care || null,
                  special_conditions: weekDetailForm.special_conditions || null,
                  partner_tips: weekDetailForm.partner_tips || null,
                  symptoms: parseJsonSafe(weekDetailForm.symptoms, []),
                  checklist: parseJsonSafe(weekDetailForm.checklist, []),
                  shopping: parseJsonSafe(weekDetailForm.shopping, []),
                  red_flags: parseJsonSafe(weekDetailForm.red_flags, []),
                  faq: parseJsonSafe(weekDetailForm.faq, []),
                  myth_vs_fact: parseJsonSafe(weekDetailForm.myth_vs_fact, []),
                  references: parseJsonSafe(weekDetailForm.references, []),
                };
                const { error } = await supabase.from('pregnancy_week_details').upsert(payload, { onConflict: 'week_number' });
                if (error) {
                  addLog('[ERROR] Failed to save week detail: ' + error.message);
                } else {
                  addLog('[DB] Saved week ' + payload.week_number + ' details');
                  const { data } = await supabase.from('pregnancy_week_details').select('*').order('week_number');
                  setWeekDetails(data || []);
                }
                setWeekDetailSaving(false);
              }}>
              {weekDetailSaving ? 'Saving...' : `💾 Save Week ${weekDetailForm.week_number || '?'} Details`}
            </button>
          </div>
        )}

        {/* ARTICLES TAB */}
        {/* YOGA SESSIONS TAB */}
        {activeTab === 'yoga' && (
          <div className="tab-pane">
            <div style={{ display: 'flex', gap: '8px', marginBottom: '24px', flexWrap: 'wrap' }}>
              {[
                ['sessions', '🎬 Sessions'], ['categories', '📂 Categories'], ['daily', '📅 Daily Plans'],
                ['weekly', '📆 Weekly Challenge'], ['pregnancy', '🤰 Pregnancy'],
                ['poses', '🧘 Poses'], ['routines', '🌿 Routines'], ['goals', '🎯 Goals'],
                ['symptoms', '💊 Symptoms'], ['phases', '🌙 Phases'], ['featured', '⭐ Featured']
              ].map(([tab, label]) => (
                <button
                  key={tab}
                  className={`btn ${activeYogaTab === tab ? 'btn-primary' : 'btn-secondary'}`}
                  onClick={() => setActiveYogaTab(tab)}
                  style={{ fontSize: '12px' }}
                >
                  {label}
                </button>
              ))}
            </div>

            {activeYogaTab === 'sessions' && (
              <>
                <div className="table-toolbar">
                  <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Yoga Sessions ({yogaSessions.length})</h2>
                  <button className="btn btn-primary" onClick={() => {
                    setEditItem(null);
                    setYogaForm({ name: '', description: '', media_url: '', audio_url: '', image_url: '', timer: 15, phases: [], category: '' });
                    setActiveModal('yoga');
                  }}>
                    <Icon.Plus /> Add Session
                  </button>
                </div>
                <div className="premium-table-wrapper">
                  <table className="premium-table">
                    <thead>
                      <tr><th>Name</th><th>Category</th><th>Timer</th><th>Phases</th><th style={{ textAlign: 'right' }}>Actions</th></tr>
                    </thead>
                    <tbody>
                      {yogaSessions.map(session => (
                        <tr key={session.id}>
                          <td><strong>{session.name}</strong></td>
                          <td>{session.category || '-'}</td>
                          <td>{session.timer} min</td>
                          <td>{session.phases?.join(', ') || '-'}</td>
                          <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => {
                              setEditItem(session);
                              setYogaForm({ name: session.name || '', description: session.description || '', media_url: session.media_url || '', audio_url: session.audio_url || '', image_url: session.image_url || '', timer: session.timer || 15, phases: session.phases || [], category: session.category || '' });
                              setActiveModal('yoga');
                            }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={() => handleDeleteYoga(session.id, session.name)}><Icon.Delete /></button>
</div></td>
                        </tr>
                      ))}
                      {yogaSessions.length === 0 && (<tr><td colSpan="5" style={{ textAlign: 'center', padding: '32px' }}>No yoga sessions found.</td></tr>)}
                    </tbody>
                  </table>
                </div>
              </>
            )}

            {activeYogaTab === 'categories' && (
              <>
                <div className="table-toolbar">
                  <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Yoga Categories ({yogaCategories.length})</h2>
                  <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaCategoryForm({ title: '', description: '', illustration: '', benefits: '' }); setActiveModal('yogaCategory'); }}><Icon.Plus /> Add Category</button>
                </div>
                <div className="premium-table-wrapper">
                  <table className="premium-table">
                    <thead><tr><th>Icon</th><th>Title</th><th>Description</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                    <tbody>
                      {yogaCategories.map(cat => (
                        <tr key={cat.id}>
                          <td><span style={{ fontSize: '24px' }}>{cat.illustration}</span></td>
                          <td><strong>{cat.title}</strong></td>
                          <td>{cat.description}</td>
                          <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(cat); setYogaCategoryForm({ title: cat.title, description: cat.description, illustration: cat.illustration, benefits: cat.benefits }); setActiveModal('yogaCategory'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={() => handleDeleteYogaCategory(cat.id, cat.title)}><Icon.Delete /></button>
</div></td>
                        </tr>
                      ))}
                      {yogaCategories.length === 0 && (<tr><td colSpan="4" style={{ textAlign: 'center', padding: '32px' }}>No categories.</td></tr>)}
                    </tbody>
                  </table>
                </div>
              </>
            )}

            {activeYogaTab === 'daily' && (
              <>
                <div className="table-toolbar">
                  <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Daily Plans ({yogaDailyPlans.length})</h2>
                  <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaDailyPlanForm({ target_date: new Date().toISOString().split('T')[0], session_id: yogaSessions[0]?.id || '' }); setActiveModal('yogaDailyPlan'); }}><Icon.Plus /> Add Plan</button>
                </div>
                <div className="premium-table-wrapper">
                  <table className="premium-table">
                    <thead><tr><th>Date</th><th>Session</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                    <tbody>
                      {yogaDailyPlans.map(plan => (
                        <tr key={plan.id}>
                          <td><strong>{plan.target_date}</strong></td>
                          <td>{yogaSessions.find(s => s.id === plan.session_id)?.name || 'Unknown'}</td>
                          <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(plan); setYogaDailyPlanForm({ target_date: plan.target_date, session_id: plan.session_id }); setActiveModal('yogaDailyPlan'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={() => handleDeleteYogaDailyPlan(plan.id, plan.target_date)}><Icon.Delete /></button>
</div></td>
                        </tr>
                      ))}
                      {yogaDailyPlans.length === 0 && (<tr><td colSpan="3" style={{ textAlign: 'center', padding: '32px' }}>No daily plans.</td></tr>)}
                    </tbody>
                  </table>
                </div>
              </>
            )}

            {activeYogaTab === 'weekly' && (
              <>
                <div className="table-toolbar">
                  <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Weekly Challenges ({yogaWeeklyChallenges.length})</h2>
                  <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaWeeklyChallengeForm({ week_number: 1, day_number: 1, day_name: 'Monday', title: '', session_id: yogaSessions[0]?.id || '', duration_minutes: 15, calories: 50, xp: 50 }); setActiveModal('yogaWeeklyChallenge'); }}><Icon.Plus /> Add Day</button>
                </div>
                <div className="premium-table-wrapper">
                  <table className="premium-table">
                    <thead><tr><th>Week</th><th>Day</th><th>Title</th><th>Session</th><th>Rewards</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                    <tbody>
                      {yogaWeeklyChallenges.map(wc => (
                        <tr key={wc.id}>
                          <td><strong>Wk {wc.week_number}</strong></td>
                          <td>Day {wc.day_number} ({wc.day_name})</td>
                          <td>{wc.title}</td>
                          <td>{yogaSessions.find(s => s.id === wc.session_id)?.name || 'None'}</td>
                          <td>{wc.xp} XP | {wc.calories} cal</td>
                          <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(wc); setYogaWeeklyChallengeForm({ week_number: wc.week_number, day_number: wc.day_number, day_name: wc.day_name, title: wc.title, session_id: wc.session_id || '', duration_minutes: wc.duration_minutes, calories: wc.calories, xp: wc.xp }); setActiveModal('yogaWeeklyChallenge'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={() => handleDeleteYogaWeeklyChallenge(wc.id, wc.title)}><Icon.Delete /></button>
</div></td>
                        </tr>
                      ))}
                      {yogaWeeklyChallenges.length === 0 && (<tr><td colSpan="6" style={{ textAlign: 'center', padding: '32px' }}>No challenges.</td></tr>)}
                    </tbody>
                  </table>
                </div>
              </>
            )}

            {activeYogaTab === 'pregnancy' && (
              <>
                <div className="table-toolbar">
                  <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Pregnancy Weeks ({pregnancyYogaWeeks.length})</h2>
                  <button className="btn btn-primary" onClick={() => { setEditItem(null); setPregnancyYogaWeekForm({ week_number: 1, title: '', baby_development: '', mother_tips: '', safety_notice: '', illustration: '👶', session_id: '' }); setActiveModal('pregnancyYogaWeek'); }}><Icon.Plus /> Add Week</button>
                </div>
                <div className="premium-table-wrapper">
                  <table className="premium-table">
                    <thead><tr><th>Week</th><th>Title</th><th>Recommended Session</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                    <tbody>
                      {pregnancyYogaWeeks.map(pw => (
                        <tr key={pw.week_number}>
                          <td><strong>Week {pw.week_number}</strong></td>
                          <td>{pw.illustration} {pw.title}</td>
                          <td>{yogaSessions.find(s => s.id === pw.session_id)?.name || 'None'}</td>
                          <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(pw); setPregnancyYogaWeekForm({ week_number: pw.week_number, title: pw.title, baby_development: pw.baby_development, mother_tips: pw.mother_tips, safety_notice: pw.safety_notice, illustration: pw.illustration, session_id: pw.session_id || '' }); setActiveModal('pregnancyYogaWeek'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={() => handleDeletePregnancyYogaWeek(pw.week_number)}><Icon.Delete /></button>
</div></td>
                        </tr>
                      ))}
                      {pregnancyYogaWeeks.length === 0 && (<tr><td colSpan="4" style={{ textAlign: 'center', padding: '32px' }}>No pregnancy weeks.</td></tr>)}
                    </tbody>
                  </table>
                </div>
              </>
            )}
          {/* ── POSES SUB-TAB ── */}
          {activeYogaTab === 'poses' && (
            <>
              <div className="table-toolbar">
                <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Yoga Poses ({yogaPoses.length})</h2>
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaPoseForm({ name: '', sanskrit: '', emoji: '🧘', difficulty: 'Beginner', duration_seconds: 60, category: '', body_focus: [], best_phase: [], benefits: [], avoid_if: [], steps: [], breathing: '', tips: '', modification: '', is_pregnancy_safe: false, is_period_safe: true }); setActiveModal('yogaPose'); }}><Icon.Plus /> Add Pose</button>
              </div>
              <div className="premium-table-wrapper">
                <table className="premium-table">
                  <thead><tr><th>Emoji</th><th>Name</th><th>Sanskrit</th><th>Difficulty</th><th>Duration</th><th>Category</th><th>Phase</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                  <tbody>
                    {yogaPoses.map(p => (
                      <tr key={p.id}>
                        <td style={{ fontSize: '24px' }}>{p.emoji}</td>
                        <td><strong>{p.name}</strong></td>
                        <td style={{ color: 'var(--text-muted)', fontStyle: 'italic' }}>{p.sanskrit}</td>
                        <td><span className={`badge ${p.difficulty === 'Beginner' ? 'badge-follicular' : p.difficulty === 'Advanced' ? 'badge-menstrual' : 'badge-luteal'}`}>{p.difficulty}</span></td>
                        <td>{p.duration_seconds}s</td>
                        <td>{p.category}</td>
                        <td>{(p.best_phase || []).join(', ')}</td>
                        <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(p); setYogaPoseForm(p); setActiveModal('yogaPose'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={async () => { if (confirm(`Delete "${p.name}"?`)) { await adminFetchJson('/api/admin/catalog', { method: 'POST', body: { table: 'yoga_poses', operation: 'delete', id: p.id } }); setYogaPoses(prev => prev.filter(x => x.id !== p.id)); } }}><Icon.Delete /></button>
</div></td>
                      </tr>
                    ))}
                    {yogaPoses.length === 0 && <tr><td colSpan="8" style={{ textAlign: 'center', padding: '32px' }}>No poses yet. Run yoga_schema_v2.sql + yoga_seed_data.sql first.</td></tr>}
                  </tbody>
                </table>
              </div>
            </>
          )}

          {/* ── ROUTINES SUB-TAB ── */}
          {activeYogaTab === 'routines' && (
            <>
              <div className="table-toolbar">
                <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Yoga Routines ({yogaRoutines.length})</h2>
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaRoutineForm({ title: '', description: '', emoji: '🌿', duration_minutes: 10, difficulty: 'Beginner', best_phase: [], goal: '', category: '', is_pregnancy_safe: false, is_period_safe: true, is_featured: false }); setActiveModal('yogaRoutine'); }}><Icon.Plus /> Add Routine</button>
              </div>
              <div className="premium-table-wrapper">
                <table className="premium-table">
                  <thead><tr><th>Emoji</th><th>Title</th><th>Duration</th><th>Difficulty</th><th>Goal</th><th>Phase</th><th>Featured</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                  <tbody>
                    {yogaRoutines.map(r => (
                      <tr key={r.id}>
                        <td style={{ fontSize: '24px' }}>{r.emoji}</td>
                        <td><strong>{r.title}</strong><div style={{ color: 'var(--text-muted)', fontSize: '11px' }}>{r.category}</div></td>
                        <td>{r.duration_minutes} min</td>
                        <td><span className="badge badge-follicular">{r.difficulty}</span></td>
                        <td>{r.goal || '—'}</td>
                        <td style={{ fontSize: '11px' }}>{(r.best_phase || []).join(', ')}</td>
                        <td>{r.is_featured ? '⭐' : '—'}</td>
                        <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(r); setYogaRoutineForm(r); setActiveModal('yogaRoutine'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={async () => { if (confirm(`Delete "${r.title}"?`)) { await supabase.from('yoga_routines').delete().eq('id', r.id); setYogaRoutines(prev => prev.filter(x => x.id !== r.id)); } }}><Icon.Delete /></button>
</div></td>
                      </tr>
                    ))}
                    {yogaRoutines.length === 0 && <tr><td colSpan="8" style={{ textAlign: 'center', padding: '32px' }}>No routines yet. Run yoga_seed_data.sql first.</td></tr>}
                  </tbody>
                </table>
              </div>
            </>
          )}

          {/* ── GOALS SUB-TAB ── */}
          {activeYogaTab === 'goals' && (
            <>
              <div className="table-toolbar">
                <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Yoga Goals ({yogaGoals.length})</h2>
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaGoalForm({ name: '', description: '', emoji: '🎯', category: 'wellness' }); setActiveModal('yogaGoal'); }}><Icon.Plus /> Add Goal</button>
              </div>
              <div className="premium-table-wrapper">
                <table className="premium-table">
                  <thead><tr><th>Emoji</th><th>Name</th><th>Category</th><th>Description</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                  <tbody>
                    {yogaGoals.map(g => (
                      <tr key={g.id}>
                        <td style={{ fontSize: '24px' }}>{g.emoji}</td>
                        <td><strong>{g.name}</strong></td>
                        <td><span className="badge badge-follicular">{g.category}</span></td>
                        <td>{g.description}</td>
                        <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(g); setYogaGoalForm(g); setActiveModal('yogaGoal'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={async () => { if (confirm(`Delete "${g.name}"?`)) { await supabase.from('yoga_goals').delete().eq('id', g.id); setYogaGoals(prev => prev.filter(x => x.id !== g.id)); } }}><Icon.Delete /></button>
</div></td>
                      </tr>
                    ))}
                    {yogaGoals.length === 0 && <tr><td colSpan="5" style={{ textAlign: 'center', padding: '32px' }}>No goals yet. Run yoga_seed_data.sql first.</td></tr>}
                  </tbody>
                </table>
              </div>
            </>
          )}

          {/* ── SYMPTOMS SUB-TAB ── */}
          {activeYogaTab === 'symptoms' && (
            <>
              <div className="table-toolbar">
                <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Symptoms & Recommendations ({yogaSymptoms.length})</h2>
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaSymptomForm({ name: '', description: '', emoji: '💊', recommended_pose_ids: [], cycle_phases: [] }); setActiveModal('yogaSymptom'); }}><Icon.Plus /> Add Symptom</button>
              </div>
              <div className="premium-table-wrapper">
                <table className="premium-table">
                  <thead><tr><th>Emoji</th><th>Symptom</th><th>Common Phases</th><th>Recommended Poses</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                  <tbody>
                    {yogaSymptoms.map(s => (
                      <tr key={s.id}>
                        <td style={{ fontSize: '24px' }}>{s.emoji}</td>
                        <td><strong>{s.name}</strong><div style={{ color: 'var(--text-muted)', fontSize: '11px' }}>{s.description}</div></td>
                        <td style={{ fontSize: '11px' }}>{(s.cycle_phases || []).join(', ')}</td>
                        <td style={{ fontSize: '11px' }}>{(s.recommended_pose_ids || []).length} poses linked</td>
                        <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(s); setYogaSymptomForm(s); setActiveModal('yogaSymptom'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={async () => { if (confirm(`Delete "${s.name}"?`)) { await supabase.from('yoga_symptoms').delete().eq('id', s.id); setYogaSymptoms(prev => prev.filter(x => x.id !== s.id)); } }}><Icon.Delete /></button>
</div></td>
                      </tr>
                    ))}
                    {yogaSymptoms.length === 0 && <tr><td colSpan="5" style={{ textAlign: 'center', padding: '32px' }}>No symptoms yet. Run yoga_seed_data.sql first.</td></tr>}
                  </tbody>
                </table>
              </div>
            </>
          )}

          {/* ── PHASE COLLECTIONS SUB-TAB ── */}
          {activeYogaTab === 'phases' && (
            <>
              <div className="table-toolbar">
                <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Phase Collections ({yogaPhaseCollections.length})</h2>
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaPhaseForm({ phase_name: '', title: '', subtitle: '', description: '', emoji: '🌙', color_hex: '#FF6B6B', goals: [], recommended_pose_ids: [], routine_ids: [] }); setActiveModal('yogaPhase'); }}><Icon.Plus /> Add Phase</button>
              </div>
              <div className="premium-table-wrapper">
                <table className="premium-table">
                  <thead><tr><th>Emoji</th><th>Phase</th><th>Title</th><th>Goals</th><th>Poses</th><th>Routines</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                  <tbody>
                    {yogaPhaseCollections.map(p => (
                      <tr key={p.id}>
                        <td style={{ fontSize: '24px' }}>{p.emoji}</td>
                        <td><span className="badge" style={{ background: p.color_hex + '33', color: p.color_hex }}>{p.phase_name}</span></td>
                        <td><strong>{p.title}</strong><div style={{ color: 'var(--text-muted)', fontSize: '11px' }}>{p.subtitle}</div></td>
                        <td style={{ fontSize: '11px' }}>{(p.goals || []).join(', ')}</td>
                        <td>{(p.recommended_pose_ids || []).length} poses</td>
                        <td>{(p.routine_ids || []).length} routines</td>
                        <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(p); setYogaPhaseForm(p); setActiveModal('yogaPhase'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={async () => { if (confirm(`Delete "${p.phase_name}" collection?`)) { await supabase.from('yoga_phase_collections').delete().eq('id', p.id); setYogaPhaseCollections(prev => prev.filter(x => x.id !== p.id)); } }}><Icon.Delete /></button>
</div></td>
                      </tr>
                    ))}
                    {yogaPhaseCollections.length === 0 && <tr><td colSpan="7" style={{ textAlign: 'center', padding: '32px' }}>No phase collections yet. Run yoga_seed_data.sql first.</td></tr>}
                  </tbody>
                </table>
              </div>
            </>
          )}

          {/* ── FEATURED COLLECTIONS SUB-TAB ── */}
          {activeYogaTab === 'featured' && (
            <>
              <div className="table-toolbar">
                <h2 className="table-title" style={{fontSize: '16px', margin: 0}}>Featured Collections ({yogaFeaturedCollections.length})</h2>
                <button className="btn btn-primary" onClick={() => { setEditItem(null); setYogaFeaturedForm({ title: '', subtitle: '', emoji: '⭐', color_hex: '#9D88E3', routine_ids: [], pose_ids: [], sort_order: 0 }); setActiveModal('yogaFeatured'); }}><Icon.Plus /> Add Collection</button>
              </div>
              <div className="premium-table-wrapper">
                <table className="premium-table">
                  <thead><tr><th>Emoji</th><th>Title</th><th>Subtitle</th><th>Routines</th><th>Order</th><th style={{ textAlign: 'right' }}>Actions</th></tr></thead>
                  <tbody>
                    {yogaFeaturedCollections.map(f => (
                      <tr key={f.id}>
                        <td style={{ fontSize: '24px', background: f.color_hex + '22', borderRadius: '8px', padding: '4px 8px' }}>{f.emoji}</td>
                        <td><strong>{f.title}</strong></td>
                        <td style={{ color: 'var(--text-muted)' }}>{f.subtitle}</td>
                        <td>{(f.routine_ids || []).length} routines</td>
                        <td>{f.sort_order}</td>
                        <td><div className="actions-cell">
<button className="action-icon-btn edit" onClick={() => { setEditItem(f); setYogaFeaturedForm(f); setActiveModal('yogaFeatured'); }}><Icon.Edit /></button>
<button className="action-icon-btn delete" onClick={async () => { if (confirm(`Delete "${f.title}"?`)) { await supabase.from('yoga_featured_collections').delete().eq('id', f.id); setYogaFeaturedCollections(prev => prev.filter(x => x.id !== f.id)); } }}><Icon.Delete /></button>
</div></td>
                      </tr>
                    ))}
                    {yogaFeaturedCollections.length === 0 && <tr><td colSpan="6" style={{ textAlign: 'center', padding: '32px' }}>No featured collections yet. Run yoga_seed_data.sql first.</td></tr>}
                  </tbody>
                </table>
              </div>
            </>
          )}
          </div>
        )}

        {activeTab === 'articles' && (
          <div className="premium-table-container fade-in">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px' }}>
              <h2 style={{ margin: 0, fontSize: '18px' }}>📰 Articles & Guides</h2>
              <button className="btn btn-primary" onClick={() => {
                setEditArticle(null);
                setArticleForm({ title: '', description: '', content: '', hero_image_url: '', extra_images: '', category: '', is_published: false, order_index: 0, phase_pregnancy: false, phase_period: false, phase_postpartum: false, phase_general: true, products: [] });
                setArticleModal(true);
              }}>+ New Article</button>
            </div>
            <div className="premium-table-wrapper">
              <table className="premium-table">
                <thead>
                  <tr>
                    <th>Title</th>
                    <th>Category</th>
                    <th>Phases</th>
                    <th>Status</th>
                    <th className="text-right">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {articles.length === 0 ? (
                    <tr><td colSpan="5" className="text-center" style={{padding:'2rem',color:'#888'}}>No articles yet</td></tr>
                  ) : articles.map(art => (
                    <tr key={art.id}>
                      <td className="font-medium">{art.title}</td>
                      <td><span className="badge badge-blue">{art.category}</span></td>
                      <td>
                        {(art.phase || []).map(p => (
                          <span key={p} className="badge" style={{ marginRight: '4px', background: p==='pregnancy'?'#FFF3E8':p==='period'?'#FFE8EC':p==='postpartum'?'#E8FBF9':'#E8F9EE', color: p==='pregnancy'?'#FF9950':p==='period'?'#E85D75':p==='postpartum'?'#6BBFB5':'#6BCB9B' }}>{p}</span>
                        ))}
                      </td>
                      <td><span className={`badge ${art.is_published ? 'badge-green' : ''}`} style={{background: art.is_published ? '#E8F9EE' : '#f5f5f5', color: art.is_published ? '#6BCB9B' : '#999'}}>{art.is_published ? 'Published' : 'Draft'}</span></td>
                      <td>
                        <div className="action-btns">
                          <button className="action-icon-btn edit" onClick={() => {
                            const ph = art.phase || [];
                            setEditArticle(art);
                            setArticleForm({
                              title: art.title || '', description: art.description || '', content: art.content || '',
                              hero_image_url: art.hero_image_url || '',
                              extra_images: (art.extra_images || []).join('\n'),
                              category: art.category || '', is_published: art.is_published || false,
                              order_index: art.order_index || 0,
                              phase_pregnancy: ph.includes('pregnancy'), phase_period: ph.includes('period'),
                              phase_postpartum: ph.includes('postpartum'), phase_general: ph.includes('general'),
                              products: art.products || []
                            });
                            setArticleModal(true);
                          }}><Icon.Edit /></button>
                          <button className="action-icon-btn delete" onClick={async () => {
                            if(confirm('Delete this article?')) {
                              await supabase.from('articles').delete().eq('id', art.id);
                              setArticles(prev => prev.filter(a => a.id !== art.id));
                              addLog(`[DB] Deleted article: ${art.title}`);
                            }
                          }}><Icon.Delete /></button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {['insight_category','community_insight','insight_photo_card','insight_article','doctor_qna'].includes(activeTab) && (
          <InsightsManager supabase={supabase} initialTab={activeTab} />
        )}

        {adminConfig[activeTab] && !['insight_category','community_insight','insight_photo_card','insight_article','doctor_qna'].includes(activeTab) && (
          <DynamicAdminView config={adminConfig[activeTab]} supabase={supabase} />
        )}

        {activeTab === 'analytics' && (
          <div className="premium-table-container fade-in">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px' }}>
              <h2 style={{ margin: 0, fontSize: '18px' }}>📈 User Analytics & Engagement</h2>
            </div>
            
            <div style={{ display: 'flex', gap: '20px', marginBottom: '20px' }}>
              <div className="stat-card" style={{ flex: 1, background: '#F1E9FA', padding: '16px', borderRadius: '12px' }}>
                <h3 style={{ margin: 0, fontSize: '14px', color: '#666' }}>Total Events</h3>
                <p style={{ margin: '8px 0 0', fontSize: '24px', fontWeight: 'bold' }}>{analyticsEvents.length}</p>
              </div>
              <div className="stat-card" style={{ flex: 1, background: '#E8F9EE', padding: '16px', borderRadius: '12px' }}>
                <h3 style={{ margin: 0, fontSize: '14px', color: '#666' }}>Unique Users</h3>
                <p style={{ margin: '8px 0 0', fontSize: '24px', fontWeight: 'bold' }}>
                  {new Set(analyticsEvents.map(e => e.user_id)).size}
                </p>
              </div>
            </div>

            <div className="premium-table-wrapper">
              <table className="premium-table">
                <thead>
                  <tr>
                    <th>Date/Time</th>
                    <th>User ID</th>
                    <th>Event Type</th>
                    <th>Target</th>
                  </tr>
                </thead>
                <tbody>
                  {analyticsEvents.length === 0 ? (
                    <tr><td colSpan="4" className="text-center" style={{padding:'2rem',color:'#888'}}>No analytics data found.</td></tr>
                  ) : analyticsEvents.slice(0, 50).map(evt => (
                    <tr key={evt.id}>
                      <td style={{ fontSize: '12px' }}>{new Date(evt.created_at).toLocaleString()}</td>
                      <td style={{ fontSize: '12px', color: '#888' }}>{evt.user_id === 'anonymous' ? 'Anon' : evt.user_id.slice(0, 8) + '...'}</td>
                      <td><span className="badge badge-blue">{evt.event_type}</span></td>
                      <td className="font-medium">{evt.target_name || evt.target_id || '-'}</td>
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
        </div>
      </main>

      {/* ======================================================== */}
      {/* MODAL DIALOGS */}
      {/* ======================================================== */}

      {/* Premium Session Modal */}
      {activeModal === 'premium' && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <span className="modal-title">{editItem ? "Edit Premium Session" : "New Premium Session"}</span>
              <button className="modal-close-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSavePremium}>
              <div className="modal-body form-grid">
                <div className="form-group" style={{ gridColumn: '1 / -1' }}>
                  <label className="form-label">Session Title</label>
                  <input required className="form-input" value={premiumForm.title} onChange={e => setPremiumForm({...premiumForm, title: e.target.value})} />
                </div>
                <div className="form-group" style={{ gridColumn: '1 / -1' }}>
                  <label className="form-label">Description</label>
                  <textarea className="form-input" rows="3" value={premiumForm.description} onChange={e => setPremiumForm({...premiumForm, description: e.target.value})}></textarea>
                </div>
                <div className="form-group" style={{ gridColumn: '1 / -1' }}>
                  <label className="form-label">Cover Image URL</label>
                  <input className="form-input" value={premiumForm.image_url} onChange={e => setPremiumForm({...premiumForm, image_url: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="form-label">Price ($)</label>
                  <input type="number" step="0.01" className="form-input" value={premiumForm.price} onChange={e => setPremiumForm({...premiumForm, price: parseFloat(e.target.value)})} />
                </div>
                <div className="form-group">
                  <label className="form-label">Status</label>
                  <select className="form-input" value={premiumForm.is_active} onChange={e => setPremiumForm({...premiumForm, is_active: e.target.value === 'true'})}>
                    <option value="true">Active</option>
                    <option value="false">Inactive</option>
                  </select>
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Session</button>
              </div>
            </form>
          </div>
        </div>
      )}


      {/* Client Modal */}
      {activeModal === 'clientDetails' && <ClientDetails client={editItem} onClose={() => setActiveModal(null)} />}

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
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Client</button>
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
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Upload Theme</button>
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
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Changes</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Reminder Modal */}
            {/* Pregnancy Session Modal */}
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
                <label>Image URL</label>
                <input type="url" id="p_img" className="form-input" defaultValue={editItem?.image_url || ''} placeholder="https://..." />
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
                const image_url = document.getElementById('p_img').value;
                const payload = { title, category, description, image_url };
                
                if (editItem) {
                  await adminFetchJson('/api/admin/catalog', {
                    method: 'POST',
                    body: { table: 'pregnancy_sessions', operation: 'update', id: editItem.id, payload },
                  });
                  addLog(`[DB] Updated pregnancy session: ${title}`);
                } else {
                  await adminFetchJson('/api/admin/catalog', {
                    method: 'POST',
                    body: { table: 'pregnancy_sessions', operation: 'insert', payload },
                  });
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
      )}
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
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Habit</button>
              </div>
            </form>
          </div>
        </div>
      )}
      {activeModal === 'yoga' && (
        <div className="modal-overlay">
          <div className="modal-content fade-in" style={{maxWidth: '700px'}}>
            <div className="modal-header">
              <h2>{editItem ? 'Edit Yoga Session' : 'New Yoga Session'}</h2>
              <button className="icon-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveYoga}>
              <div className="modal-body form-grid">
                <div className="form-group">
                  <label className="form-label">Name *</label>
                  <input required className="form-input" value={yogaForm.name} onChange={e => setYogaForm(p => ({...p, name: e.target.value}))} placeholder="e.g. Morning Energy Flow" />
                </div>
                <div className="form-group">
                  <label className="form-label">Category</label>
                  <input className="form-input" value={yogaForm.category} onChange={e => setYogaForm(p => ({...p, category: e.target.value}))} placeholder="e.g. General" />
                </div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}>
                  <label className="form-label">Description</label>
                  <textarea className="form-input" rows="2" value={yogaForm.description} onChange={e => setYogaForm(p => ({...p, description: e.target.value}))} />
                </div>
                <div className="form-group">
                  <label className="form-label">Image URL</label>
                  <input className="form-input" type="url" value={yogaForm.image_url} onChange={e => setYogaForm(p => ({...p, image_url: e.target.value}))} placeholder="https://..." />
                </div>
                <div className="form-group">
                  <label className="form-label">Media URL (Video)</label>
                  <input className="form-input" type="url" value={yogaForm.media_url} onChange={e => setYogaForm(p => ({...p, media_url: e.target.value}))} placeholder="https://..." />
                </div>
                <div className="form-group">
                  <label className="form-label">Audio URL</label>
                  <input className="form-input" type="url" value={yogaForm.audio_url} onChange={e => setYogaForm(p => ({...p, audio_url: e.target.value}))} placeholder="https://..." />
                </div>
                <div className="form-group">
                  <label className="form-label">Timer (Minutes)</label>
                  <input className="form-input" type="number" required value={yogaForm.timer} onChange={e => setYogaForm(p => ({...p, timer: e.target.value}))} />
                </div>
                
                {/* Phase selector */}
                <div className="form-group" style={{ gridColumn: '1/-1' }}>
                  <label className="form-label">Applicable Phases</label>
                  <div style={{ display: 'flex', gap: '16px', flexWrap: 'wrap', marginTop: '8px' }}>
                    {[
                      { key: 'general', label: '💡 General', color: '#6BCB9B' },
                      { key: 'period', label: '🩸 Menstrual (Period)', color: '#E85D75' },
                      { key: 'follicular', label: '🌱 Follicular', color: '#8E94F2' },
                      { key: 'ovulation', label: '☀️ Ovulation', color: '#FF9950' },
                      { key: 'luteal', label: '🍂 Luteal', color: '#A071A3' },
                      { key: 'pregnancy', label: '🤰 Pregnancy', color: '#FF9950' },
                      { key: 'postpartum', label: '🍼 Postpartum', color: '#6BBFB5' },
                    ].map(({key, label, color}) => {
                      const isChecked = yogaForm.phases.includes(key);
                      return (
                        <label key={key} style={{ display: 'flex', alignItems: 'center', gap: '8px', cursor: 'pointer' }}>
                          <input type="checkbox" checked={isChecked} onChange={e => {
                            if (e.target.checked) {
                              setYogaForm(p => ({...p, phases: [...p.phases, key]}));
                            } else {
                              setYogaForm(p => ({...p, phases: p.phases.filter(ph => ph !== key)}));
                            }
                          }} />
                          <span style={{ fontWeight: 600, color }}>{label}</span>
                        </label>
                      );
                    })}
                  </div>
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary" disabled={yogaSaving}>{yogaSaving ? 'Saving...' : editItem ? 'Update Session' : 'Save Session'}</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {activeModal === 'yogaCategory' && (
        <div className="modal-overlay">
          <div className="modal-content fade-in" style={{maxWidth: '500px'}}>
            <div className="modal-header">
              <h2>{editItem ? 'Edit Category' : 'New Category'}</h2>
              <button className="icon-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveYogaCategory}>
              <div className="modal-body form-grid">
                <div className="form-group"><label className="form-label">Title *</label><input required className="form-input" value={yogaCategoryForm.title} onChange={e => setYogaCategoryForm(p => ({...p, title: e.target.value}))} /></div>
                <div className="form-group"><label className="form-label">Icon / Emoji</label><input className="form-input" value={yogaCategoryForm.illustration} onChange={e => setYogaCategoryForm(p => ({...p, illustration: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}><label className="form-label">Description</label><textarea className="form-input" value={yogaCategoryForm.description} onChange={e => setYogaCategoryForm(p => ({...p, description: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}><label className="form-label">Benefits</label><textarea className="form-input" value={yogaCategoryForm.benefits} onChange={e => setYogaCategoryForm(p => ({...p, benefits: e.target.value}))} /></div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Category</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {activeModal === 'yogaDailyPlan' && (
        <div className="modal-overlay">
          <div className="modal-content fade-in" style={{maxWidth: '400px'}}>
            <div className="modal-header">
              <h2>{editItem ? 'Edit Daily Plan' : 'New Daily Plan'}</h2>
              <button className="icon-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveYogaDailyPlan}>
              <div className="modal-body form-grid">
                <div className="form-group" style={{gridColumn: '1 / -1'}}><label className="form-label">Target Date *</label><input type="date" required className="form-input" value={yogaDailyPlanForm.target_date} onChange={e => setYogaDailyPlanForm(p => ({...p, target_date: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}>
                  <label className="form-label">Session *</label>
                  <select required className="form-input" value={yogaDailyPlanForm.session_id} onChange={e => setYogaDailyPlanForm(p => ({...p, session_id: e.target.value}))}>
                    <option value="">Select a Session</option>
                    {yogaSessions.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
                  </select>
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Plan</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {activeModal === 'yogaWeeklyChallenge' && (
        <div className="modal-overlay">
          <div className="modal-content fade-in" style={{maxWidth: '600px'}}>
            <div className="modal-header">
              <h2>{editItem ? 'Edit Challenge Day' : 'New Challenge Day'}</h2>
              <button className="icon-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSaveYogaWeeklyChallenge}>
              <div className="modal-body form-grid">
                <div className="form-group"><label className="form-label">Week Number *</label><input type="number" required className="form-input" value={yogaWeeklyChallengeForm.week_number} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, week_number: e.target.value}))} /></div>
                <div className="form-group"><label className="form-label">Day Number (1-7) *</label><input type="number" min="1" max="7" required className="form-input" value={yogaWeeklyChallengeForm.day_number} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, day_number: e.target.value}))} /></div>
                <div className="form-group"><label className="form-label">Day Name *</label><input required className="form-input" placeholder="e.g. Monday" value={yogaWeeklyChallengeForm.day_name} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, day_name: e.target.value}))} /></div>
                <div className="form-group"><label className="form-label">Title *</label><input required className="form-input" placeholder="e.g. Full Body Stretch" value={yogaWeeklyChallengeForm.title} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, title: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}>
                  <label className="form-label">Session *</label>
                  <select required className="form-input" value={yogaWeeklyChallengeForm.session_id} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, session_id: e.target.value}))}>
                    <option value="">Select a Session</option>
                    {yogaSessions.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
                  </select>
                </div>
                <div className="form-group"><label className="form-label">XP *</label><input type="number" required className="form-input" value={yogaWeeklyChallengeForm.xp} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, xp: e.target.value}))} /></div>
                <div className="form-group"><label className="form-label">Calories *</label><input type="number" required className="form-input" value={yogaWeeklyChallengeForm.calories} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, calories: e.target.value}))} /></div>
                <div className="form-group"><label className="form-label">Duration (min) *</label><input type="number" required className="form-input" value={yogaWeeklyChallengeForm.duration_minutes} onChange={e => setYogaWeeklyChallengeForm(p => ({...p, duration_minutes: e.target.value}))} /></div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Challenge Day</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {activeModal === 'pregnancyYogaWeek' && (
        <div className="modal-overlay">
          <div className="modal-content fade-in" style={{maxWidth: '700px'}}>
            <div className="modal-header">
              <h2>{editItem ? 'Edit Pregnancy Week' : 'New Pregnancy Week'}</h2>
              <button className="icon-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <form onSubmit={handleSavePregnancyYogaWeek}>
              <div className="modal-body form-grid">
                <div className="form-group"><label className="form-label">Week Number *</label><input type="number" required className="form-input" value={pregnancyYogaWeekForm.week_number} onChange={e => setPregnancyYogaWeekForm(p => ({...p, week_number: e.target.value}))} /></div>
                <div className="form-group"><label className="form-label">Illustration / Emoji</label><input className="form-input" value={pregnancyYogaWeekForm.illustration} onChange={e => setPregnancyYogaWeekForm(p => ({...p, illustration: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}><label className="form-label">Title *</label><input required className="form-input" value={pregnancyYogaWeekForm.title} onChange={e => setPregnancyYogaWeekForm(p => ({...p, title: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}>
                  <label className="form-label">Session</label>
                  <select className="form-input" value={pregnancyYogaWeekForm.session_id} onChange={e => setPregnancyYogaWeekForm(p => ({...p, session_id: e.target.value}))}>
                    <option value="">No specific session</option>
                    {yogaSessions.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
                  </select>
                </div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}><label className="form-label">Baby Development</label><textarea className="form-input" rows="2" value={pregnancyYogaWeekForm.baby_development} onChange={e => setPregnancyYogaWeekForm(p => ({...p, baby_development: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}><label className="form-label">Mother Tips</label><textarea className="form-input" rows="2" value={pregnancyYogaWeekForm.mother_tips} onChange={e => setPregnancyYogaWeekForm(p => ({...p, mother_tips: e.target.value}))} /></div>
                <div className="form-group" style={{gridColumn: '1 / -1'}}><label className="form-label">Safety Notice</label><textarea className="form-input" rows="2" value={pregnancyYogaWeekForm.safety_notice} onChange={e => setPregnancyYogaWeekForm(p => ({...p, safety_notice: e.target.value}))} /></div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn btn-secondary" onClick={() => setActiveModal(null)}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Week</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {activeModal === 'guide' && (
        <div className="modal-overlay">
          <div className="modal-content fade-in" style={{maxWidth: '800px'}}>
            <div className="modal-header">
              <h2>{editItem ? 'Edit Educational Guide' : 'New Educational Guide'}</h2>
              <button className="icon-btn" onClick={() => setActiveModal(null)}><Icon.Close /></button>
            </div>
            <div className="modal-body form-grid">
              <div className="form-group">
                <label>Title</label>
                <input type="text" id="g_title" defaultValue={editItem?.title || ''} placeholder="e.g. Understanding Your Body Rhythm" />
              </div>
              <div className="form-group">
                <label>Category</label>
                <input type="text" id="g_category" defaultValue={editItem?.category || 'Cycle Health'} placeholder="e.g. Cycle Health" />
              </div>
              <div className="form-group" style={{gridColumn: '1 / -1'}}>
                <label>Markdown Content</label>
                <textarea id="g_content" rows="15" defaultValue={editItem?.content || ''} style={{fontFamily: 'monospace'}}></textarea>
              </div>
            </div>
            <div className="modal-footer">
              <button className="secondary-btn" onClick={() => setActiveModal(null)}>Cancel</button>
              <button className="primary-btn" onClick={async () => {
                const title = document.getElementById('g_title').value;
                const category = document.getElementById('g_category').value;
                const content = document.getElementById('g_content').value;
                const payload = { title, category, content };
                
                if (editItem) {
                  await supabase.from('educational_guides').update(payload).eq('id', editItem.id);
                  addLog(`[DB] Updated guide: ${title}`);
                } else {
                  await supabase.from('educational_guides').insert(payload);
                  addLog(`[DB] Added guide: ${title}`);
                }
                setActiveModal(null);
                fetchSupabaseData();
              }}>
                {editItem ? 'Update Guide' : 'Save Guide'}
              </button>
            </div>
          </div>
        </div>
      )}
      {/* Article Modal */}
      {articleModal && (
        <div className="modal-overlay">
          <div className="modal-content" style={{ maxWidth: '760px', maxHeight: '90vh', overflowY: 'auto' }}>
            <div className="modal-header">
              <span className="modal-title">{editArticle ? 'Edit Article' : 'New Article'}</span>
              <button className="modal-close-btn" onClick={() => setArticleModal(false)}><Icon.Close /></button>
            </div>
            <form onSubmit={async (e) => {
              e.preventDefault();
              setArticleSaving(true);
              const phases = [];
              if (articleForm.phase_pregnancy) phases.push('pregnancy');
              if (articleForm.phase_period) phases.push('period');
              if (articleForm.phase_postpartum) phases.push('postpartum');
              if (articleForm.phase_general) phases.push('general');
              const extraImages = articleForm.extra_images.split('\n').map(s => s.trim()).filter(Boolean);
              const payload = {
                title: articleForm.title, description: articleForm.description || null,
                content: articleForm.content || null, hero_image_url: articleForm.hero_image_url || null,
                extra_images: extraImages, category: articleForm.category,
                phase: phases.length ? phases : ['general'],
                is_published: articleForm.is_published, order_index: parseInt(articleForm.order_index) || 0,
                products: articleForm.products
              };
              let err;
              if (editArticle) {
                ({ error: err } = await supabase.from('articles').update(payload).eq('id', editArticle.id));
              } else {
                ({ error: err } = await supabase.from('articles').insert(payload));
              }
              if (err) { addLog('[ERROR] ' + err.message); }
              else {
                addLog(`[DB] ${editArticle ? 'Updated' : 'Created'} article: ${payload.title}`);
                const { data } = await supabase.from('articles').select('*').order('order_index').order('created_at', { ascending: false });
                setArticles(data || []);
                setArticleModal(false);
              }
              setArticleSaving(false);
            }}>
              <div className="modal-body form-grid">
                <div className="form-group" style={{ gridColumn: '1/-1' }}>
                  <label className="form-label">Title *</label>
                  <input className="form-input" required value={articleForm.title} onChange={e => setArticleForm(p => ({...p, title: e.target.value}))} />
                </div>
                <div className="form-group" style={{ gridColumn: '1/-1' }}>
                  <label className="form-label">Short Description (shown on cards)</label>
                  <textarea className="form-input" rows="2" value={articleForm.description} onChange={e => setArticleForm(p => ({...p, description: e.target.value}))} />
                </div>
                <div className="form-group">
                  <label className="form-label">Category (section heading in app) *</label>
                  <input className="form-input" required value={articleForm.category} onChange={e => setArticleForm(p => ({...p, category: e.target.value}))} placeholder="e.g. Nutrition, Mental Health" />
                </div>
                <div className="form-group">
                  <label className="form-label">Hero Image URL</label>
                  <input className="form-input" type="url" value={articleForm.hero_image_url} onChange={e => setArticleForm(p => ({...p, hero_image_url: e.target.value}))} placeholder="https://..." />
                  {articleForm.hero_image_url && <img src={articleForm.hero_image_url} alt="preview" style={{ marginTop: '8px', height: '80px', borderRadius: '8px', objectFit: 'cover' }} onError={e => e.target.style.display='none'} />}
                </div>
                <div className="form-group" style={{ gridColumn: '1/-1' }}>
                  <label className="form-label">Full Content (Markdown supported)</label>
                  <textarea className="form-input" rows="10" style={{ fontFamily: 'monospace', fontSize: '13px' }} value={articleForm.content} onChange={e => setArticleForm(p => ({...p, content: e.target.value}))} placeholder="## Heading&#10;&#10;Your article content here..." />
                </div>
                <div className="form-group" style={{ gridColumn: '1/-1' }}>
                  <label className="form-label">Extra Image URLs (one per line)</label>
                  <textarea className="form-input" rows="3" value={articleForm.extra_images} onChange={e => setArticleForm(p => ({...p, extra_images: e.target.value}))} placeholder="https://image1.com&#10;https://image2.com" />
                </div>

                {/* Phase selector */}
                <div className="form-group" style={{ gridColumn: '1/-1' }}>
                  <label className="form-label">Show in Phases</label>
                  <div style={{ display: 'flex', gap: '16px', flexWrap: 'wrap', marginTop: '8px' }}>
                    {[
                      { key: 'phase_general', label: '💡 General', color: '#6BCB9B' },
                      { key: 'phase_period', label: '🩸 Period', color: '#E85D75' },
                      { key: 'phase_pregnancy', label: '🤰 Pregnancy', color: '#FF9950' },
                      { key: 'phase_postpartum', label: '🍼 Postpartum', color: '#6BBFB5' },
                    ].map(({key, label, color}) => (
                      <label key={key} style={{ display: 'flex', alignItems: 'center', gap: '8px', cursor: 'pointer' }}>
                        <input type="checkbox" checked={articleForm[key]} onChange={e => setArticleForm(p => ({...p, [key]: e.target.checked}))} />
                        <span style={{ fontWeight: 600, color }}>{label}</span>
                      </label>
                    ))}
                  </div>
                </div>

                {/* Products */}
                <div className="form-group" style={{ gridColumn: '1/-1' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '10px' }}>
                    <label className="form-label" style={{ margin: 0 }}>🛍️ Products (optional)</label>
                    <button type="button" style={{ fontSize: '12px', background: '#F0E8FF', color: '#B07FD4', border: 'none', padding: '4px 12px', borderRadius: '8px', cursor: 'pointer', fontWeight: 600 }}
                      onClick={() => setArticleForm(p => ({...p, products: [...p.products, { name: '', link: '', image_url: '' }]}))}>
                      + Add Product
                    </button>
                  </div>
                  {articleForm.products.map((prod, i) => (
                    <div key={i} style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr auto', gap: '8px', marginBottom: '10px', background: '#FAFAFA', padding: '12px', borderRadius: '10px' }}>
                      <input className="form-input" placeholder="Product Name" value={prod.name} onChange={e => { const ps = [...articleForm.products]; ps[i] = {...ps[i], name: e.target.value}; setArticleForm(p => ({...p, products: ps})); }} />
                      <input className="form-input" placeholder="Product Link URL" value={prod.link} onChange={e => { const ps = [...articleForm.products]; ps[i] = {...ps[i], link: e.target.value}; setArticleForm(p => ({...p, products: ps})); }} />
                      <input className="form-input" placeholder="Product Image URL" value={prod.image_url} onChange={e => { const ps = [...articleForm.products]; ps[i] = {...ps[i], image_url: e.target.value}; setArticleForm(p => ({...p, products: ps})); }} />
                      <button type="button" style={{ background: '#FFE8EC', color: '#E85D75', border: 'none', borderRadius: '8px', cursor: 'pointer', padding: '0 10px' }} onClick={() => setArticleForm(p => ({...p, products: p.products.filter((_, j) => j !== i)}))}>✕</button>
                    </div>
                  ))}
                </div>

                <div className="form-group">
                  <label className="form-label">Order Index</label>
                  <input className="form-input" type="number" value={articleForm.order_index} onChange={e => setArticleForm(p => ({...p, order_index: e.target.value}))} />
                </div>
                <div className="form-group" style={{ display: 'flex', alignItems: 'center', gap: '12px', paddingTop: '28px' }}>
                  <input type="checkbox" id="art_published" checked={articleForm.is_published} onChange={e => setArticleForm(p => ({...p, is_published: e.target.checked}))} />
                  <label htmlFor="art_published" style={{ fontWeight: 600, color: '#6BCB9B', cursor: 'pointer' }}>✅ Published (visible in app)</label>
                </div>
              </div>
              <div className="modal-footer">
                <button type="button" className="btn btn-secondary" onClick={() => setArticleModal(false)}>Cancel</button>
                <button type="submit" className="btn btn-primary" disabled={articleSaving}>{articleSaving ? 'Saving...' : editArticle ? 'Update Article' : 'Publish Article'}</button>
              </div>
            </form>
          </div>
        </div>
      )}

    </div>
  );
}
