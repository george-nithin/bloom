-- ============================================================================
-- Bloom — Daily Stories v2 Sample Seed Data (Unpublished by Default)
-- File: supabase/migrations/20261220000002_daily_stories_v2_sample_seed.sql
--
-- Contains 3 complete v2 sample stories demonstrating the 4-layer architecture:
--   1. Understanding Your Fertile Window (6 slides)
--   2. Understanding Menstrual Cramps (6 slides)
--   3. Nourishing Your Body (6 slides)
--
-- Notes:
--   - All sample stories have `is_published = false` so they do NOT appear
--     to production users until explicitly published for testing.
--   - All `illustration_url` and `cover_image_url` values are NULL until real
--     transparent WebP illustrations are uploaded to Supabase Storage.
--   - No fabricated medical references or medical-review claims are included.
--   - Idempotent via deterministic UUIDs + ON CONFLICT DO NOTHING.
-- ============================================================================

BEGIN;

-- ── Story 1: Understanding Your Fertile Window ──────────────────────────────
INSERT INTO public.daily_stories (
  id, title, description, images, phases, cover_image_url, category, place,
  cover_background_color, cover_text_color, color_palette, background_mode,
  background_style, is_published, sort_order, content_version
) VALUES (
  '11111111-1111-4111-8111-111111111101',
  'Understanding Your Fertile Window',
  'Learn how ovulation, cycle signals, and timing work together across your cycle.',
  '[]'::jsonb,
  '["Follicular", "Ovulation"]'::jsonb,
  NULL,
  'Fertility',
  'home',
  '#0F766E',
  '#FFFFFF',
  '{"id": "emerald_teal", "primary": "#0F766E", "secondary": "#14B8A6", "accent": "#FBBF24", "dark": "#0B4F4A", "light": "#CCFBF1", "text": "#FFFFFF"}'::jsonb,
  'sequential',
  'layered_waves',
  false,
  10,
  2
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.daily_story_slides (
  id, story_id, slide_order, heading, content, content_blocks,
  illustration_url, illustration_alt, illustration_alignment, illustration_scale,
  background_style, layout_type, slide_type, duration_seconds, source_references
) VALUES
(
  '11111111-1111-4111-8111-111111111111',
  '11111111-1111-4111-8111-111111111101',
  0,
  'Understanding Your Fertile Window',
  'A clear, practical guide to what happens around ovulation and what cycle predictions can and cannot tell you.',
  '[
    {"type": "paragraph", "text": "Your cycle changes every day, and a short window near ovulation plays a central role in fertility."},
    {"type": "highlight", "title": "In this story", "text": "How ovulation works, body signals to notice, and why calendar estimates have limits."}
  ]'::jsonb,
  NULL,
  'Editorial illustration of a blooming botanical calendar representing the menstrual cycle rhythm',
  'center',
  1.00,
  'layered_waves',
  'title_cover',
  'cover',
  6,
  '[]'::jsonb
),
(
  '11111111-1111-4111-8111-111111111112',
  '11111111-1111-4111-8111-111111111101',
  1,
  'What Is Fertility in a Cycle?',
  'Conception is only possible during a limited number of days in each menstrual cycle, centred around the release of an egg.',
  '[
    {"type": "paragraph", "text": "Conception is only possible during a limited set of days in each cycle, centred around ovulation."},
    {"type": "bullet_list", "items": [
      "An egg is typically viable for about 12 to 24 hours after release.",
      "Sperm can survive in the reproductive tract for up to 5 days under favourable conditions."
    ]}
  ]'::jsonb,
  NULL,
  'Minimal anatomical diagram showing the ovary and egg release during a cycle',
  'center',
  1.00,
  'organic_shapes',
  'illustration_top',
  'introduction',
  8,
  '[]'::jsonb
),
(
  '11111111-1111-4111-8111-111111111113',
  '11111111-1111-4111-8111-111111111101',
  2,
  'Ovulation and the Fertile Window',
  'Together, the days leading up to ovulation and the day of ovulation itself make up the fertile window—roughly six days in a typical ovulatory cycle.',
  '[
    {"type": "paragraph", "text": "Because sperm can wait for the egg, the fertile window includes the five days before ovulation plus ovulation day itself."},
    {"type": "takeaway", "text": "Ovulation timing varies from person to person and can even shift from cycle to cycle."}
  ]'::jsonb,
  NULL,
  'Visual timeline metaphor highlighting a glowing 6-day window along a curved cycle arc',
  'center',
  1.00,
  'soft_curves',
  'illustration_top',
  'explanation',
  9,
  '[]'::jsonb
),
(
  '11111111-1111-4111-8111-111111111114',
  '11111111-1111-4111-8111-111111111101',
  3,
  'Body Signals Around Ovulation',
  'Many people notice subtle physical changes as estrogen rises before ovulation, such as clearer, stretchier cervical mucus or mild one-sided lower abdominal sensations.',
  '[
    {"type": "subheading", "text": "Common observations"},
    {"type": "bullet_list", "items": [
      "Cervical mucus often becomes clearer, slippery, and egg-white-like.",
      "Some people notice mild lower pelvic twinges or breast sensitivity.",
      "Basal body temperature typically rises slightly after ovulation has already occurred."
    ]}
  ]'::jsonb,
  NULL,
  'Expressive editorial character noting gentle body cues in a wellness journal',
  'center',
  1.00,
  'abstract_circles',
  'illustration_top',
  'content',
  10,
  '[]'::jsonb
),
(
  '11111111-1111-4111-8111-111111111115',
  '11111111-1111-4111-8111-111111111101',
  4,
  'Important Prediction Limitations',
  'App-estimated fertile windows are informational estimates based on logged cycle history. They do not guarantee pregnancy probability and must not be used as contraception.',
  '[
    {"type": "warning", "title": "Not for contraception", "text": "Predicted fertile windows are estimates only and are not a reliable method of preventing pregnancy."},
    {"type": "paragraph", "text": "Stress, illness, travel, sleep changes, and natural cycle variation can shift ovulation unexpectedly."}
  ]'::jsonb,
  NULL,
  'Editorial compass illustration showing approximate guidance rather than fixed certainty',
  'center',
  1.00,
  'editorial_color_block',
  'illustration_top',
  'disclaimer',
  10,
  '[]'::jsonb
),
(
  '11111111-1111-4111-8111-111111111116',
  '11111111-1111-4111-8111-111111111101',
  5,
  'Key Takeaways',
  'Consistent period and symptom logging helps you spot your own patterns over time, while clinical questions are always best discussed with a qualified healthcare professional.',
  '[
    {"type": "numbered_list", "items": [
      "The fertile window spans the days right before ovulation through ovulation day.",
      "Body cues like cervical mucus complement calendar tracking.",
      "Predictions are estimates—never rely on them alone for contraception."
    ]},
    {"type": "takeaway", "text": "Track consistently to understand your unique rhythm."}
  ]'::jsonb,
  NULL,
  'Warm celebratory botanical emblem symbolising body literacy and awareness',
  'center',
  1.00,
  'layered_tonal',
  'illustration_top',
  'summary',
  9,
  '[]'::jsonb
) ON CONFLICT (id) DO NOTHING;

