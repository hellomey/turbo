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
  // Old and alternate legal paths. The app links to the canonical /privacy and /terms.
  async redirects() {
    const to = (source, destination) => ({ source, destination, permanent: true });
    return [
      to("/legal", "/privacy"),
      to("/legal/privacy", "/privacy"),
      to("/legal/privacy-policy", "/privacy"),
      to("/legal/terms", "/terms"),
      to("/legal/terms-of-use", "/terms"),
      to("/legal/refunds", "/refunds"),
      to("/legal/refund-policy", "/refunds"),
      to("/legal/community-guidelines", "/community-guidelines"),
      to("/legal/rules", "/rules"),
      to("/privacy-policy", "/privacy"),
      to("/terms-of-use", "/terms"),
      to("/terms-and-conditions", "/terms"),
      to("/refund-policy", "/refunds"),
      to("/guidelines", "/community-guidelines"),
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
