-- Create daily_stories table
CREATE TABLE IF NOT EXISTS public.daily_stories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    cover_image_url TEXT,
    images JSONB NOT NULL DEFAULT '[]'::jsonb,
    category TEXT,
    place TEXT,
    phases JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE public.daily_stories ENABLE ROW LEVEL SECURITY;

-- Allow public read access to stories
CREATE POLICY "Enable read access for all users" ON public.daily_stories
    FOR SELECT USING (true);

-- Allow authenticated admins (dashboard) to insert/update/delete if needed
CREATE POLICY "Enable all access for authenticated users" ON public.daily_stories
    FOR ALL USING (auth.role() = 'authenticated');

-- Create storage bucket for stories if it doesn't exist
INSERT INTO storage.buckets (id, name, public) 
VALUES ('stories', 'stories', true)
ON CONFLICT (id) DO NOTHING;

-- Storage policies for 'stories' bucket
CREATE POLICY "Public Access" ON storage.objects
    FOR SELECT USING (bucket_id = 'stories');

CREATE POLICY "Authenticated inserts" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'stories' AND auth.role() = 'authenticated');

-- Insert Demo Data
INSERT INTO public.daily_stories (title, cover_image_url, images, category, place, phases)
VALUES (
    'Today''s pregnancy chance',
    'https://via.placeholder.com/300x400.png?text=Pregnancy+Chance',
    '["https://via.placeholder.com/1080x1920.png?text=Story+1", "https://via.placeholder.com/1080x1920.png?text=Story+2"]'::jsonb,
    'Insights',
    'Main Dashboard',
    '["Follicular", "Ovulation", "Luteal", "Menstruation"]'::jsonb
),
(
    'Pregnancy without ejaculation',
    'https://via.placeholder.com/300x400.png?text=Info',
    '["https://via.placeholder.com/1080x1920.png?text=Info+1", "https://via.placeholder.com/1080x1920.png?text=Info+2", "https://via.placeholder.com/1080x1920.png?text=Info+3"]'::jsonb,
    'Education',
    'Main Dashboard',
    '["Follicular", "Ovulation", "Luteal", "Menstruation"]'::jsonb
);
