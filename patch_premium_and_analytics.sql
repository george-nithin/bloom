-- ============================================================================
-- BLOOM APP: PREMIUM SESSIONS AND ANALYTICS PATCH
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. PREMIUM SESSIONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.premium_sessions (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    title TEXT NOT NULL,
    description TEXT,
    image_url TEXT,
    price NUMERIC DEFAULT 0,
    page_clicks INTEGER DEFAULT 0,
    purchases INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.premium_sessions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Enable read/write for all on premium_sessions" ON public.premium_sessions;
CREATE POLICY "Enable read/write for all on premium_sessions" ON public.premium_sessions FOR ALL USING (true);

-- ----------------------------------------------------------------------------
-- 2. PREMIUM PURCHASES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.premium_purchases (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    user_id TEXT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    session_id TEXT NOT NULL REFERENCES public.premium_sessions(id) ON DELETE CASCADE,
    amount_paid NUMERIC DEFAULT 0,
    purchased_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, session_id)
);

ALTER TABLE public.premium_purchases ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Enable read for users on premium_purchases" ON public.premium_purchases;
CREATE POLICY "Enable read for users on premium_purchases" ON public.premium_purchases 
    FOR SELECT USING (auth.uid()::text = user_id::text);

-- ----------------------------------------------------------------------------
-- 3. PURCHASED PRODUCTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.purchased_products (
    id TEXT PRIMARY KEY DEFAULT uuid_generate_v4()::text,
    user_id TEXT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    product_id TEXT NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
    price_at_purchase NUMERIC,
    purchased_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.purchased_products ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Enable read for users on purchased_products" ON public.purchased_products;
CREATE POLICY "Enable read for users on purchased_products" ON public.purchased_products 
    FOR SELECT USING (auth.uid()::text = user_id::text);
