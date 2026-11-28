-- ============================================================================
-- Phase 1 Security & Privacy Lock-Down Migration
-- Fixes:
--   C1: Make lab-report-pdf storage bucket private with owner-only SELECT RLS
--   C2: Restrict public/open RLS policies on content and private user tables
-- ============================================================================

-- ── 1. Lock down lab-report-pdf Storage Bucket (C1) ─────────────────────────
UPDATE storage.buckets
SET public = false
WHERE id = 'lab-report-pdf';

DROP POLICY IF EXISTS "Users can view their own files" ON storage.objects;
DROP POLICY IF EXISTS "Public can view user files if bucket is public" ON storage.objects;

CREATE POLICY "Users can view only their own lab report files"
  ON storage.objects
  FOR SELECT
  USING (
    bucket_id = 'lab-report-pdf'
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- ── 2. Lock down Global Content Tables (Read-Only for clients) (C2) ─────────
-- insight_category
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON public.insight_category;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.insight_category;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.insight_category;

-- community_insight
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON public.community_insight;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.community_insight;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.community_insight;

-- insight_photo_card
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON public.insight_photo_card;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.insight_photo_card;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.insight_photo_card;

-- insight_article
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON public.insight_article;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.insight_article;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.insight_article;

-- doctor_qna
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON public.doctor_qna;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.doctor_qna;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.doctor_qna;

-- premium_sessions & yoga_sessions (catalog tables: read-only for clients)
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'premium_sessions') THEN
    DROP POLICY IF EXISTS "Enable read/write for all on premium_sessions" ON public.premium_sessions;
    DROP POLICY IF EXISTS "Public read access for premium_sessions" ON public.premium_sessions;
    CREATE POLICY "Public read access for premium_sessions"
      ON public.premium_sessions FOR SELECT USING (true);
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'yoga_sessions') THEN
    DROP POLICY IF EXISTS "Enable read/write for all on yoga_sessions" ON public.yoga_sessions;
    DROP POLICY IF EXISTS "Public read access for yoga_sessions" ON public.yoga_sessions;
    CREATE POLICY "Public read access for yoga_sessions"
      ON public.yoga_sessions FOR SELECT USING (true);
  END IF;
END $$;

-- ── 3. Scope Private User Health Tables to auth.uid() (C2) ──────────────────
DO $$
BEGIN
  -- lab_biomarker
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'lab_biomarker') THEN
    ALTER TABLE public.lab_biomarker
      ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;
    DROP POLICY IF EXISTS "Public read access for lab_biomarker" ON public.lab_biomarker;
    DROP POLICY IF EXISTS "Users can manage own lab_biomarker" ON public.lab_biomarker;
    CREATE POLICY "Users can manage own lab_biomarker"
      ON public.lab_biomarker FOR ALL
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);
  END IF;

  -- partner_craving
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'partner_craving') THEN
    ALTER TABLE public.partner_craving
      ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;
    DROP POLICY IF EXISTS "Public read access for partner_craving" ON public.partner_craving;
    DROP POLICY IF EXISTS "Users can manage own partner_craving" ON public.partner_craving;
    CREATE POLICY "Users can manage own partner_craving"
      ON public.partner_craving FOR ALL
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);
  END IF;

  -- partner_appointment
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'partner_appointment') THEN
    ALTER TABLE public.partner_appointment
      ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;
    DROP POLICY IF EXISTS "Public read access for partner_appointment" ON public.partner_appointment;
    DROP POLICY IF EXISTS "Users can manage own partner_appointment" ON public.partner_appointment;
    CREATE POLICY "Users can manage own partner_appointment"
      ON public.partner_appointment FOR ALL
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);
  END IF;
END $$;
