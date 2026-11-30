import Image from "next/image";
import Link from "next/link";
import SiteHeader from "../components/landing/SiteHeader";
import SiteFooter from "../components/landing/SiteFooter";
import Download from "../components/landing/Download";
import Faq from "../components/landing/Faq";
import { Sparkle } from "../components/landing/Wordmark";
import { EXAMS } from "../lib/exams";

const EXAM_STRIP: { code: string; label: string }[] = [
  { code: "upsc-cse", label: "UPSC" },
  { code: "ssc-cgl", label: "SSC" },
  { code: "ibps-po", label: "Banking" },
  { code: "rrb-ntpc", label: "Railways" },
  { code: "tnpsc-group-4", label: "TNPSC" },
  { code: "jee", label: "JEE" },
  { code: "neet-ug", label: "NEET" },
  { code: "cuet-ug", label: "CUET" },
  { code: "gate", label: "GATE" },
  { code: "cat", label: "CAT" },
  { code: "ca", label: "CA" },
  { code: "ctet", label: "CTET" },
];

const FEATURES: { title: string; text: string }[] = [
  {
    title: "A Study Map of lamps",
    text: "Every topic in your exam's official syllabus is a lamp. Learn it and it lights. Pass the recall checks that follow and it stays bright. Leave it for weeks and it dims, so the map always shows what to revise.",
  },
  {
    title: "Daily practice and timed mocks",
    text: "A short practice set every day, and full mock tests that follow your exam's real pattern: OMR or computer based, with negative marking where your exam has it.",
  },
  {
    title: "Past papers",
    text: "Previous years' questions from the official exam bodies, sorted by topic and year. Anything not yet checked against the official answer key is labelled as a practice set.",
  },
  {
    title: "A plan and a focus timer",
    text: "A study plan worked back from your exam date, and a focus timer that blocks distracting apps on Android until the session ends.",
  },
  {
    title: "Study mates and groups",
    text: "A feed of learners preparing for the same exam. Ask a doubt, answer one, join a group, or sit in a study room while others work too.",
  },
  {
    title: "Rankings you choose to join",
    text: "Weekly boards for study hours and mock scores. They list only people who opt in, by display name.",
  },
];

