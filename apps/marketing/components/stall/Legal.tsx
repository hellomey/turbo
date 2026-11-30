import Link from "next/link";
import { StallShell, DraftNotice } from "./Shell";
import "./legal.css";

/** A fact only the founder can supply. Shown highlighted so it cannot be missed before launch. */
export function Ph({ children }: { children: React.ReactNode }) {
  return <span className="lg-ph">[{children}]</span>;
}

const LINKS: { href: string; label: string }[] = [
  { href: "/privacy", label: "Privacy" },
  { href: "/terms", label: "Terms" },
  { href: "/refunds", label: "Refunds" },
  { href: "/community-guidelines", label: "Community guidelines" },
  { href: "/rules", label: "Game rules and odds" },
  { href: "/contact", label: "Contact" },
];

export function LegalPage({
  title,
  updated,
  draft = true,
  children,
}: {
  title: string;
  updated: string;
  draft?: boolean;
  children: React.ReactNode;
}) {
  return (
    <StallShell>
      <div className="lg">
        <h1>{title}</h1>
        <p className="lg-meta">Last updated: {updated}</p>
        {children}
        {draft && <DraftNotice />}
        <nav className="lg-nav" aria-label="Legal pages">
          {LINKS.map((l) => (
            <Link key={l.href} href={l.href}>
              {l.label}
            </Link>
          ))}
        </nav>
      </div>
    </StallShell>
  );
}
