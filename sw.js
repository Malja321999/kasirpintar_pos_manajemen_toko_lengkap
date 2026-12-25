// Menyimpan aplikasi di perangkat supaya bisa dibuka tanpa internet.
// Selalu ambil versi terbaru dulu; simpanan hanya dipakai saat jaringan putus.
const CACHE = 'kasirpintar-v2';
const FILES = ['./', 'index.html',
  'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.js',
  'https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js',
  'https://cdn.jsdelivr.net/npm/jsbarcode@3.11.6/dist/JsBarcode.all.min.js'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => Promise.allSettled(FILES.map(f => c.add(f)))).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(k => Promise.all(k.filter(n => n !== CACHE).map(n => caches.delete(n)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  // Data Supabase tidak pernah disimpan di sini
  if (e.request.method !== 'GET' || (url.origin !== location.origin && url.hostname !== 'cdn.jsdelivr.net')) return;
  const cached = () => caches.match(e.request, { ignoreSearch: e.request.mode === 'navigate' })
    .then(r => r || (e.request.mode === 'navigate' ? caches.match('index.html') : Response.error()));
  const network = fetch(e.request).then(res => {
    if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(e.request, copy)); }
    return res;
  });
  // Jaringan lambat lebih dari 4 detik: pakai simpanan
  e.respondWith(Promise.race([network, new Promise((_, no) => setTimeout(no, 4000))]).catch(() => cached().then(r => r.type === 'error' ? network : r)));
});
