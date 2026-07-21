-- ============================================================================
-- BLOOM APP: YOGA DATABASE SCHEMA V2
-- Run this AFTER supabase_yoga_schema_update.sql (which creates existing tables)
-- New tables: yoga_poses, yoga_routines, yoga_routine_poses, yoga_goals,
--             yoga_symptoms, yoga_phase_collections, yoga_levels,
--             yoga_featured_collections, yoga_body_focus
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. YOGA LEVELS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_levels (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    emoji TEXT DEFAULT '🧘',
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_levels ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_levels" ON public.yoga_levels;
CREATE POLICY "Public read/write yoga_levels" ON public.yoga_levels FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 2. YOGA BODY FOCUS AREAS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_body_focus (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name TEXT NOT NULL UNIQUE,
    emoji TEXT DEFAULT '💪',
    sort_order INTEGER DEFAULT 0
);
ALTER TABLE public.yoga_body_focus ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_body_focus" ON public.yoga_body_focus;
CREATE POLICY "Public read/write yoga_body_focus" ON public.yoga_body_focus FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 3. YOGA GOALS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_goals (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    emoji TEXT DEFAULT '🎯',
    category TEXT DEFAULT 'wellness', -- wellness, fitness, mindfulness
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_goals ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_goals" ON public.yoga_goals;
CREATE POLICY "Public read/write yoga_goals" ON public.yoga_goals FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 4. YOGA POSES (core table, ~70-80 poses)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_poses (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name TEXT NOT NULL,
    sanskrit TEXT,
    emoji TEXT DEFAULT '🧘',          -- placeholder until Supabase Storage images
    image_url TEXT,                    -- future Supabase Storage URL
    difficulty TEXT DEFAULT 'Beginner', -- Beginner, Intermediate, Advanced
    duration_seconds INTEGER DEFAULT 60,
    category TEXT,
    body_focus JSONB DEFAULT '[]'::jsonb,    -- ["Hips", "Back", "Spine"]
    best_phase JSONB DEFAULT '[]'::jsonb,   -- ["Period", "Luteal"]
    benefits JSONB DEFAULT '[]'::jsonb,     -- ["Relieves cramps", ...]
    avoid_if JSONB DEFAULT '[]'::jsonb,     -- ["Knee injury", ...]
    steps JSONB DEFAULT '[]'::jsonb,        -- ["Sit on heels", ...]
    breathing TEXT,
    tips TEXT,
    modification TEXT,
    is_pregnancy_safe BOOLEAN DEFAULT FALSE,
    is_period_safe BOOLEAN DEFAULT TRUE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_poses ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_poses" ON public.yoga_poses;
CREATE POLICY "Public read/write yoga_poses" ON public.yoga_poses FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 5. YOGA ROUTINES (~40-50 routines)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_routines (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    title TEXT NOT NULL,
    description TEXT,
    emoji TEXT DEFAULT '🌿',
    image_url TEXT,
    duration_minutes INTEGER DEFAULT 10,
    difficulty TEXT DEFAULT 'Beginner',
    best_phase JSONB DEFAULT '[]'::jsonb,  -- ["Follicular", "Ovulation"]
    goal TEXT,                             -- FK-style reference to yoga_goals.name
    category TEXT,
    is_pregnancy_safe BOOLEAN DEFAULT FALSE,
    is_period_safe BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_routines ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_routines" ON public.yoga_routines;
CREATE POLICY "Public read/write yoga_routines" ON public.yoga_routines FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 6. YOGA ROUTINE POSES (join table: which poses belong to each routine)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_routine_poses (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    routine_id TEXT NOT NULL REFERENCES public.yoga_routines(id) ON DELETE CASCADE,
    pose_id TEXT NOT NULL REFERENCES public.yoga_poses(id) ON DELETE CASCADE,
    sort_order INTEGER DEFAULT 0,
    duration_seconds INTEGER DEFAULT 60,  -- override pose default
    UNIQUE(routine_id, pose_id)
);
ALTER TABLE public.yoga_routine_poses ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_routine_poses" ON public.yoga_routine_poses;
CREATE POLICY "Public read/write yoga_routine_poses" ON public.yoga_routine_poses FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 7. YOGA SYMPTOMS (symptoms -> recommended poses)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_symptoms (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    emoji TEXT DEFAULT '💊',
    recommended_pose_ids JSONB DEFAULT '[]'::jsonb, -- array of yoga_poses.id
    cycle_phases JSONB DEFAULT '[]'::jsonb,          -- when this symptom is common
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_symptoms ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_symptoms" ON public.yoga_symptoms;
CREATE POLICY "Public read/write yoga_symptoms" ON public.yoga_symptoms FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 8. YOGA PHASE COLLECTIONS (4 menstrual phase collections)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_phase_collections (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    phase_name TEXT NOT NULL UNIQUE,  -- Menstrual, Follicular, Ovulation, Luteal
    title TEXT NOT NULL,
    subtitle TEXT,
    description TEXT,
    emoji TEXT DEFAULT '🌙',
    color_hex TEXT DEFAULT '#FF6B6B',
    goals JSONB DEFAULT '[]'::jsonb,              -- ["Reduce cramps", "Relax nervous system"]
    recommended_pose_ids JSONB DEFAULT '[]'::jsonb, -- array of yoga_poses.id
    routine_ids JSONB DEFAULT '[]'::jsonb,         -- array of yoga_routines.id
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_phase_collections ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_phase_collections" ON public.yoga_phase_collections;
CREATE POLICY "Public read/write yoga_phase_collections" ON public.yoga_phase_collections FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 9. YOGA FEATURED COLLECTIONS (spotlight collections on home screen)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.yoga_featured_collections (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    title TEXT NOT NULL,
    subtitle TEXT,
    emoji TEXT DEFAULT '⭐',
    image_url TEXT,
    color_hex TEXT DEFAULT '#9D88E3',
    routine_ids JSONB DEFAULT '[]'::jsonb,   -- curated list of yoga_routines.id
    pose_ids JSONB DEFAULT '[]'::jsonb,      -- optional curated poses
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_featured_collections ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read/write yoga_featured_collections" ON public.yoga_featured_collections;
CREATE POLICY "Public read/write yoga_featured_collections" ON public.yoga_featured_collections FOR ALL USING (true);
