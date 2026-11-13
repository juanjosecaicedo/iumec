importScripts("https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyAVOauyhcFX6xO5qNs89IiYh1f2Q6T4Alo",
  authDomain: "task-c9de7.firebaseapp.com",
  databaseURL: "https://task-c9de7.firebaseio.com",
  projectId: "task-c9de7",
  storageBucket: "task-c9de7.firebasestorage.app",
  messagingSenderId: "971990557772",
  appId: "1:971990557772:web:11e1b7d08b310957fb00e9",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log("[firebase-messaging-sw.js] Received background message", payload);
});
