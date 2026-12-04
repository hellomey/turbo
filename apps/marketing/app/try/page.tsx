import type { Metadata } from "next";
import { StallShell } from "../../components/stall/Shell";
import TryFlow from "../../components/stall/TryFlow";

export const metadata: Metadata = {
  title: "Try HeyMey: light up your exam syllabus",
  description:
    "Try HeyMey in your browser, no install needed. A study app for UPSC, SSC, banking, TNPSC, JEE, NEET, CA and more.",
};

export default function TryPage() {
  return (
    <StallShell>
      <TryFlow />
    </StallShell>
  );
}
