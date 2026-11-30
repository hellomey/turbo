/** Serif "HeyMey" wordmark with the copper sparkle from the stall poster. */
export function Sparkle({ className }: { className?: string }) {
  return (
    <svg className={className} viewBox="0 0 24 24" aria-hidden="true" focusable="false">
      <path d="M12 0c.6 6.2 5.8 11.4 12 12-6.2.6-11.4 5.8-12 12C11.4 17.8 6.2 12.6 0 12 6.2 11.4 11.4 6.2 12 0Z" fill="currentColor" />
    </svg>
  );
}

export default function Wordmark() {
  return (
    <span className="wm">
      <span className="wm-hey">Hey</span>
      <span className="wm-mey">Mey</span>
      <Sparkle className="wm-spark" />
    </span>
  );
}
