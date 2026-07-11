-- Run this script in your Supabase SQL Editor to create the necessary tables for Pregnancy Tracking

-- 1. Pregnancy Sessions (Categories/Topics)
CREATE TABLE public.pregnancy_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    category TEXT,
    description TEXT,
    order_index INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for pregnancy_sessions
ALTER TABLE public.pregnancy_sessions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read access for pregnancy_sessions" ON public.pregnancy_sessions FOR SELECT USING (true);
-- Assumes admin writes happen with service_role key or specific admin policy

-- 2. Pregnancy Chapters (Content inside Sessions)
CREATE TABLE public.pregnancy_chapters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_id UUID REFERENCES public.pregnancy_sessions(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    content TEXT,
    order_index INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for pregnancy_chapters
ALTER TABLE public.pregnancy_chapters ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read access for pregnancy_chapters" ON public.pregnancy_chapters FOR SELECT USING (true);

-- 3. Pregnancy Symptoms (User's daily logs)
CREATE TABLE public.pregnancy_symptoms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    symptoms JSONB DEFAULT '[]'::jsonb,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, date)
);

-- Enable RLS for pregnancy_symptoms
ALTER TABLE public.pregnancy_symptoms ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage their own pregnancy symptoms" ON public.pregnancy_symptoms 
    USING (auth.uid() = user_id);

-- 4. Doctor Appointments
CREATE TABLE public.doctor_appointments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    date TIMESTAMP WITH TIME ZONE NOT NULL,
    title TEXT NOT NULL,
    notes TEXT,
    reminder_set BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for doctor_appointments
ALTER TABLE public.doctor_appointments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage their own doctor appointments" ON public.doctor_appointments 
    USING (auth.uid() = user_id);
