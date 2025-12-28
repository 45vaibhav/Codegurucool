// lib/students/home_screen.dart

import '/auth/signup_screen.dart';
import 'package:codegurucool/auth/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'profile_screen.dart'; 
import 'course_detail_screen.dart'; 
import 'dart:ui';
import 'settings_screen.dart';
import 'attendance_screen.dart'; 
import 'apti_home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- NAVIGATION STATE ---
  int _currentIndex = 0; 
  
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = ['All', 'Java', 'DSML', 'Flutter', 'DSA'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Helper for subtitle formatting
  String _formatSubtitle(String? description) {
    if (description == null || description.isEmpty) return "No description available.";
    return "${description.split('.')[0]}.";
  }

  // --- HEADER SECTION ---
  Widget _buildHeaderSection(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  height: 40, width: 40,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.code, color: Colors.black),
                ),
                const SizedBox(width: 12),
                const Text("CodeGurucool", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
            
            if (user != null)
              _buildAuthButton(context, "Profile", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())))
            else
              _buildAuthButton(context, "Signup", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WelcomeScreen()))),
          ],
        );
      },
    );
  }

  Widget _buildAuthButton(BuildContext context, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [Color(0xFF5370F8), Color(0xFF8B5CF6)]),
          boxShadow: [
            BoxShadow(color: const Color(0xFF5370F8).withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  // --- MAIN DASHBOARD VIEW ---
  Widget _buildHomeDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 120), 
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(context),
          const SizedBox(height: 30),
          _buildSearchBar(),
          const SizedBox(height: 25),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: _categories.map((label) => _buildChip(label)).toList()),
          ),
          const SizedBox(height: 25),
          _buildCourseStream(),
        ],
      ),
    );
  }

  // --- SCREEN SWITCHER ---
  Widget _getBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeDashboard();
      case 1:
        return const AttendanceScreen(); // The new screen
      case 2:
        return const SettingsScreen(isDarkMode: true);
      case 3:
        return const AptiHomeScreen();
      default:
        return _buildHomeDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E), 
      body: SafeArea( 
        child: _getBody(),
      ),
      bottomNavigationBar: CustomBottomNavBarUI(
        selectedIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFF1C1F2E), borderRadius: BorderRadius.circular(25), border: Border.all(color: Colors.white12)),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        onChanged: (value) => setState(() {}),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search, color: Colors.grey),
          hintText: "Search courses...", hintStyle: TextStyle(color: Colors.grey),
          border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
      ),
    );
  }

  Widget _buildChip(String label) {
    final isSelected = label == _selectedCategory;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected ? const LinearGradient(colors: [Color(0xFF5370F8), Color(0xFF8B5CF6)]) : null,
          color: isSelected ? null : const Color(0xFF1C1F2E),
          border: isSelected ? null : Border.all(color: Colors.white12),
        ),
        child: Text(label, style: TextStyle(color: Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }

  Widget _buildCourseStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('courses').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final searchLower = _searchController.text.toLowerCase();
        final selectedCategoryLower = _selectedCategory.toLowerCase();
        
        final docs = snapshot.data!.docs.where((doc) {
          final title = (doc['title'] as String? ?? '').toLowerCase();
          final matchesSearch = searchLower.isEmpty || title.contains(searchLower);
          final matchesCategory = selectedCategoryLower == 'all' || title.contains(selectedCategoryLower);
          return matchesSearch && matchesCategory;
        }).toList();

        if (docs.isEmpty) return const Center(child: Text("No courses found.", style: TextStyle(color: Colors.grey)));

        return Column(
          children: docs.asMap().entries.map((entry) => _buildCourseCardUI(document: entry.value, index: entry.key)).toList(),
        );
      },
    );
  }

  Widget _buildCourseCardUI({required DocumentSnapshot document, required int index}) {
    final data = document.data() as Map<String, dynamic>;
    final title = data['title'] ?? "Untitled";
    
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CourseDetailScreen(courseId: document.id, courseTitle: title))),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: _getGradientColor(index).withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 15),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromARGB(255, 41, 44, 63),
                    Color(0xFF1C1F2E),
                  ],
                ),
                border: Border.all(
                  width: 1.5,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 110,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomRight,
                            end: Alignment.topLeft,
                            colors: [
                              _getGradientColor(index).withOpacity(0.6),
                              _getGradientColor(index).withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 20,
                        right: 20,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withOpacity(0.2)),
                              ),
                              child: const Icon(Icons.bolt_rounded, color: Colors.amber, size: 22),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 15,
                        left: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getGradientColor(index),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "NEW",
                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.8,
                                ),
                              ),
                            ),
                            const Icon(Icons.north_east_rounded, color: Colors.white30, size: 20),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _formatSubtitle(data['description']),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.4),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                _buildMiniStat(Icons.play_circle_outline, "12 Lessons"),
                                const SizedBox(width: 16),
                                _buildMiniStat(Icons.schedule, "4h 30m"),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF5370F8)),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Color _getGradientColor(int index) => [
    const Color(0xFF1E2235), 
    const Color(0xFF113841), 
    const Color(0xFF231E35), 
    const Color(0xFF35201E)
  ][index % 4];
}

// --- REFACTORED BOTTOM NAV BAR (3 ITEMS) ---
class CustomBottomNavBarUI extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const CustomBottomNavBarUI({super.key, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 30, left: 30, right: 30), // Adjusted for 3 items
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2432), borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround, 
        children: [
          _NavItem(
            icon: Icons.home_filled, 
            label: "Home", 
            isSelected: selectedIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavItem(
            icon: Icons.qr_code_scanner_rounded, // Better icon for Attendance
            label: "Attendance", 
            isSelected: selectedIndex == 1,
            onTap: () => onTap(1),
          ),
          _NavItem(
            icon: Icons.settings_rounded, 
            label: "Settings", 
            isSelected: selectedIndex == 2,
            onTap: () => onTap(2),
          ),
          _NavItem(
            icon: Icons.psychology_outlined, 
            label: "Apti", 
            isSelected: selectedIndex == 3,
            onTap: () => onTap(3),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon; 
  final String label; 
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.label, required this.onTap, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min, 
        children: [
          Icon(icon, color: isSelected ? const Color(0xFF5370F8) : Colors.grey, size: 26),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, color: isSelected ? const Color(0xFF5370F8) : Colors.grey)),
        ],
      ),
    );
  }
}