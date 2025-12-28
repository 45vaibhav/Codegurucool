import 'package:codegurucool/students/PlacementInfo.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/welcome_screen.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // COLORS
  static const Color primaryColor = Color(0xFF5370F8);
  static const Color darkBg = Color(0xFF1E1E1E);
  static const Color cardColor = Color(0xFF1C1F2E);
  static const Color lightText = Colors.white;
  static const Color mutedText = Color(0xFFCCCCCC);
  static const Color successColor = Color(0xFF10B981);
  static const Color errorColor = Color(0xFFEF4444);

  final User? _user = FirebaseAuth.instance.currentUser;

  Map<String, dynamic> _userData = {};
  bool _isLoading = true;
  String? _errorMessage;

  String studentName = 'Loading...';
  String studentId = 'N/A';
  String enrollmentDate = 'N/A';

  @override
  void initState() {
    super.initState();
    if (_user != null) {
      _fetchUserData();
    }
  }

  // ---------------- FETCH USER DATA ----------------
  Future<void> _fetchUserData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .get();

      if (doc.exists) {
        _userData = doc.data()!;
        studentName = _userData['name'] ?? 'N/A';
        studentId = _userData['studentId'] ?? 'N/A';

        final ts = _userData['enrollmentDate'] as Timestamp?;
        enrollmentDate =
            ts != null ? ts.toDate().toString().split(' ')[0] : 'N/A';
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to load profile";
        _isLoading = false;
      });
    }
  }

  // ---------------- LOGOUT ----------------
  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  // ---------------- UI HELPERS ----------------
  Widget _infoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: mutedText)),
          Text(value,
              style: TextStyle(
                  color: color ?? lightText, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ---------------- PLACEMENT READINESS ----------------
  Widget _placementReadiness() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Placement Readiness",
            style: TextStyle(
                color: lightText, fontSize: 18, fontWeight: FontWeight.bold)),
        const Divider(color: Colors.white24),
        Row(
          children: [
            _progressCard("Technical", 0.6, Colors.blue, Icons.code),
            const SizedBox(width: 12),
            _progressCard("Numerical", 0.4, Colors.orange, Icons.calculate),
          ],
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _progressCard(
      String label, double value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text("${(value * 100).toInt()}%",
                style: const TextStyle(
                    color: lightText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: mutedText)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: value,
              color: color,
              backgroundColor: Colors.white10,
            )
          ],
        ),
      ),
    );
  }

  // ---------------- PLACEMENT BUTTON ----------------
  Widget _placementButton() {
    final bool isPlaced = _userData['placed'] == true;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 30),
      child: ElevatedButton.icon(
        onPressed: isPlaced
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PlacementInfoScreen()),
                ).then((_) => _fetchUserData());
              },
        icon: Icon(isPlaced ? Icons.check_circle : Icons.work),
        label: Text(
          isPlaced ? "Already Placed 🎉" : "Mark as Placed",
          style: const TextStyle(fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPlaced ? successColor : primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: darkBg,
        body: Center(
            child: CircularProgressIndicator(color: primaryColor)),
      );
    }

    if (_user == null) {
      return const Scaffold(
        backgroundColor: darkBg,
        body: Center(
            child: Text("Access Denied",
                style: TextStyle(color: lightText))),
      );
    }

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        title: const Text("My Profile",
            style: TextStyle(color: lightText)),
        actions: [
          TextButton.icon(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout, color: primaryColor),
            label:
                const Text("Logout", style: TextStyle(color: primaryColor)),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ID CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: primaryColor,
                    child:
                        Icon(Icons.person, color: lightText, size: 35),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(studentName,
                          style: const TextStyle(
                              color: lightText,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                      Text("Student ID: $studentId",
                          style: const TextStyle(color: mutedText)),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),

            _placementReadiness(),
            _placementButton(),

            const Text("Enrollment Details",
                style: TextStyle(
                    color: lightText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white24),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _infoRow("Enrolled Since", enrollmentDate),
                  _infoRow("Status",
                      (_userData['placed'] == true)
                          ? "Placed"
                          : "Not Placed",
                      color: (_userData['placed'] == true)
                          ? successColor
                          : errorColor),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
