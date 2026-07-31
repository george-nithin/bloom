-- ============================================================================
-- BLOOM APP MASTER SUPABASE DATABASE SCHEMA
-- Execute this script in your Supabase SQL Editor to provision all required tables,
-- row-level security (RLS) policies, indexes, and initial configuration.
-- ============================================================================

-- Enable UUID extension if not enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ----------------------------------------------------------------------------
-- 1. PROFILES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
    id TEXT PRIMARY KEY,
    name TEXT,
    email TEXT,
    dob DATE,
    height NUMERIC,
    weight NUMERIC,
    cy_len INTEGER DEFAULT 28,
    p_len INTEGER DEFAULT 5,
    cycle_phase TEXT,
    journal_count INTEGER DEFAULT 0,
    reminders_completed TEXT,
    joined_date DATE DEFAULT CURRENT_DATE,
    is_pregnant BOOLEAN DEFAULT FALSE,
    pregnancy_start_date TIMESTAMP WITH TIME ZONE,
    is_postpartum BOOLEAN DEFAULT FALSE,
    postpartum_start_date TIMESTAMP WITH TIME ZONE,
    trying_to_conceive BOOLEAN DEFAULT TRUE,
    stress_level INTEGER DEFAULT 2,
    xp INTEGER DEFAULT 0,
    level INTEGER DEFAULT 1,
    total_xp INTEGER DEFAULT 0,
    gems INTEGER DEFAULT 0,
    unlocked_achievements JSONB DEFAULT '[]'::jsonb,
    achievement_progress JSONB DEFAULT '{}'::jsonb,
    journal_theme_id TEXT DEFAULT 'coquette',
    journal_bg_image TEXT,
    notifications_enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
CREATE POLICY "Users can view their own profile" ON public.profiles
    FOR SELECT USING (auth.uid()::text = id::text);

DROP POLICY IF EXISTS "Users can insert/update their own profile" ON public.profiles;
CREATE POLICY "Users can insert/update their own profile" ON public.profiles
    FOR ALL USING (auth.uid()::text = id::text);


-- ----------------------------------------------------------------------------
-- 2. PERIOD LOGS / CYCLES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.period_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    period_length INTEGER,
    cycle_length INTEGER,
    is_irregular BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.period_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own period logs" ON public.period_logs;
CREATE POLICY "Users can manage their own period logs" ON public.period_logs
    FOR ALL USING (auth.uid()::text = user_id::text);

CREATE INDEX IF NOT EXISTS idx_period_logs_user_date ON public.period_logs(user_id, start_date DESC);


-- ----------------------------------------------------------------------------
-- 3. DAILY LOGS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.daily_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    date DATE NOT NULL,
    cycle_id TEXT,
    is_period_day BOOLEAN DEFAULT FALSE,
    period_day_number INTEGER,
    flow TEXT,
    clots TEXT,
    pain_level INTEGER,
    symptoms JSONB DEFAULT '[]'::jsonb,
    medicines JSONB DEFAULT '[]'::jsonb,
    weight NUMERIC,
    temperature NUMERIC,
    mood TEXT,
    water_intake INTEGER,
    sleep NUMERIC,
    activity TEXT,
    notes JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, date)
);

ALTER TABLE public.daily_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own daily logs" ON public.daily_logs;
CREATE POLICY "Users can manage their own daily logs" ON public.daily_logs
    FOR ALL USING (auth.uid()::text = user_id::text);

CREATE INDEX IF NOT EXISTS idx_daily_logs_user_date ON public.daily_logs(user_id, date DESC);


-- ----------------------------------------------------------------------------
-- 4. JOURNALS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.journals (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    log_date DATE NOT NULL,
    title TEXT,
    description TEXT,
    mood TEXT,
    photo_urls JSONB DEFAULT '[]'::jsonb,
    voice_note_url TEXT,
    tags JSONB DEFAULT '[]'::jsonb,
    weather TEXT,
    location TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.journals ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own journals" ON public.journals;
CREATE POLICY "Users can manage their own journals" ON public.journals
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 5. MOOD LOGS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.mood_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    log_date DATE NOT NULL,
    mood TEXT,
    energy_level INTEGER,
    stress_level INTEGER,
    sleep_quality INTEGER,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, log_date)
);

