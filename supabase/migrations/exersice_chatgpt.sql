create extension if not exists pgcrypto;

create table if not exists public.exercises (
    id uuid primary key default gen_random_uuid(),

    name text not null,
    slug text unique,

    short_description text,
    instructions text,
    benefits text,

    exercise_type text,
    difficulty text default 'beginner',

    equipment text default 'none',
    duration_seconds integer,
    repetitions integer,
    sets integer,
    rest_seconds integer,

    target_area text,
    muscle_groups text[],

    -- Women's health categories
    menstrual_phase boolean default false,
    follicular_phase boolean default false,
    ovulation_phase boolean default false,
    luteal_phase boolean default false,

    pms boolean default false,
    period_pain boolean default false,

    pregnancy boolean default false,
    first_trimester boolean default false,
    second_trimester boolean default false,
    third_trimester boolean default false,
    postpartum boolean default false,

    pcod boolean default false,
    pcos boolean default false,

    general_exercise boolean default false,
    morning_exercise boolean default false,
    evening_exercise boolean default false,

    -- Exercise suitability
    intensity text default 'gentle',
    suitable_for_beginner boolean default true,

    contraindications text,
    modifications text,

    -- AI generation
    image_prompt text,
    image_status text default 'pending',

    image_url text,
    thumbnail_url text,

    image_format text default 'webp',
    image_width integer default 1024,
    image_height integer default 1536,

    -- Storage
    storage_bucket text default 'workout-images',
    storage_path text,

    -- Ordering
    sort_order integer default 0,
    is_active boolean default true,

    created_at timestamptz default now(),
    updated_at timestamptz default now()
);

//////////////

create table if not exists public.exercise_categories (
    id uuid primary key default gen_random_uuid(),

    name text not null,
    slug text unique not null,

    description text,

    category_type text,

    icon text,

    sort_order integer default 0,

    is_active boolean default true,

    created_at timestamptz default now()
);

/////////////////

insert into public.exercise_categories
(name, slug, category_type, sort_order)
values

('Menstrual Phase', 'menstrual-phase', 'cycle', 1),
('Follicular Phase', 'follicular-phase', 'cycle', 2),
('Ovulation Phase', 'ovulation-phase', 'cycle', 3),
('Luteal Phase', 'luteal-phase', 'cycle', 4),

('PMS', 'pms', 'women-health', 5),
('Period Pain Relief', 'period-pain-relief', 'women-health', 6),

('Pregnancy', 'pregnancy', 'pregnancy', 7),
('1st Trimester', 'first-trimester', 'pregnancy', 8),
('2nd Trimester', 'second-trimester', 'pregnancy', 9),
('3rd Trimester', 'third-trimester', 'pregnancy', 10),
('Postpartum', 'postpartum', 'pregnancy', 11),

('General Exercise', 'general-exercise', 'general', 12),
('Morning Exercise', 'morning-exercise', 'time', 13),
('Evening Exercise', 'evening-exercise', 'time', 14),

('PCOD', 'pcod', 'women-health', 15),
('PCOS', 'pcos', 'women-health', 16),
('Hormonal Wellness', 'hormonal-wellness', 'women-health', 17),
('Pelvic Floor', 'pelvic-floor', 'women-health', 18),

('Daily Challenge', 'daily-challenge', 'challenge', 19),
('Weekly Challenge', 'weekly-challenge', 'challenge', 20);

////////////////

create table if not exists public.exercise_category_map (
    exercise_id uuid not null references public.exercises(id) on delete cascade,
    category_id uuid not null references public.exercise_categories(id) on delete cascade,

    primary key (exercise_id, category_id)
);

//////////////////////

create table if not exists public.challenges (
    id uuid primary key default gen_random_uuid(),

    title text not null,
    slug text unique not null,

    description text,

    challenge_type text not null,

    start_date date,
    end_date date,

    duration_days integer,

    difficulty text default 'beginner',

    cover_image_url text,

    is_active boolean default true,

    created_at timestamptz default now(),
    updated_at timestamptz default now()
);

/////////////////////////

create table if not exists public.challenge_exercises (
    id uuid primary key default gen_random_uuid(),

    challenge_id uuid not null
        references public.challenges(id)
        on delete cascade,

    exercise_id uuid not null
        references public.exercises(id)
        on delete cascade,

    day_number integer,
    exercise_order integer default 0,

    duration_seconds integer,
    repetitions integer,
    sets integer,

    created_at timestamptz default now()
);

////////////////////////////

create table if not exists public.exercise_image_jobs (
    id uuid primary key default gen_random_uuid(),

    exercise_id uuid not null
        references public.exercises(id)
        on delete cascade,

    prompt text not null,

    model text,

    status text default 'pending',

    attempt_count integer default 0,

    width integer default 1024,
    height integer default 1536,

    format text default 'webp',

    transparent_background boolean default true,

    source_image_url text,

    generated_image_url text,

    storage_path text,

    error_message text,

    created_at timestamptz default now(),
    started_at timestamptz,
    completed_at timestamptz
);