const rank = {
  created: 10,
  checkout_started: 20,
  pending: 30,
  authorized: 40,
  captured: 50,
  failed: 60,
  cancelled: 60,
  refund_pending: 70,
  refunded: 80,
  refund_failed: 70
};
export function canMoveTo(current, next) {
  if (current === next) {
    return true;
  }
  // Terminal successful payment must never become failed.
  if (current === "captured") {
    return next === "refunded" || next === "refund_pending" || next === "refund_failed";
  }
  if (current === "refunded") {
    return false;
  }
  // Captured is authoritative over pending/authorized.
  if (next === "captured") {
    return true;
  }
  // A webhook/API may report failed after a pending attempt.
  if (next === "failed" && (current === "created" || current === "checkout_started" || current === "pending")) {
    return true;
  }
  // Allow authorized from pending/checkout.
  if (next === "authorized" && (current === "created" || current === "checkout_started" || current === "pending")) {
    return true;
  }
  return (rank[next] ?? 0) >= (rank[current] ?? 0);
}
export function normalizeRazorpayStatus(status) {
  switch(status){
    case "authorized":
      return "authorized";
    case "captured":
      return "captured";
    case "failed":
      return "failed";
    case "refunded":
      return "refunded";
    case "created":
      return "pending";
    default:
      return "pending";
  }
}
