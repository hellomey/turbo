import type { Metadata } from "next";
import Link from "next/link";
import { StallShell } from "../../components/stall/Shell";
import { CATEGORIES, EXAMS } from "../../lib/exams";

export const metadata: Metadata = {
  title: "Exams on HeyMey: UPSC, SSC, Banking, Railways, TNPSC, JEE, NEET, CA and more",
  description:
    "Every exam you can prepare for on HeyMey, by category: government jobs, entrance exams, university, professional courses, school and study abroad.",
  alternates: { canonical: "/exams" },
};

export default function ExamsPage() {
  return (
    <StallShell>
      <h1>Pick your exam</h1>
      <p>
        HeyMey turns each exam&apos;s official syllabus into a study map that lights up as you learn. Choose your exam
        to see what HeyMey gives you for it.
      </p>
      {CATEGORIES.map((c) => {
        const list = EXAMS.filter((e) => e.category === c.key);
        if (!list.length) return null;
        return (
          <section key={c.key} aria-labelledby={`cat-${c.key}`}>
            <h2 id={`cat-${c.key}`}>{c.label}</h2>
            <p>{c.blurb}</p>
            <ul>
              {list.map((e) => (
                <li key={e.code}>
                  <Link href={`/exams/${e.code}`}>{e.name}</Link> <span>· {e.conductingBody}</span>
                </li>
              ))}
            </ul>
          </section>
        );
      })}
    </StallShell>
  );
}
