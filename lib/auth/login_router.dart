// lib/pages/auth/login_router.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../admin/admin_dashboard_screen.dart';
import '../students/home_screen.dart'; // Student destination
import 'login_screen.dart'; // Ensure your Login UI is imported

class LoginRouter extends StatefulWidget {
  const LoginRouter({super.key});

  @override
  State<LoginRouter> createState() => _LoginRouterState();
}

class _LoginRouterState extends State<LoginRouter> {
  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure the widget is built before navigating
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _routeUser();
    });
  }

  // --- Robust Role Extraction Function ---
  String _getRoleFromSnapshot(DocumentSnapshot userDoc) {
    if (!userDoc.exists) {
      return 'student'; 
    }

    final data = userDoc.data() as Map<String, dynamic>?; 

    if (data == null || !data.containsKey('role')) {
      return 'student'; 
    }

    final roleValue = data['role'];
    if (roleValue is String) {
      return roleValue;
    }

    return 'student'; 
  }

  Future<void> _routeUser() async {
    final user = FirebaseAuth.instance.currentUser;

    // --- FIX 1: Handle Logged Out State ---
    if (user == null) { 
      _navigateTo(const LoginScreen()); 
      return;
    }

    try {
      // 1. Fetch the role from Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      // 2. Define the role
      final String role = _getRoleFromSnapshot(userDoc);
      
      // 3. Navigate based on the determined role
      if (role == 'admin') {
        _navigateTo(const AdminDashboardScreen());
      } else {
        _navigateTo(const HomeScreen()); 
      }
    } catch (e) {
      debugPrint('Error routing user: $e');
      // --- FIX 2: Better Fallback Logic ---
      if (FirebaseAuth.instance.currentUser == null) {
        _navigateTo(const LoginScreen());
      } else {
        _navigateTo(const HomeScreen()); 
      }
    }
  }

  void _navigateTo(Widget screen) {
    if (mounted) {
      // Small delay prevents conflict with AuthChecker stream triggers
      Future.delayed(Duration.zero, () {
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => screen),
            (Route<dynamic> route) => false,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF1E1E1E),
      body: Center(
        child: CircularProgressIndicator(
          color: Color(0xFF5370F8),
        ),
      ),
    );
  }
}