"use client";

import React from "react";

const faqs = [
  {
    q: "Is HeyMey a coaching institute or course seller?",
    a: "No. HeyMey is a product company building a gamified preparation app. We don't sell 100-hour passive lecture videos. We convert the official TNPSC syllabus into glowing lamps, spaced recall checks, and squad battles.",
  },
  {
    q: "Which exams are covered at launch?",
    a: "TNPSC Group 4 (including VAO) first, with Group 2 and 2A being added next. Exam Alerts come only from official TNPSC pages, and every alert is checked by a person before it reaches you.",
  },
  {
    q: "How does the Study Map and Lamp system work?",
    a: "Every topic is a lamp with three rings: Lit when you learn it, Steady when you remember it through spaced recall (1, 3, 7, 21 days), and Gold when you score 80%+ under timed exam conditions. Overdue topics slowly dim to guide your daily revision.",
  },
  {
    q: "Is HeyMey available for free?",
    a: "Yes. HeyMey is free to use: the Study Map, recall checks, practice, the Study Timer, squads and the daily games. Paid plans are not on sale yet. When they are, prices will be shown before you pay, and nothing you earn in games can be bought or cashed out.",
  },
  {
    q: "How do I install HeyMey on Android?",
    a: "Open heymey.app/try on your phone and tap Download the Android app. Open the HeyMey.apk file, allow the install from your browser when Android asks, then tap Install. HeyMey is not on the Play Store yet, so Android asks once. The app tells you when an update is ready.",
  },
  {
    q: "I use an iPhone. How do I get HeyMey?",
    a: "Use HeyMey as a web app. Open app.heymey.app in Safari, tap the Share button (the square with an arrow), choose Add to Home Screen, then tap Add. HeyMey gets its own icon and opens full screen, like an app. App blocking during focus sessions is available only in the Android app.",
  },
  {
    q: "Can I try it without installing anything?",
    a: "Yes. Open app.heymey.app in any browser on a phone or laptop and play as a guest. Sign in with your email when you want to save your progress.",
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
