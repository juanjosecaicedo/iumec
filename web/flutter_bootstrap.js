{{flutter_js}}
{{flutter_build_config}}

// Flutter's own service worker is not registered: pwa-sw.js (registered in
// index.html) takes care of caching, and two workers on one scope would fight.
_flutter.loader.load();
