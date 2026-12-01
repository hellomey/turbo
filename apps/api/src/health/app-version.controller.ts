import { Controller, Get, Inject, Query } from "@nestjs/common";
import { AppVersionQuery } from "@heymey/contracts";
import type { SettingsPort } from "@heymey/domain/shared";
import { parse } from "../platform/zod.js";
import { SETTINGS } from "../platform/tokens.js";

/** Where the Android APK is published. The marketing site redirects it to the current file on dl.heymey.app. */
export const ANDROID_DOWNLOAD_URL = "https://heymey.app/download/android";

const VERSION = /^\d{1,4}\.\d{1,4}\.\d{1,4}$/;
const clean = (v: string) => (VERSION.test(v.trim()) ? v.trim() : "0.0.0");

/**
 * In-app update check (release 2.1, item 11). Public: the app asks on start, before or after sign-in. Values are
 * runtime settings edited in Desk. Only Android is sideloaded, so other platforms always get "0.0.0" (no prompt).
 */
@Controller()
export class AppVersionController {
  constructor(@Inject(SETTINGS) private readonly settings: SettingsPort) {}

  @Get("v1/app/version")
  async version(@Query() query: unknown) {
    const { platform } = parse(AppVersionQuery, query);
    if (platform !== "android") {
      return { platform, latestVersion: "0.0.0", minVersion: "0.0.0", releaseNotes: "", downloadUrl: ANDROID_DOWNLOAD_URL };
    }
    const [latest, min, notes] = await Promise.all([
      this.settings.text("app.android.latest_version", "0.0.0"),
      this.settings.text("app.android.min_version", "0.0.0"),
      this.settings.text("app.android.release_notes", "Fixes and small improvements."),
    ]);
    return { platform, latestVersion: clean(latest), minVersion: clean(min), releaseNotes: notes, downloadUrl: ANDROID_DOWNLOAD_URL };
  }
}
