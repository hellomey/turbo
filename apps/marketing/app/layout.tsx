import type { Metadata, Viewport } from "next";
import { Fraunces, Nunito_Sans } from "next/font/google";
import "./globals.css";

const display = Fraunces({
  subsets: ["latin"],
  weight: ["400", "500", "600"],
  style: ["normal", "italic"],
  variable: "--font-display",
  display: "swap",
});

const body = Nunito_Sans({
  subsets: ["latin"],
  weight: ["400", "600", "700", "800"],
  variable: "--font-body",
  display: "swap",
});

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#f7f0e6",
};

const TITLE = "HeyMey: study app and learner network for UPSC, SSC, banking, TNPSC, JEE, NEET, CA and more";
const DESCRIPTION =
  "Prepare for UPSC, SSC, banking, railways, TNPSC and state PSCs, JEE, NEET, CUET, GATE, CAT, CA and more. A syllabus map that lights up as you learn, daily practice, mock tests, a focus timer and study mates. Free to start.";

export const metadata: Metadata = {
  metadataBase: new URL("https://heymey.app"),
  title: TITLE,
  description: DESCRIPTION,
  alternates: { canonical: "/" },
  icons: { icon: "/favicon.svg" },
  openGraph: {
    title: TITLE,
    description: DESCRIPTION,
    url: "https://heymey.app/",
    siteName: "HeyMey",
    locale: "en_IN",
    type: "website",
  },
  twitter: { card: "summary_large_image", title: TITLE, description: DESCRIPTION },
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en-IN" className={`${display.variable} ${body.variable}`}>
      <body>{children}</body>
    </html>
  );
}
