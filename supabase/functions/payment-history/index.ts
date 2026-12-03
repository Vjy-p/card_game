import { corsHeaders, handleOptions } from "../shared/cors.ts";
import { supabaseAdmin } from "../shared/supabase.ts";

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });

Deno.serve(async (req) => {
  const options = handleOptions(req);
  if (options) return options;

  try {
    if (req.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405);
    }

    const auth = req.headers.get("Authorization");
    if (!auth?.startsWith("Bearer ")) {
      return json({ error: "unauthorized" }, 401);
    }

    const token = auth.substring(7);
    const { data: userData, error: authError } =
      await supabaseAdmin.auth.getUser(token);
    if (authError || !userData.user) {
      return json({ error: "unauthorized" }, 401);
    }

    let body: Record<string, unknown> = {};
    try {
      body = await req.json();
    } catch {
      body = {};
    }

    const rawPage = Number(body.page ?? 1);
    const rawLimit = Number(body.limit ?? 20);
    const page = Number.isFinite(rawPage) ? Math.max(1, Math.trunc(rawPage)) : 1;
    const limit = Number.isFinite(rawLimit)
      ? Math.min(50, Math.max(1, Math.trunc(rawLimit)))
      : 20;
    const from = (page - 1) * limit;
    const to = from + limit - 1;

    const { data, error, count } = await supabaseAdmin
      .from("payments")
      .select(
        `
        id,
        user_id,
        client_request_id,
        razorpay_order_id,
        razorpay_payment_id,
        amount,
        currency,
        status,
        razorpay_status,
        payment_method,
        error_code,
        error_description,
        error_reason,
        receipt,
        metadata,
        fulfilment_status,
        created_at,
        updated_at,
        paid_at,
        failed_at
      `,
        { count: "exact" },
      )
      .eq("user_id", userData.user.id)
      .order("created_at", { ascending: false })
      .range(from, to);

    if (error) {
      console.error("Payment history database error:", error);
      return json({ error: "payment_history_query_failed" }, 500);
    }

    return json({
      success: true,
      page,
      limit,
      total: count ?? 0,
      has_more: (count ?? 0) > page * limit,
      payments: data ?? [],
    });
  } catch (error) {
    console.error("Payment history error:", error);
    return json({ error: "payment_history_failed" }, 500);
  }
});
