/**
 * The one-time-code email, as plain text and as HTML. Section 38 step 2 still holds: no links, no images, no tracking
 * pixels. The HTML is table-based with inline styles (mail clients ignore most CSS), and it is safe in dark mode: the
 * colours below read well on their own, and a `prefers-color-scheme: dark` block swaps them where the client honours it.
 * Colours are the HeyMey tokens in dart/hm_design (ivory, night indigo, temple gold).
 */
export type OtpPurpose = "login" | "delete_account" | "guardian_action" | "password_reset";

export interface OtpEmail {
  subject: string;
  text: string;
  html: string;
}

export const OTP_EXPIRY_MINUTES = 10;

const REASON: Record<OtpPurpose, string> = {
  login: "Use it to sign in to HeyMey.",
  delete_account: "It confirms deleting your HeyMey account.",
  password_reset: "Use it to set a new password for your HeyMey account.",
  guardian_action: "It confirms an action on the HeyMey account of the young person you look after, such as deleting it.",
};

const IGNORE = "Did you not ask for this? Ignore this email and nothing changes on your account.";
const NEVER = "Never share this code with anyone, including people who say they work at HeyMey.";

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

const SANS = "'Nunito','Segoe UI',Helvetica,Arial,sans-serif";
const MONO = "'SFMono-Regular',Menlo,Consolas,'Courier New',monospace";

export function composeOtpEmail(purpose: OtpPurpose, code: string): OtpEmail {
  const reason = REASON[purpose];
  const expiry = `It expires in ${OTP_EXPIRY_MINUTES} minutes.`;
  const text = [`Your HeyMey code is ${code}.`, "", `${reason} ${expiry}`, "", IGNORE, NEVER, "", "HeyMey Technologies"].join("\n");

  const c = esc(code);
  const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<meta name="supported-color-schemes" content="light dark">
<title>Your HeyMey code</title>
<style>
  @media (prefers-color-scheme: dark) {
    .hm-bg { background-color: #0f1230 !important; }
    .hm-card { background-color: #1a1e45 !important; border-color: #2c3170 !important; }
    .hm-code { background-color: #0f1230 !important; border-color: #f2b33d !important; }
    .hm-ink { color: #fff8ec !important; }
    .hm-muted { color: #b9bcd9 !important; }
    .hm-gold { color: #f2b33d !important; }
  }
  @media only screen and (max-width: 480px) {
    .hm-pad { padding-left: 20px !important; padding-right: 20px !important; }
    .hm-digits { font-size: 30px !important; letter-spacing: 6px !important; }
  }
</style>
</head>
<body class="hm-bg" style="margin:0;padding:0;background-color:#fff8ec;">
<table role="presentation" class="hm-bg" width="100%" cellpadding="0" cellspacing="0" border="0" style="background-color:#fff8ec;">
  <tr>
    <td align="center" style="padding:32px 12px;">
      <table role="presentation" class="hm-card" width="480" cellpadding="0" cellspacing="0" border="0" style="width:100%;max-width:480px;background-color:#ffffff;border:1px solid #e8e0d2;border-radius:20px;">
        <tr>
          <td class="hm-pad" style="padding:32px 36px 8px 36px;font-family:${SANS};">
            <span class="hm-ink" style="font-size:20px;font-weight:800;letter-spacing:0.2px;color:#0f1230;">Hey</span><span class="hm-gold" style="font-size:20px;font-weight:800;letter-spacing:0.2px;color:#9a5800;">Mey</span>
          </td>
        </tr>
        <tr>
          <td class="hm-pad hm-ink" style="padding:16px 36px 4px 36px;font-family:${SANS};font-size:22px;line-height:30px;font-weight:800;color:#1c1c1e;">Your code</td>
        </tr>
        <tr>
          <td class="hm-pad hm-muted" style="padding:0 36px 20px 36px;font-family:${SANS};font-size:15px;line-height:24px;color:#5f5b55;">${esc(reason)}</td>
        </tr>
        <tr>
          <td class="hm-pad" style="padding:0 36px;">
            <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
              <tr>
                <td class="hm-code" align="center" style="background-color:#fff8ec;border:2px solid #f2b33d;border-radius:14px;padding:18px 12px;">
                  <span class="hm-digits hm-ink" style="font-family:${MONO};font-size:36px;line-height:44px;font-weight:700;letter-spacing:10px;color:#0f1230;">${c}</span>
                </td>
              </tr>
            </table>
          </td>
        </tr>
        <tr>
          <td class="hm-pad hm-muted" style="padding:16px 36px 0 36px;font-family:${SANS};font-size:14px;line-height:22px;color:#5f5b55;">Expires in ${OTP_EXPIRY_MINUTES} minutes.</td>
        </tr>
        <tr>
          <td class="hm-pad" style="padding:24px 36px 0 36px;"><table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr><td class="hm-card" style="border-top:1px solid #e8e0d2;font-size:0;line-height:0;height:1px;">&nbsp;</td></tr></table></td>
        </tr>
        <tr>
          <td class="hm-pad hm-muted" style="padding:20px 36px 4px 36px;font-family:${SANS};font-size:14px;line-height:22px;color:#5f5b55;">${esc(IGNORE)}</td>
        </tr>
        <tr>
          <td class="hm-pad hm-muted" style="padding:0 36px 28px 36px;font-family:${SANS};font-size:14px;line-height:22px;color:#5f5b55;">${esc(NEVER)}</td>
        </tr>
      </table>
      <table role="presentation" width="480" cellpadding="0" cellspacing="0" border="0" style="width:100%;max-width:480px;">
        <tr>
          <td class="hm-muted" align="center" style="padding:16px 12px 0 12px;font-family:${SANS};font-size:12px;line-height:18px;color:#5f5b55;">HeyMey Technologies</td>
        </tr>
      </table>
    </td>
  </tr>
</table>
</body>
</html>
`;
  // Plain transactional subject with the code, so it shows in the notification without opening the mail.
  const subject = purpose === "login" ? `Your HeyMey sign-in code: ${code}` : `Your HeyMey code: ${code}`;
  return { subject, text, html };
}
