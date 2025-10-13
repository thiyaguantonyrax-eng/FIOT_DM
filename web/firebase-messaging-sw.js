// web/firebase-messaging-sw.js

// Use compat builds in a service worker
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');

// Initialize Firebase (same project as your app)
self.firebase?.apps?.length
  ? null
  : firebase.initializeApp({
      apiKey: "AIzaSyA0fDxlvBAfG6MDJxlTAtXEpB0UYHhWCOk",
      authDomain: "rax-fiotplatform.firebaseapp.com",
      projectId: "rax-fiotplatform",
      // ✅ Firebase storage bucket should be *.appspot.com
      storageBucket: "rax-fiotplatform.appspot.com",
      messagingSenderId: "657177101784",
      appId: "1:657177101784:web:d3762ecd08df62fba21ead",
      // ✅ close the string correctly (or remove this line if you don't use Analytics on web)
      measurementId: "G-MHXPZXHZSJ"
    });

// Get Messaging instance
const messaging = firebase.messaging();

// Handle background messages (optional)
messaging.onBackgroundMessage((payload) => {
  // Keep this simple in SW (no optional chaining if you want to be extra safe)
  const n = (payload && payload.notification) || {};
  const title = n.title || 'Background Message';
  const options = {
    body: n.body || '',
    // Ensure this icon exists or remove this line
    icon: '/icons/Icon-192.png',
    data: payload && payload.data
  };
  self.registration.showNotification(title, options);
});

// Dev hygiene: take control quickly
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));
