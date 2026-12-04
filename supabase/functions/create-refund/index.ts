import { corsHeaders, handleOptions } from "../shared/cors.ts";
import { isValidUuid } from "../shared/packages.ts";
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

    const authorization = req.headers.get("Authorization");
    if (!authorization?.startsWith("Bearer ")) {
      return json({ error: "unauthorized" }, 401);
    }

    const token = authorization.substring(7);
    const { data: userData, error: authError } =
      await supabaseAdmin.auth.getUser(token);
    if (authError || !userData.user) {
      return json({ error: "unauthorized" }, 401);
    }

    // Refunds require admin/support role — never allow arbitrary user self-refunds
    const role = userData.user.app_metadata?.role;
    if (role !== "admin" && role !== "support") {
      return json({ error: "forbidden" }, 403);
    }

    let body: Record<string, unknown>;
    try {
      body = await req.json();
    } catch {
      return json({ error: "invalid_json" }, 400);
    }

    const paymentId = String(body.payment_id ?? "").trim();
    const targetUserId = String(body.user_id ?? "").trim();
    if (!isValidUuid(paymentId) || !isValidUuid(targetUserId)) {
      return json({ error: "invalid_payment_or_user_id" }, 400);
    }

    // Atomically lock and claim refund request in DB before hitting Razorpay API
    const { data: claimedPayment, error: claimError } = await supabaseAdmin.rpc(
      "claim_full_refund",
      {
        p_payment_id: paymentId,
        p_user_id: targetUserId,
      },
    );

    if (claimError || !claimedPayment) {
      const msg = claimError?.message ?? "refund_claim_failed";
      const statusCode = msg.includes("payment_not_found") ? 404 : 400;
      return json({ error: msg }, statusCode);
    }

    const refundAmount = Number(claimedPayment.amount);
    if (!Number.isFinite(refundAmount) || refundAmount <= 0) {
      return json({ error: "invalid_refund_amount" }, 400);
    }

    const keyId = Deno.env.get("RAZORPAY_KEY_ID");
    const keySecret = Deno.env.get("RAZORPAY_KEY_SECRET");
    if (!keyId || !keySecret) {
      console.error("Razorpay credentials missing for create-refund");
      return json({ error: "configuration_error" }, 500);
    }

    const credentials = btoa(`${keyId}:${keySecret}`);
    const razorpayResponse = await fetch(
      `https://api.razorpay.com/v1/payments/${encodeURIComponent(claimedPayment.razorpay_payment_id)}/refund`,
      {
        method: "POST",
        headers: {
          Authorization: `Basic ${credentials}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          amount: refundAmount,
          notes: {
            payment_id: claimedPayment.id,
            user_id: targetUserId,
            issued_by: userData.user.id,
            reason: "Full refund",
          },
        }),
      },
    );

    const razorpayData = await razorpayResponse.json();
    if (!razorpayResponse.ok) {
      console.error("Razorpay refund failed:", razorpayData);
      await supabaseAdmin
        .from("payments")
        .update({ refund_requested_at: null })
        .eq("id", claimedPayment.id);
      return json({ error: "razorpay_refund_failed" }, razorpayResponse.status);
    }

    const { data: refund, error: refundError } = await supabaseAdmin
      .from("payment_refunds")
      .insert({
        payment_id: claimedPayment.id,
        user_id: targetUserId,
        razorpay_refund_id: razorpayData.id,
        razorpay_payment_id: claimedPayment.razorpay_payment_id,
        amount: refundAmount,
        currency: claimedPayment.currency ?? "INR",
        status: razorpayData.status ?? "pending",
        reason: "Full refund",
        metadata: {
          source: "create-refund",
          issued_by: userData.user.id,
          razorpay: razorpayData,
        },
      })
      .select()
      .single();

    if (refundError) {
      console.error("Refund database error:", refundError);
      await supabaseAdmin
        .from("payments")
        .update({ status: "refund_pending" })
        .eq("id", claimedPayment.id);
      return json({ error: "refund_record_failed" }, 500);
    }

    if (razorpayData.status === "processed") {
      const { error: clawbackError } = await supabaseAdmin.rpc(
        "process_payment_refund_clawback",
        {
          p_payment_id: claimedPayment.id,
          p_razorpay_refund_id: razorpayData.id,
          p_amount: refundAmount,
          p_refund_status: "processed",
        },
      );
      if (clawbackError) {
        console.error("Refund clawback failed:", clawbackError);
        await supabaseAdmin
          .from("payments")
          .update({ status: "refund_pending" })
          .eq("id", claimedPayment.id);
      }
    } else {
      await supabaseAdmin
        .from("payments")
        .update({ status: "refund_pending" })
        .eq("id", claimedPayment.id);
    }

    return json({ success: true, refund });
  } catch (error) {
    console.error("create-refund error:", error);
    return json({ error: "create_refund_failed" }, 500);
  }
});
