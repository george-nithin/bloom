-- Create the user analytics table to track clicks, views, and data changes
CREATE TABLE IF NOT EXISTS public.user_analytics (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id TEXT, -- Can be linked to profiles.id
    event_type TEXT NOT NULL, -- e.g., 'login', 'view_article', 'click_yoga', 'view_guide', 'search_product', 'click_product'
    target_id TEXT, -- ID of the specific item interacted with (optional)
    target_name TEXT, -- Name of the specific item (optional, for easy querying)
    metadata JSONB DEFAULT '{}'::jsonb, -- Store extra context like weight, height, cycle phase, search query, etc.
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Add indexes for faster querying in the admin dashboard
CREATE INDEX IF NOT EXISTS idx_analytics_event_type ON public.user_analytics(event_type);
CREATE INDEX IF NOT EXISTS idx_analytics_user_id ON public.user_analytics(user_id);
CREATE INDEX IF NOT EXISTS idx_analytics_created_at ON public.user_analytics(created_at DESC);

-- Enable RLS (Optional, depending on your setup. If using anon key, you may need policies to allow insert)
-- ALTER TABLE public.user_analytics ENABLE ROW LEVEL SECURITY;
-- CREATE POLICY "Allow anonymous inserts" ON public.user_analytics FOR INSERT WITH CHECK (true);
-- CREATE POLICY "Allow read access for admins" ON public.user_analytics FOR SELECT USING (true);
