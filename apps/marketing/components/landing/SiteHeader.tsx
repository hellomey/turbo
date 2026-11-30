import Link from "next/link";
import Wordmark from "./Wordmark";

export default function SiteHeader() {
  return (
    <header className="hdr">
      <div className="wrap hdr-in">
        <Link href="/" className="hdr-brand" aria-label="HeyMey home">
          <Wordmark />
        </Link>
        <nav aria-label="Main" className="hdr-nav">
          <a href="/#features">Features</a>
          <Link href="/exams">Exams</Link>
          <a href="/#stall">Stall 130</a>
          <a href="/#faq">FAQ</a>
        </nav>
        <a href="/#download" className="btn btn-sm">
          Get the app
        </a>
      </div>
    </header>
  );
}
