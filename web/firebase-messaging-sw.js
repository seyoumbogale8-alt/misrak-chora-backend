self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(
      (windowClients) => {
        for (const client of windowClients) {
          if ('focus' in client) return client.focus();
        }
        return self.clients.openWindow('/');
      },
    ),
  );
});

importScripts(
  'https://www.gstatic.com/firebasejs/13.0.0/firebase-app-compat.js',
);
importScripts(
  'https://www.gstatic.com/firebasejs/13.0.0/firebase-messaging-compat.js',
);

firebase.initializeApp({
  apiKey: 'AIzaSyB9SPET2ghRQ0mA0Sh14I2Vbsx3LVqZLu4',
  appId: '1:1064240536304:web:1068d214a1a7b35b8c0035',
  messagingSenderId: '1064240536304',
  projectId: 'ecl3h-ai',
  authDomain: 'ecl3h-ai.firebaseapp.com',
  storageBucket: 'ecl3h-ai.firebasestorage.app',
  measurementId: 'G-DGFL1GXNFQ',
});

firebase.messaging();