-- ── Story 2: Understanding Menstrual Cramps ─────────────────────────────────
INSERT INTO public.daily_stories (
  id, title, description, images, phases, cover_image_url, category, place,
  cover_background_color, cover_text_color, color_palette, background_mode,
  background_style, is_published, sort_order, content_version
) VALUES (
  '22222222-2222-4222-8222-222222222201',
  'Understanding Menstrual Cramps',
  'Why period cramps happen, everyday ways to find comfort, and signs worth discussing with a doctor.',
  '[]'::jsonb,
  '["Menstruation", "Luteal"]'::jsonb,
  NULL,
  'Period Care',
  'home',
  '#9F1239',
  '#FFFFFF',
  '{"id": "burgundy_rose", "primary": "#9F1239", "secondary": "#E11D48", "accent": "#FDA4AF", "dark": "#6B0F28", "light": "#FFE4E6", "text": "#FFFFFF"}'::jsonb,
  'fixed',
  'organic_shapes',
  false,
  20,
  2
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.daily_story_slides (
  id, story_id, slide_order, heading, content, content_blocks,
  illustration_url, illustration_alt, illustration_alignment, illustration_scale,
  background_style, layout_type, slide_type, duration_seconds, source_references
) VALUES
(
  '22222222-2222-4222-8222-222222222211',
  '22222222-2222-4222-8222-222222222201',
  0,
  'Understanding Menstrual Cramps',
  'What causes period pain, practical comfort strategies, and when pain deserves medical attention.',
  '[
    {"type": "paragraph", "text": "Period cramps are common, but understanding why they happen can make managing them feel much more grounded."},
    {"type": "highlight", "title": "What you will learn", "text": "The biology of cramps, gentle relief ideas, and signs to check with a clinician."}
  ]'::jsonb,
  NULL,
  'Editorial illustration of a woman wrapped in a warm blanket with a soothing cup of tea',
  'center',
  1.00,
  'organic_shapes',
  'title_cover',
  'cover',
  6,
  '[]'::jsonb
),
(
  '22222222-2222-4222-8222-222222222212',
  '22222222-2222-4222-8222-222222222201',
  1,
  'Why Cramps Happen',
  'During menstruation, natural chemical messengers called prostaglandins help the uterus gently contract to shed its lining. Higher prostaglandin levels can trigger stronger contractions.',
  '[
    {"type": "paragraph", "text": "As your period begins, the uterine lining releases compounds called prostaglandins that signal the uterine muscle to contract."},
    {"type": "takeaway", "text": "Stronger contractions temporarily reduce blood flow to the tissue, which creates that familiar cramping ache."}
  ]'::jsonb,
  NULL,
  'Stylised anatomical illustration depicting gentle rhythmic wave lines around the uterus',
  'center',
  1.00,
  'layered_waves',
  'illustration_top',
  'explanation',
  9,
  '[]'::jsonb
),
(
  '22222222-2222-4222-8222-222222222213',
  '22222222-2222-4222-8222-222222222201',
  2,
  'Common Companion Symptoms',
  'Cramps often start just before or on the first day of bleeding and may come with lower back ache, fatigue, digestive shifts, or mild headaches.',
  '[
    {"type": "bullet_list", "items": [
      "Throbbing or dull ache in the lower abdomen or lower back.",
      "Fatigue or lower energy during the first 1 to 2 days of flow.",
      "Mild bloating or digestive changes linked to prostaglandins."
    ]}
  ]'::jsonb,
  NULL,
  'Expressive character resting comfortably with gentle botanical shapes around her',
  'center',
  1.00,
  'soft_curves',
  'illustration_top',
  'content',
  8,
  '[]'::jsonb
),
(
  '22222222-2222-4222-8222-222222222214',
  '22222222-2222-4222-8222-222222222201',
  3,
  'Gentle Self-Care Approaches',
  'Warmth, light movement, hydration, and rest can help ease mild to moderate discomfort for many people.',
  '[
    {"type": "subheading", "text": "Comfort ideas to try"},
    {"type": "bullet_list", "items": [
      "Apply a warm heating pad or hot water bottle to your lower abdomen.",
      "Try gentle stretching, restorative yoga, or a slow walk to encourage circulation.",
      "Stay hydrated with warm water or herbal infusions and prioritise rest."
    ]}
  ]'::jsonb,
  NULL,
  'Editorial illustration of a warm heating pad, yoga mat, and herbal tea mug',
  'center',
  1.00,
  'diagonal_composition',
  'illustration_top',
  'tips',
  9,
  '[]'::jsonb
),
(
  '22222222-2222-4222-8222-222222222215',
  '22222222-2222-4222-8222-222222222201',
  4,
  'When to Seek Medical Advice',
  'Severe pain that disrupts daily life is not something you simply have to endure. Consider speaking with a healthcare provider if symptoms escalate.',
  '[
    {"type": "warning", "title": "Check in with a clinician if you notice", "text": "Pain that regularly stops you from work or school, worsens over time, comes with very heavy bleeding, or persists outside your period."}
  ]'::jsonb,
  NULL,
  'Warm editorial illustration of a supportive conversation with a healthcare professional',
  'center',
  1.00,
  'editorial_color_block',
  'illustration_top',
  'warning',
  9,
  '[]'::jsonb
),
(
  '22222222-2222-4222-8222-222222222216',
  '22222222-2222-4222-8222-222222222201',
  5,
  'Listen to Your Body',
  'Logging cramp intensity and what brings relief helps you build a personalised comfort toolkit and gives your clinician helpful context if you ever need care.',
  '[
    {"type": "takeaway", "text": "Mild cramps are common, warmth and gentle movement often help, and severe or worsening pain always deserves professional support."}
  ]'::jsonb,
  NULL,
  'Calm botanical heart illustration symbolising self-compassion and comfort',
  'center',
  1.00,
  'radial_gradient',
  'illustration_top',
  'summary',
  8,
  '[]'::jsonb
) ON CONFLICT (id) DO NOTHING;

