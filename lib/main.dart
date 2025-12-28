// lib/main.dart

import 'package:codegurucool/auth/login_router.dart';
import 'package:codegurucool/students/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Import your destinations
import '/auth/login_router.dart';
import '/students/home_screen.dart'; 
import '/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vibe Class App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1E1E1E), 
        scaffoldBackgroundColor: const Color(0xFF1E1E1E), 
        brightness: Brightness.dark,
        useMaterial3: true,
        // Optional: Define a consistent transition for all pages
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      // The entry point of your app
      home: const AuthChecker(),
    );
  }
}

// --- Auth Checker for Initial Routing ---
class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Listens to real-time changes in login status
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // State 1: Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5370F8),
              ),
            ),
          );
        }
        
        // State 2: User is Logged In
        if (snapshot.hasData && snapshot.data != null) {
          /* Redirect to the LoginRouter. 
             The Router will check Firestore for the 'admin' or 'student' role 
             and push the correct Dashboard.
          */
          return const LoginRouter(); 
        }
        
        // State 3: User is Logged Out (Guest Access)
        /* When a user logs out, Firebase clears the 'data'. 
           The stream updates, and the app automatically shows the HomeScreen.
           This prevents the "blackout" because the app always has a valid 
           destination screen (HomeScreen) even when unauthenticated.
        */
        return const HomeScreen();
      },
    );
  }
}