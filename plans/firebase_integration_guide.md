# Firebase Integration Plan for Okah Thmey

This guide explains how to connect your Okah Thmey Flutter app with Firebase for:
- **Authentication** - User login/signup
- **Cloud Firestore** - Database for jobs, applications, messages
- **Cloud Storage** - File uploads (resumes, profile images)
- **Cloud Messaging** - Push notifications

---

## Step 1: Create Firebase Project

### 1.1 Go to Firebase Console
1. Visit [console.firebase.google.com](https://console.firebase.google.com)
2. Click "Add project" 
3. Enter project name: `okah-thmey`
4. Disable Google Analytics (optional, for simpler setup)
5. Click "Create project"

### 1.2 Register Your App
1. In Firebase console, click the **Android** icon (or iOS if building for iOS)
2. Enter Android package name: ``
3. Click "Register app"
4. Download `google-services.json`

---

## Step 2: Configure Android

### 2.1 Add Google Services Plugin
Open `android/build.gradle.kts` com.example.okah_thmeyand add:
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // Add this line
}
```

### 2.2 Add Classpath
Open `android/build.gradle` (root level, not app level) and add:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

### 2.3 Move google-services.json
Copy the downloaded `google-services.json` to:
```
android/app/google-services.json
```

---

## Step 3: Configure iOS (if needed)

### 3.1 Download GoogleService-Info.plist
1. In Firebase console, add iOS app
2. Download `GoogleService-Info.plist`
3. Add to: `ios/Runner/GoogleService-Info.plist`

### 3.2 Update Podfile
Open `ios/Podfile` and add at top:
```ruby
platform :ios, '12.0'
```

---

## Step 4: Add Firebase Dependencies

### 4.1 Update pubspec.yaml
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  url_launcher: ^6.3.1
  
  # Firebase Core
  firebase_core: ^3.12.1
  
  # Firebase Auth
  firebase_auth: ^5.5.2
  
  # Cloud Firestore
  cloud_firestore: ^5.6.6
  
  # Cloud Storage (for resumes)
  firebase_storage: ^12.4.4
  
  # Cloud Messaging (Push Notifications)
  firebase_messaging: ^15.2.4
  
  # Local Auth (fingerprint/face)
  local_auth: ^2.3.0
  
  # Utilities
  path_provider: ^2.1.5
  shared_preferences: ^2.3.5
```

### 4.2 Get Dependencies
```bash
flutter pub get
```

---

## Step 5: Initialize Firebase in App

### 5.1 Update main.dart
```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:okah_thmey/screens/auth/welcome_screen.dart';
import 'package:okah_thmey/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Okah_thmey - Job Portal',
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
```

---

## Step 6: Firebase Services Setup

### 6.1 Firestore Database Structure

Create these collections in Firestore:

```
users/
  {userId}/
    name: string
    email: string
    role: string (job_seeker | employer)
    phone: string
    profileImage: string (URL)
    createdAt: timestamp

jobs/
  {jobId}/
    title: string
    icon: string
    image: string
    description: string
    salary: number
    location: string
    categoryId: number
    companyId: string
    employerId: string
    status: string (active | closed)
    createdAt: timestamp

applications/
  {applicationId}/
    jobId: string
    userId: string
    resumeId: string
    status: string (pending | accepted | rejected)
    appliedAt: timestamp

resumes/
  {resumeId}/
    userId: string
    fileName: string
    fileUrl: string (Storage URL)
    isDefault: boolean
    uploadedAt: timestamp

messages/
  {conversationId}/
    participants: array
    lastMessage: string
    lastMessageAt: timestamp

messages/{conversationId}/messages/
  {messageId}/
    senderId: string
    content: string
    sentAt: timestamp
    isRead: boolean
```

### 6.2 Storage Buckets

Create Storage bucket for:
- `/resumes/` - User resume files
- `/profiles/` - Profile images

---

## Step 7: Create Firebase Services

