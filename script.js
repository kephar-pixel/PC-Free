// Lazy-load the hero background video so the page paints immediately.
(function () {
  var video = document.querySelector('video.hero-video');
  if (!video) return;

  if (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;

  var started = false;
  var start = function () {
    if (started) return;
    started = true;
    var attempt = function () {
      var p = video.play();
      if (p && p.catch) p.catch(function () {});
    };
    if (video.readyState >= 2) {
      attempt();
      return;
    }
    video.addEventListener('canplay', function once() {
      video.removeEventListener('canplay', once);
      attempt();
    }, { once: true });
    video.load();
  };

  var userActivated = false;
  ['scroll', 'pointerdown', 'keydown', 'touchstart'].forEach(function (evt) {
    window.addEventListener(evt, function () {
      userActivated = true;
      start();
    }, { once: true, passive: true });
  });

  window.addEventListener('load', function () {
    setTimeout(function () {
      if (!document.hidden) start();
    }, 1500);
  }, { once: true });

  document.addEventListener('visibilitychange', function () {
    if (document.visibilityState === 'visible' && userActivated) start();
  });
})();