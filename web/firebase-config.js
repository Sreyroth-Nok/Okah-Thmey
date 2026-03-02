// Firebase configuration for Web
// Your Firebase config from Firebase Console

const firebaseConfig = {
  apiKey: "AIzaSyDf7glRfWwpqYT0ck23ul6bOJC2AcmQ57s",
  authDomain: "job-portal-app-d29d3.firebaseapp.com",
  projectId: "job-portal-app-d29d3",
  storageBucket: "job-portal-app-d29d3.firebasestorage.app",
  messagingSenderId: "134069140453",
  appId: "1:134069140453:web:afd48ee0eac4245b618d0c",
  measurementId: "G-0PNR6EZ8QV"
};

// Initialize Firebase (will be used by Flutter SDK)
if (!firebase.apps.length) {
  firebase.initializeApp(firebaseConfig);
} else {
  firebase.app(); // Use existing app
}

// Initialize Analytics
firebase.analytics();
