import SiteHeader from "../landing/SiteHeader";
import SiteFooter from "../landing/SiteFooter";
import "./stall.css";

/** Shell for the inner pages (exams, waitlist, rules, legal): the site header and footer around a reading column. */
export function StallShell({ children }: { children: React.ReactNode }) {
  return (
    <>
      <SiteHeader />
      <main className="st">
        <div className="st-wrap">{children}</div>
      </main>
      <SiteFooter />
    </>
  );
}

export function DraftNotice() {
  return (
    <div className="st-draft" role="note">
      <p>
        <b>Draft, pending legal review.</b> This page is not final. The reviewed
        text will replace it before HeyMey takes any payment.
      </p>
    </div>
  );
}
