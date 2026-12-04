/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: false,
  poweredByHeader: false,
  compress: true,
  images: {
    remotePatterns: [
      {
        protocol: "https",
        hostname: "d8j0ntlcm91z4.cloudfront.net",
      },
      {
        protocol: "https",
        hostname: "api.dicebear.com",
      },
    ],
  },
  eslint: {
    // ESLint is not configured for this project.
    ignoreDuringBuilds: true,
  },
  // /try was the old "try it" page. Printed stall QR codes still point there, so it redirects home for good
  // (Next keeps the ?src= tag). HeyMey is a phone app: no web page lives at /try.
  async redirects() {
    return [
      { source: "/try", destination: "/", permanent: true },
      { source: "/try/:path*", destination: "/", permanent: true },
    ];
  },
  async headers() {
    const immutable = [
      { key: "Cache-Control", value: "public, max-age=31536000, immutable" },
    ];
    return [
      // Android checks this file for passkeys and app links: JSON, no redirect, cached briefly so a fix lands fast.
      {
        source: "/.well-known/assetlinks.json",
        headers: [
          { key: "Content-Type", value: "application/json" },
          { key: "Cache-Control", value: "public, max-age=300" },
        ],
      },
      { source: "/rive/:path*", headers: immutable },
      { source: "/fonts/:path*", headers: immutable },
      { source: "/images/:path*", headers: immutable },
      { source: "/icons/:path*", headers: immutable },
    ];
  },
  webpack: (config) => {
    config.experiments = { ...config.experiments, asyncWebAssembly: true };
    return config;
  },
};

export default nextConfig;
