import test from 'node:test';
import assert from 'node:assert/strict';
import {
  extractBearerToken,
  isAuthorizedAdminUser,
  validateCatalogMutation,
  validateStorageUpload,
  verifyAdminRequest,
} from '../src/lib/adminAuth.js';

function makeRequest(authHeader) {
  return {
    headers: new Headers(authHeader ? { Authorization: authHeader } : {}),
  };
}

function makeFakeSupabase({ user = null, error = null } = {}) {
  return {
    auth: {
      async getUser() {
        return { data: { user }, error };
      },
    },
  };
}

test('verifyAdminRequest rejects anonymous caller (missing Bearer token) with 401', async () => {
  const res = await verifyAdminRequest(makeRequest(null), {
    supabaseClient: makeFakeSupabase(),
    env: { ADMIN_USER_IDS: 'admin-1' },
  });
  assert.equal(res.ok, false);
  assert.equal(res.status, 401);
});

test('verifyAdminRequest rejects invalid/expired JWT with 401', async () => {
  const res = await verifyAdminRequest(makeRequest('Bearer bad.jwt.token'), {
    supabaseClient: makeFakeSupabase({ user: null, error: { message: 'invalid' } }),
    env: { ADMIN_USER_IDS: 'admin-1' },
  });
  assert.equal(res.ok, false);
  assert.equal(res.status, 401);
});

test('verifyAdminRequest rejects regular authenticated user with 403', async () => {
  const res = await verifyAdminRequest(makeRequest('Bearer valid.jwt.token'), {
    supabaseClient: makeFakeSupabase({
      user: {
        id: 'user-regular',
        email: 'user@example.com',
        email_confirmed_at: '2026-01-01T00:00:00Z',
        user_metadata: { role: 'admin' }, // client-editable metadata must NEVER grant admin
        app_metadata: {},
      },
    }),
    env: { ADMIN_USER_IDS: 'admin-1', ADMIN_EMAILS: 'admin@example.com' },
  });
  assert.equal(res.ok, false);
  assert.equal(res.status, 403);
});

test('isAuthorizedAdminUser rejects unconfirmed email even if listed in ADMIN_EMAILS', () => {
  const allowed = isAuthorizedAdminUser(
    {
      id: 'user-2',
      email: 'admin@example.com',
      email_confirmed_at: null,
      app_metadata: {},
    },
    { ADMIN_EMAILS: 'admin@example.com' },
  );
  assert.equal(allowed, false);
});

test('verifyAdminRequest allows server-verified app_metadata.role=admin and ADMIN_USER_IDS', async () => {
  const byClaim = await verifyAdminRequest(makeRequest('Bearer valid.jwt.token'), {
    supabaseClient: makeFakeSupabase({
      user: { id: 'u-claim', app_metadata: { role: 'admin' } },
    }),
    env: {},
  });
  assert.equal(byClaim.ok, true);
  assert.equal(byClaim.user.id, 'u-claim');

  const byId = await verifyAdminRequest(makeRequest('Bearer valid.jwt.token'), {
    supabaseClient: makeFakeSupabase({
      user: { id: 'admin-uuid-1', app_metadata: {} },
    }),
    env: { ADMIN_USER_IDS: 'admin-uuid-1, admin-uuid-2' },
  });
  assert.equal(byId.ok, true);
});

test('extractBearerToken rejects malformed headers', () => {
  assert.equal(extractBearerToken(makeRequest('Basic abc')), null);
  assert.equal(extractBearerToken(makeRequest('Bearer tok with spaces')), null);
  assert.equal(extractBearerToken(makeRequest('Bearer abc.def.ghi')), 'abc.def.ghi');
});

test('validateStorageUpload enforces bucket, MIME, extension, and size limits', () => {
  // Reject unauthorized bucket (e.g., lab-report-pdf)
  assert.equal(
    validateStorageUpload({
      bucket: 'lab-report-pdf',
      fileName: 'report.pdf',
      mimeType: 'application/pdf',
      sizeBytes: 1000,
    }).ok,
    false,
  );

  // Reject SVG in stories, allow SVG in article-images
  assert.equal(
    validateStorageUpload({
      bucket: 'stories',
      fileName: 'banner.svg',
      mimeType: 'image/svg+xml',
      sizeBytes: 1000,
    }).ok,
    false,
  );
  const svgArticle = validateStorageUpload({
    bucket: 'article-images',
    fileName: '../../evil.svg',
    mimeType: 'image/svg+xml',
    sizeBytes: 2048,
  });
  assert.equal(svgArticle.ok, true);
  assert.equal(svgArticle.safePath.includes('..'), false);
  assert.equal(svgArticle.safePath.endsWith('.svg'), true);

  // Reject oversized file (> 1 MB)
  assert.equal(
    validateStorageUpload({
      bucket: 'article-images',
      fileName: 'big.jpg',
      mimeType: 'image/jpeg',
      sizeBytes: 2_000_000,
    }).ok,
    false,
  );
});

test('validateCatalogMutation enforces strict table and operation allowlists', () => {
  // Reject non-catalog user table
  assert.equal(
    validateCatalogMutation({
      table: 'profiles',
      operation: 'delete',
      id: '123',
    }).ok,
    false,
  );
  // Reject update without id
  assert.equal(
    validateCatalogMutation({
      table: 'pregnancy_sessions',
      operation: 'update',
      payload: { title: 'Test' },
    }).ok,
    false,
  );
  // Allow valid yoga_poses delete
  assert.equal(
    validateCatalogMutation({
      table: 'yoga_poses',
      operation: 'delete',
      id: 'pose-1',
    }).ok,
    true,
  );
});
