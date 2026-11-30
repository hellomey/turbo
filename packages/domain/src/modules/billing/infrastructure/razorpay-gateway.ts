import { createHmac, timingSafeEqual } from "node:crypto";
import type { PaymentGateway } from "../application/payments.js";

const sameHex = (a: string, b: string) => {
  const x = Buffer.from(a, "utf8");
  const y = Buffer.from(b, "utf8");
  return x.length === y.length && timingSafeEqual(x, y);
};

/**
 * Razorpay Orders API over fetch (no SDK). The key secret stays on the server. Test keys (rzp_test_...) and live
 * keys work the same way; which one runs is decided only by the environment.
 */
export class RazorpayGateway implements PaymentGateway {
  constructor(
    private readonly cfg: { keyId?: string | undefined; keySecret?: string | undefined; webhookSecret?: string | undefined },
    private readonly fetcher: typeof fetch = fetch,
  ) {}

  get configured() {
    return Boolean(this.cfg.keyId && this.cfg.keySecret);
  }

  get keyId() {
    return this.cfg.keyId ?? "";
  }

  async createOrder(a: { amountPaise: number; receipt: string; notes: Record<string, string> }) {
    const auth = Buffer.from(`${this.cfg.keyId}:${this.cfg.keySecret}`).toString("base64");
    const res = await this.fetcher("https://api.razorpay.com/v1/orders", {
      method: "POST",
      headers: { authorization: `Basic ${auth}`, "content-type": "application/json" },
      body: JSON.stringify({ amount: a.amountPaise, currency: "INR", receipt: a.receipt, notes: a.notes }),
      signal: AbortSignal.timeout(10_000),
    });
    if (!res.ok) throw new Error(`razorpay orders ${res.status}`);
    const body = (await res.json()) as { id?: string };
    if (!body.id) throw new Error("razorpay order without id");
    return { id: body.id };
  }

  async fetchOrder(orderId: string) {
    const auth = Buffer.from(`${this.cfg.keyId}:${this.cfg.keySecret}`).toString("base64");
    const get = async <T>(path: string): Promise<T> => {
      const res = await this.fetcher(`https://api.razorpay.com/v1/orders/${encodeURIComponent(orderId)}${path}`, {
        headers: { authorization: `Basic ${auth}` },
        signal: AbortSignal.timeout(8_000),
      });
      if (!res.ok) throw new Error(`razorpay order lookup ${res.status}`);
      return (await res.json()) as T;
    };
    const order = await get<{ status?: string; amount?: number; currency?: string }>("");
    const status = order.status === "paid" || order.status === "attempted" ? order.status : "created";
    let paymentId: string | null = null;
    if (status === "paid") {
      const list = await get<{ items?: { id?: string; status?: string }[] }>("/payments");
      paymentId = list.items?.find((p) => p.status === "captured")?.id ?? null;
    }
    return { status, paymentId, amountPaise: order.amount ?? 0, currency: order.currency ?? "" } as const;
  }

  verifyPayment(orderId: string, paymentId: string, signature: string) {
    if (!this.cfg.keySecret) return false;
    const expected = createHmac("sha256", this.cfg.keySecret).update(`${orderId}|${paymentId}`).digest("hex");
    return sameHex(expected, signature);
  }

  verifyWebhook(rawBody: string, signature: string) {
    if (!this.cfg.webhookSecret) return false;
    const expected = createHmac("sha256", this.cfg.webhookSecret).update(rawBody).digest("hex");
    return sameHex(expected, signature);
  }
}
