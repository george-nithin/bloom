-- SQL script to create categories and cycle_phases tables

-- Categories Table
CREATE TABLE IF NOT EXISTS public.categories (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    icon TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Cycle Phases Table
CREATE TABLE IF NOT EXISTS public.cycle_phases (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    color_hex TEXT,
    order_index INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Insert default cycle phases
INSERT INTO public.cycle_phases (name, description, color_hex, order_index) VALUES
('Follicular', 'The time between the first day of the period and ovulation.', '#EADFF5', 1),
('Ovulation', 'When an ovary releases an egg.', '#FDE8E0', 2),
('Luteal', 'The time between ovulation and before the start of menstruation.', '#FCE8E5', 3),
('Menstrual', 'The monthly shedding of the lining of the uterus.', '#FFCDD2', 4),
('Pregnancy', 'The period from conception to birth.', '#E1F5FE', 5),
('Postpartum', 'The period beginning immediately after the birth of a child.', '#E8F5E9', 6)
ON CONFLICT (name) DO NOTHING;

-- Insert default categories
INSERT INTO public.categories (name, description, icon) VALUES
('Nutrition', 'Diet and nutrition guides', 'apple'),
('Fitness', 'Workout and physical activity', 'activity'),
('Mental Health', 'Wellness and mindfulness', 'heart'),
('Medical', 'Health and medical conditions', 'stethoscope')
ON CONFLICT (name) DO NOTHING;
