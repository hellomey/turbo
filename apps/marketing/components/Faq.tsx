"use client";

import React from "react";

const faqs = [
  {
    q: "Is HeyMey a coaching institute or course seller?",
    a: "No. HeyMey is a product company building a gamified preparation app. We don't sell 100-hour passive lecture videos. We turn each exam's official syllabus into a map of lamps, with spaced recall checks, practice, mock tests and study mates.",
  },
  {
    q: "Which exams does HeyMey cover?",
    a: "Government exams (UPSC, SSC, banking, railways, TNPSC and other state PSCs, defence, CTET, judicial services), entrance exams (JEE, NEET, CUET, CLAT, NDA), GATE, CAT and placements, professional courses (CA, CS, CMA, UGC NET, NEET-PG) and study abroad (IELTS, GRE, GMAT). TNPSC has the full course today; for other exams you start with the official syllabus map and practice while our team writes and checks the lessons. Exam Alerts come only from official websites, and a person checks every alert before it reaches you.",
  },
  {
    q: "How does the Study Map and Lamp system work?",
    a: "Every topic is a lamp with three rings: Lit when you learn it, Steady when you remember it through spaced recall (1, 3, 7, 21 days), and Gold when you score 80%+ under timed exam conditions. Overdue topics slowly dim to guide your daily revision.",
  },
  {
    q: "Is HeyMey available for free?",
    a: "Yes. The free plan keeps the Study Map, lessons, daily practice, a weekly mock test, the Study Timer, study mates and the daily games. HeyMey Pro adds unlimited mocks, full reports, AI doubt help and offline packs. Pro comes as a one-time plan for 1, 3 or 12 months, or as an auto-renewing plan by UPI Autopay that you can stop any time. The price you see before you pay is the full price. Nothing you earn in games can be bought or cashed out.",
  },
  {
    q: "How do I install HeyMey on Android?",
    a: "Open heymey.app on your phone and tap Get App: the download starts at once. Open the HeyMey.apk file, allow the install from your browser when Android asks, then tap Install. HeyMey is not on the Play Store yet, so Android asks once. The app tells you when an update is ready.",
  },
  {
    q: "I use an iPhone. How do I get HeyMey?",
    a: "Use HeyMey as a web app. Open app.heymey.app in Safari, tap the Share button (the square with an arrow), choose Add to Home Screen, then tap Add. HeyMey gets its own icon and opens full screen, like an app. App blocking during focus sessions is available only in the Android app.",
  },
  {
    q: "Can I use HeyMey on a laptop or computer?",
    a: "No. HeyMey is made for your phone: the Android app, or the web app added to your iPhone Home Screen. On a computer, scan the QR code on heymey.app with your phone to get it.",
  },
];

export default function Faq() {
  return (
    <section className="c-faq" id="faq" data-faq="">
      <div className="c-faq__trail" data-trail=""></div>

      <div className="c-faq__content">
        <h3 className="c-faq__title">FAQs</h3>
        <div className="c-faq__list">
          {faqs.map((faq, idx) => (
            <div className="c-accordion" key={idx}>
              <details>
                <summary>{faq.q}</summary>
              </details>
              <div>
                <div>
                  <p>{faq.a}</p>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
