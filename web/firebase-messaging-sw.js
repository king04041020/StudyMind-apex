/* Firebase Messaging worker. The deployment workflow replaces these public Firebase web config placeholders. */
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: '__FIREBASE_WEB_API_KEY__',
  authDomain: '__FIREBASE_WEB_AUTH_DOMAIN__',
  projectId: 'studymind-4f791',
  storageBucket: '__FIREBASE_WEB_STORAGE_BUCKET__',
  messagingSenderId: '__FIREBASE_WEB_MESSAGING_SENDER_ID__',
  appId: '__FIREBASE_WEB_APP_ID__'
});

const messaging = firebase.messaging();
messaging.onBackgroundMessage((payload) => {
  const title = payload.notification?.title || payload.data?.founderName || 'KAVELYNT';
  const options = {
    body: payload.notification?.body || '',
    icon: 'icons/Icon-192.png',
    data: payload.data || {}
  };
  self.registration.showNotification(title, options);
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const target = new URL('./', self.location.href).toString();
  event.waitUntil(clients.matchAll({ type: 'window', includeUncontrolled: true }).then((windows) => {
    for (const client of windows) {
      if ('focus' in client) {
        client.navigate(target);
        return client.focus();
      }
    }
    return clients.openWindow(target);
  }));
});
