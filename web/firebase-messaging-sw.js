// Shows push notifications for the dashboard while it is closed or in the background.
// Keep the version in step with supportedFirebaseJsSdkVersion in the firebase_core_web package.
importScripts('https://www.gstatic.com/firebasejs/12.12.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/12.12.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyC5ZL45vCZSKTkOpIW0AEj-DLjAbpIXfyY',
  appId: '1:280149848478:web:0edda7b775ded45ace668f',
  messagingSenderId: '280149848478',
  projectId: 'elkafrawy-portfolio',
  storageBucket: 'elkafrawy-portfolio.firebasestorage.app',
  authDomain: 'elkafrawy-portfolio.firebaseapp.com',
});

// Messages carry a notification, which Firebase shows by itself
firebase.messaging();

// Notifications the open dashboard shows itself (not from Firebase) open the page they point to
self.addEventListener('notificationclick', (event) => {
  const data = event.notification.data;
  if (!data || data.FCM_MSG || !data.link) return;
  event.notification.close();
  const url = new URL(data.link, self.location.origin).href;
  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then((windows) => {
      const open = windows.find((client) => client.url.startsWith(url));
      return open ? open.focus() : self.clients.openWindow(url);
    }),
  );
});
