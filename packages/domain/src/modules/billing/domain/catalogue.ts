/**
 * What HeyMey sells (plan v2 §7). Prices are integer paise, 18% GST included. These are the founder-approved
 * proposal prices; change them here only with a founder decision. Pro is prepaid and never renews on its own.
 * Sparks buy cosmetics only and are never a prize (money/game firewall).
 */
export type ProductId = "pro_1m" | "pro_3m" | "pro_12m" | "exam_pass" | "sparks_100" | "sparks_300" | "sparks_800";

export interface ProductDef {
  id: ProductId;
  kind: "pro" | "exam_pass" | "sparks";
  title: string;
  description: string;
  pricePaise: number;
  days: number | null;
  sparks: number | null;
  badge: string | null;
}

export const CATALOGUE: readonly ProductDef[] = [
  { id: "pro_1m", kind: "pro", title: "Pro for 1 month", description: "Unlimited practice and mocks, full reports, AI doubt help, offline packs. Does not renew on its own.", pricePaise: 14_900, days: 30, sparks: null, badge: null },
  { id: "pro_3m", kind: "pro", title: "Pro for 3 months", description: "Everything in Pro for 90 days. Does not renew on its own.", pricePaise: 39_900, days: 90, sparks: null, badge: null },
  { id: "pro_12m", kind: "pro", title: "Pro for 12 months", description: "Everything in Pro for 365 days. Does not renew on its own.", pricePaise: 99_900, days: 365, sparks: null, badge: "Best value" },
  { id: "exam_pass", kind: "exam_pass", title: "Exam Pass", description: "Pro until your exam date, up to 12 months. Pay once.", pricePaise: 49_900, days: 365, sparks: null, badge: null },
  { id: "sparks_100", kind: "sparks", title: "100 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 2_900, days: null, sparks: 100, badge: null },
  { id: "sparks_300", kind: "sparks", title: "300 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 7_900, days: null, sparks: 300, badge: null },
  { id: "sparks_800", kind: "sparks", title: "800 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 19_900, days: null, sparks: 800, badge: null },
];

export const GST_NOTE = "Prices include 18% GST. You get a receipt by email and in the app.";

export function productOf(id: string): ProductDef | undefined {
  return CATALOGUE.find((p) => p.id === id);
}
