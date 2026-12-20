-- ============================================================================
-- Bloom Phase 3.17 Finalisation — Part C: Stories Storage Lockdown (FINAL)
-- ============================================================================
-- STATUS: BLOCKED PENDING PRODUCTION CMS DEPLOYMENT & UPLOAD TESTS
--         (401 anon, 403 non-admin, 200 admin upload via /api/admin/upload).
--
-- SCOPE:
--   * Exact expression identity check on "Authenticated inserts" (to drop).
--   * Exact expression identity check on "Public Access" (to preserve).
--   * Aborts if ANY unexpected INSERT, UPDATE, DELETE, or ALL policy affects
--     the `stories` bucket (including bucket-unscoped global write policies).
--   * Drops ONLY "Authenticated inserts" on storage.objects.
-- ============================================================================

BEGIN;

DO $$
DECLARE
  v_insert_match      INTEGER;
  v_select_match      INTEGER;
  v_unexpected_writes TEXT;
BEGIN
  -- 1. Exact identity of the INSERT policy to drop
  SELECT count(*) INTO v_insert_match
  FROM pg_policies p
  WHERE p.schemaname = 'storage'
    AND p.tablename = 'objects'
    AND p.policyname = 'Authenticated inserts'
    AND p.cmd = 'INSERT'
    AND p.roles = ARRAY['public']::name[]
    AND p.qual IS NULL
    AND p.with_check = '((bucket_id = ''stories''::text) AND (auth.role() = ''authenticated''::text))';

  IF v_insert_match <> 1 THEN
    RAISE EXCEPTION 'M2b ABORT: Exact policy "Authenticated inserts" on stories did not match expected live expression (found %).', v_insert_match;
  END IF;

  -- 2. Exact identity of the public SELECT policy to preserve
  SELECT count(*) INTO v_select_match
  FROM pg_policies p
  WHERE p.schemaname = 'storage'
    AND p.tablename = 'objects'
    AND p.policyname = 'Public Access'
    AND p.cmd = 'SELECT'
    AND p.roles = ARRAY['public']::name[]
    AND p.qual = '(bucket_id = ''stories''::text)'
    AND p.with_check IS NULL;

  IF v_select_match <> 1 THEN
    RAISE EXCEPTION 'M2b ABORT: Expected public SELECT policy "Public Access" on stories did not match live expression (found %).', v_select_match;
  END IF;

  -- 3. Abort if ANY other INSERT/UPDATE/DELETE/ALL policy can affect `stories`
  --    (either explicitly referencing 'stories' or lacking any bucket_id filter)
  SELECT string_agg(p.policyname || ' (' || p.cmd || ')', '; ')
  INTO v_unexpected_writes
  FROM pg_policies p
  WHERE p.schemaname = 'storage'
    AND p.tablename = 'objects'
    AND p.cmd IN ('INSERT', 'UPDATE', 'DELETE', 'ALL')
    AND p.policyname IS DISTINCT FROM 'Authenticated inserts'
    AND (
      COALESCE(p.qual, '') ILIKE '%''stories''%'
      OR COALESCE(p.with_check, '') ILIKE '%''stories''%'
      OR (COALESCE(p.qual, '') NOT ILIKE '%bucket_id%' AND COALESCE(p.with_check, '') NOT ILIKE '%bucket_id%')
    );

  IF v_unexpected_writes IS NOT NULL THEN
    RAISE EXCEPTION 'M2b ABORT: Unexpected write policy(ies) affecting stories bucket: %', v_unexpected_writes;
  END IF;
END $$;

DROP POLICY "Authenticated inserts" ON storage.objects;

COMMIT;
