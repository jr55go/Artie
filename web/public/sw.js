/* Artie installability service worker.
 *
 * Chrome requires a fetch handler before it will offer Install. This worker
 * never writes Cache Storage and never answers /api/*, SSE, or non-GET
 * traffic, so auth sessions and live streams stay on the network.
 */
const CACHE_PREFIX = "artie-pwa-";

function shouldBypass(request) {
  if (request.method !== "GET" && request.method !== "HEAD") {
    return true;
  }
  let url;
  try {
    url = new URL(request.url);
  } catch {
    return true;
  }
  if (url.origin !== self.location.origin) {
    return true;
  }
  if (url.pathname === "/api" || url.pathname.startsWith("/api/")) {
    return true;
  }
  const accept = request.headers.get("Accept") || "";
  if (accept.includes("text/event-stream")) {
    return true;
  }
  return false;
}

self.addEventListener("install", (event) => {
  event.waitUntil(self.skipWaiting());
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((key) => key.startsWith(CACHE_PREFIX)).map((key) => caches.delete(key))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener("fetch", (event) => {
  if (shouldBypass(event.request)) {
    return;
  }
  event.respondWith(fetch(event.request));
});
