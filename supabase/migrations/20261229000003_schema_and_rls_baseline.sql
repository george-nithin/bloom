-- P2-26 & P2-31: Idempotent schema baseline & RLS hardening for tables queried by the app
-- Safe to run on both existing production databases and fresh staging restores.

-- 1. reminders_v2
CREATE TABLE IF NOT EXISTS public.reminders_v2 (
  id text NOT NULL,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  category text NOT NULL DEFAULT 'custom',
  repeat_interval text NOT NULL DEFAULT 'daily',
  scheduled_time text NOT NULL DEFAULT '08:00:00',
  notifications_enabled boolean NOT NULL DEFAULT true,
  is_active boolean NOT NULL DEFAULT true,
  completed_dates jsonb NOT NULL DEFAULT '[]'::jsonb,
  skipped_dates jsonb NOT NULL DEFAULT '[]'::jsonb,
  missed_dates jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT reminders_v2_pkey PRIMARY KEY (id)
);

ALTER TABLE public.reminders_v2 ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage own reminders_v2" ON public.reminders_v2;
CREATE POLICY "Users manage own reminders_v2" ON public.reminders_v2
  FOR ALL USING (auth.uid()::text = user_id::text)
  WITH CHECK (auth.uid()::text = user_id::text);

-- 2. self_care_logs
CREATE TABLE IF NOT EXISTS public.self_care_logs (
  id text NOT NULL,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  category text NOT NULL,
  title text,
  duration_minutes integer,
  notes text,
  logged_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT self_care_logs_pkey PRIMARY KEY (id)
);

ALTER TABLE public.self_care_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage own self_care_logs" ON public.self_care_logs;
CREATE POLICY "Users manage own self_care_logs" ON public.self_care_logs
  FOR ALL USING (auth.uid()::text = user_id::text)
  WITH CHECK (auth.uid()::text = user_id::text);

-- 3. care_habits_logs
CREATE TABLE IF NOT EXISTS public.care_habits_logs (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  habit_id text NOT NULL,
  completed_dates jsonb NOT NULL DEFAULT '[]'::jsonb,
  updated_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT care_habits_logs_pkey PRIMARY KEY (id)
);

ALTER TABLE public.care_habits_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage own care_habits_logs" ON public.care_habits_logs;
CREATE POLICY "Users manage own care_habits_logs" ON public.care_habits_logs
  FOR ALL USING (auth.uid()::text = user_id::text)
  WITH CHECK (auth.uid()::text = user_id::text);

-- 4. saved_products
CREATE TABLE IF NOT EXISTS public.saved_products (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  product_id text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT saved_products_pkey PRIMARY KEY (id)
);

ALTER TABLE public.saved_products ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage own saved_products" ON public.saved_products;
CREATE POLICY "Users manage own saved_products" ON public.saved_products
  FOR ALL USING (auth.uid()::text = user_id::text)
  WITH CHECK (auth.uid()::text = user_id::text);

-- 5. pregnancy_outcomes
CREATE TABLE IF NOT EXISTS public.pregnancy_outcomes (
  id text NOT NULL,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  outcome_type text NOT NULL,
  outcome_date date NOT NULL,
  pregnancy_start_date date,
  notes text,
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT pregnancy_outcomes_pkey PRIMARY KEY (id)
);

ALTER TABLE public.pregnancy_outcomes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage own pregnancy_outcomes" ON public.pregnancy_outcomes;
CREATE POLICY "Users manage own pregnancy_outcomes" ON public.pregnancy_outcomes
  FOR ALL USING (auth.uid()::text = user_id::text)
  WITH CHECK (auth.uid()::text = user_id::text);

-- 6. groups & group_members
CREATE TABLE IF NOT EXISTS public.groups (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  name text NOT NULL,
  invite_code text NOT NULL UNIQUE,
  owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  invite_expires_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT groups_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.group_members (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  group_id uuid NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role text NOT NULL DEFAULT 'member',
  joined_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT group_members_pkey PRIMARY KEY (id),
  CONSTRAINT group_members_unique UNIQUE (group_id, user_id)
);

ALTER TABLE public.groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Group members can read their groups" ON public.groups;
CREATE POLICY "Group members can read their groups" ON public.groups
  FOR SELECT USING (
    owner_id::text = auth.uid()::text
    OR EXISTS (
      SELECT 1 FROM public.group_members gm
      WHERE gm.group_id::text = groups.id::text AND gm.user_id::text = auth.uid()::text
    )
  );

DROP POLICY IF EXISTS "Creators manage their groups" ON public.groups;
DROP POLICY IF EXISTS "Owners manage their groups" ON public.groups;
CREATE POLICY "Owners manage their groups" ON public.groups
  FOR ALL USING (owner_id::text = auth.uid()::text)
  WITH CHECK (owner_id::text = auth.uid()::text);

DROP POLICY IF EXISTS "Members read group_members for own groups" ON public.group_members;
CREATE POLICY "Members read group_members for own groups" ON public.group_members
  FOR SELECT USING (
    user_id::text = auth.uid()::text
    OR EXISTS (
      SELECT 1 FROM public.group_members gm
      WHERE gm.group_id::text = group_members.group_id::text AND gm.user_id::text = auth.uid()::text
    )
  );

DROP POLICY IF EXISTS "Users manage own group membership" ON public.group_members;
CREATE POLICY "Users manage own group membership" ON public.group_members
  FOR INSERT WITH CHECK (user_id::text = auth.uid()::text);

DROP POLICY IF EXISTS "Users leave own group membership" ON public.group_members;
CREATE POLICY "Users leave own group membership" ON public.group_members
  FOR DELETE USING (user_id::text = auth.uid()::text);

-- 7. P2-26 Storage lockdown verification:
-- Ensure lab-report-pdf stays private and article-images writes are admin/service_role only
UPDATE storage.buckets SET public = false WHERE id = 'lab-report-pdf';

DROP POLICY IF EXISTS "Authenticated users can upload article images" ON storage.objects;
DROP POLICY IF EXISTS "Service role manages article images" ON storage.objects;
CREATE POLICY "Service role manages article images" ON storage.objects
  FOR ALL TO service_role
  USING (bucket_id = 'article-images')
  WITH CHECK (bucket_id = 'article-images');
