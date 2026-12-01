import { describe, expect, it } from "vitest";
import { composeOtpEmail } from "../../src/modules/auth/index.js";

const purposes = ["login", "delete_account", "guardian_action"] as const;

describe("OTP email template", () => {
  for (const purpose of purposes) {
    describe(purpose, () => {
      const mail = composeOtpEmail(purpose, "482913");

      it("matches the snapshot (plain text and HTML)", () => {
        expect(mail.text).toMatchSnapshot();
        expect(mail.html).toMatchSnapshot();
      });

      it("shows the code once in one block, with expiry and the did-not-ask line", () => {
        expect(mail.text.startsWith("Your HeyMey code is 482913.")).toBe(true);
        expect(mail.text).toContain("expires in 10 minutes");
        expect(mail.text).toMatch(/ignore this email/i);
        expect(mail.html.match(/>482913</g)).toHaveLength(1);
        expect(mail.html).toContain("Expires in 10 minutes");
        expect(mail.html).toMatch(/ignore this email/i);
      });

      it("has no links, images or scripts (section 38 step 2)", () => {
        for (const part of [mail.text, mail.html]) {
          expect(part).not.toMatch(/https?:\/\/|www\./i);
        }
        expect(mail.html).not.toMatch(/<(a|img|script|link|iframe)\b/i);
      });

      it("is table based and declares light and dark colour schemes", () => {
        expect(mail.html).toContain('<meta name="color-scheme" content="light dark">');
        expect(mail.html).toContain("prefers-color-scheme: dark");
        expect(mail.html).toContain('role="presentation"');
        expect(mail.html).not.toMatch(/<(div|p)\b[^>]*style="[^"]*display:\s*(flex|grid)/i);
      });
    });
  }

  it("says what the code is for", () => {
    expect(composeOtpEmail("login", "000123").text).toContain("sign in to HeyMey");
    expect(composeOtpEmail("delete_account", "000123").text).toContain("confirms deleting your HeyMey account");
    expect(composeOtpEmail("guardian_action", "000123").text).toContain("young person you look after");
  });

  it("escapes anything that is not a digit, so a bad input cannot inject markup", () => {
    expect(composeOtpEmail("login", "<b>1</b>").html).not.toContain("<b>1</b>");
  });
});
