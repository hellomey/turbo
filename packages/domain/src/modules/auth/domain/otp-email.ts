/**
 * The one-time-code email, as plain text and as HTML. Written to reach the inbox, not the spam folder (docs/runbooks/email-deliverability.md):
 * a fixed subject, the code in the first line of both parts, no links, no images, no tracking pixels, no hidden text, no
 * promotional words, and almost no styling (so every client, including dark mode, shows it the way it likes).
 * Section 38 step 2 still holds.
 */
export type OtpPurpose = "login" | "delete_account" | "guardian_action" | "password_reset";

export interface OtpEmail {
  subject: string;
  text: string;
  html: string;
}

export const OTP_EXPIRY_MINUTES = 10;

/** The same subject for every code, so filters and sender reputation see one consistent message. */
export const OTP_SUBJECT = "Your HeyMey code";

const REASON: Record<OtpPurpose, string> = {
  login: "Use it to sign in to HeyMey.",
  delete_account: "It confirms deleting your HeyMey account.",
  password_reset: "Use it to set a new password for your HeyMey account.",
  guardian_action: "It confirms an action on the HeyMey account of the young person you look after, such as deleting it.",
};

const IGNORE = "Did you not ask for this? Ignore this email and nothing changes on your account.";
const NEVER = "Never share this code with anyone, including people who say they work at HeyMey.";

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

export function composeOtpEmail(purpose: OtpPurpose, code: string): OtpEmail {
  const reason = REASON[purpose];
  const expiry = `It expires in ${OTP_EXPIRY_MINUTES} minutes.`;
  const text = [`Your HeyMey code is ${code}.`, "", `${reason} ${expiry}`, "", IGNORE, NEVER, "", "HeyMey Technologies"].join("\n");

  const p = "margin:0 0 16px 0;";
  const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<meta name="supported-color-schemes" content="light dark">
<title>${OTP_SUBJECT}</title>
</head>
<body style="margin:0;padding:16px;font-family:Arial,Helvetica,sans-serif;font-size:16px;line-height:24px;">
<p style="${p}">Your HeyMey code is <strong style="font-family:Consolas,'Courier New',monospace;font-size:24px;letter-spacing:4px;">${esc(code)}</strong></p>
<p style="${p}">${esc(reason)} Expires in ${OTP_EXPIRY_MINUTES} minutes.</p>
<p style="${p}">${esc(IGNORE)}</p>
<p style="${p}">${esc(NEVER)}</p>
<p style="margin:0;">HeyMey Technologies</p>
</body>
</html>
`;
  return { subject: OTP_SUBJECT, text, html };
}
