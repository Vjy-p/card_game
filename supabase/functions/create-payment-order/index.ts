import { corsHeaders, handleOptions } from "../shared/cors.ts";
import { COIN_PACKAGES, isValidUuid } from "../shared/packages.ts";
import { createRazorpayOrder } from "../shared/razorpay.ts";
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

    const authHeader = req.headers.get("Authorization");
    if (!authHeader?.startsWith("Bearer ")) {
      return json({ error: "unauthorized" }, 401);
    }

    const token = authHeader.substring(7);
    const { data: userData, error: userError } =
      await supabaseAdmin.auth.getUser(token);
    if (userError || !userData.user) {
      return json({ error: "unauthorized" }, 401);
    }
    const user = userData.user;

    let body: Record<string, unknown>;
    try {
      body = await req.json();
    } catch {
      return json({ error: "invalid_json" }, 400);
    }

    const packageId = String(body.package_id ?? "").trim();
    const clientRequestId = String(body.client_request_id ?? "").trim();

    if (!isValidUuid(clientRequestId)) {
      return json({ error: "invalid_client_request_id" }, 400);
    }

    // Authoritative server-side package catalog lookup (never trust client amount/coins)
    const pkg = COIN_PACKAGES[packageId];
    if (!pkg) {
      return json({ error: "invalid_package_id" }, 400);
    }

    // Idempotency check
    const { data: existing, error: existingErr } = await supabaseAdmin
      .from("payments")
      .select("*")
      .eq("user_id", user.id)
      .eq("client_request_id", clientRequestId)
      .maybeSingle();

    if (existingErr) {
      console.error("Existing payment lookup error:", existingErr);
      return json({ error: "payment_lookup_failed" }, 500);
    }

    if (existing?.razorpay_order_id) {
      return json({
        success: true,
        existing: true,
        payment: {
          id: existing.id,
          razorpay_order_id: existing.razorpay_order_id,
          amount: existing.amount,
          currency: existing.currency,
          status: existing.status,
        },
      });
    }

    const receipt = `rcpt_${crypto.randomUUID().replaceAll("-", "")}`;
    const razorpayOrder = await createRazorpayOrder({
      amount: pkg.amountInPaise,
      currency: pkg.currency,
      receipt,
      notes: {
        user_id: user.id,
        client_request_id: clientRequestId,
        package_id: pkg.id,
        coins: String(pkg.coins),
      },
    });

    const { data: payment, error } = await supabaseAdmin
      .from("payments")
      .insert({
        user_id: user.id,
        client_request_id: clientRequestId,
        razorpay_order_id: razorpayOrder.id,
        amount: pkg.amountInPaise,
        currency: pkg.currency,
        status: "created",
        receipt,
        metadata: {
          user_id: user.id,
          package_id: pkg.id,
          coins: pkg.coins,
        },
      })
      .select()
      .single();

    if (error) {
      // Handle concurrent duplicate client_request_id insert gracefully
      if (error.code === "23505") {
        const { data: concurrent } = await supabaseAdmin
          .from("payments")
          .select("*")
          .eq("user_id", user.id)
          .eq("client_request_id", clientRequestId)
          .maybeSingle();
        if (concurrent?.razorpay_order_id) {
          return json({
            success: true,
            existing: true,
            payment: {
              id: concurrent.id,
              razorpay_order_id: concurrent.razorpay_order_id,
              amount: concurrent.amount,
              currency: concurrent.currency,
              status: concurrent.status,
            },
          });
        }
      }
      console.error("Payment insert error:", error);
      return json({ error: "database_insert_failed" }, 500);
    }

    return json({
      success: true,
      existing: false,
      payment: {
        id: payment.id,
        razorpay_order_id: razorpayOrder.id,
        amount: pkg.amountInPaise,
        currency: pkg.currency,
        status: "created",
      },
    });
  } catch (error) {
    console.error("create-payment-order error:", error);
    return json({ error: "create_payment_failed" }, 500);
  }
});
