-- Create Lab Reports Table
CREATE TABLE IF NOT EXISTS public.lab_report (
    id TEXT PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    file_name TEXT,
    report_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    title TEXT,
    overall_score INTEGER,
    overall_status TEXT,
    key_findings TEXT[],
    diet_recommendations TEXT[],
    supplement_recommendations TEXT[],
    lifestyle_recommendations TEXT[],
    questions_for_doctor TEXT[],
    raw_extracted_text TEXT,
    file_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for lab_report
ALTER TABLE public.lab_report ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage their own lab reports"
    ON public.lab_report
    FOR ALL
    USING (auth.uid() = user_id);


-- Create Lab Biomarkers Table
CREATE TABLE IF NOT EXISTS public.lab_biomarker (
    id TEXT PRIMARY KEY,
    report_id TEXT REFERENCES public.lab_report(id) ON DELETE CASCADE,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    value DOUBLE PRECISION,
    value_display TEXT,
    unit TEXT,
    reference_range TEXT,
    status TEXT,
    category TEXT,
    clinical_insight TEXT
);

-- Enable RLS for lab_biomarker
ALTER TABLE public.lab_biomarker ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage their own lab biomarkers"
    ON public.lab_biomarker
    FOR ALL
    USING (auth.uid() = user_id);
