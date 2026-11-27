// Agriloft CRM – lets phones install the app. Always loads fresh from the network; data lives in Supabase.
self.addEventListener('install', e => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', () => {});
