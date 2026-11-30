import type { Metadata } from "next";
import { LegalPage, Ph } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Contact | HeyMey",
  description: "How to reach HeyMey Technologies, including support and the grievance officer.",
};

export default function Page() {
  return (
    <LegalPage title="Contact" updated="30 November 2026">
      <h2>HeyMey Technologies</h2>
      <p>
        Registered address: <Ph>address</Ph>
        <br />
        Email: <Ph>support email</Ph>
        <br />
        Phone: <Ph>phone number and hours</Ph>
        <br />
        GSTIN: <Ph>GST number</Ph>
        <br />
        Registration number: <Ph>registration number, if any</Ph>
      </p>

      <h2>Help with the app or a payment</h2>
      <p>
        Open Settings, then Support, to send a message with your details attached. Or write to the support email
        above. For money problems, see <a className="st-link" href="/refunds">Refunds</a>.
      </p>

      <h2>Grievance officer</h2>
      <p>
        For privacy requests, complaints about content and anything under the IT Rules, 2021:
        <br />
        Name: <Ph>officer name</Ph>
        <br />
        Email: <Ph>grievance email</Ph>
        <br />
        Address: <Ph>address</Ph>
      </p>
      <p>
        We acknowledge a complaint within <Ph>number of hours</Ph> and resolve it within <Ph>number of days</Ph>.
      </p>
    </LegalPage>
  );
}
