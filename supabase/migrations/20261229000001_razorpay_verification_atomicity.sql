-- Enforce unique payment IDs and provide an atomic, idempotent RPC
-- for activating Razorpay subscriptions.

CREATE UNIQUE INDEX IF NOT EXISTS idx_razorpay_orders_payment_id_unique
  ON public.razorpay_orders (razorpay_payment_id)
  WHERE razorpay_payment_id IS NOT NULL;

CREATE OR REPLACE FUNCTION public.activate_razorpay_subscription(
  p_user_id UUID,
  p_order_id TEXT,
  p_payment_id TEXT
)
RETURNS TABLE (
  tier TEXT,
  is_yearly BOOLEAN,
  razorpay_order_id TEXT,
  razorpay_payment_id TEXT,
  renewal_date TIMESTAMPTZ,
  already_processed BOOLEAN
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_order public.razorpay_orders%ROWTYPE;
  v_now TIMESTAMPTZ := NOW();
  v_renewal TIMESTAMPTZ;
  v_existing_sub public.user_subscriptions%ROWTYPE;
BEGIN
  SELECT *
  INTO v_order
  FROM public.razorpay_orders
  WHERE razorpay_order_id = p_order_id
    AND user_id = p_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Order not found';
  END IF;

  -- Idempotent replay: same payment already verified & activated
  IF v_order.status = 'paid' THEN
    IF v_order.razorpay_payment_id IS DISTINCT FROM p_payment_id THEN
      RAISE EXCEPTION 'Order already paid with a different payment ID';
    END IF;

    SELECT *
    INTO v_existing_sub
    FROM public.user_subscriptions
    WHERE user_id = p_user_id;

    RETURN QUERY SELECT
      COALESCE(v_existing_sub.tier, v_order.tier),
      COALESCE(v_existing_sub.is_yearly, v_order.is_yearly),
      p_order_id,
      p_payment_id,
      COALESCE(
        v_existing_sub.renewal_date,
        v_order.paid_at + CASE WHEN v_order.is_yearly THEN INTERVAL '365 days' ELSE INTERVAL '30 days' END
      ),
      TRUE;
    RETURN;
  END IF;

  v_renewal := v_now + CASE WHEN v_order.is_yearly THEN INTERVAL '365 days' ELSE INTERVAL '30 days' END;

  UPDATE public.razorpay_orders
  SET razorpay_payment_id = p_payment_id,
      status = 'paid',
      paid_at = COALESCE(paid_at, v_now)
  WHERE id = v_order.id;

  INSERT INTO public.user_subscriptions (
    user_id,
    tier,
    is_yearly,
    status,
    razorpay_order_id,
    razorpay_payment_id,
    start_date,
    renewal_date,
    updated_at
  )
  VALUES (
    p_user_id,
    v_order.tier,
    v_order.is_yearly,
    'active',
    p_order_id,
    p_payment_id,
    v_now,
    v_renewal,
    v_now
  )
  ON CONFLICT (user_id) DO UPDATE SET
    tier = EXCLUDED.tier,
    is_yearly = EXCLUDED.is_yearly,
    status = 'active',
    razorpay_order_id = EXCLUDED.razorpay_order_id,
    razorpay_payment_id = EXCLUDED.razorpay_payment_id,
    start_date = EXCLUDED.start_date,
    renewal_date = EXCLUDED.renewal_date,
    updated_at = EXCLUDED.updated_at;

  RETURN QUERY SELECT
    v_order.tier,
    v_order.is_yearly,
    p_order_id,
    p_payment_id,
    v_renewal,
    FALSE;
END;
$$;

REVOKE ALL ON FUNCTION public.activate_razorpay_subscription(UUID, TEXT, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.activate_razorpay_subscription(UUID, TEXT, TEXT) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.activate_razorpay_subscription(UUID, TEXT, TEXT) TO service_role;
