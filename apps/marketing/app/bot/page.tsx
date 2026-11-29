import type { Metadata } from "next";
import { StallShell } from "../../components/stall/Shell";

export const metadata: Metadata = { title: "HeyMeyPapersBot | HeyMey" };

/** Who our crawler is and how it behaves (BOLT-0136). Linked from its User-Agent. */
export default function Page() {
  return (
    <StallShell>
      <h1>HeyMeyPapersBot</h1>
      <p>
        HeyMeyPapersBot collects TNPSC question papers and answer keys that the Tamil Nadu Public Service Commission
        publishes on tnpsc.gov.in, so aspirants can find them in one place in the HeyMey app.
      </p>
      <ul>
        <li>It visits tnpsc.gov.in only.</li>
        <li>It reads robots.txt first and follows it.</li>
        <li>It makes at most one request every 1.2 seconds.</li>
        <li>It runs only when our team starts it, not on a schedule.</li>
        <li>Each paper links back to its official source.</li>
      </ul>
      <p>
        To ask us to change how it behaves, email <a href="mailto:contact@heymey.app">contact@heymey.app</a>.
      </p>
    </StallShell>
  );
}