ALTER TABLE public.mood_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own mood logs" ON public.mood_logs;
CREATE POLICY "Users can manage their own mood logs" ON public.mood_logs
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 6. REMINDERS V2 TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.reminders_v2 (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    category TEXT,
    repeat_interval TEXT,
    scheduled_time TIME,
    notifications_enabled BOOLEAN DEFAULT TRUE,
    is_active BOOLEAN DEFAULT TRUE,
    completed_dates JSONB DEFAULT '[]'::jsonb,
    skipped_dates JSONB DEFAULT '[]'::jsonb,
    missed_dates JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.reminders_v2 ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own reminders" ON public.reminders_v2;
CREATE POLICY "Users can manage their own reminders" ON public.reminders_v2
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 7. SELF CARE LOGS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.self_care_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    activity_name TEXT NOT NULL,
    category TEXT,
    last_done DATE,
    next_due DATE,
    frequency_days INTEGER,
    photo_urls JSONB DEFAULT '[]'::jsonb,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.self_care_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own self care logs" ON public.self_care_logs;
CREATE POLICY "Users can manage their own self care logs" ON public.self_care_logs
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 8. CARE HABITS LOGS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.care_habits_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    habit_id TEXT NOT NULL,
    completed_dates JSONB DEFAULT '[]'::jsonb,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, habit_id)
);

ALTER TABLE public.care_habits_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own care habit logs" ON public.care_habits_logs;
CREATE POLICY "Users can manage their own care habit logs" ON public.care_habits_logs
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 9. SAVED PRODUCTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.saved_products (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    user_id TEXT NOT NULL,
    product_id TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, product_id)
);

