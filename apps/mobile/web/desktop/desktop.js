// Phone-only gate (founder rule: HeyMey is a phone app and a phone PWA, never a desktop app). On a computer the
// app does not load: the page shows a QR code to open heymey.app on a phone. Phones and tablets (Android, iPhone,
// iPad, including iPadOS that reports itself as a Mac) load the app. There is no "open anyway" switch and no URL
// parameter that skips it; the decision is made from the device, not the window width, so resizing a desktop
// window does not unlock it. Lives in its own file because the CSP blocks inline scripts.
(function () {
  var MOBILE_LINK = 'https://heymey.app/?src=desktop-app';

  function isPhoneOrTablet() {
    var ua = navigator.userAgent || '';
    if (/Android|iPhone|iPad|iPod|Mobile/i.test(ua)) return true;
    // iPadOS 13+ asks for the desktop site and reports "Macintosh"; touch points give it away.
    if (/Macintosh/i.test(ua) && navigator.maxTouchPoints > 1) return true;
    if (navigator.userAgentData && navigator.userAgentData.mobile) return true;
    return false;
  }

  function loadApp() {
    var s = document.createElement('script');
    s.src = 'flutter_bootstrap.js';
    s.async = true;
    document.body.appendChild(s);
  }

  if (isPhoneOrTablet()) {
    loadApp();
    return;
  }

  document.getElementById('hm-desktop').className = 'on';
  var note = document.getElementById('hd-note');
  document.getElementById('hd-copy').addEventListener('click', function () {
    var done = function () { note.textContent = 'Link copied. Send it to your phone.'; };
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(MOBILE_LINK).then(done, function () { note.textContent = MOBILE_LINK; });
    } else {
      note.textContent = MOBILE_LINK;
    }
  });
})();
