import { NextResponse } from 'next/server';
import { verifyAdminRequest } from '../../../lib/adminAuth';

const SAFE_PROFILE_COLUMNS =
  'id, name, cycle_phase, journal_count, reminders_completed, joined_date, account_type';

export async function GET(request) {
  const auth = await verifyAdminRequest(request);
  if (!auth.ok) {
    return NextResponse.json({ error: auth.error }, { status: auth.status });
  }

  const { supabase } = auth;

  try {
    const { data: authData, error: authErr } = await supabase.auth.admin.listUsers();
    if (authErr) throw authErr;

    const { data: profileData, error: profileErr } = await supabase
      .from('profiles')
      .select(SAFE_PROFILE_COLUMNS);
    if (profileErr) throw profileErr;

    const profilesById = new Map((profileData || []).map((p) => [p.id, p]));

    const users = (authData?.users || []).map((user) => {
      const profile = profilesById.get(user.id) || {};
      const name =
        profile.name ||
        user.user_metadata?.name ||
        user.user_metadata?.full_name ||
        'Unknown User';

      return {
        id: user.id,
        email: user.email || null,
        name,
        cycle_phase: profile.cycle_phase ?? null,
        journal_count: profile.journal_count ?? 0,
        reminders_completed: profile.reminders_completed ?? null,
        joined_date: profile.joined_date || user.created_at,
        account_type: profile.account_type ?? null,
      };
    });

    return NextResponse.json(users);
  } catch (error) {
    console.error('[API /api/clients] Internal error:', error?.message || error);
    return NextResponse.json({ error: 'Failed to load clients' }, { status: 500 });
  }
}