### 7.1 Firebase Auth Service
Create `lib/services/firebase_auth_service.dart`:

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Register
  Future<User?> register(String email, String password, String name, String role) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      // Save user to Firestore
      await _db.collection('users').doc(result.user!.uid).set({
        'name': name,
        'email': email,
        'role': role,
        'phone': '',
        'profileImage': '',
        'createdAt': DateTime.now(),
      });
      
      return result.user;
    } catch (e) {
      print('Registration error: $e');
      return null;
    }
  }

  // Login
  Future<User?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      return result.user;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Get current user
  User? get currentUser => _auth.currentUser;
}
```

### 7.2 Firebase Job Service
Create `lib/services/firebase_job_service.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseJobService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get all jobs
  Future<List<Map<String, dynamic>>> getJobs() async {
    QuerySnapshot snapshot = await _db.collection('jobs')
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .get();
    
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  // Get jobs by category
  Future<List<Map<String, dynamic>>> getJobsByCategory(int categoryId) async {
    QuerySnapshot snapshot = await _db.collection('jobs')
        .where('categoryId', isEqualTo: categoryId)
        .where('status', isEqualTo: 'active')
        .get();
    
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  // Create job (employer)
  Future<bool> createJob(Map<String, dynamic> jobData) async {
    try {
      await _db.collection('jobs').add({
        ...jobData,
        'createdAt': DateTime.now(),
        'status': 'active',
      });
      return true;
    } catch (e) {
      print('Create job error: $e');
      return false;
    }
  }
}
```

### 7.3 Firebase Storage Service
Create `lib/services/firebase_storage_service.dart`:

```dart
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload resume
  Future<String?> uploadResume(File file, String userId) async {
    try {
      String fileName = 'resumes/${userId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      UploadTask task = _storage.ref().child(fileName).putFile(file);
      
      TaskSnapshot snapshot = await task;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  // Upload profile image
  Future<String?> uploadProfileImage(File file, String userId) async {
    try {
      String fileName = 'profiles/$userId.jpg';
      UploadTask task = _storage.ref().child(fileName).putFile(file);
      
      TaskSnapshot snapshot = await task;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }
}
```

---

## Step 8: Push Notifications Setup

### 8.1 Firebase Messaging Service
Create `lib/services/notification_service.dart`:

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> initialize() async {
    // Request permission
    NotificationSettings settings = await _messaging.requestPermission();
    
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get token
      String? token = await _messaging.getToken();
      print('FCM Token: $token');
      
      // Save token to Firestore for this user
      // (You would save this in your user document)
      
      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((message) {
        print('Received foreground message: ${message.notification?.body}');
      });
    }
  }

  // Subscribe to topic (e.g., new jobs in category)
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
  }

  // Send notification (from server/cloud function)
  Future<void> sendNotification(String userId, String title, String body) async {
    // This would typically be done via Cloud Functions
    await _db.collection('notifications').add({
      'userId': userId,
      'title': title,
      'body': body,
      'isRead': false,
      'createdAt': DateTime.now(),
    });
  }
}
```

---

## Step 9: Build & Test

### 9.1 Build Debug APK
```bash
flutter build apk --debug
```

### 9.2 Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| App crashes on launch | Check google-services.json is correct |
| Auth not working | Enable Auth in Firebase Console |
| Can't upload files | Enable Storage in Firebase Console |
| Push notifications not working | Enable Firebase Cloud Messaging |
| Build fails | Run `flutter clean` then `flutter pub get` |

---

## Firebase Console Checklist

Make sure to enable these in Firebase Console:

- [ ] **Authentication** → Sign-in method → Email/Password
- [ ] **Firestore Database** → Create database (start in test mode)
- [ ] **Storage** → Start in test mode
- [ ] **Cloud Messaging** → Set up (for Android)

---

## Next Steps After Firebase Setup

1. Replace mock services with Firebase services
2. Update AuthService to use FirebaseAuth
3. Update JobService to use Firestore
4. Update ResumeService to use Firebase Storage
5. Add push notification handling
6. Test all features

Would you like me to start implementing Firebase integration in the code?