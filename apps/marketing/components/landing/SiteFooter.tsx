import Link from "next/link";
import Wordmark from "./Wordmark";

const LEGAL = [
  { href: "/privacy", label: "Privacy" },
  { href: "/terms", label: "Terms" },
  { href: "/refunds", label: "Refunds" },
  { href: "/rules", label: "Game rules and odds" },
  { href: "/community-guidelines", label: "Community guidelines" },
  { href: "/contact", label: "Contact" },
];

export default function SiteFooter() {
  return (
    <footer className="ftr">
      <div className="wrap ftr-in">
        <div className="ftr-brand">
          <Wordmark />
          <p>A study app and learner network for Indian exams, made by HeyMey Technologies.</p>
        </div>
        <nav aria-label="Site" className="ftr-col">
          <a href="/#download">Get the app</a>
          <Link href="/exams">All exams</Link>
          <a href="https://app.heymey.app">Open the web app</a>
          <a href="/#faq">FAQ</a>
        </nav>
        <nav aria-label="Legal" className="ftr-col">
          {LEGAL.map((l) => (
            <Link key={l.href} href={l.href}>
              {l.label}
            </Link>
          ))}
        </nav>
      </div>
      <div className="wrap ftr-base">
        <p>&copy; {new Date().getFullYear()} HeyMey Technologies</p>
      </div>
    </footer>
  );
}
