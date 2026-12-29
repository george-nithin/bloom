-- Remote app version configuration for in-app update prompts.
-- Update `latest_version`, `latest_build_number`, and optional `min_supported_build_number`
-- whenever you publish a new release to Google Play or the App Store.

CREATE TABLE IF NOT EXISTS public.app_version_config (
  platform TEXT PRIMARY KEY CHECK (platform IN ('android', 'ios')),
  latest_version TEXT NOT NULL,
  latest_build_number INTEGER NOT NULL CHECK (latest_build_number > 0),
  min_supported_build_number INTEGER NOT NULL DEFAULT 1 CHECK (min_supported_build_number > 0),
  title TEXT NOT NULL DEFAULT 'New Version Available',
  message TEXT NOT NULL DEFAULT 'A new version of Bloom is available with improvements and bug fixes. Update now for the best experience.',
  store_url TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.app_version_config ENABLE ROW LEVEL SECURITY;

-- Anyone (including signed-out guests) can read the current app version config.
DROP POLICY IF EXISTS "Public read app_version_config" ON public.app_version_config;
CREATE POLICY "Public read app_version_config"
  ON public.app_version_config FOR SELECT
  USING (true);

INSERT INTO public.app_version_config (
  platform,
  latest_version,
  latest_build_number,
  min_supported_build_number,
  title,
  message,
  store_url,
  is_active
)
VALUES
  (
    'android',
    '1.0.0',
    2,
    1,
    'Update Available',
    'A new version of Bloom is available on Google Play with improvements and bug fixes.',
    'https://play.google.com/store/apps/details?id=com.bloom.app.bloom',
    TRUE
  ),
  (
    'ios',
    '1.0.0',
    2,
    1,
    'Update Available',
    'A new version of Bloom is available on the App Store with improvements and bug fixes.',
    'https://apps.apple.com',
    TRUE
  )
ON CONFLICT (platform) DO NOTHING;
