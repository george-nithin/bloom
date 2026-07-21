DROP TABLE IF EXISTS public.yoga_sessions CASCADE;

CREATE TABLE public.yoga_sessions (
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

CREATE POLICY "Enable read/write for all on yoga_sessions" ON public.yoga_sessions FOR ALL USING (true);

-- Insert demo data
INSERT INTO public.yoga_sessions (id, name, description, category, timer, phases, media_url, audio_url)
VALUES 
('y1', 'Morning Energy Flow', 'Start your day with an energizing 15-minute flow.', 'General', 15, '["general", "follicular", "ovulation"]'::jsonb, 'https://example.com/video1.mp4', 'https://example.com/audio1.mp3'),
('y2', 'Gentle Cramp Relief', 'Slow stretches to alleviate pelvic pain and lower back aches.', 'Period', 10, '["period"]'::jsonb, 'https://example.com/video2.mp4', 'https://example.com/audio2.mp3'),
('y3', 'Deep Sleep Nidra', 'A calming yoga nidra to prepare your mind for restful sleep.', 'Sleep', 20, '["luteal", "general", "postpartum"]'::jsonb, 'https://example.com/video3.mp4', 'https://example.com/audio3.mp3');
