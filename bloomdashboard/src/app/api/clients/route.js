import { createClient } from '@supabase/supabase-js';
import { NextResponse } from 'next/server';

export async function GET() {
  const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!supabaseUrl || !supabaseServiceKey) {
    return NextResponse.json({ error: 'Missing Supabase credentials' }, { status: 500 });
  }

  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  try {
    // Fetch users from auth.users (this requires service role key)
    const { data: authData, error: authErr } = await supabase.auth.admin.listUsers();
    if (authErr) throw authErr;

    // Fetch profile data from public.profiles
    const { data: profileData, error: profileErr } = await supabase.from('profiles').select('*');
    if (profileErr) throw profileErr;

    // Merge auth data with profile data
    const users = authData.users.map(user => {
      const profile = profileData.find(p => p.id === user.id) || {};
      
      // Attempt to extract name from user_metadata (like Google Auth full_name or name)
      const name = profile.name || user.user_metadata?.name || user.user_metadata?.full_name || 'Unknown User';
      
      return {
        ...profile,
        id: user.id,
        email: user.email,
        name: name,
        joined_date: profile.joined_date || user.created_at,
      };
    });

    return NextResponse.json(users);
  } catch (error) {
    console.error('Error fetching clients:', error);
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
