/** Thrown when every model in the route failed or the budget is exhausted. Callers degrade gracefully (AI_BUSY). */
export class AiUnavailableError extends Error {
  constructor(readonly reason: "all_models_failed" | "budget_exhausted" | "user_limit" | "not_configured") {
    super(reason);
    this.name = "AiUnavailableError";
  }
}

/** Strip obvious personal data before anything leaves the server. Extended in the AI bolt. */
export function redact(text: string): string {
  return text
    .replace(/[\w.+-]+@[\w-]+\.[\w.-]+/g, "[email]")
    .replace(/(?:\+91[\s-]?)?[6-9]\d{9}\b/g, "[phone]");
}
