const FAQS: { q: string; a: string }[] = [
  {
    q: "Is HeyMey a coaching institute?",
    a: "No. HeyMey is a study app. It turns each exam's official syllabus into a map of topics, then gives you practice, mock tests, a plan and other learners preparing for the same exam. You will not find hundred-hour lecture bundles here.",
  },
  {
    q: "Which exams can I prepare for?",
    a: "Government exams (UPSC, SSC, banking, railways, TNPSC and other state PSCs, defence, teaching, judiciary), entrance exams (JEE, NEET, CUET, CLAT, NDA), GATE, CAT and placements, professional courses (CA, CS, CMA, UGC NET, NEET-PG) and study abroad. TNPSC Group 4, Group 2 and Group 2A have the full course today. For other exams you start with the official syllabus map and practice while our team writes and checks the lessons.",
  },
  {
    q: "How do the lamps on the Study Map work?",
    a: "Every topic in the syllabus is a lamp. It lights when you learn the topic, stays bright when you pass short recall checks spread over the following weeks, and turns gold when you score well on it under timed exam conditions. Topics you have not revised in a while slowly dim, so you can see what to revise next.",
  },
  {
    q: "Is HeyMey free?",
    a: "Yes, there is a free plan with the Study Map, lessons, daily practice, a weekly mock test, the focus timer and study mates. HeyMey Pro adds unlimited mocks, full reports and offline packs. Prices, including GST, are shown in the app before you pay. Nothing you earn in HeyMey's games can be bought or cashed out.",
  },
  {
    q: "Is the Android app on the Play Store?",
    a: "Not yet. Until it is, you download it from heymey.app/download/android. Android asks once whether your browser may install apps; after that, HeyMey tells you inside the app when an update is ready.",
  },
  {
    q: "I use an iPhone. How do I get HeyMey?",
    a: "Open app.heymey.app in Safari, tap the Share button, choose Add to Home Screen, then tap Add. HeyMey gets its own icon and opens full screen. Blocking other apps during a focus session works only in the Android app.",
  },
  {
    q: "Can I try it without installing anything?",
    a: "Yes. Open app.heymey.app in any browser on a phone or laptop. Sign in with your email when you want to keep your progress.",
  },
  {
    q: "I am under 18. Can I join?",
    a: "HeyMey accounts are for people aged 18 and over, unless a parent or guardian approves the account inside the app.",
  },
];

export default function Faq() {
  return (
    <div className="faq">
      {FAQS.map((f) => (
        <details key={f.q}>
          <summary>{f.q}</summary>
          <p>{f.a}</p>
        </details>
      ))}
    </div>
  );
}
