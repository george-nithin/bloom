-- ─────────────────────────────────────────────────────────────────────────────
-- SUPABASE POSTGRESQL SCHEMA FOR BESTIE CIRCLE (GROUP SHARING HUB)
-- ─────────────────────────────────────────────────────────────────────────────

-- Clean up any existing tables and functions to prevent type conflicts
DROP TABLE IF EXISTS public.member_locations CASCADE;
DROP TABLE IF EXISTS public.shared_shopping_list CASCADE;
DROP TABLE IF EXISTS public.group_chat_messages CASCADE;
DROP TABLE IF EXISTS public.product_likes CASCADE;
DROP TABLE IF EXISTS public.shared_products CASCADE;
DROP TABLE IF EXISTS public.event_responses CASCADE;
DROP TABLE IF EXISTS public.shared_events CASCADE;
DROP TABLE IF EXISTS public.group_invitations CASCADE;
DROP TABLE IF EXISTS public.group_members CASCADE;
DROP TABLE IF EXISTS public.groups CASCADE;
DROP FUNCTION IF EXISTS public.is_group_member(TEXT, UUID) CASCADE;
DROP FUNCTION IF EXISTS public.is_group_member(UUID, UUID) CASCADE;

-- 1. Create GROUPS Table
CREATE TABLE public.groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    name TEXT NOT NULL,
    invite_code TEXT UNIQUE NOT NULL,
    owner_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    cover_url TEXT,
    emoji TEXT DEFAULT '🌸',
    is_invite_only BOOLEAN DEFAULT TRUE NOT NULL,
    max_members INTEGER DEFAULT 10 NOT NULL
);

-- Enable Row Level Security (RLS)
ALTER TABLE public.groups ENABLE ROW LEVEL SECURITY;

-- 2. Create GROUP MEMBERS Table
CREATE TABLE public.group_members (
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    role TEXT DEFAULT 'member' NOT NULL CHECK (role IN ('owner', 'admin', 'member')),
    nickname TEXT,
    PRIMARY KEY (group_id, user_id)
);

ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;

