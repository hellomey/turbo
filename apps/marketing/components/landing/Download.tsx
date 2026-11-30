"use client";

import { useEffect, useState } from "react";
import { QR_SVG } from "../../lib/qr-download";

type Device = "android" | "ios" | "desktop";

const WEB_APP = "https://app.heymey.app";

function detect(): { device: Device; iosOtherBrowser: boolean } {
  const ua = navigator.userAgent;
  const iPadOs = /Macintosh/.test(ua) && navigator.maxTouchPoints > 1;
  if (/Android/i.test(ua)) return { device: "android", iosOtherBrowser: false };
  if (/iPhone|iPad|iPod/.test(ua) || iPadOs) {
    return { device: "ios", iosOtherBrowser: /CriOS|FxiOS|EdgiOS|OPiOS|GSA\//.test(ua) };
  }
  return { device: "desktop", iosOtherBrowser: false };
}

const TABS: { key: Device; label: string }[] = [
  { key: "android", label: "Android" },
  { key: "ios", label: "iPhone and iPad" },
  { key: "desktop", label: "Computer" },
];

/* Small line icons for the install steps. Stroke uses currentColor so they follow the theme. */
const icon = {
  file: (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <path d="M9 3h10l6 6v20H9z" />
      <path d="M19 3v6h6" />
      <path d="M16 14v9m-4-4 4 4 4-4" />
    </svg>
  ),
  shield: (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <path d="M16 3 6 7v8c0 7 4.5 11.5 10 14 5.5-2.5 10-7 10-14V7z" />
      <path d="m11.5 16 3 3 6-6.5" />
    </svg>
  ),
  tap: (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <rect x="5" y="9" width="22" height="10" rx="5" />
      <path d="M12 14h8" />
      <path d="M17 22v6m-3-3 3 3 3-3" />
    </svg>
  ),
  share: (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <path d="M11 12H8v16h16V12h-3" />
      <path d="M16 3v16m-5-11 5-5 5 5" />
    </svg>
  ),
  addHome: (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <rect x="5" y="5" width="22" height="22" rx="5" />
      <path d="M16 11v10m-5-5h10" />
    </svg>
  ),
  add: (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <rect x="4" y="10" width="24" height="12" rx="6" />
      <path d="M10.5 16h11" />
    </svg>
  ),
  install: (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <rect x="3" y="7" width="26" height="18" rx="3" />
      <path d="M3 12h26" />
      <rect x="20" y="15" width="6" height="6" rx="1" />
      <path d="M23 16.5v3m-1.5-1.5h3" />
    </svg>
  ),
};

function Steps({ items }: { items: { icon: React.ReactNode; title: string; text: string }[] }) {
  return (
    <ol className="steps">
      {items.map((s, i) => (
        <li key={s.title}>
          <span className="steps-ic">{s.icon}</span>
          <span className="steps-n">Step {i + 1}</span>
          <b>{s.title}</b>
          <span>{s.text}</span>
        </li>
      ))}
    </ol>
  );
}

export default function Download() {
  const [device, setDevice] = useState<Device>("android");
  const [iosOther, setIosOther] = useState(false);
  const [detected, setDetected] = useState(false);

  useEffect(() => {
    const d = detect();
    setDevice(d.device);
    setIosOther(d.iosOtherBrowser);
    setDetected(true);
  }, []);

  return (
    <div className="dl">
      <div className="dl-tabs" role="group" aria-label="Choose your device">
        {TABS.map((t) => (
          <button
            key={t.key}
            type="button"
            className="dl-tab"
            aria-pressed={device === t.key}
            onClick={() => setDevice(t.key)}
          >
            {t.label}
          </button>
        ))}
      </div>
      {detected ? (
        <p className="dl-detected" aria-live="polite">
          {device === "android" && "This looks like an Android phone."}
          {device === "ios" && "This looks like an iPhone or iPad."}
          {device === "desktop" && "This looks like a computer."}
        </p>
      ) : null}

      {device === "android" && (
        <div className="dl-panel">
          <div className="dl-cta">
            <a className="btn btn-lg" href="/download/android">
              Download the Android app
            </a>
            <p className="fine">Free. HeyMey is not on the Play Store yet, so the file comes straight from heymey.app.</p>
          </div>
          <Steps
            items={[
              { icon: icon.file, title: "Open the file", text: "When HeyMey.apk finishes downloading, tap it in the notification or in Downloads." },
              {
                icon: icon.shield,
                title: "Allow this browser",
                text: "Android asks once. Tap Settings, turn on Allow from this source, then go back.",
              },
              { icon: icon.tap, title: "Tap Install", text: "Then open HeyMey. When a new version is ready, the app offers the update itself." },
            ]}
          />
        </div>
      )}

      {device === "ios" && (
        <div className="dl-panel">
          <div className="dl-cta">
            <a className="btn btn-lg" href={WEB_APP}>
              Open HeyMey
            </a>
            <p className="fine">
              On iPhone and iPad, HeyMey runs as a web app. Add it to your Home Screen and it opens full screen with its own
              icon.
            </p>
            {iosOther ? (
              <p className="dl-warn">You are in a browser other than Safari. Copy the link and open it in Safari to add HeyMey to your Home Screen.</p>
            ) : (
              <p className="fine">Using Chrome or another browser? Open app.heymey.app in Safari for these steps.</p>
            )}
          </div>
          <Steps
            items={[
              { icon: icon.share, title: "Tap Share", text: "In Safari, tap the Share button: the square with an arrow pointing up." },
              { icon: icon.addHome, title: "Add to Home Screen", text: "Scroll the list and choose Add to Home Screen." },
              { icon: icon.add, title: "Tap Add", text: "HeyMey appears on your Home Screen. Open it from there." },
            ]}
          />
        </div>
      )}

      {device === "desktop" && (
        <div className="dl-panel dl-desk">
          <div className="dl-cta">
            <a className="btn btn-lg" href={WEB_APP}>
              Open the web app
            </a>
            <div className="dl-hint">
              <span className="steps-ic">{icon.install}</span>
              <p>
                <b>Install as an app.</b> In Chrome or Edge, click the install icon at the right end of the address bar, then
                Install. HeyMey gets its own window.
              </p>
            </div>
          </div>
          <figure className="dl-qr">
            <div className="dl-qr-code" role="img" aria-label="QR code that opens heymey.app/#download on your phone" dangerouslySetInnerHTML={{ __html: QR_SVG }} />
            <figcaption>Scan with your phone camera to get HeyMey on your phone.</figcaption>
          </figure>
        </div>
      )}

      <p className="dl-age">
        HeyMey accounts are for people aged 18 and over, unless a parent or guardian approves the account inside the app.
      </p>
    </div>
  );
}