export default function Home() {
  const present = EXAM_STRIP.filter((e) => EXAMS.some((x) => x.code === e.code));
  return (
    <>
      <a className="skip" href="#main">
        Skip to content
      </a>
      <SiteHeader />
      <main id="main">
        <section className="hero" aria-labelledby="hero-title">
          <div className="wrap hero-in">
            <div className="hero-copy enter">
              <p className="eyebrow">Study app and learner network for Indian exams</p>
              <h1 id="hero-title" className="display">
                Study for your exam. <em>Meet the people</em> studying for it too.
              </h1>
              <p className="lede">
                HeyMey turns the official syllabus of UPSC, SSC, banking, railways, TNPSC, JEE, NEET, CA and more into a map
                of lamps that light up as you learn. Practise daily, sit timed mocks, and study alongside people aiming for the
                same paper.
              </p>
              <div className="hero-actions">
                <a href="#download" className="btn btn-lg">
                  Get the app
                </a>
                <Link href="/exams" className="btn-ghost">
                  See all exams
                </Link>
              </div>
              <p className="fine">Free plan. Android app, or the web app on iPhone and computers.</p>
            </div>
            <div className="hero-art enter enter-late" aria-hidden="true">
              <div className="arch">
                <span className="arch-line" />
                <Sparkle className="arch-spark" />
                <Image
                  src="/images/mey/mey_hold_lamp.png"
                  alt=""
                  width={315}
                  height={360}
                  priority
                  sizes="(max-width: 760px) 200px, 280px"
                  className="arch-mey"
                />
              </div>
            </div>
          </div>
        </section>

        <section className="exams" aria-labelledby="exams-title">
          <div className="wrap">
            <h2 id="exams-title" className="kicker">
              One app for every major Indian exam
            </h2>
            <ul className="exams-list">
              {present.map((e) => (
                <li key={e.code}>
                  <Link href={`/exams/${e.code}`}>{e.label}</Link>
                </li>
              ))}
              <li>
                <Link href="/exams" className="exams-all">
                  All {EXAMS.length} exam tracks
                </Link>
              </li>
            </ul>
          </div>
        </section>

        <section id="features" className="sec" aria-labelledby="features-title">
          <div className="wrap">
            <div className="sec-head">
              <p className="eyebrow">What you get</p>
              <h2 id="features-title" className="display-2">
                Everything your exam asks of you, in one place.
              </h2>
            </div>
            <ol className="feat">
              {FEATURES.map((f, i) => (
                <li key={f.title}>
                  <span className="feat-n" aria-hidden="true">
                    {String(i + 1).padStart(2, "0")}
                  </span>
                  <h3>{f.title}</h3>
                  <p>{f.text}</p>
                </li>
              ))}
            </ol>
            <div className="plans">
              <div>
                <h3>Free plan</h3>
                <p>The Study Map, lessons, daily practice, a weekly mock test, the focus timer and study mates.</p>
              </div>
              <div>
                <h3>HeyMey Pro</h3>
                <p>Unlimited mocks, full reports and offline packs. Prices, including GST, are shown in the app before you pay.</p>
              </div>
            </div>
          </div>
        </section>

        <section className="sec mey" aria-labelledby="mey-title">
          <div className="wrap mey-in">
            <div className="mey-art">
              <Image
                src="/images/mey/mey9_wave.png"
                alt="Mey, a small clay lamp with a smiling flame, waving"
                width={475}
                height={512}
                sizes="(max-width: 760px) 200px, 280px"
              />
            </div>
            <div>
              <p className="eyebrow">Meet Mey</p>
              <h2 id="mey-title" className="display-2">
                A small lamp to keep you company.
              </h2>
              <p className="lede">
                Mey is the clay lamp you will see all over the app. Mey points out the topics that are dimming, cheers when a
                lamp turns gold, and keeps quiet while you focus. Miss a day and nothing resets. You pick up where you stopped.
              </p>
            </div>
          </div>
        </section>

        <section id="download" className="sec dlsec" aria-labelledby="download-title">
          <div className="wrap">
            <div className="sec-head">
              <p className="eyebrow">Get HeyMey</p>
              <h2 id="download-title" className="display-2">
                On your phone in three steps.
              </h2>
            </div>
            <Download />
          </div>
        </section>

        <section id="stall" className="sec stall" aria-labelledby="stall-title">
          <div className="wrap stall-in">
            <div>
              <p className="eyebrow">Meet us in Coimbatore</p>
              <h2 id="stall-title" className="display-2">
                Hall A, Stall 130.
              </h2>
              <p className="lede">
                HeyMey is at the Products of PSG Products expo, part of the centenary celebrations of PSG &amp; Sons&apos;
                Charities. Come and try the app with us.
              </p>
              <dl className="stall-facts">
                <div>
                  <dt>Dates</dt>
                  <dd>December 9 to 13, 2026</dd>
                </div>
                <div>
                  <dt>Venue</dt>
                  <dd>CODISSIA Trade Fair Complex, Coimbatore</dd>
                </div>
                <div>
                  <dt>Find us</dt>
                  <dd>Hall A, Stall 130</dd>
                </div>
              </dl>
              <p className="fine">Get your free visitor pass before you go.</p>
            </div>
            <div className="stall-poster">
              <Image
                src="/images/stall/psg-expo-poster.png"
                alt="Expo poster: HeyMey at Hall A, Stall 130, December 9 to 13, 2026, CODISSIA Trade Fair Complex, Coimbatore"
                width={473}
                height={588}
                sizes="(max-width: 760px) 90vw, 420px"
              />
            </div>
          </div>
        </section>

        <section id="faq" className="sec" aria-labelledby="faq-title">
          <div className="wrap faq-wrap">
            <div className="sec-head">
              <p className="eyebrow">Questions</p>
              <h2 id="faq-title" className="display-2">
                Before you start
              </h2>
            </div>
            <Faq />
          </div>
        </section>
      </main>
      <SiteFooter />
    </>
  );
}