-- 3. Create GROUP INVITATIONS Table
CREATE TABLE public.group_invitations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    invite_code TEXT NOT NULL,
    email TEXT NOT NULL,
    status TEXT DEFAULT 'waiting' NOT NULL CHECK (status IN ('waiting', 'accepted', 'rejected', 'expired')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.group_invitations ENABLE ROW LEVEL SECURITY;

-- 4. Create SHARED EVENTS Table
CREATE TABLE public.shared_events (
    id TEXT PRIMARY KEY,
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    creator_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    location TEXT,
    event_date DATE NOT NULL,
    event_time TEXT NOT NULL,
    notes TEXT,
    attachment_urls TEXT[] DEFAULT '{}'::TEXT[],
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.shared_events ENABLE ROW LEVEL SECURITY;

-- 5. Create EVENT RESPONSES Table
CREATE TABLE public.event_responses (
    event_id TEXT NOT NULL REFERENCES public.shared_events(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    status TEXT DEFAULT 'pending' NOT NULL CHECK (status IN ('going', 'no', 'maybe', 'pending')),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    PRIMARY KEY (event_id, user_id)
);

ALTER TABLE public.event_responses ENABLE ROW LEVEL SECURITY;

-- 6. Create SHARED PRODUCTS Table
CREATE TABLE public.shared_products (
    id TEXT PRIMARY KEY,
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    brand TEXT NOT NULL,
    price TEXT NOT NULL,
    category TEXT NOT NULL,
    note TEXT,
    image_url TEXT,
    likes_count INTEGER DEFAULT 0 NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.shared_products ENABLE ROW LEVEL SECURITY;

-- 7. Create PRODUCT LIKES Table (for rating/liking products shared)
CREATE TABLE public.product_likes (
    product_id TEXT NOT NULL REFERENCES public.shared_products(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    PRIMARY KEY (product_id, user_id)
);

ALTER TABLE public.product_likes ENABLE ROW LEVEL SECURITY;

-- 8. Create GROUP CHAT MESSAGES Table
CREATE TABLE public.group_chat_messages (
    id TEXT PRIMARY KEY,
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    message_text TEXT,
    message_type TEXT DEFAULT 'text' NOT NULL CHECK (message_type IN ('text', 'product', 'poll')),
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.group_chat_messages ENABLE ROW LEVEL SECURITY;

-- 9. Create SHARED SHOPPING LIST Table
CREATE TABLE public.shared_shopping_list (
    id TEXT PRIMARY KEY,
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    item_name TEXT NOT NULL,
    assigned_to TEXT, -- User ID or nickname
    completed BOOLEAN DEFAULT FALSE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.shared_shopping_list ENABLE ROW LEVEL SECURITY;

-- 10. Create MEMBER LOCATIONS Table (for live tracking)
CREATE TABLE public.member_locations (
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    sharing_until TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    PRIMARY KEY (user_id, group_id)
);

ALTER TABLE public.member_locations ENABLE ROW LEVEL SECURITY;

-- ─────────────────────────────────────────────────────────────────────────────
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ─────────────────────────────────────────────────────────────────────────────

-- Helper function to check if user is a member of a group
CREATE OR REPLACE FUNCTION public.is_group_member(group_id UUID, user_id UUID)
RETURNS BOOLEAN SECURITY DEFINER AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.group_members 
        WHERE public.group_members.group_id = is_group_member.group_id 
        AND public.group_members.user_id = is_group_member.user_id
    );
END;
$$ LANGUAGE plpgsql;

-- groups policies
CREATE POLICY "Users can create groups" ON public.groups FOR INSERT WITH CHECK (auth.uid() = owner_id);
CREATE POLICY "Members can view their group" ON public.groups FOR SELECT USING (public.is_group_member(id, auth.uid()));
CREATE POLICY "Owners can update group details" ON public.groups FOR UPDATE USING (auth.uid() = owner_id);
CREATE POLICY "Owners can delete group" ON public.groups FOR DELETE USING (auth.uid() = owner_id);

-- group_members policies
CREATE POLICY "Anyone can join a group" ON public.group_members FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Members can view other members" ON public.group_members FOR SELECT USING (public.is_group_member(group_id, auth.uid()));
CREATE POLICY "Members can update their own profile" ON public.group_members FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Owners can remove members" ON public.group_members FOR DELETE USING (
    auth.uid() = user_id OR 
    EXISTS (SELECT 1 FROM public.groups WHERE public.groups.id = group_id AND public.groups.owner_id = auth.uid())
);

-- shared_events policies
CREATE POLICY "Members can view group events" ON public.shared_events FOR SELECT USING (public.is_group_member(group_id, auth.uid()));
CREATE POLICY "Members can insert group events" ON public.shared_events FOR INSERT WITH CHECK (public.is_group_member(group_id, auth.uid()) AND auth.uid() = creator_id);
CREATE POLICY "Creators can update events" ON public.shared_events FOR UPDATE USING (auth.uid() = creator_id);
CREATE POLICY "Creators/Owners can delete events" ON public.shared_events FOR DELETE USING (
    auth.uid() = creator_id OR 
    EXISTS (SELECT 1 FROM public.groups WHERE public.groups.id = group_id AND public.groups.owner_id = auth.uid())
);

-- event_responses policies
CREATE POLICY "Members can view responses" ON public.event_responses FOR SELECT USING (EXISTS (SELECT 1 FROM public.shared_events WHERE public.shared_events.id = event_id AND public.is_group_member(public.shared_events.group_id, auth.uid())));
CREATE POLICY "Members can update response" ON public.event_responses FOR ALL USING (auth.uid() = user_id);

-- shared_products policies
CREATE POLICY "Members can view shared products" ON public.shared_products FOR SELECT USING (public.is_group_member(group_id, auth.uid()));
CREATE POLICY "Members can share products" ON public.shared_products FOR INSERT WITH CHECK (public.is_group_member(group_id, auth.uid()) AND auth.uid() = user_id);
CREATE POLICY "Owners can delete shared products" ON public.shared_products FOR DELETE USING (auth.uid() = user_id);

-- group_chat_messages policies
CREATE POLICY "Members can view chat messages" ON public.group_chat_messages FOR SELECT USING (public.is_group_member(group_id, auth.uid()));
CREATE POLICY "Members can send chat messages" ON public.group_chat_messages FOR INSERT WITH CHECK (public.is_group_member(group_id, auth.uid()) AND auth.uid() = sender_id);

-- shared_shopping_list policies
CREATE POLICY "Members can manage shopping list" ON public.shared_shopping_list FOR ALL USING (public.is_group_member(group_id, auth.uid()));

-- member_locations policies
CREATE POLICY "Members can view live locations" ON public.member_locations FOR SELECT USING (public.is_group_member(group_id, auth.uid()));
CREATE POLICY "Members can update their own location" ON public.member_locations FOR ALL USING (auth.uid() = user_id);
