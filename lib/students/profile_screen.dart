// lib/students/profile_screen.dart (Visual Upgrade to Card-Based UI)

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
  // --- COLOR PALETTE ---
  static const Color primaryColor = Color(0xFF5370F8); 
  static const Color accentColor = Color(0xFF8B5CF6);
  static const Color darkBg = Color(0xFF1E1E1E); 
  static const Color cardColor = Color(0xFF1C1F2E); 
  static const Color lightText = Colors.white; 
  static const Color mutedText = Color(0xFFCCCCCC); 
  static const Color successColor = Color(0xFF10B981); 
  static const Color errorColor = Color(0xFFEF4444); 

  // --- STATE AND DATA FIELDS ---
  final User? _user = FirebaseAuth.instance.currentUser;
  Map<String, dynamic> _userData = {};
  bool _isLoading = true;
  String? _errorMessage;

  String studentName = 'Loading Name...';
  String studentMobile = 'N/A';
  String studentId = 'N/A';
  String enrollmentDate = 'N/A'; 
  List<String> _enrolledCourseIds = []; 

  @override
  void initState() {
    super.initState();
    if (_user != null) {
      _fetchUserData();
    } else {
      setState(() => _isLoading = false);
    }
  }

  // --- APTITUDE PROGRESS CALCULATION LOGIC (Added Feature) ---
  Map<String, double> _calculateAptiProgress(AsyncSnapshot<QuerySnapshot> solved, AsyncSnapshot<QuerySnapshot> total) {
    int techTotal = 0, numTotal = 0, techSolved = 0, numSolved = 0;
    Map<String, String> questionMap = {};

    if (total.hasData) {
      for (var doc in total.data!.docs) {
        String cat = doc['category'] ?? '';
        questionMap[doc.id] = cat;
        if (cat == 'Technical') techTotal++;
        if (cat == 'Numerical') numTotal++;
      }
    }
    if (solved.hasData && total.hasData) {
      for (var doc in solved.data!.docs) {
        String? cat = questionMap[doc.id];
        if (cat == 'Technical') techSolved++;
        else if (cat == 'Numerical') numSolved++;
      }
    }
    return {
      'tech': techTotal == 0 ? 0 : techSolved / techTotal,
      'num': numTotal == 0 ? 0 : numSolved / numTotal,
    };
  }

  // --- CORE LOGIC: Fetch Profile Data (Original Logic Kept) ---
  Future<void> _fetchUserData() async {
    if (_user == null) return;
    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(_user!.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data() ?? {};
        studentName = data['name'] as String? ?? 'N/A';
        studentMobile = data['mobile'] as String? ?? 'N/A';
        studentId = data['studentId'] as String? ?? 'N/A';
        final timestamp = data['enrollmentDate'] as Timestamp?;
        enrollmentDate = timestamp?.toDate().toString().split(' ')[0] ?? 'N/A';
        _enrolledCourseIds = List<String>.from(data['selectedCourseIds'] ?? []);
        
        if (mounted) {
          setState(() {
            _userData = data;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() { _isLoading = false; _errorMessage = "Profile data not found."; });
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _errorMessage = "Failed to load data."; });
    }
  }

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  // --- UI BUILDERS (Original Logic Kept) ---
  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: Text(label, style: const TextStyle(color: mutedText, fontSize: 14))),
          Expanded(flex: 6, child: Text(value, style: TextStyle(color: valueColor ?? lightText, fontSize: 16, fontWeight: FontWeight.w600), textAlign: TextAlign.right)),
        ],
      ),
    );
  }
  
  Widget _buildFeeRow(String title, String amount, Color color, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: color, fontSize: isTotal ? 20 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(amount, style: TextStyle(color: color, fontSize: isTotal ? 20 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatCurrency(num amount) => '₹${amount.toStringAsFixed(0)}';

  // --- NEW: PLACEMENT READINESS SECTION ---
  Widget _buildPlacementReadiness() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Placement Readiness', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText)),
        const Divider(color: Colors.white24),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(_user!.uid).collection('solved_apti').snapshots(),
          builder: (context, solvedSnapshot) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('aptitude_questions').snapshots(),
              builder: (context, totalSnapshot) {
                Map<String, double> progress = _calculateAptiProgress(solvedSnapshot, totalSnapshot);

                return Row(
                  children: [
                    _buildAptiStatCard("Technical", progress['tech']!, primaryColor, Icons.code),
                    const SizedBox(width: 12),
                    _buildAptiStatCard("Numerical", progress['num']!, Colors.orangeAccent, Icons.calculate),
                  ],
                );
              },
            );
          },
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildAptiStatCard(String label, double percent, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text("${(percent * 100).toInt()}%", style: const TextStyle(color: lightText, fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: mutedText, fontSize: 11)),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: percent, backgroundColor: Colors.white10, color: color, minHeight: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseAndBatchDetails() {
    final courseId = _userData['courseId'] as String? ?? 'N/A';
    final batchId = _userData['batchId'] as String? ?? 'N/A';

    if (courseId == 'N/A') {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15)),
        child: _buildInfoRow('Enrollment Status', 'Not Enrolled', valueColor: errorColor),
      );
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('courses').doc(courseId).get(),
      builder: (context, snapshot) {
        String courseTitle = 'Loading...';
        if (snapshot.hasData && snapshot.data!.exists) {
          courseTitle = snapshot.data!.get('title') as String? ?? 'Unknown Course';
        }
        final status = _userData['enrollmentStatus'] as String? ?? 'Pending';
        final statusColor = status == 'enrolled' ? successColor : errorColor;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enrollment Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText)),
            const Divider(color: Colors.white24),
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
              child: Column(
                children: [
                  _buildInfoRow('Status', status.toUpperCase(), valueColor: statusColor),
                  _buildInfoRow('Course', courseTitle),
                  _buildInfoRow('Batch ID', batchId),
                  _buildInfoRow('Enrolled Since', enrollmentDate),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildFinancialSummary() {
    final totalFee = (_userData['totalFee'] as num?)?.toDouble() ?? 0.0;
    final feePaid = (_userData['feePaid'] as num?)?.toDouble() ?? 0.0;
    final balanceDue = (_userData['balanceDue'] as num?)?.toDouble() ?? totalFee;
    final isFullyPaid = balanceDue <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Financial Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText)),
        const Divider(color: Colors.white24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
          child: Column(
            children: [
              _buildInfoRow('Total Course Fee', _formatCurrency(totalFee)),
              _buildInfoRow('Fee Paid', _formatCurrency(feePaid), valueColor: successColor),
              _buildFeeRow('Balance Due', _formatCurrency(balanceDue), balanceDue > 0 ? errorColor : successColor, isTotal: true),
              const SizedBox(height: 15),
              if (!isFullyPaid)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.payment, size: 20),
                    label: Text('Pay Remaining ${_formatCurrency(balanceDue)}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: errorColor, foregroundColor: lightText,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null || _isLoading) {
      return Scaffold(
        backgroundColor: darkBg,
        body: Center(child: _isLoading ? const CircularProgressIndicator(color: primaryColor) : Text(_errorMessage ?? "Access Denied.", style: const TextStyle(color: lightText))),
      );
    }
    
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg, elevation: 0,
        title: const Text('My Profile', style: TextStyle(color: lightText, fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout, color: primaryColor, size: 20),
            label: const Text('Logout', style: TextStyle(color: primaryColor, fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IDENTITY CARD
            Container(
              width: double.infinity, padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 30),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
              child: Row(
                children: [
                  const CircleAvatar(radius: 35, backgroundColor: primaryColor, child: Icon(Icons.person, color: lightText, size: 35)),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(studentName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: lightText)),
                      Text("Student ID: $studentId", style: const TextStyle(fontSize: 14, color: mutedText)),
                    ],
                  ),
                ],
              ),
            ),
            
            // --- NEW FEATURE: PLACEMENT TRACKER ---
            _buildPlacementReadiness(),

            // ENROLLMENT DETAILS
            _buildCourseAndBatchDetails(),

            // FINANCIAL SUMMARY
            if (_userData.containsKey('courseId') && _userData['courseId'] != null)
              _buildFinancialSummary(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}