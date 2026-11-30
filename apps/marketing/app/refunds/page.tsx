import type { Metadata } from "next";
import { LegalPage, Ph } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Refunds | HeyMey",
  description: "What you can get a refund for, how to ask, and how long it takes through Razorpay.",
};

export default function Page() {
  return (
    <LegalPage title="Refunds" updated="30 November 2026">
      <p>
        You should pay only for something that works for you. This page says what we refund, how to ask and how long
        it takes. All payments go through Razorpay, and refunds go back the same way.
      </p>

      <h2>What we refund</h2>
      <table className="lg-table">
        <thead>
          <tr>
            <th scope="col">Purchase</th>
            <th scope="col">Refund</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>You were charged twice, or charged and did not get what you bought</td>
            <td>Full refund</td>
          </tr>
          <tr>
            <td>Pro or Exam Pass</td>
            <td><Ph>Founder to decide: window in days, full or partial</Ph></td>
          </tr>
          <tr>
            <td>Sparks</td>
            <td>Not refundable once added to your account, except where the law requires</td>
          </tr>
          <tr>
            <td>A payment by a guardian for an under-18 account</td>
            <td>Same rules as above, asked for by the guardian</td>
          </tr>
        </tbody>
      </table>
      <p>
        One-time Pro does not renew by itself. Auto-renew Pro stops in one tap in the app, before the next charge, and you
        keep the time already paid for. <Ph>Founder to decide: refund rule for an auto-renew charge</Ph>. Prices include 18% GST. When we refund a
        payment, the GST on it is refunded too.
      </p>

      <h2>How to ask</h2>
      <ol className="lg-list">
        <li>Open Settings, then Support, and choose Payment help. Or write to <Ph>support email</Ph>.</li>
        <li>Give the email on your account and the date and amount of the payment.</li>
        <li>We reply within <Ph>number of working days</Ph>.</li>
      </ol>

      <h2>How long it takes</h2>
      <p>
        Once we approve a refund, we start it in Razorpay. Razorpay and your bank or UPI app usually need 5 to 7
        working days to return the money, and some banks take longer. If the money has not arrived after that, write
        to us with the payment date and amount.
      </p>

      <h2>Invoices and credit notes</h2>
      <p>
        You get a GST invoice for every payment, by email and in the app under your receipts. When we refund a
        payment, we issue a credit note linked to that invoice.
      </p>

      <h2>Your legal rights</h2>
      <p>
        Nothing on this page limits your rights under the Consumer Protection Act, 2019. If we cannot settle a
        problem, you can complain to the National Consumer Helpline or a consumer commission.
      </p>
    </LegalPage>
  );
}
