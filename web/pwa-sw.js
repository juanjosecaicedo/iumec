// Service worker of the IUMEC web app (PWA).
//
// Network first: every visit gets the latest deploy, and what was loaded is kept
// so the app still opens without a connection. Only this site's own files are
// cached; the API (another origin) and Firebase are never touched.
const CACHE = 'iumec-pwa-v2';

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== self.location.origin) return;

  // The typefaces never change: from the cache, so the app opens without waiting.
  // A new version of one needs a new CACHE name. Not the icon fonts, such as
  // assets/fonts/MaterialIcons-Regular.otf: each build trims them to the icons in
  // use, so an old copy leaves the new icons blank.
  if (/\/assets\/(assets\/fonts|fonts\/fallback)\//.test(url.pathname)) {
    event.respondWith(
      caches.match(request).then((cached) => cached || fetch(request).then((response) => {
        if (response.ok) {
          const copy = response.clone();
          caches.open(CACHE).then((cache) => cache.put(request, copy));
        }
        return response;
      })),
    );
    return;
  }

  event.respondWith(
    fetch(request)
      .then((response) => {
        if (response.ok && response.type === 'basic') {
          const copy = response.clone();
          caches.open(CACHE).then((cache) => cache.put(request, copy));
        }
        return response;
      })
      .catch(() =>
        caches.match(request).then((cached) =>
          cached || (request.mode === 'navigate' ? caches.match('./') : Response.error()),
        ),
      ),
  );
});
