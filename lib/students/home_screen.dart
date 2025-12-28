// lib/students/home_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:codegurucool/auth/welcome_screen.dart';
import 'package:codegurucool/students/profile_screen.dart';
import 'package:codegurucool/students/course_detail_screen.dart';
import 'package:codegurucool/students/settings_screen.dart';
import 'package:codegurucool/students/attendance_screen.dart';
import 'package:codegurucool/students/apti_home_screen.dart';
import 'package:codegurucool/students/placements_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = ['All', 'Java', 'DSML', 'Flutter', 'DSA'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------------- SCREEN SWITCHER ----------------
  Widget _getBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeDashboard();
      case 1:
        return const AttendanceScreen();
      case 2:
        return const SettingsScreen(isDarkMode: true);
      case 3:
        return const PlacedStudentsScreen(); // ✅ WORKING
      case 4:
        return const AptiHomeScreen();
      default:
        return _buildHomeDashboard();
    }
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(child: _getBody()),
      bottomNavigationBar: CustomBottomNavBarUI(
        selectedIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }

  // ---------------- HOME DASHBOARD ----------------
  Widget _buildHomeDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(),
          const SizedBox(height: 30),
          _buildSearchBar(),
          const SizedBox(height: 25),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map(_buildChip).toList(),
            ),
          ),
          const SizedBox(height: 25),
          _buildCourseStream(),
        ],
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeaderSection() {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(Icons.code, color: Colors.white),
                SizedBox(width: 10),
                Text(
                  "CodeGurucool",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        user != null ? const ProfileScreen() : const WelcomeScreen(),
                  ),
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5370F8), Color(0xFF8B5CF6)],
                  ),
                ),
                child: Text(
                  user != null ? "Profile" : "Signup",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }

  // ---------------- SEARCH ----------------
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1F2E),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white12),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search, color: Colors.grey),
          hintText: "Search courses...",
          hintStyle: TextStyle(color: Colors.grey),
          border: InputBorder.none,
        ),
      ),
    );
  }

  // ---------------- CATEGORY CHIP ----------------
  Widget _buildChip(String label) {
    final isSelected = label == _selectedCategory;

    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected ? null : const Color(0xFF1C1F2E),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF5370F8), Color(0xFF8B5CF6)],
                )
              : null,
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  // ---------------- COURSES ----------------
  Widget _buildCourseStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('courses').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final search = _searchController.text.toLowerCase();

        final docs = snapshot.data!.docs.where((doc) {
          final title = (doc['title'] ?? '').toString().toLowerCase();
          final matchSearch = search.isEmpty || title.contains(search);
          final matchCategory = _selectedCategory == 'All' ||
              title.contains(_selectedCategory.toLowerCase());
          return matchSearch && matchCategory;
        }).toList();

        if (docs.isEmpty) {
          return const Center(
            child: Text("No courses found", style: TextStyle(color: Colors.grey)),
          );
        }

        return Column(
          children: docs.map((doc) {
            return _buildCourseCard(doc);
          }).toList(),
        );
      },
    );
  }

  Widget _buildCourseCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final title = data['title'] ?? 'Untitled';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                CourseDetailScreen(courseId: doc.id, courseTitle: title),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1F2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ===================== BOTTOM NAV =====================

class CustomBottomNavBarUI extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const CustomBottomNavBarUI({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 25),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2432),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home, "Home", 0),
          _navItem(Icons.qr_code_scanner, "Attendance", 1),
          _navItem(Icons.settings, "Settings", 2),
          _navItem(Icons.school, "Placed", 3),
          _navItem(Icons.psychology, "Apti", 4),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              color: selected ? const Color(0xFF5370F8) : Colors.grey),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: selected ? const Color(0xFF5370F8) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
