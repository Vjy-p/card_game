function getCredentials() {
  const keyId = Deno.env.get("RAZORPAY_KEY_ID");
  const keySecret = Deno.env.get("RAZORPAY_KEY_SECRET");
  if (!keyId || !keySecret) {
    throw new Error("Razorpay credentials are missing");
  }
  return { keyId, keySecret };
}

function basicAuth() {
  const { keyId, keySecret } = getCredentials();
  return btoa(`${keyId}:${keySecret}`);
}

export async function razorpayRequest(path: string, options: RequestInit = {}) {
  const response = await fetch(`https://api.razorpay.com/v1${path}`, {
    ...options,
    headers: {
      Authorization: `Basic ${basicAuth()}`,
      "Content-Type": "application/json",
      ...(options.headers ?? {}),
    },
  });
  const text = await response.text();
  let data;
  try {
    data = JSON.parse(text);
  } catch {
    data = { raw: text };
  }
  if (!response.ok) {
    throw new Error(`Razorpay API ${response.status}: ${JSON.stringify(data)}`);
  }
  return data;
}

export async function createRazorpayOrder(params: {
  amount: number;
  currency: string;
  receipt: string;
  notes?: Record<string, string>;
}) {
  return razorpayRequest("/orders", {
    method: "POST",
    body: JSON.stringify({
      amount: params.amount,
      currency: params.currency,
      receipt: params.receipt,
      payment_capture: 1,
      notes: params.notes ?? {},
    }),
  });
}

export async function fetchRazorpayOrder(orderId: string) {
  return razorpayRequest(`/orders/${encodeURIComponent(orderId)}`);
}

export async function fetchRazorpayPayment(paymentId: string) {
  return razorpayRequest(`/payments/${encodeURIComponent(paymentId)}`);
}

export async function fetchOrderPayments(orderId: string) {
  return razorpayRequest(`/orders/${encodeURIComponent(orderId)}/payments`);
}
