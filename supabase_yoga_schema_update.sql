-- 1. Yoga Categories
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

-- Insert Mock Categories
INSERT INTO public.yoga_categories (id, title, description, illustration, benefits) VALUES
('cat_morning', 'Morning Yoga', 'Start your day with energy and focus.', '🌅', 'Boosts energy, improves flexibility, and centers the mind.'),
('cat_flexibility', 'Flexibility', 'Deep stretches to improve range of motion.', '🤸‍♀️', 'Reduces injury risk, relieves muscle tension.'),
('cat_stress', 'Stress Relief', 'Calming sequences to lower cortisol.', '🧘‍♀️', 'Promotes relaxation, improves sleep.')
ON CONFLICT DO NOTHING;

-- 2. Yoga Daily Plans
CREATE TABLE IF NOT EXISTS public.yoga_daily_plans (
    id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
    target_date DATE NOT NULL UNIQUE,
    session_id TEXT REFERENCES public.yoga_sessions(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
ALTER TABLE public.yoga_daily_plans ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable read/write for all on yoga_daily_plans" ON public.yoga_daily_plans FOR ALL USING (true);

-- Insert Mock Daily Plan for today
INSERT INTO public.yoga_daily_plans (target_date, session_id) VALUES
(CURRENT_DATE, (SELECT id FROM public.yoga_sessions LIMIT 1))
ON CONFLICT DO NOTHING;

-- 3. Yoga Weekly Challenges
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

-- Insert Mock Weekly Challenge
INSERT INTO public.yoga_weekly_challenges (week_number, day_number, day_name, title, duration_minutes, calories, xp) VALUES
(42, 1, 'Monday', 'Morning Stretch', 15, 50, 50),
(42, 2, 'Tuesday', 'Hip Opening', 20, 75, 60),
(42, 3, 'Wednesday', 'Core Balance', 25, 100, 80),
(42, 4, 'Thursday', 'Breathing Exercise', 10, 30, 40),
(42, 5, 'Friday', 'Evening Relaxation', 20, 60, 70),
(42, 6, 'Saturday', 'Power Vinyasa', 45, 250, 150),
(42, 7, 'Sunday', 'Recovery Yoga', 30, 120, 100)
ON CONFLICT DO NOTHING;

-- 4. Pregnancy Yoga Weeks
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

-- Insert Mock Pregnancy Weeks
INSERT INTO public.pregnancy_yoga_weeks (week_number, title, baby_development, mother_tips, safety_notice, illustration) VALUES
(12, 'Week 12: End of First Trimester', 'Your baby is fully formed! Fingers and toes are distinct.', 'Morning sickness might start fading. Keep up gentle movements.', 'Avoid deep twists and core-intensive poses.', '👶'),
(20, 'Week 20: Halfway There', 'Your baby can hear your heartbeat and voice.', 'You might start feeling the baby move (quickening).', 'Do not lie flat on your back (supine position) for long periods.', '🤰')
ON CONFLICT DO NOTHING;

-- 5. User History & Tracking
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

CREATE TABLE IF NOT EXISTS public.yoga_saved_sessions (
    user_id TEXT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    session_id TEXT NOT NULL REFERENCES public.yoga_sessions(id) ON DELETE CASCADE,
    saved_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (user_id, session_id)
);
ALTER TABLE public.yoga_saved_sessions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can read own yoga_saved_sessions" ON public.yoga_saved_sessions FOR SELECT USING (auth.uid()::text = user_id);
CREATE POLICY "Users can modify own yoga_saved_sessions" ON public.yoga_saved_sessions FOR ALL USING (auth.uid()::text = user_id);

-- Also allow ALL access for admin dashboard since it uses service role / anon keys for now
CREATE POLICY "Dashboard admin access for history" ON public.yoga_history FOR ALL USING (true);
CREATE POLICY "Dashboard admin access for saved" ON public.yoga_saved_sessions FOR ALL USING (true);
