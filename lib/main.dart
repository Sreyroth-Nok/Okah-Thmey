import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:okah_thmey/screens/auth/auth_screen.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/services/localization_service.dart';

// Check if running on web
const bool isWeb = identical(0, 0.0);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize localization
  await LocalizationService.initialize();
  
  // Initialize Firebase - different for web vs mobile
  if (isWeb) {
    // For web, Firebase is initialized via JavaScript in firebase-config.js
    // We just need to ensure Firebase is ready
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyDf7glRfWwpqYT0ck23ul6bOJC2AcmQ57s",
          authDomain: "job-portal-app-d29d3.firebaseapp.com",
          projectId: "job-portal-app-d29d3",
          storageBucket: "job-portal-app-d29d3.firebasestorage.app",
          messagingSenderId: "134069140453",
          appId: "1:134069140453:web:afd48ee0eac4245b618d0c",
          measurementId: "G-0PNR6EZ8QV"
        )
      );
    } catch (e) {
      // Web might already be initialized by firebase-config.js
      print('Firebase web initialization: $e');
    }
  } else {
    // For mobile
    await Firebase.initializeApp();
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  void _handleLocaleChange(Locale locale) {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    // Listen for locale changes
    LocalizationService.registerLocaleChangeCallback(_handleLocaleChange);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Okah Thmey - Job Portal',
      theme: AppTheme.lightTheme,
      home: AuthScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
