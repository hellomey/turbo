import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { StallShell } from "../../../components/stall/Shell";
import { CATEGORIES, EXAMS, examByCode } from "../../../lib/exams";

export function generateStaticParams() {
  return EXAMS.map((e) => ({ code: e.code }));
}

export async function generateMetadata({ params }: { params: Promise<{ code: string }> }): Promise<Metadata> {
  const exam = examByCode((await params).code);
  if (!exam) return {};
  const title = `${exam.name} preparation app: syllabus map, practice and mock tests | HeyMey`;
  const description = `Prepare for ${exam.name} with HeyMey: the official syllabus as a study map, daily practice, mock tests, a study planner, a focus timer and study mates. Free to start.`;
  return {
    title,
    description,
    alternates: { canonical: `/exams/${exam.code}` },
    openGraph: { title, description, url: `https://heymey.app/exams/${exam.code}`, siteName: "HeyMey", locale: "en_IN", type: "website" },
  };
}

export default async function ExamPage({ params }: { params: Promise<{ code: string }> }) {
  const exam = examByCode((await params).code);
  if (!exam) notFound();
  const category = CATEGORIES.find((c) => c.key === exam.category);
  const p = exam.pattern;
  // Structured data: what the page is about. No ratings, reviews or counts (nothing invented).
  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "Course",
    name: `${exam.name} preparation`,
    description: exam.description,
    provider: { "@type": "Organization", name: "HeyMey Technologies", sameAs: "https://heymey.app" },
    isAccessibleForFree: true,
    inLanguage: "en-IN",
  };
  return (
    <StallShell>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }} />
      <p>
        <Link href="/exams">All exams</Link>
        {category ? <> · {category.label}</> : null}
      </p>
      <h1>{exam.name} preparation</h1>
      <p>{exam.description}</p>
      <p>
        Conducted by <b>{exam.conductingBody}</b>. Official website:{" "}
        <a href={exam.officialUrl} rel="noopener nofollow" target="_blank">
          {exam.officialUrl.replace(/^https?:\/\//, "").replace(/\/$/, "")}
        </a>
        . Always confirm dates and eligibility in the official notification.
      </p>
      {p ? (
        <p>
          Exam pattern (as last checked): {p.questions} questions in {p.minutes} minutes,{" "}
          {p.mode === "cbt" ? "computer-based" : "OMR sheet"}, {p.negative ? "with" : "no"} negative marking.
        </p>
      ) : null}

      <h2>What HeyMey gives you for {exam.name}</h2>
      <ul>
        <li>
          <b>Study map:</b> every topic of the official syllabus is a lamp. Learn it and it lights; revise it and it
          stays bright.
        </li>
        <li>
          <b>Practice and mock tests:</b> daily questions and timed mocks, with a readiness meter that shows how its
          number is worked out.
        </li>
        <li>
          <b>Study planner and focus timer:</b> a plan around your exam date, and a timer that can block distracting
          apps on Android.
        </li>
        <li>
          <b>Study mates:</b> learners preparing for the same exam, doubts and answers, groups and weekly study-hour
          boards.
        </li>
        <li>
          <b>Exam alerts:</b> official notifications, admit cards and results, checked by a person before they reach
          you.
        </li>
      </ul>
      {exam.fullCourse ? (
        <p>
          <b>Full course available:</b> lessons, official past papers and mock tests are ready for this exam.
        </p>
      ) : (
        <p>
          <b>Being built:</b> you can start today with the syllabus map and practice. Lessons are added as our team
          writes and checks them against official sources.
        </p>
      )}
      {exam.audience === "minor" ? (
        <p>
          HeyMey accounts are for learners aged 18 and over for now. Students under 18 can join the waitlist; we will
          open accounts with a parent&apos;s consent.
        </p>
      ) : null}
      <p>
        <Link href={`/try?src=exam-${exam.code}`}>
          <b>Start free</b>
        </Link>{" "}
        on Android or in your browser.
      </p>
    </StallShell>
  );
}
