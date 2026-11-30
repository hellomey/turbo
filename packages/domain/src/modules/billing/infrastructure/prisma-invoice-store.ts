import type { PrismaClient } from "@heymey/db";
import type { InvoiceDraft, InvoiceStore } from "../application/invoices.js";
import { creditNoteNumber, invoiceNumber, type CreditNoteRecord, type InvoiceRecord } from "../domain/invoice.js";

const isUnique = (e: unknown) => typeof e === "object" && e !== null && (e as { code?: string }).code === "P2002";

/** Numbers come from DocumentCounter, bumped in the same transaction as the document row: no gaps from failures, no reuse. */
export class PrismaInvoiceStore implements InvoiceStore {
  constructor(private readonly prisma: PrismaClient) {}

  byPurchase(purchaseId: string): Promise<InvoiceRecord | null> {
    return this.prisma.invoice.findUnique({ where: { purchaseId } });
  }

  byId(id: string): Promise<InvoiceRecord | null> {
    return this.prisma.invoice.findUnique({ where: { id } });
  }

  listOf(userId: string, limit: number): Promise<InvoiceRecord[]> {
    return this.prisma.invoice.findMany({ where: { userId }, orderBy: { issuedAt: "desc" }, take: limit });
  }

  async create(draft: InvoiceDraft): Promise<InvoiceRecord> {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const c = await tx.documentCounter.upsert({
          where: { series: `INV-${draft.fy}` },
          create: { series: `INV-${draft.fy}`, last: 1 },
          update: { last: { increment: 1 } },
        });
        return tx.invoice.create({ data: { ...draft, seq: c.last, number: invoiceNumber(draft.fy, c.last) } });
      });
    } catch (e) {
      // A parallel webhook won the race: the transaction rolled back (so no number was used) and we return its invoice.
      if (isUnique(e)) {
        const won = await this.byPurchase(draft.purchaseId);
        if (won) return won;
      }
      throw e;
    }
  }

  creditNoteOf(invoiceId: string): Promise<CreditNoteRecord | null> {
    return this.prisma.creditNote.findUnique({ where: { invoiceId } });
  }

  async createCreditNote(inv: InvoiceRecord, at: Date): Promise<CreditNoteRecord> {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const c = await tx.documentCounter.upsert({
          where: { series: `CN-${inv.fy}` },
          create: { series: `CN-${inv.fy}`, last: 1 },
          update: { last: { increment: 1 } },
        });
        return tx.creditNote.create({
          data: {
            invoiceId: inv.id,
            fy: inv.fy,
            seq: c.last,
            number: creditNoteNumber(inv.fy, c.last),
            issuedAt: at,
            totalPaise: inv.totalPaise,
            taxablePaise: inv.taxablePaise,
            cgstPaise: inv.cgstPaise,
            sgstPaise: inv.sgstPaise,
            igstPaise: inv.igstPaise,
          },
        });
      });
    } catch (e) {
      if (isUnique(e)) {
        const won = await this.creditNoteOf(inv.id);
        if (won) return won;
      }
      throw e;
    }
  }

  async numbersFor(purchaseIds: string[]): Promise<Map<string, string>> {
    if (purchaseIds.length === 0) return new Map();
    const rows = await this.prisma.invoice.findMany({ where: { purchaseId: { in: purchaseIds } }, select: { purchaseId: true, number: true } });
    return new Map(rows.map((r) => [r.purchaseId, r.number]));
  }

  async buyerOf(userId: string) {
    const u = await this.prisma.user.findUnique({ where: { id: userId }, select: { email: true, nickname: true } });
    return { name: u?.nickname ?? null, email: u?.email ?? null };
  }
}
