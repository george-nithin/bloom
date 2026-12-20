import { NextResponse } from 'next/server';
import {
  validateCatalogMutation,
  verifyAdminRequest,
} from '../../../../lib/adminAuth';

export async function POST(request) {
  const auth = await verifyAdminRequest(request);
  if (!auth.ok) {
    return NextResponse.json({ error: auth.error }, { status: auth.status });
  }

  let body;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: 'Invalid JSON body' }, { status: 400 });
  }

  const validation = validateCatalogMutation(body);
  if (!validation.ok) {
    return NextResponse.json({ error: validation.error }, { status: 400 });
  }

  const { table, operation, id, payload, onConflict } = validation;

  try {
    let query;
    if (operation === 'insert') {
      query = auth.supabase.from(table).insert([payload]).select();
    } else if (operation === 'update') {
      query = auth.supabase.from(table).update(payload).eq('id', id).select();
    } else if (operation === 'delete') {
      query = auth.supabase.from(table).delete().eq('id', id);
    } else if (operation === 'upsert') {
      query = onConflict
        ? auth.supabase.from(table).upsert([payload], { onConflict }).select()
        : auth.supabase.from(table).upsert([payload]).select();
    }

    const { data, error } = await query;
    if (error) {
      console.error('[API /api/admin/catalog] DB error:', error.message);
      return NextResponse.json({ error: 'Catalog operation failed' }, { status: 500 });
    }

    return NextResponse.json({ ok: true, data: data ?? null });
  } catch (error) {
    console.error('[API /api/admin/catalog] Internal error:', error?.message || error);
    return NextResponse.json({ error: 'Catalog request failed' }, { status: 500 });
  }
}
