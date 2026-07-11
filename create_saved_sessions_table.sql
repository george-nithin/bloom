-- Run this script in your Supabase SQL Editor to create the saved_pregnancy_sessions table

CREATE TABLE public.saved_pregnancy_sessions (
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    session_id UUID REFERENCES public.pregnancy_sessions(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (user_id, session_id)
);

-- RLS Policies
ALTER TABLE public.saved_pregnancy_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own saved sessions" 
ON public.saved_pregnancy_sessions FOR SELECT 
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own saved sessions" 
ON public.saved_pregnancy_sessions FOR INSERT 
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own saved sessions" 
ON public.saved_pregnancy_sessions FOR DELETE 
USING (auth.uid() = user_id);
