importScripts(
  "https://www.gstatic.com/firebasejs/13.0.0/firebase-app-compat.js"
);

importScripts(
  "https://www.gstatic.com/firebasejs/13.0.0/firebase-messaging-compat.js"
);

firebase.initializeApp({
  apiKey: "AIzaSyC9o3jo2ujH45Jq9w07JLIB6R2pB4wRJmJ",
  authDomain: "calc-7b86b.firebaseapp.com",
  projectId: "calc-7b86b",
  storageBucket: "calc-7b86b.firebasestorage.app",
  messagingSenderId: "1016741294784",
  appId: "1:1016741294784:web:3c78620e5f4b4527183325",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log(
    "[firebase-messaging-sw.js] Background message received:",
    payload
  );

  const notificationTitle =
    payload.notification?.title ||
    payload.data?.title ||
    "New Notification";

  const notificationBody =
    payload.notification?.body ||
    payload.data?.body ||
    "You have a new notification.";

  self.registration.showNotification(notificationTitle, {
    body: notificationBody,
    icon: "/icons/Icon-192.png",
  });
});