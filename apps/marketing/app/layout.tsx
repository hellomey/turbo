import type { Metadata, Viewport } from "next";
import "./globals.css";

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#ffffff",
};

export const metadata: Metadata = {
  metadataBase: new URL("https://heymey.app"),
  title: "HeyMey: study app for UPSC, SSC, Banking, TNPSC, JEE, NEET, CA and more",
  description:
    "Study for UPSC, SSC, banking, railways, TNPSC, JEE, NEET, CUET, GATE, CAT, CA and more. A syllabus map that lights up as you learn, daily practice, mock tests, a focus timer and study mates. Free to start.",
  keywords: ["exam preparation app", "UPSC preparation", "SSC CGL preparation", "bank exam preparation", "RRB NTPC", "TNPSC Group 4", "JEE preparation", "NEET preparation", "CA foundation", "GATE preparation", "mock tests", "previous year question papers", "study planner"],
  alternates: { canonical: "/" },
  icons: {
    icon: "/favicon.svg",
  },
  openGraph: {
    title: "HeyMey: study app for UPSC, SSC, Banking, TNPSC, JEE, NEET, CA and more",
    description:
      "HeyMey is a study app for every Indian exam: UPSC, SSC, banking, railways, TNPSC and state PSCs, JEE, NEET, CUET, GATE, CAT, CA and more. A syllabus map that lights up as you learn, daily practice, mock tests, a focus timer and study mates. Free to start.",
    url: "https://heymey.app/",
    siteName: "HeyMey",
    locale: "en_IN",
    type: "website",
  },
  twitter: {
    card: "summary_large_image",
    title: "HeyMey: study app for UPSC, SSC, Banking, TNPSC, JEE, NEET, CA and more",
    description:
      "HeyMey is a study app for every Indian exam: UPSC, SSC, banking, railways, TNPSC and state PSCs, JEE, NEET, CUET, GATE, CAT, CA and more. A syllabus map that lights up as you learn, daily practice, mock tests, a focus timer and study mates. Free to start.",
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className="lenis">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link
          rel="preconnect"
          href="https://fonts.gstatic.com"
          crossOrigin="anonymous"
        />
        <link
          href="https://fonts.googleapis.com/css2?family=Geist:wght@300;400;500;600;700&family=Nunito:wght@600;800;900&family=Inter+Tight:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500&display=swap"
          rel="stylesheet"
        />
      </head>
      <body>{children}</body>
    </html>
  );
}
