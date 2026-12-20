import { NextResponse } from 'next/server';
import {
  validateStorageUpload,
  verifyAdminRequest,
} from '../../../../lib/adminAuth';

export async function POST(request) {
  const auth = await verifyAdminRequest(request);
  if (!auth.ok) {
    return NextResponse.json({ error: auth.error }, { status: auth.status });
  }

  try {
    const formData = await request.formData();
    const bucket = String(formData.get('bucket') || '').trim();
    const file = formData.get('file');

    if (!file || typeof file.arrayBuffer !== 'function') {
      return NextResponse.json({ error: 'File is required' }, { status: 400 });
    }

    const validation = validateStorageUpload({
      bucket,
      fileName: file.name || '',
      mimeType: file.type || '',
      sizeBytes: typeof file.size === 'number' ? file.size : 0,
    });

    if (!validation.ok) {
      return NextResponse.json({ error: validation.error }, { status: 400 });
    }

    const buffer = Buffer.from(await file.arrayBuffer());
    const { error: uploadError } = await auth.supabase.storage
      .from(bucket)
      .upload(validation.safePath, buffer, {
        contentType: validation.mimeType,
        upsert: false,
      });

    if (uploadError) {
      console.error('[API /api/admin/upload] Storage error:', uploadError.message);
      return NextResponse.json({ error: 'Upload failed' }, { status: 500 });
    }

    const { data } = auth.supabase.storage
      .from(bucket)
      .getPublicUrl(validation.safePath);

    return NextResponse.json({
      publicUrl: data.publicUrl,
      path: validation.safePath,
    });
  } catch (error) {
    console.error('[API /api/admin/upload] Internal error:', error?.message || error);
    return NextResponse.json({ error: 'Upload request failed' }, { status: 500 });
  }
}
