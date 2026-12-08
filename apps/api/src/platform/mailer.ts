import nodemailer from "nodemailer";
import { composeOtpEmail, type OtpMailer } from "@heymey/domain/modules/auth";
import { DomainError } from "@heymey/domain/shared";
import type { ApiEnv } from "./env.js";
import { buildBrevoPayload, buildResendPayload, buildSmtpMail } from "./mail-builder.js";

type MailEnv = Pick<
  ApiEnv,
  | "EMAIL_PROVIDER" | "EMAIL_FALLBACK_PROVIDER" | "SMTP_HOST" | "SMTP_PORT" | "SMTP_SECURE" | "SMTP_USER" | "SMTP_PASS"
  | "BREVO_API_KEY" | "RESEND_API_KEY" | "EMAIL_FROM" | "EMAIL_FROM_NAME"
> & Partial<Pick<ApiEnv, "SMTP_FROM" | "BREVO_DAILY_LIMIT" | "SMTP_DAILY_LIMIT" | "RESEND_DAILY_LIMIT">>;

/**
 * Daily send counter per provider (r24), kept in Postgres. `reserve` counts one send and answers true only while the
 * provider is under `limit` today (IST day). Without a counter every provider is always tried.
 */
export interface EmailQuota {
  reserve(provider: Provider, limit: number): Promise<boolean>;
  /** Gives back a slot taken by `reserve` when the send then failed, so failed attempts do not use up the day's quota. */
  release?(provider: Provider): Promise<void>;
}
type Provider = "smtp" | "brevo" | "resend";
type Message = { to: string; subject: string; text: string; html?: string };

/** Never put the address or the code in an error: only which provider failed and why in general terms. */
async function viaSmtp(env: MailEnv, m: Message): Promise<void> {
  if (!env.SMTP_USER || !env.SMTP_PASS) throw new Error("mailer: SMTP_USER / SMTP_PASS are not set");
  const transport = nodemailer.createTransport({
    host: env.SMTP_HOST,
    port: env.SMTP_PORT,
    secure: env.SMTP_SECURE,
    auth: { user: env.SMTP_USER, pass: env.SMTP_PASS },
    connectionTimeout: 6000,
    greetingTimeout: 6000,
    socketTimeout: 8000,
  });
  try {
    await transport.sendMail(buildSmtpMail(env, m));
  } finally {
    transport.close();
  }
}

/** The provider's short error code or name (for example `unauthorized`, `invalid_parameter`), never the message body, which can echo an address. */
async function safeReason(res: Response): Promise<string> {
  try {
    const body = (await res.json()) as { code?: unknown; name?: unknown; error?: unknown };
    const v = [body.code, body.name].find((x) => typeof x === "string" && /^[\w.-]{1,60}$/.test(x));
    return typeof v === "string" ? ` (${v})` : "";
  } catch {
    return "";
  }
}

async function viaBrevo(env: MailEnv, m: Message, fetchImpl: typeof fetch): Promise<void> {
  if (!env.BREVO_API_KEY) throw new Error("mailer: BREVO_API_KEY is not set");
  const res = await fetchImpl("https://api.brevo.com/v3/smtp/email", {
    method: "POST",
    headers: { "api-key": env.BREVO_API_KEY, "content-type": "application/json", accept: "application/json" },
    body: JSON.stringify(buildBrevoPayload(env, m)),
  });
  if (!res.ok) throw new Error(`mailer: brevo responded ${res.status}${await safeReason(res)}`);
}

async function viaResend(env: MailEnv, m: Message, fetchImpl: typeof fetch): Promise<void> {
  if (!env.RESEND_API_KEY) throw new Error("mailer: RESEND_API_KEY is not set");
  const res = await fetchImpl("https://api.resend.com/emails", {
    method: "POST",
    headers: { authorization: `Bearer ${env.RESEND_API_KEY}`, "content-type": "application/json" },
    body: JSON.stringify(buildResendPayload(env, m)),
  });
  if (!res.ok) throw new Error(`mailer: resend responded ${res.status}${await safeReason(res)}`);
}

/**
 * Sends the OTP email from the request: primary provider first, then the fallback if the primary throws (quota, outage,
 * bad credentials). HTML and plain text in one message (multipart), so clients that block HTML still get the code. If both fail the request fails visibly. Never logs the address or the code.
 */
export function httpOtpMailer(env: MailEnv, fetchImpl?: typeof fetch, quota?: EmailQuota): OtpMailer {
  const plain = httpPlainMailer(env, fetchImpl, quota);
  return {
    async send({ to, code, purpose }) {
      const { subject, text, html } = composeOtpEmail(purpose, code);
      await plain.send({ to, subject, text, html });
    },
  };
}

/** Any message (guardian approval emails, institution invitations) with an optional HTML part, through the same primary and fallback providers. */
export function httpPlainMailer(env: MailEnv, fetchImpl?: typeof fetch, quota?: EmailQuota, log: (line: string) => void = (l) => console.info(l)): { send(m: Message): Promise<void> } {
  const limit: Record<Provider, number> = {
    brevo: env.BREVO_DAILY_LIMIT ?? 300,
    smtp: env.SMTP_DAILY_LIMIT ?? 500,
    resend: env.RESEND_DAILY_LIMIT ?? 100,
  };
  const order: Provider[] = [env.EMAIL_PROVIDER, ...(env.EMAIL_FALLBACK_PROVIDER === "none" || env.EMAIL_FALLBACK_PROVIDER === env.EMAIL_PROVIDER ? [] : [env.EMAIL_FALLBACK_PROVIDER])];
  return {
    async send(m) {
      const doFetch = fetchImpl ?? globalThis.fetch;
      const errors: string[] = [];
      for (const p of order) {
        if (quota && !(await quota.reserve(p, limit[p]))) continue; // used up today: do not even try
        try {
          if (p === "smtp") await viaSmtp(env, m);
          else if (p === "brevo") await viaBrevo(env, m, doFetch);
          else await viaResend(env, m, doFetch);
          // Only the provider name: never the address or the code. A provider that answered OK is the end of the chain, so a message is never sent twice.
          log(`mailer: sent via ${p}${errors.length ? ` after ${errors.length} failed attempt(s)` : ""}`);
          return;
        } catch (err) {
          await quota?.release?.(p).catch(() => undefined);
          errors.push(`${p}: ${err instanceof Error ? err.message.replace(/[\w.+-]+@[\w.-]+/g, "<email>") : "failed"}`);
        }
      }
      if (errors.length === 0) throw new DomainError("EMAIL_QUOTA_EXHAUSTED", { alternatives: ["google", "passkey"] });
      log(`mailer: every provider failed (${errors.join("; ")})`);
      throw new Error(`mailer: every provider failed (${errors.join("; ")})`);
    },
  };
}
