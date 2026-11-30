import { NextResponse, type NextRequest } from "next/server";

/**
 * Printed QR codes point to heymey.app/try?src=flex (and similar). The /try page is gone, so send those visits to the
 * download section of the home page, keeping the query string so the source tag still arrives.
 */
export function middleware(request: NextRequest) {
  const url = request.nextUrl.clone();
  url.pathname = "/";
  url.hash = "download";
  return NextResponse.redirect(url, 308);
}

export const config = { matcher: ["/try", "/try/:path*"] };
