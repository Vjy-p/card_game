import { corsHeaders, handleOptions } from "../shared/cors.ts";
import { hmacSha256Hex, timingSafeEqual } from "../shared/crypto.ts";
import { isValidUuid } from "../shared/packages.ts";
import { canMoveTo } from "../shared/payment-state.ts";
import { fetchRazorpayPayment } from "../shared/razorpay.ts";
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

    const keySecret = Deno.env.get("RAZORPAY_KEY_SECRET");
    if (!keySecret) {
      console.error("Missing RAZORPAY_KEY_SECRET");
      return json({ error: "configuration_error" }, 500);
    }

    const authorization = req.headers.get("Authorization");
    if (!authorization?.startsWith("Bearer ")) {
      return json({ error: "unauthorized" }, 401);
    }

    const token = authorization.substring(7);
    const { data: userData, error: userError } =
      await supabaseAdmin.auth.getUser(token);
    if (userError || !userData.user) {
      return json({ error: "unauthorized" }, 401);
    }
    const userId = userData.user.id;

    let body: Record<string, unknown>;
    try {
      body = await req.json();
    } catch {
      return json({ error: "invalid_json" }, 400);
    }

    const paymentId = String(body.payment_id ?? "").trim();
    const callbackOrderId = String(body.order_id ?? "").trim();
    const razorpayPaymentId = String(body.razorpay_payment_id ?? "").trim();
    const signature = String(body.razorpay_signature ?? "").trim();

    if (
      !isValidUuid(paymentId) ||
      !callbackOrderId ||
      !razorpayPaymentId ||
      !signature
    ) {
      return json({ error: "missing_or_invalid_payment_fields" }, 400);
    }

    const { data: payment, error: paymentError } = await supabaseAdmin
      .from("payments")
      .select("*")
      .eq("id", paymentId)
      .eq("user_id", userId)
      .single();

    if (paymentError || !payment) {
      return json({ error: "payment_not_found" }, 404);
    }

    if (!payment.razorpay_order_id) {
      return json({ error: "missing_razorpay_order_id" }, 500);
    }

    if (payment.razorpay_order_id !== callbackOrderId) {
      return json({ error: "order_id_mismatch" }, 400);
    }

    if (
      payment.status === "captured" &&
      payment.fulfilment_status === "completed" &&
      payment.razorpay_payment_id === razorpayPaymentId
    ) {
      return json({
        success: true,
        already_processed: true,
        status: "captured",
      });
    }

    const message = `${payment.razorpay_order_id}|${razorpayPaymentId}`;
    const expectedSignature = await hmacSha256Hex(keySecret, message);
    if (!timingSafeEqual(expectedSignature, signature)) {
      return json({ error: "invalid_signature" }, 400);
    }

    const razorpayPayment = await fetchRazorpayPayment(razorpayPaymentId);
    if (razorpayPayment.order_id !== payment.razorpay_order_id) {
      return json({ error: "razorpay_order_mismatch" }, 400);
    }
    if (Number(razorpayPayment.amount) !== Number(payment.amount)) {
      return json({ error: "amount_mismatch" }, 400);
    }
    if (
      String(razorpayPayment.currency ?? "").toUpperCase() !==
      String(payment.currency ?? "INR").toUpperCase()
    ) {
      return json({ error: "currency_mismatch" }, 400);
    }

    const razorpayStatus = razorpayPayment.status;

    if (razorpayStatus === "captured") {
      const coinsToAdd = Math.max(0, Number(payment.metadata?.coins ?? 0));
      const { data: fulfillResult, error: fulfillError } =
        await supabaseAdmin.rpc("fulfill_payment_and_credit_coins", {
          p_payment_id: payment.id,
          p_user_id: userId,
          p_razorpay_payment_id: razorpayPaymentId,
          p_signature: signature,
          p_razorpay_status: razorpayStatus,
          p_payment_method: razorpayPayment.method ?? null,
          p_coins: coinsToAdd,
        });

      if (fulfillError || fulfillResult?.success !== true) {
        console.error("fulfill_payment_and_credit_coins failed:", fulfillError, fulfillResult);
        return json({ error: "fulfilment_failed" }, 500);
      }

      const { error: attemptError } = await supabaseAdmin
        .from("payment_attempts")
        .upsert(
          {
            payment_id: payment.id,
            attempt_number: 1,
            razorpay_payment_id: razorpayPaymentId,
            status: "captured",
          },
          { onConflict: "payment_id,attempt_number" },
        );
      if (attemptError) {
        console.error("payment_attempts upsert warning:", attemptError);
      }

      return json({
        success: true,
        status: "captured",
        already_processed: fulfillResult.already_processed === true,
        coins_credited: fulfillResult.coins_credited ?? 0,
        new_balance: fulfillResult.new_balance,
      });
    }

    if (razorpayStatus === "authorized") {
      if (!canMoveTo(payment.status, "authorized")) {
        return json({ success: true, status: payment.status });
      }
      const { error: authUpdErr } = await supabaseAdmin
        .from("payments")
        .update({
          razorpay_payment_id: razorpayPaymentId,
          razorpay_status: razorpayStatus,
          payment_method: razorpayPayment.method,
          status: "authorized",
        })
        .eq("id", payment.id);
      if (authUpdErr) console.error("payments authorized update failed:", authUpdErr);
      return json({ success: true, status: "authorized" });
    }

    if (razorpayStatus === "failed") {
      if (!canMoveTo(payment.status, "failed")) {
        return json({ success: true, status: payment.status });
      }
      const { error: failUpdErr } = await supabaseAdmin
        .from("payments")
        .update({
          razorpay_payment_id: razorpayPaymentId,
          razorpay_status: razorpayStatus,
          payment_method: razorpayPayment.method,
          status: "failed",
          error_code: razorpayPayment.error_code,
          error_description: razorpayPayment.error_description,
          error_reason: razorpayPayment.error_reason,
          failed_at: new Date().toISOString(),
        })
        .eq("id", payment.id);
      if (failUpdErr) console.error("payments failed update failed:", failUpdErr);
      return json({ success: true, status: "failed" });
    }

    if (!canMoveTo(payment.status, "pending")) {
      return json({ success: true, status: payment.status });
    }

    const { error: pendUpdErr } = await supabaseAdmin
      .from("payments")
      .update({
        razorpay_payment_id: razorpayPaymentId,
        razorpay_status: razorpayStatus,
        status: "pending",
      })
      .eq("id", payment.id);
    if (pendUpdErr) console.error("payments pending update failed:", pendUpdErr);

    return json({ success: true, status: "pending" });
  } catch (error) {
    console.error("verify-payment error:", error);
    return json({ error: "verification_failed" }, 500);
  }
});
