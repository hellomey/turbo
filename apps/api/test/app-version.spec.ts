import { describe, expect, it } from "vitest";
import { ANDROID_DOWNLOAD_URL, AppVersionController } from "../src/health/app-version.controller.js";

const settingsWith = (values: Record<string, string>) =>
  ({
    text: async (key: string, fallback: string) => values[key] ?? fallback,
    int: async (_key: string, fallback: number) => fallback,
  }) as never;

describe("GET /v1/app/version", () => {
  it("returns the Android release from settings", async () => {
    const c = new AppVersionController(
      settingsWith({ "app.android.latest_version": "2.1.0", "app.android.min_version": "2.0.0", "app.android.release_notes": "New Settings screen." }),
    );
    expect(await c.version({ platform: "android" })).toEqual({
      platform: "android",
      latestVersion: "2.1.0",
      minVersion: "2.0.0",
      releaseNotes: "New Settings screen.",
      downloadUrl: ANDROID_DOWNLOAD_URL,
    });
  });

  it("defaults to android and to no release when settings are unset", async () => {
    const r = await new AppVersionController(settingsWith({})).version({});
    expect(r.platform).toBe("android");
    expect(r.latestVersion).toBe("0.0.0");
    expect(r.minVersion).toBe("0.0.0");
  });

  it("ignores a badly formed version instead of forcing an update", async () => {
    const r = await new AppVersionController(settingsWith({ "app.android.min_version": "v9" })).version({ platform: "android" });
    expect(r.minVersion).toBe("0.0.0");
  });

  it("never prompts on web or iOS", async () => {
    const r = await new AppVersionController(settingsWith({ "app.android.latest_version": "9.0.0" })).version({ platform: "web" });
    expect(r.latestVersion).toBe("0.0.0");
  });
});
