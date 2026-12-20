-- ============================================================================
-- Bloom Phase 3.17 Finalisation — Post-Execution Verification (PASS / FAIL)
-- ============================================================================
-- STRICTLY READ-ONLY. Run AFTER executing Parts A, B, and (when unblocked) C.
-- Every critical check returns an explicit PASS or FAIL.
-- Uses aclexplode(...) grantee = 0 for PUBLIC (never has_*_privilege('PUBLIC')).
-- ============================================================================

WITH checks AS (
  -- 1. Part A columns exist with exact types & period_logs.updated_at is NOT NULL with 0 NULLs
  SELECT '1_part_a_schema_and_not_null' AS check_id,
    CASE WHEN (
      SELECT count(*) FROM (VALUES
        ('daily_logs','cervical_mucus','text','YES'),
        ('daily_logs','travel_status','text','YES'),
        ('daily_logs','illness_status','text','YES'),
        ('period_logs','updated_at','timestamptz','NO'),
        ('profiles','account_type','text','NO'),
        ('profiles','estimated_due_date','timestamptz','YES'),
        ('profiles','is_due_date_confirmed','bool','NO'),
        ('profiles','pregnancy_confirmation_date','timestamptz','YES'),
        ('profiles','pregnancy_confirmation_method','text','YES')
      ) AS req(tbl, col, udt, nullable)
      JOIN information_schema.columns c
        ON c.table_schema='public' AND c.table_name=req.tbl AND c.column_name=req.col
       AND c.udt_name=req.udt AND c.is_nullable=req.nullable
    ) = 9
    AND EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_schema='public' AND table_name='profiles' AND column_name='account_type'
        AND column_default IS NULL
    )
    AND EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_schema='public' AND table_name='profiles' AND column_name='is_due_date_confirmed'
        AND column_default ILIKE '%false%'
    )
    AND (SELECT count(*) FROM public.period_logs WHERE updated_at IS NULL) = 0
    THEN 'PASS' ELSE 'FAIL' END AS status,
    'null_updated_at=' || (SELECT count(*)::text FROM public.period_logs WHERE updated_at IS NULL) AS detail

  UNION ALL
  -- 1b. profiles.account_type CHECK constraint, immutability trigger, and valid values
  SELECT '1b_profiles_account_type_immutability',
    CASE WHEN EXISTS (
      SELECT 1 FROM pg_constraint con
      JOIN pg_class rel ON rel.oid = con.conrelid
      JOIN pg_namespace nsp ON nsp.oid = rel.relnamespace
      WHERE nsp.nspname = 'public' AND rel.relname = 'profiles'
        AND con.contype = 'c' AND con.conname = 'profiles_account_type_check'
        AND pg_get_constraintdef(con.oid) ILIKE '%individual%'
        AND pg_get_constraintdef(con.oid) ILIKE '%partner%'
    ) AND EXISTS (
      SELECT 1 FROM pg_trigger t
      JOIN pg_class c ON c.oid = t.tgrelid
      JOIN pg_namespace n ON n.oid = c.relnamespace
      JOIN pg_proc p ON p.oid = t.tgfoid
      WHERE n.nspname = 'public' AND c.relname = 'profiles'
        AND t.tgname = 'trg_profiles_immutable_account_type'
        AND p.proname = 'bloom_enforce_immutable_account_type'
        AND t.tgenabled <> 'D'
        AND NOT t.tgisinternal
    ) AND (
      SELECT count(*) FROM public.profiles
      WHERE account_type IS NULL OR account_type NOT IN ('individual', 'partner')
    ) = 0 THEN 'PASS' ELSE 'FAIL' END,
    'invalid_account_type_rows=' || (
      SELECT count(*)::text FROM public.profiles
      WHERE account_type IS NULL OR account_type NOT IN ('individual', 'partner')
    )

  UNION ALL
  -- 2. pregnancy_outcomes RLS enabled, 4 exact owner policies, zero PUBLIC/anon ACLs
  SELECT '2_pregnancy_outcomes_rls_and_acls',
    CASE WHEN (
      SELECT relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
      WHERE n.nspname='public' AND c.relname='pregnancy_outcomes'
    ) IS TRUE
    AND (
      SELECT count(*) FROM pg_policies
      WHERE schemaname='public' AND tablename='pregnancy_outcomes'
        AND policyname IN ('pregnancy_outcomes_owner_select','pregnancy_outcomes_owner_insert','pregnancy_outcomes_owner_update','pregnancy_outcomes_owner_delete')
    ) = 4
    AND (SELECT count(*) FROM pg_policies WHERE schemaname='public' AND tablename='pregnancy_outcomes') = 4
    AND (
      SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
      CROSS JOIN LATERAL aclexplode(COALESCE(c.relacl, acldefault('r', c.relowner))) a
      WHERE n.nspname='public' AND c.relname='pregnancy_outcomes'
        AND (a.grantee = 0 OR pg_get_userbyid(a.grantee) = 'anon')
    ) = 0
    THEN 'PASS' ELSE 'FAIL' END,
    'policies=' || (SELECT count(*)::text FROM pg_policies WHERE schemaname='public' AND tablename='pregnancy_outcomes')

  UNION ALL
  -- 3. All 3 Partner RPCs exist, SECURITY DEFINER, search_path pinned, trusted owner,
  --    ZERO PUBLIC/anon EXECUTE (via aclexplode proacl), authenticated EXECUTE = true
  SELECT '3_partner_rpcs_security_and_exec',
    CASE WHEN (
      SELECT count(*) FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
      JOIN pg_roles r ON r.oid = p.proowner
      WHERE n.nspname = 'public'
        AND p.proname IN ('accept_partner_pairing','disconnect_partner_pairing','get_partner_shared_snapshot')
        AND p.prosecdef = true
        AND (r.rolname = 'postgres' OR r.rolsuper)
        AND p.proconfig IS NOT NULL
        AND 'search_path=pg_catalog, public' = ANY(p.proconfig)
        AND has_function_privilege('authenticated', p.oid, 'EXECUTE') = true
        AND has_function_privilege('anon', p.oid, 'EXECUTE') = false
        AND NOT EXISTS (
          SELECT 1 FROM aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) a
          WHERE a.grantee = 0 AND a.privilege_type = 'EXECUTE'
        )
    ) = 3 THEN 'PASS' ELSE 'FAIL' END,
    'verified_rpcs=' || (
      SELECT count(*)::text FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname='public' AND p.proname IN ('accept_partner_pairing','disconnect_partner_pairing','get_partner_shared_snapshot')
    ) || '/3'

  UNION ALL
  -- 4. Cross-role single-active-pairing trigger & internal rate-limit table locked down
  SELECT '4_cross_role_uniqueness_trigger_and_ratelimit',
    CASE WHEN EXISTS (
      SELECT 1 FROM pg_trigger t
      JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace
      JOIN pg_proc p ON p.oid=t.tgfoid
      WHERE n.nspname='public' AND c.relname='partner_pairings'
        AND t.tgname='trg_partner_pairings_single_active_connection'
        AND p.proname='bloom_enforce_single_active_pairing' AND NOT t.tgisinternal
    ) AND (
      SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
      CROSS JOIN LATERAL aclexplode(COALESCE(c.relacl, acldefault('r', c.relowner))) a
      WHERE n.nspname='public' AND c.relname='partner_pairing_attempts'
        AND (a.grantee = 0 OR pg_get_userbyid(a.grantee) IN ('anon','authenticated'))
    ) = 0 THEN 'PASS' ELSE 'FAIL' END,
    'trigger_and_ratelimit_verified'

  UNION ALL
  -- 5. Expected indexes exist with exact definitions/predicates
  SELECT '5_required_indexes_definitions',
    CASE WHEN EXISTS (
      SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='idx_period_logs_user_start' AND indexdef ILIKE '%(user_id, start_date DESC)%'
    ) AND EXISTS (
      SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='idx_pregnancy_outcomes_user_ts' AND indexdef ILIKE '%(user_id, "timestamp" DESC)%'
    ) AND EXISTS (
      SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='idx_partner_pairings_waiting_code_norm' AND indexdef ILIKE '%UNIQUE%' AND indexdef ILIKE '%waiting%'
    ) AND EXISTS (
      SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='idx_partner_pairings_one_connected_creator' AND indexdef ILIKE '%UNIQUE%' AND indexdef ILIKE '%connected%'
    ) AND EXISTS (
      SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='idx_partner_pairings_one_connected_receiver' AND indexdef ILIKE '%UNIQUE%' AND indexdef ILIKE '%connected%'
    ) THEN 'PASS' ELSE 'FAIL' END,
    'all_5_index_definitions_checked'

  UNION ALL
  -- 6. Stories bucket has public SELECT ("Public Access") and ZERO client write policies (after M2b)
  SELECT '6_stories_bucket_no_client_writes',
    CASE WHEN EXISTS (
      SELECT 1 FROM pg_policies p
      WHERE p.schemaname='storage' AND p.tablename='objects'
        AND p.policyname='Public Access' AND p.cmd='SELECT'
        AND p.roles=ARRAY['public']::name[] AND p.qual='(bucket_id = ''stories''::text)' AND p.with_check IS NULL
    ) AND NOT EXISTS (
      SELECT 1 FROM pg_policies p
      WHERE p.schemaname='storage' AND p.tablename='objects'
        AND p.cmd IN ('INSERT','UPDATE','DELETE','ALL')
        AND (COALESCE(p.qual,'') ILIKE '%''stories''%' OR COALESCE(p.with_check,'') ILIKE '%''stories''%'
             OR (COALESCE(p.qual,'') NOT ILIKE '%bucket_id%' AND COALESCE(p.with_check,'') NOT ILIKE '%bucket_id%'))
    ) THEN 'PASS' ELSE 'FAIL' END,
    'stories_write_policies=' || (
      SELECT count(*)::text FROM pg_policies p
      WHERE p.schemaname='storage' AND p.tablename='objects'
        AND p.cmd IN ('INSERT','UPDATE','DELETE','ALL')
        AND (COALESCE(p.qual,'') ILIKE '%''stories''%' OR COALESCE(p.with_check,'') ILIKE '%''stories''%')
    )
)
SELECT jsonb_build_object(
  'overall_status', CASE WHEN bool_and(status = 'PASS') THEN 'PASS' ELSE 'FAIL' END,
  'checks', jsonb_agg(jsonb_build_object('check_id', check_id, 'status', status, 'detail', detail) ORDER BY check_id)
) AS stage2_postcheck_result
FROM checks;
