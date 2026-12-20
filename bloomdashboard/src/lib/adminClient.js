import { supabase } from './supabase';

export async function getAdminAuthHeaders(supabaseClient = supabase) {
  const { data } = await supabaseClient.auth.getSession();
  const accessToken = data?.session?.access_token;
  if (!accessToken) {
    throw new Error('Administrator sign-in required');
  }
  return {
    Authorization: `Bearer ${accessToken}`,
  };
}

export async function adminFetchJson(url, { method = 'GET', body, supabaseClient = supabase } = {}) {
  const authHeaders = await getAdminAuthHeaders(supabaseClient);
  const headers = { ...authHeaders };
  if (body !== undefined) {
    headers['Content-Type'] = 'application/json';
  }
  const res = await fetch(url, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(json.error || `Request failed (${res.status})`);
  }
  return json;
}

export async function adminUploadFile(bucket, file, supabaseClient = supabase) {
  const authHeaders = await getAdminAuthHeaders(supabaseClient);
  const formData = new FormData();
  formData.append('bucket', bucket);
  formData.append('file', file);
  const res = await fetch('/api/admin/upload', {
    method: 'POST',
    headers: authHeaders,
    body: formData,
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok || !json.publicUrl) {
    throw new Error(json.error || `Upload failed (${res.status})`);
  }
  return json.publicUrl;
}
