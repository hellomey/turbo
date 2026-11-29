/**
 * Android download on our own domain: heymey.app/download/android streams the latest release APK as HeyMey.apk.
 * The source location stays on the server, so the page and the browser only ever see heymey.app. The release
 * workflow keeps a stable "heymey-latest.apk" asset up to date. Edge runtime: the body streams without a size cap.
 */
export const runtime = "edge";

// Read on the server only; never sent to the browser.
const SOURCE =
  process.env.APK_SOURCE_URL ??
  ["https:", "", "github.com", "hellomey", "turbo", "releases", "download", "latest", "heymey-latest.apk"].join("/");

export async function GET(request: Request): Promise<Response> {
  const check = new URL(request.url).searchParams.get("check") === "1";
  const upstream = await fetch(SOURCE, { method: check ? "HEAD" : "GET", redirect: "follow", cache: "no-store" });
  if (!upstream.ok || (!check && !upstream.body)) {
    return new Response("The download is not available right now. Please try again in a few minutes.", {
      status: 503,
      headers: { "content-type": "text/plain; charset=utf-8", "retry-after": "120" },
    });
  }
  const headers = new Headers({
    "content-type": "application/vnd.android.package-archive",
    "content-disposition": 'attachment; filename="HeyMey.apk"',
    // Short CDN cache so a new release reaches people within minutes.
    "cache-control": "public, max-age=0, s-maxage=300, stale-while-revalidate=600",
    "x-content-type-options": "nosniff",
  });
  const length = upstream.headers.get("content-length");
  if (length) headers.set("content-length", length);
  // ?check=1 returns only the headers (uptime checks), without moving the file.
  if (check) return new Response(null, { status: 200, headers });
  return new Response(upstream.body, { status: 200, headers });
}
