import { corsHeaders, handleOptions } from "../shared/cors.ts";
import { isValidUuid } from "../shared/packages.ts";
import { canMoveTo } from "../shared/payment-state.ts";
import { fetchOrderPayments, fetchRazorpayPayment } from "../shared/razorpay.ts";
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

    let body: Record<string, unknown>;
    try {
      body = await req.json();
    } catch {
      return json({ error: "invalid_json" }, 400);
    }

    const paymentId = String(body.payment_id ?? "").trim();
    if (!isValidUuid(paymentId)) {
      return json({ error: "invalid_payment_id" }, 400);
    }

    const { data: payment, error } = await supabaseAdmin
      .from("payments")
      .select("*")
      .eq("id", paymentId)
      .eq("user_id", userData.user.id)
      .single();

    if (error || !payment) {
      return json({ error: "payment_not_found" }, 404);
    }

    if (
      (payment.status === "captured" &&
        payment.fulfilment_status === "completed") ||
      payment.status === "refunded" ||
      payment.status === "refund_pending" ||
      payment.status === "refund_failed"
    ) {
      return json({ success: true, payment });
    }

    if (!payment.razorpay_order_id) {
      return json({ success: true, payment });
    }

    let razorpayPayment = null;
    if (payment.razorpay_payment_id) {
      try {
        razorpayPayment = await fetchRazorpayPayment(
          payment.razorpay_payment_id,
        );
      } catch {
        // Fallback to order-level lookup
      }
    }

    if (!razorpayPayment) {
      const response = await fetchOrderPayments(payment.razorpay_order_id);
      const items = response.items ?? [];
      if (items.length > 0) {
        razorpayPayment =
          items.find((x: any) => x.status === "captured") ??
          items.find((x: any) => x.status === "authorized") ??
          items[0];
      }
    }

    if (!razorpayPayment) {
      return json({
        success: true,
        payment: { ...payment, status: "pending" },
      });
    }

    if (razorpayPayment.order_id !== payment.razorpay_order_id) {
      return json({ error: "order_mismatch" }, 409);
    }
    if (Number(razorpayPayment.amount) !== Number(payment.amount)) {
      return json({ error: "amount_mismatch" }, 409);
    }
    if (
      String(razorpayPayment.currency ?? "").toUpperCase() !==
      String(payment.currency ?? "INR").toUpperCase()
    ) {
      return json({ error: "currency_mismatch" }, 409);
    }

    const status = String(razorpayPayment.status ?? "");
    let nextStatus = "pending";
    if (status === "captured") nextStatus = "captured";
    else if (status === "authorized") nextStatus = "authorized";
    else if (status === "failed") nextStatus = "failed";

    if (nextStatus === "captured" && canMoveTo(payment.status, "captured")) {
      const coinsToAdd = Math.max(0, Number(payment.metadata?.coins ?? 0));
      const { data: fulfillResult, error: fulfillError } =
        await supabaseAdmin.rpc("fulfill_payment_and_credit_coins", {
          p_payment_id: payment.id,
          p_user_id: userData.user.id,
          p_razorpay_payment_id: razorpayPayment.id,
          p_signature: "",
          p_razorpay_status: status,
          p_payment_method: razorpayPayment.method ?? null,
          p_coins: coinsToAdd,
        });
      if (fulfillError || fulfillResult?.success !== true) {
        console.error("payment-status fulfilment failed:", fulfillError);
        return json({ error: "fulfilment_failed" }, 500);
      }

      const { data: refreshed, error: refreshErr } = await supabaseAdmin
        .from("payments")
        .select("*")
        .eq("id", payment.id)
        .single();
      if (refreshErr) return json({ error: "payment_lookup_failed" }, 500);
      return json({ success: true, payment: refreshed });
    }

    if (canMoveTo(payment.status, nextStatus)) {
      const update: Record<string, unknown> = {
        razorpay_payment_id: razorpayPayment.id,
        razorpay_status: status,
        payment_method: razorpayPayment.method,
        status: nextStatus,
      };
      if (nextStatus === "failed") {
        update.failed_at = new Date().toISOString();
        update.error_code = razorpayPayment.error_code;
        update.error_description = razorpayPayment.error_description;
        update.error_reason = razorpayPayment.error_reason;
      }

      const { data: updated, error: updErr } = await supabaseAdmin
        .from("payments")
        .update(update)
        .eq("id", payment.id)
        .select()
        .single();

      if (updErr || !updated) {
        console.error("payment-status update failed:", updErr);
        return json({ error: "payment_update_failed" }, 500);
      }
      return json({ success: true, payment: updated });
    }

    return json({ success: true, payment });
  } catch (error) {
    console.error("payment-status error:", error);
    return json({ error: "payment_status_failed" }, 500);
  }
});
