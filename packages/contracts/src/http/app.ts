import { z } from "../zod.js";

/**
 * The in-app update check (release 2.1, item 11). Values come from runtime settings that staff edit in Desk
 * (`app.android.latest_version`, `app.android.min_version`, `app.android.release_notes`). Android only: the APK is
 * sideloaded, so it gets no store updates.
 */
export const AppVersionQuery = z.object({ platform: z.enum(["android", "ios", "web"]).default("android") });

export const AppVersion = z
  .object({
    platform: z.enum(["android", "ios", "web"]),
    /** Newest released version, e.g. "2.1.0". "0.0.0" means no release is published yet. */
    latestVersion: z.string(),
    /** Versions below this must update before they can continue (hard update). */
    minVersion: z.string(),
    releaseNotes: z.string(),
    downloadUrl: z.url(),
  })
  .openapi("AppVersion");
