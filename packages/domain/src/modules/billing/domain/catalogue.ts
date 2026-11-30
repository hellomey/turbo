/**
 * What HeyMey sells (plan v2 §7). Products live in the `Product` table and are edited in Desk Finance (ADMIN, audited).
 * CATALOGUE below is only the seed: the founder-approved proposal prices that infra/supabase/sql/10_dynamic_config.sql
 * inserts once. Prices are integer paise, 18% GST included. Pro is prepaid and never renews on its own.
 * Sparks buy cosmetics only and are never a prize (money/game firewall).
 */
export type ProductId = string;
export type ProductKind = "pro" | "exam_pass" | "sparks";

export interface ProductDef {
  id: ProductId;
  kind: ProductKind;
  title: string;
  description: string;
  pricePaise: number;
  days: number | null;
  sparks: number | null;
  badge: string | null;
  active: boolean;
  sortOrder: number;
  updatedBy: string | null;
  updatedAt: Date | null;
}

const seed = (p: Omit<ProductDef, "active" | "updatedBy" | "updatedAt">): ProductDef => ({ ...p, active: true, updatedBy: null, updatedAt: null });

export const CATALOGUE: readonly ProductDef[] = [
  seed({ id: "pro_1m", kind: "pro", title: "Pro for 1 month", description: "Unlimited practice and mocks, full reports, AI doubt help, offline packs. Does not renew on its own.", pricePaise: 14_900, days: 30, sparks: null, badge: null, sortOrder: 10 }),
  seed({ id: "pro_3m", kind: "pro", title: "Pro for 3 months", description: "Everything in Pro for 90 days. Does not renew on its own.", pricePaise: 39_900, days: 90, sparks: null, badge: null, sortOrder: 20 }),
  seed({ id: "pro_12m", kind: "pro", title: "Pro for 12 months", description: "Everything in Pro for 365 days. Does not renew on its own.", pricePaise: 99_900, days: 365, sparks: null, badge: "Best value", sortOrder: 30 }),
  seed({ id: "exam_pass", kind: "exam_pass", title: "Exam Pass", description: "Pro until your exam date, up to 12 months. Pay once.", pricePaise: 49_900, days: 365, sparks: null, badge: null, sortOrder: 40 }),
  seed({ id: "sparks_100", kind: "sparks", title: "100 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 2_900, days: null, sparks: 100, badge: null, sortOrder: 50 }),
  seed({ id: "sparks_300", kind: "sparks", title: "300 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 7_900, days: null, sparks: 300, badge: null, sortOrder: 60 }),
  seed({ id: "sparks_800", kind: "sparks", title: "800 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 19_900, days: null, sparks: 800, badge: null, sortOrder: 70 }),
];

/** Fallback for the `billing.gst_note` setting. */
export const GST_NOTE = "Prices include 18% GST. You get a receipt by email and in the app.";

/** Desk price bounds: 1 rupee to 1,00,000 rupees. */
export const PRICE_MIN_PAISE = 100;
export const PRICE_MAX_PAISE = 10_000_000;

export interface ProductPatch {
  title?: string;
  description?: string;
  pricePaise?: number;
  badge?: string | null;
  active?: boolean;
  /** Must equal the product id when the price changes. */
  confirm?: string;
}
