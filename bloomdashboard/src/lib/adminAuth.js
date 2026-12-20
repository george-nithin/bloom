import crypto from 'crypto';
import { createClient } from '@supabase/supabase-js';

export const ALLOWED_UPLOAD_BUCKETS = Object.freeze({
  'article-images': {
    maxBytes: 1048576, // 1 MB
    mimeTypes: new Set([
      'image/jpeg',
      'image/png',
      'image/webp',
      'image/svg+xml',
    ]),
    extensions: new Set(['jpg', 'jpeg', 'png', 'webp', 'svg']),
  },
  stories: {
    maxBytes: 1048576, // 1 MB
    mimeTypes: new Set(['image/jpeg', 'image/png', 'image/webp']),
    extensions: new Set(['jpg', 'jpeg', 'png', 'webp']),
  },
});

export const ALLOWED_CATALOG_TABLES = new Set([
  'yoga_poses',
  'pregnancy_sessions',
  'daily_stories',
]);

export const ALLOWED_CATALOG_OPS = new Set([
  'insert',
  'update',
  'delete',
  'upsert',
]);

export function parseAllowlist(rawValue, { lowercase = false } = {}) {
  if (!rawValue || typeof rawValue !== 'string') return new Set();
  return new Set(
    rawValue
      .split(',')
      .map((item) => item.trim())
      .filter(Boolean)
      .map((item) => (lowercase ? item.toLowerCase() : item)),
  );
}

/**
 * Independent server-side admin authorization check.
 * NEVER trusts client-supplied headers, query params, or user_metadata.
 */
export function isAuthorizedAdminUser(user, env = process.env) {
  if (!user || typeof user !== 'object' || !user.id) return false;

  // 1. Server-managed JWT app_metadata claim (cannot be edited by end users)
  if (user.app_metadata?.role === 'admin') {
    return true;
  }

  // 2. Server-only ADMIN_USER_IDS allowlist
  const adminIds = parseAllowlist(env.ADMIN_USER_IDS);
  if (adminIds.has(String(user.id))) {
    return true;
  }

  // 3. Server-only ADMIN_EMAILS allowlist (requires verified email from Supabase Auth)
  const adminEmails = parseAllowlist(env.ADMIN_EMAILS, { lowercase: true });
  const verifiedEmail =
    typeof user.email === 'string' && Boolean(user.email_confirmed_at)
      ? user.email.trim().toLowerCase()
      : null;
  if (verifiedEmail && adminEmails.has(verifiedEmail)) {
    return true;
  }

  return false;
}

export function extractBearerToken(request) {
  const authHeader =
    request?.headers?.get?.('authorization') ||
    request?.headers?.get?.('Authorization') ||
    '';
  if (typeof authHeader !== 'string') return null;
  const match = authHeader.match(/^Bearer\s+([A-Za-z0-9._-]+)$/i);
  return match ? match[1] : null;
}

export function createServiceSupabaseClient(env = process.env) {
  const supabaseUrl = env.NEXT_PUBLIC_SUPABASE_URL;
  const supabaseServiceKey = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!supabaseUrl || !supabaseServiceKey) {
    return null;
  }
  return createClient(supabaseUrl, supabaseServiceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

/**
 * Verifies the caller's Supabase JWT server-side via auth.getUser(token)
 * and checks independent server-side admin authorization.
 */
export async function verifyAdminRequest(request, { env = process.env, supabaseClient } = {}) {
  const token = extractBearerToken(request);
  if (!token) {
    return { ok: false, status: 401, error: 'Authentication required' };
  }

  const supabase = supabaseClient || createServiceSupabaseClient(env);
  if (!supabase) {
    return { ok: false, status: 500, error: 'Server configuration unavailable' };
  }

  try {
    const { data, error } = await supabase.auth.getUser(token);
    if (error || !data?.user) {
      return { ok: false, status: 401, error: 'Invalid or expired session' };
    }

    if (!isAuthorizedAdminUser(data.user, env)) {
      return { ok: false, status: 403, error: 'Administrator authorization required' };
    }

    return { ok: true, user: data.user, supabase };
  } catch {
    return { ok: false, status: 401, error: 'Session verification failed' };
  }
}

export function validateStorageUpload({ bucket, fileName, mimeType, sizeBytes }) {
  const config = ALLOWED_UPLOAD_BUCKETS[bucket];
  if (!config) {
    return { ok: false, error: 'Unsupported storage bucket' };
  }

  if (typeof sizeBytes !== 'number' || sizeBytes <= 0 || sizeBytes > config.maxBytes) {
    return { ok: false, error: `File size must be between 1 byte and ${config.maxBytes} bytes` };
  }

  const normalizedMime = typeof mimeType === 'string' ? mimeType.trim().toLowerCase() : '';
  if (!config.mimeTypes.has(normalizedMime)) {
    return { ok: false, error: 'Unsupported file MIME type for this bucket' };
  }

  const rawName = typeof fileName === 'string' ? fileName : '';
  const ext = rawName.includes('.') ? rawName.split('.').pop().trim().toLowerCase() : '';
  if (!config.extensions.has(ext)) {
    return { ok: false, error: 'Unsupported file extension for this bucket' };
  }

  const safePath = `${Date.now()}_${crypto.randomBytes(8).toString('hex')}.${ext}`;
  return { ok: true, safePath, mimeType: normalizedMime };
}

export function validateCatalogMutation(body) {
  if (!body || typeof body !== 'object') {
    return { ok: false, error: 'Invalid request payload' };
  }

  const { table, operation, id, payload, onConflict } = body;
  if (!ALLOWED_CATALOG_TABLES.has(table)) {
    return { ok: false, error: 'Table is not permitted for catalog mutation' };
  }

  if (!ALLOWED_CATALOG_OPS.has(operation)) {
    return { ok: false, error: 'Unsupported operation' };
  }

  if ((operation === 'update' || operation === 'delete') && (!id || typeof id !== 'string')) {
    return { ok: false, error: 'Valid record id is required for update/delete' };
  }

  if ((operation === 'insert' || operation === 'update' || operation === 'upsert')) {
    if (!payload || typeof payload !== 'object' || Array.isArray(payload)) {
      return { ok: false, error: 'Object payload is required for write operations' };
    }
  }

  if (onConflict !== undefined && (typeof onConflict !== 'string' || !/^[a-z0-9_]+$/.test(onConflict))) {
    return { ok: false, error: 'Invalid onConflict column name' };
  }

  return { ok: true, table, operation, id, payload, onConflict };
}