-- ── Story 3: Nourishing Your Body ───────────────────────────────────────────
INSERT INTO public.daily_stories (
  id, title, description, images, phases, cover_image_url, category, place,
  cover_background_color, cover_text_color, color_palette, background_mode,
  background_style, is_published, sort_order, content_version
) VALUES (
  '33333333-3333-4333-8333-333333333301',
  'Nourishing Your Body',
  'Everyday nutrition, hydration, and movement habits that support steady energy throughout your cycle.',
  '[]'::jsonb,
  '["Menstruation", "Follicular", "Ovulation", "Luteal"]'::jsonb,
  NULL,
  'Wellness',
  'home',
  '#C2410C',
  '#FFFFFF',
  '{"id": "terracotta_sun", "primary": "#C2410C", "secondary": "#EA580C", "accent": "#FDE047", "dark": "#7C2D12", "light": "#FFEDD5", "text": "#FFFFFF"}'::jsonb,
  'random_per_slide',
  'geometric_shapes',
  false,
  30,
  2
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.daily_story_slides (
  id, story_id, slide_order, heading, content, content_blocks,
  illustration_url, illustration_alt, illustration_alignment, illustration_scale,
  background_style, layout_type, slide_type, duration_seconds, source_references
) VALUES
(
  '33333333-3333-4333-8333-333333333311',
  '33333333-3333-4333-8333-333333333301',
  0,
  'Nourishing Your Body',
  'Simple, sustainable nourishment, hydration, and movement habits that adapt to how you feel each day.',
  '[
    {"type": "paragraph", "text": "Supporting your wellbeing does not require rigid rules—small, steady daily choices add up."},
    {"type": "highlight", "title": "Core pillars", "text": "Balanced meals, consistent hydration, joyful movement, and restful routines."}
  ]'::jsonb,
  NULL,
  'Vibrant editorial illustration of colourful whole foods, herbs, and a sunlit water carafe',
  'center',
  1.00,
  'geometric_shapes',
  'title_cover',
  'cover',
  6,
  '[]'::jsonb
),
(
  '33333333-3333-4333-8333-333333333312',
  '33333333-3333-4333-8333-333333333301',
  1,
  'Balanced, Colourful Nutrition',
  'Pairing complex carbohydrates, protein, healthy fats, and fibre helps keep blood sugar and mood steadier across busy days.',
  '[
    {"type": "bullet_list", "items": [
      "Include iron-rich greens, legumes, or lean proteins—especially around your period.",
      "Add colourful fruits and vegetables for fibre and micronutrients.",
      "Healthy fats like olive oil, nuts, and seeds support lasting satiety."
    ]}
  ]'::jsonb,
  NULL,
  'Editorial bowl illustration bursting with leafy greens, citrus, grains, and seeds',
  'center',
  1.00,
  'organic_shapes',
  'illustration_top',
  'content',
  9,
  '[]'::jsonb
),
(
  '33333333-3333-4333-8333-333333333313',
  '33333333-3333-4333-8333-333333333301',
  2,
  'Hydration That Feels Effortless',
  'Even mild dehydration can amplify fatigue, headaches, and sluggishness. Keeping water within reach makes hydration automatic.',
  '[
    {"type": "paragraph", "text": "Water supports digestion, circulation, and focus throughout every phase of your cycle."},
    {"type": "takeaway", "text": "Try pairing a glass of water with routines you already do, like waking up or starting a meal."}
  ]'::jsonb,
  NULL,
  'Playful editorial illustration of a sparkling glass of water with mint and lemon',
  'center',
  1.00,
  'layered_waves',
  'illustration_top',
  'tips',
  8,
  '[]'::jsonb
),
(
  '33333333-3333-4333-8333-333333333314',
  '33333333-3333-4333-8333-333333333301',
  3,
  'Everyday Movement',
  'Movement does not have to mean intense workouts. Matching your activity to your energy level keeps momentum sustainable.',
  '[
    {"type": "bullet_list", "items": [
      "High-energy days: brisk walks, strength work, or dynamic flows.",
      "Lower-energy days: gentle stretching, mobility, or a short outdoor stroll.",
      "Consistency matters far more than perfection."
    ]}
  ]'::jsonb,
  NULL,
  'Expressive female character stretching outdoors surrounded by abstract shapes',
  'center',
  1.00,
  'diagonal_composition',
  'illustration_top',
  'content',
  9,
  '[]'::jsonb
),
(
  '33333333-3333-4333-8333-333333333315',
  '33333333-3333-4333-8333-333333333301',
  4,
  'Building Healthy Habits',
  'Start with one tiny, realistic habit at a time rather than overhauling everything at once.',
  '[
    {"type": "numbered_list", "items": [
      "Pick one small daily anchor (like an afternoon glass of water or 10-minute walk).",
      "Notice how it affects your energy and mood over a week.",
      "Adjust gently without guilt when life gets busy."
    ]}
  ]'::jsonb,
  NULL,
  'Editorial stepping-stone visual metaphor with warm ascending botanical accents',
  'center',
  1.00,
  'minimal_abstract',
  'illustration_top',
  'tips',
  9,
  '[]'::jsonb
),
(
  '33333333-3333-4333-8333-333333333316',
  '33333333-3333-4333-8333-333333333301',
  5,
  'Your Daily Rhythm',
  'Small acts of nourishment—balanced food, water, movement, and rest—work together to help you feel your best every day.',
  '[
    {"type": "takeaway", "text": "Nourishment is a daily practice, not an all-or-nothing rulebook."}
  ]'::jsonb,
  NULL,
  'Radiant botanical sun illustration representing steady everyday vitality',
  'center',
  1.00,
  'layered_tonal',
  'illustration_top',
  'summary',
  7,
  '[]'::jsonb
) ON CONFLICT (id) DO NOTHING;

COMMIT;