ALTER TABLE public.saved_products ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own saved products" ON public.saved_products;
CREATE POLICY "Users can manage their own saved products" ON public.saved_products
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 10. ASSESSMENT RESULTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.assessment_results (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    assessment_id TEXT NOT NULL,
    total_score INTEGER,
    max_score INTEGER,
    normalized_score INTEGER,
    result_level INTEGER,
    summary TEXT,
    doctor_recommendation TEXT,
    disclaimer TEXT,
    answers JSONB DEFAULT '[]'::jsonb,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.assessment_results ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own assessment results" ON public.assessment_results;
CREATE POLICY "Users can manage their own assessment results" ON public.assessment_results
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 11. BABY TRACKING TABLES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.baby_feeding_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    type TEXT NOT NULL,
    duration_minutes INTEGER DEFAULT 0,
    amount_ml INTEGER,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.baby_feeding_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own baby feeding logs" ON public.baby_feeding_logs;
CREATE POLICY "Users can manage their own baby feeding logs" ON public.baby_feeding_logs
    FOR ALL USING (auth.uid()::text = user_id::text);

CREATE TABLE IF NOT EXISTS public.baby_diaper_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    type TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.baby_diaper_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own baby diaper logs" ON public.baby_diaper_logs;
CREATE POLICY "Users can manage their own baby diaper logs" ON public.baby_diaper_logs
    FOR ALL USING (auth.uid()::text = user_id::text);

CREATE TABLE IF NOT EXISTS public.baby_sleep_logs (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.baby_sleep_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own baby sleep logs" ON public.baby_sleep_logs;
CREATE POLICY "Users can manage their own baby sleep logs" ON public.baby_sleep_logs
    FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 12. SQUAD & GROUPS TABLES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.groups (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    invite_code TEXT UNIQUE NOT NULL,
    owner_id TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.groups ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Group members can view group" ON public.groups;
CREATE POLICY "Group members can view group" ON public.groups
    FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users can insert group" ON public.groups;
CREATE POLICY "Users can insert group" ON public.groups
    FOR INSERT WITH CHECK (auth.uid()::text = owner_id::text);

CREATE TABLE IF NOT EXISTS public.group_members (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    group_id TEXT,
    user_id TEXT,
    role TEXT DEFAULT 'member',
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(group_id, user_id)
);

ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public select group_members" ON public.group_members;
CREATE POLICY "Public select group_members" ON public.group_members FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users manage group_members" ON public.group_members;
CREATE POLICY "Users manage group_members" ON public.group_members FOR ALL USING (auth.uid()::text = user_id::text);

CREATE TABLE IF NOT EXISTS public.shared_events (
    id TEXT PRIMARY KEY,
    group_id TEXT,
    creator_id TEXT,
    title TEXT NOT NULL,
    category TEXT,
    event_date DATE NOT NULL,
    event_time TIME,
    location TEXT,
    notes TEXT,
    attachment_urls JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.shared_events ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Group members can view shared_events" ON public.shared_events;
CREATE POLICY "Group members can view shared_events" ON public.shared_events FOR SELECT USING (true);

DROP POLICY IF EXISTS "Creators can manage shared_events" ON public.shared_events;
CREATE POLICY "Creators can manage shared_events" ON public.shared_events FOR ALL USING (auth.uid()::text = creator_id::text);

CREATE TABLE IF NOT EXISTS public.event_responses (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    event_id TEXT,
    user_id TEXT,
    status TEXT NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(event_id, user_id)
);

ALTER TABLE public.event_responses ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public select event_responses" ON public.event_responses;
CREATE POLICY "Public select event_responses" ON public.event_responses FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users manage event_responses" ON public.event_responses;
CREATE POLICY "Users manage event_responses" ON public.event_responses FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 13. PARTNER PAIRING TABLES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.partner_pairings (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    creator_id TEXT,
    receiver_id TEXT,
    pairing_code TEXT UNIQUE NOT NULL,
    status TEXT DEFAULT 'waiting', -- 'waiting', 'connected'
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.partner_pairings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view and manage their partner pairings" ON public.partner_pairings;
CREATE POLICY "Users can view and manage their partner pairings" ON public.partner_pairings
    FOR ALL USING (auth.uid()::text = creator_id::text OR auth.uid()::text = receiver_id::text);

-- Allow users to lookup a waiting pairing by its code
CREATE POLICY "Anyone can select waiting pairings" ON public.partner_pairings
    FOR SELECT USING (status = 'waiting');

-- Allow users to connect themselves to a waiting pairing
CREATE POLICY "Users can pair themselves to a waiting code" ON public.partner_pairings
    FOR UPDATE USING (status = 'waiting' AND receiver_id IS NULL);

CREATE TABLE IF NOT EXISTS public.partner_privacy_settings (
    user_id TEXT PRIMARY KEY,
    share_period_dates BOOLEAN DEFAULT TRUE,
    share_moods BOOLEAN DEFAULT TRUE,
    share_symptoms BOOLEAN DEFAULT TRUE,
    share_pregnancy_progress BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.partner_privacy_settings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage their partner privacy" ON public.partner_privacy_settings;
CREATE POLICY "Users manage their partner privacy" ON public.partner_privacy_settings FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 14. PREGNANCY HUB TABLES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.pregnancy_sessions (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    title TEXT NOT NULL,
    category TEXT,
    description TEXT,
    image_url TEXT,
    order_index INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.pregnancy_sessions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read access for pregnancy_sessions" ON public.pregnancy_sessions;
CREATE POLICY "Public read access for pregnancy_sessions" ON public.pregnancy_sessions FOR SELECT USING (true);

CREATE TABLE IF NOT EXISTS public.pregnancy_chapters (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    session_id TEXT,
    title TEXT NOT NULL,
    content TEXT,
    order_index INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.pregnancy_chapters ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read access for pregnancy_chapters" ON public.pregnancy_chapters;
CREATE POLICY "Public read access for pregnancy_chapters" ON public.pregnancy_chapters FOR SELECT USING (true);

CREATE TABLE IF NOT EXISTS public.pregnancy_symptoms (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    user_id TEXT,
    date DATE NOT NULL,
    symptoms JSONB DEFAULT '[]'::jsonb,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, date)
);

ALTER TABLE public.pregnancy_symptoms ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own pregnancy symptoms" ON public.pregnancy_symptoms;
CREATE POLICY "Users can manage their own pregnancy symptoms" ON public.pregnancy_symptoms FOR ALL USING (auth.uid()::text = user_id::text);

CREATE TABLE IF NOT EXISTS public.doctor_appointments (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    user_id TEXT,
    date TIMESTAMP WITH TIME ZONE NOT NULL,
    title TEXT NOT NULL,
    doctor_name TEXT,
    hospital_name TEXT,
    notes TEXT,
    reminder_set BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.doctor_appointments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage their own doctor appointments" ON public.doctor_appointments;
CREATE POLICY "Users can manage their own doctor appointments" ON public.doctor_appointments FOR ALL USING (auth.uid()::text = user_id::text);

CREATE TABLE IF NOT EXISTS public.saved_pregnancy_sessions (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    user_id TEXT,
    session_id TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, session_id)
);

ALTER TABLE public.saved_pregnancy_sessions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage saved pregnancy sessions" ON public.saved_pregnancy_sessions;
CREATE POLICY "Users can manage saved pregnancy sessions" ON public.saved_pregnancy_sessions FOR ALL USING (auth.uid()::text = user_id::text);


-- ----------------------------------------------------------------------------
-- 15. CONTENT CATALOG TABLES (PUBLIC READ)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.products (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    name TEXT NOT NULL,
    brand TEXT,
    description TEXT,
    price TEXT,
    url TEXT,
    image_path TEXT,
    category TEXT,
    phase TEXT,
    who_it_is_for TEXT,
    skin_type TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read access for products" ON public.products;
CREATE POLICY "Public read access for products" ON public.products FOR SELECT USING (true);

CREATE TABLE IF NOT EXISTS public.journal_themes (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    cover_color TEXT,
    page_color TEXT,
    text_color TEXT,
    accent_color TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.journal_themes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read access for journal_themes" ON public.journal_themes;
CREATE POLICY "Public read access for journal_themes" ON public.journal_themes FOR SELECT USING (true);

CREATE TABLE IF NOT EXISTS public.educational_guides (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    category TEXT,
    description TEXT,
    content TEXT,
    author TEXT,
    read_time_minutes INTEGER DEFAULT 5,
    cover_image_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.educational_guides ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read access for educational_guides" ON public.educational_guides;
CREATE POLICY "Public read access for educational_guides" ON public.educational_guides FOR SELECT USING (true);

CREATE TABLE IF NOT EXISTS public.articles (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    content TEXT NOT NULL,
    summary TEXT,
    author TEXT,
    read_time INTEGER DEFAULT 5,
    image_url TEXT,
    is_published BOOLEAN DEFAULT TRUE,
    order_index INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.articles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read access for articles" ON public.articles;
CREATE POLICY "Public read access for articles" ON public.articles FOR SELECT USING (true);

CREATE TABLE IF NOT EXISTS public.yoga_sessions (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name TEXT NOT NULL,
    description TEXT,
    media_url TEXT,
    audio_url TEXT,
    image_url TEXT,
    timer INTEGER DEFAULT 15,
    phases JSONB DEFAULT '[]'::jsonb,
    category TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.yoga_sessions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Enable read/write for all on yoga_sessions" ON public.yoga_sessions;
DROP POLICY IF EXISTS "Public read access for yoga_sessions" ON public.yoga_sessions;
CREATE POLICY "Enable read/write for all on yoga_sessions" ON public.yoga_sessions FOR ALL USING (true);


-- ----------------------------------------------------------------------------
-- 16. USER ANALYTICS & LOGS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.user_analytics (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    user_id TEXT,
    event_name TEXT NOT NULL,
    event_properties JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.user_analytics ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can insert analytics" ON public.user_analytics;
CREATE POLICY "Users can insert analytics" ON public.user_analytics FOR INSERT WITH CHECK (auth.uid()::text = user_id::text);

-- ----------------------------------------------------------------------------
-- 17. YOGA EXPANSION (CATEGORIES, DAILY PLANS, CHALLENGES, PREGNANCY, HISTORY)
-- ----------------------------------------------------------------------------

-- Yoga Categories
CREATE TABLE IF NOT EXISTS public.yoga_categories (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    title TEXT NOT NULL,
    description TEXT,
    illustration TEXT,
    benefits TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_categories ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable read/write for all on yoga_categories" ON public.yoga_categories FOR ALL USING (true);

-- Yoga Daily Plans
CREATE TABLE IF NOT EXISTS public.yoga_daily_plans (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    target_date DATE NOT NULL UNIQUE,
    session_id TEXT REFERENCES public.yoga_sessions(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_daily_plans ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable read/write for all on yoga_daily_plans" ON public.yoga_daily_plans FOR ALL USING (true);

-- Yoga Weekly Challenges
CREATE TABLE IF NOT EXISTS public.yoga_weekly_challenges (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    week_number INTEGER NOT NULL,
    day_number INTEGER NOT NULL CHECK (day_number BETWEEN 1 AND 7),
    day_name TEXT NOT NULL,
    title TEXT NOT NULL,
    session_id TEXT REFERENCES public.yoga_sessions(id) ON DELETE SET NULL,
    duration_minutes INTEGER DEFAULT 15,
    calories INTEGER DEFAULT 50,
    xp INTEGER DEFAULT 50,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(week_number, day_number)
);
ALTER TABLE public.yoga_weekly_challenges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable read/write for all on yoga_weekly_challenges" ON public.yoga_weekly_challenges FOR ALL USING (true);

-- Pregnancy Yoga Weeks
CREATE TABLE IF NOT EXISTS public.pregnancy_yoga_weeks (
    week_number INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    baby_development TEXT,
    mother_tips TEXT,
    safety_notice TEXT,
    illustration TEXT,
    session_id TEXT REFERENCES public.yoga_sessions(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.pregnancy_yoga_weeks ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable read/write for all on pregnancy_yoga_weeks" ON public.pregnancy_yoga_weeks FOR ALL USING (true);

-- User Tracking
CREATE TABLE IF NOT EXISTS public.yoga_history (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id TEXT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    session_id TEXT NOT NULL REFERENCES public.yoga_sessions(id) ON DELETE CASCADE,
    completed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    duration_minutes INTEGER DEFAULT 0,
    calories_burned INTEGER DEFAULT 0,
    xp_earned INTEGER DEFAULT 0
);
ALTER TABLE public.yoga_history ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can read own yoga_history" ON public.yoga_history FOR SELECT USING (auth.uid()::text = user_id);
CREATE POLICY "Users can insert own yoga_history" ON public.yoga_history FOR INSERT WITH CHECK (auth.uid()::text = user_id);
CREATE POLICY "Dashboard admin access for history" ON public.yoga_history FOR ALL USING (true);

CREATE TABLE IF NOT EXISTS public.yoga_saved_sessions (
    user_id TEXT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    session_id TEXT NOT NULL REFERENCES public.yoga_sessions(id) ON DELETE CASCADE,
    saved_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (user_id, session_id)
);
ALTER TABLE public.yoga_saved_sessions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can read own yoga_saved_sessions" ON public.yoga_saved_sessions FOR SELECT USING (auth.uid()::text = user_id);
CREATE POLICY "Users can modify own yoga_saved_sessions" ON public.yoga_saved_sessions FOR ALL USING (auth.uid()::text = user_id);
CREATE POLICY "Dashboard admin access for saved" ON public.yoga_saved_sessions FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- PARTNER RLS POLICIES (ALLOW CONNECTED PARTNERS TO VIEW EACH OTHER'S DATA)
-- ----------------------------------------------------------------------------

CREATE POLICY "Partners can view profiles" ON public.profiles FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.partner_pairings WHERE status = 'connected' AND ( (creator_id::text = auth.uid()::text AND receiver_id::text = profiles.id::text) OR (receiver_id::text = auth.uid()::text AND creator_id::text = profiles.id::text) ))
);

CREATE POLICY "Partners can view period_logs" ON public.period_logs FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.partner_pairings WHERE status = 'connected' AND ( (creator_id::text = auth.uid()::text AND receiver_id::text = period_logs.user_id::text) OR (receiver_id::text = auth.uid()::text AND creator_id::text = period_logs.user_id::text) ))
);

CREATE POLICY "Partners can view daily_logs" ON public.daily_logs FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.partner_pairings WHERE status = 'connected' AND ( (creator_id::text = auth.uid()::text AND receiver_id::text = daily_logs.user_id::text) OR (receiver_id::text = auth.uid()::text AND creator_id::text = daily_logs.user_id::text) ))
);

CREATE POLICY "Partners can view privacy settings" ON public.partner_privacy_settings FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.partner_pairings WHERE status = 'connected' AND ( (creator_id::text = auth.uid()::text AND receiver_id::text = partner_privacy_settings.user_id::text) OR (receiver_id::text = auth.uid()::text AND creator_id::text = partner_privacy_settings.user_id::text) ))
);
