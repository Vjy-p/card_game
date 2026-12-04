import { hmacSha256Hex, timingSafeEqual } from "../shared/crypto.ts";
import { canMoveTo } from "../shared/payment-state.ts";
import { supabaseAdmin } from "../shared/supabase.ts";

function response(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  let eventId: string | null = null;
  try {
    if (req.method !== "POST") {
      return response({ error: "method_not_allowed" }, 405);
    }

    const webhookSecret = Deno.env.get("RAZORPAY_WEBHOOK_SECRET");
    if (!webhookSecret) {
      console.error("RAZORPAY_WEBHOOK_SECRET is not configured");
      return response({ error: "configuration_error" }, 500);
    }

    const rawBody = await req.text();
    const signature = req.headers.get("x-razorpay-signature");
    eventId = req.headers.get("x-razorpay-event-id");

    if (!signature) {
      return response({ error: "missing_signature" }, 401);
    }
    if (!eventId) {
      return response({ error: "missing_event_id" }, 400);
    }

    const expected = await hmacSha256Hex(webhookSecret, rawBody);
    if (!timingSafeEqual(expected, signature)) {
      console.error("Invalid Razorpay webhook signature");
      return response({ error: "invalid_signature" }, 401);
    }

    let payload: Record<string, any>;
    try {
      payload = JSON.parse(rawBody);
    } catch {
      return response({ error: "invalid_json" }, 400);
    }
    const eventType = String(payload.event ?? "");

    // Idempotency: only skip if already processed === true; allow retries on failed attempts
    const { data: existingEvent, error: lookupErr } = await supabaseAdmin
      .from("razorpay_webhook_events")
      .select("id, processed")
      .eq("event_id", eventId)
      .maybeSingle();

    if (lookupErr) {
      console.error("Webhook event lookup failed:", lookupErr);
      return response({ error: "event_lookup_failed" }, 500);
    }

    if (existingEvent?.processed === true) {
      return response({ success: true, duplicate: true });
    }

    if (!existingEvent) {
      const { error: insertErr } = await supabaseAdmin
        .from("razorpay_webhook_events")
        .insert({
          event_id: eventId,
          event_type: eventType,
          payload,
          processed: false,
        });
      if (insertErr) {
        if (insertErr.code === "23505") {
          return response({ success: true, duplicate: true });
        }
        console.error("Webhook event insert failed:", insertErr);
        return response({ error: "event_insert_failed" }, 500);
      }
    }

    if (
      eventType === "payment.authorized" ||
      eventType === "payment.captured" ||
      eventType === "payment.failed"
    ) {
      const paymentEntity = payload?.payload?.payment?.entity;
      if (!paymentEntity) {
        throw new Error("Missing payment entity");
      }

      const razorpayPaymentId = String(paymentEntity.id ?? "");
      const razorpayOrderId = String(paymentEntity.order_id ?? "");

      const { data: payment } = await supabaseAdmin
        .from("payments")
        .select("*")
        .eq("razorpay_order_id", razorpayOrderId)
        .maybeSingle();

      if (payment) {
        if (
          Number(paymentEntity.amount) !== Number(payment.amount) ||
          String(paymentEntity.currency ?? "").toUpperCase() !==
            String(payment.currency ?? "INR").toUpperCase()
        ) {
          throw new Error("Payment amount or currency mismatch");
        }

        const nextStatus =
          eventType === "payment.captured"
            ? "captured"
            : eventType === "payment.authorized"
              ? "authorized"
              : "failed";

        if (nextStatus === "captured") {
          if (canMoveTo(payment.status, "captured")) {
            const coinsToAdd = Math.max(0, Number(payment.metadata?.coins ?? 0));
            const { data: fulfillResult, error: fulfillError } =
              await supabaseAdmin.rpc("fulfill_payment_and_credit_coins", {
                p_payment_id: payment.id,
                p_user_id: payment.user_id,
                p_razorpay_payment_id: razorpayPaymentId,
                p_signature: "",
                p_razorpay_status: paymentEntity.status ?? "captured",
                p_payment_method: paymentEntity.method ?? null,
                p_coins: coinsToAdd,
              });
            if (fulfillError || fulfillResult?.success !== true) {
              throw new Error("Atomic webhook fulfilment failed");
            }
          }
        } else if (canMoveTo(payment.status, nextStatus)) {
          const update: Record<string, unknown> = {
            razorpay_payment_id: razorpayPaymentId,
            razorpay_status: paymentEntity.status,
            payment_method: paymentEntity.method,
            status: nextStatus,
            error_code: paymentEntity.error_code ?? null,
            error_description: paymentEntity.error_description ?? null,
            error_reason: paymentEntity.error_reason ?? null,
          };
          if (nextStatus === "failed") {
            update.failed_at = new Date().toISOString();
          }
          const { error: updErr } = await supabaseAdmin
            .from("payments")
            .update(update)
            .eq("id", payment.id);
          if (updErr) throw updErr;
        }
      }
    } else if (eventType === "order.paid") {
      const order = payload?.payload?.order?.entity;
      const orderId = order?.id;
      if (orderId) {
        const { data: payment } = await supabaseAdmin
          .from("payments")
          .select("*")
          .eq("razorpay_order_id", orderId)
          .maybeSingle();

        if (payment && canMoveTo(payment.status, "captured")) {
          if (
            Number(order.amount_paid ?? order.amount) < Number(payment.amount) ||
            String(order.currency ?? "").toUpperCase() !==
              String(payment.currency ?? "INR").toUpperCase()
          ) {
            throw new Error("Order amount or currency mismatch");
          }
          const coinsToAdd = Math.max(0, Number(payment.metadata?.coins ?? 0));
          const orderPaymentId =
            payload?.payload?.payment?.entity?.id ??
            order?.payments?.items?.[0]?.id ??
            payment.razorpay_payment_id ??
            "";
          const { data: fulfillResult, error: fulfillError } =
            await supabaseAdmin.rpc("fulfill_payment_and_credit_coins", {
              p_payment_id: payment.id,
              p_user_id: payment.user_id,
              p_razorpay_payment_id: orderPaymentId,
              p_signature: "",
              p_razorpay_status: "paid",
              p_payment_method: payment.payment_method ?? null,
              p_coins: coinsToAdd,
            });
          if (fulfillError || fulfillResult?.success !== true) {
            throw new Error("Atomic order.paid fulfilment failed");
          }
        }
      }
    } else if (eventType === "refund.processed" || eventType === "refund.failed") {
      const refundEntity = payload?.payload?.refund?.entity;
      if (refundEntity) {
        const razorpayPaymentId = String(refundEntity.payment_id ?? "");
        const razorpayRefundId = String(refundEntity.id ?? "");
        const { data: payment } = await supabaseAdmin
          .from("payments")
          .select("id")
          .eq("razorpay_payment_id", razorpayPaymentId)
          .maybeSingle();
        if (payment) {
          const { data: clawbackResult, error: clawbackError } =
            await supabaseAdmin.rpc("process_payment_refund_clawback", {
              p_payment_id: payment.id,
              p_razorpay_refund_id: razorpayRefundId,
              p_amount: Number(refundEntity.amount ?? 0),
              p_refund_status:
                eventType === "refund.processed" ? "processed" : "failed",
            });
          if (clawbackError || clawbackResult?.success !== true) {
            throw new Error("Refund clawback RPC failed");
          }
        }
      }
    }

    const { error: markErr } = await supabaseAdmin
      .from("razorpay_webhook_events")
      .update({
        processed: true,
        processed_at: new Date().toISOString(),
        processing_error: null,
      })
      .eq("event_id", eventId);

    if (markErr) {
      console.error("Failed to mark webhook processed:", markErr);
      return response({ error: "mark_processed_failed" }, 500);
    }

    return response({ success: true });
  } catch (error) {
    console.error("razorpay-webhook error:", error);
    if (eventId) {
      await supabaseAdmin
        .from("razorpay_webhook_events")
        .update({
          processing_error:
            error instanceof Error ? error.message : String(error),
        })
        .eq("event_id", eventId);
    }
    return response({ error: "webhook_processing_failed" }, 500);
  }
});
