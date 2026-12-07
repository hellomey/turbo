/**
 * Android download on our own domain: heymey.app/download/android streams the latest release APK as HeyMey.apk.
 * The source location stays on the server, so the page and the browser only ever see heymey.app. The release
 * workflow keeps a stable "heymey-latest.apk" asset up to date. Edge runtime: the body streams without a size cap.
 */
export const runtime = "edge";

import { MAX_HOPS, isAllowedUpstream, lengthWithinCap, normalisedSearch } from "../../../lib/apk-guard";

// Read on the server only; never sent to the browser.
const SOURCE =
  process.env.APK_SOURCE_URL ??
  ["https:", "", "github.com", "hellomey", "turbo", "releases", "download", "latest", "heymey-latest.apk"].join("/");

const unavailable = () =>
  new Response("The download is not available right now. Please try again in a few minutes.", {
    status: 503,
    headers: { "content-type": "text/plain; charset=utf-8", "retry-after": "120" },
  });

/** Follows redirects by hand so every hop is checked against the host allowlist. */
async function fetchAllowed(method: string): Promise<Response | null> {
  let url = SOURCE;
  for (let hop = 0; hop <= MAX_HOPS; hop++) {
    if (!isAllowedUpstream(url)) return null;
    const res = await fetch(url, { method, redirect: "manual", cache: "no-store" });
    if (res.status >= 300 && res.status < 400) {
      const next = res.headers.get("location");
      if (!next) return null;
      url = new URL(next, url).toString();
      continue;
    }
    return res;
  }
  return null;
}

export async function GET(request: Request): Promise<Response> {
  const requestUrl = new URL(request.url);
  // Only ?check=1 is meaningful. Any other query string would be a separate CDN cache key, so send it to the clean URL.
  const wanted = normalisedSearch(requestUrl.search);
  if (requestUrl.search !== wanted) {
    return new Response(null, {
      status: 302,
      headers: { location: `${requestUrl.pathname}${wanted}`, "cache-control": "public, max-age=3600" },
    });
  }
  const check = wanted === "?check=1";
  const upstream = await fetchAllowed(check ? "HEAD" : "GET");
  if (!upstream || !upstream.ok || (!check && !upstream.body)) return unavailable();
  const length = upstream.headers.get("content-length");
  if (!lengthWithinCap(length)) return unavailable();
  const headers = new Headers({
    "content-type": "application/vnd.android.package-archive",
    "content-disposition": 'attachment; filename="HeyMey.apk"',
    // Short CDN cache so a new release reaches people within minutes.
    "cache-control": "public, max-age=0, s-maxage=300, stale-while-revalidate=600",
    "x-content-type-options": "nosniff",
  });
  if (length) headers.set("content-length", length);
  // ?check=1 returns only the headers (uptime checks), without moving the file.
  if (check) return new Response(null, { status: 200, headers });
  return new Response(upstream.body, { status: 200, headers });
}
