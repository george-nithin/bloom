-- Insight Page Database Tables

CREATE TABLE public.insight_category (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  title text NOT NULL,
  subtitle text,
  section_type text NOT NULL, -- e.g., 'photo_cards', 'articles', 'community', 'doctor_qna'
  order_index integer NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT insight_category_pkey PRIMARY KEY (id)
);

CREATE TABLE public.community_insight (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  category_id uuid REFERENCES public.insight_category(id) ON DELETE CASCADE,
  name text NOT NULL,
  role text NOT NULL,
  question text NOT NULL,
  answers_count text NOT NULL,
  views_count text NOT NULL,
  tags text[] NOT NULL DEFAULT '{}',
  gradient text[] NOT NULL DEFAULT '{}',
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT community_insight_pkey PRIMARY KEY (id)
);

CREATE TABLE public.insight_photo_card (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  category_id uuid REFERENCES public.insight_category(id) ON DELETE CASCADE,
  title text NOT NULL,
  icon_name text NOT NULL,
  gradient text[] NOT NULL DEFAULT '{}',
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT insight_photo_card_pkey PRIMARY KEY (id)
);

CREATE TABLE public.insight_article (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  category_id uuid REFERENCES public.insight_category(id) ON DELETE CASCADE,
  title text NOT NULL,
  subtitle text NOT NULL,
  icon_name text NOT NULL,
  color text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT insight_article_pkey PRIMARY KEY (id)
);

CREATE TABLE public.doctor_qna (
  id uuid NOT NULL DEFAULT extensions.uuid_generate_v4(),
  category_id uuid REFERENCES public.insight_category(id) ON DELETE CASCADE,
  doctor_name text NOT NULL,
  specialty text NOT NULL,
  question text NOT NULL,
  snippet text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT timezone('utc'::text, now()),
  CONSTRAINT doctor_qna_pkey PRIMARY KEY (id)
);

-- Enable RLS
ALTER TABLE public.insight_category ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.community_insight ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.insight_photo_card ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.insight_article ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.doctor_qna ENABLE ROW LEVEL SECURITY;

-- Allow public read access
CREATE POLICY "Enable read access for all users" ON public.insight_category FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.community_insight FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.insight_photo_card FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.insight_article FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.doctor_qna FOR SELECT USING (true);
