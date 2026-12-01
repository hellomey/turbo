import { authEnv, baseEnv, cloudinaryEnv, databaseEnv, httpEnv, emailEnv, jobsEnv, loadEnv, papersEnv, razorpayEnv, supabaseStorageEnv, webhookEnv } from "@heymey/config";

export const apiEnvSchema = baseEnv
  .extend(databaseEnv.shape)
  .extend(emailEnv.shape)
  .extend(authEnv.shape)
  .extend(httpEnv.shape)
  .extend(webhookEnv.shape)
  .extend(papersEnv.shape)
  .extend(cloudinaryEnv.shape)
  .extend(razorpayEnv.shape)
  .extend(jobsEnv.shape)
  .extend(supabaseStorageEnv.shape);

export type ApiEnv = ReturnType<typeof loadApiEnv>;

export function loadApiEnv(source: Record<string, string | undefined> = process.env) {
  return loadEnv(apiEnvSchema, source);
}
