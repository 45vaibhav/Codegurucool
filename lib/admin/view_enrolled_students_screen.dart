// lib/pages/admin/view_enrolled_students_screen.dart (Student List for a Batch)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'EnrolledStudentProfile.dart';// Import the next screen

class ViewEnrolledStudentsScreen extends StatelessWidget {
  final String courseId;
  final String batchId;
  final String courseTitle; // Title includes Course and Batch name

  const ViewEnrolledStudentsScreen({
    super.key,
    required this.courseId,
    required this.batchId,
    required this.courseTitle,
  });

  // --- COLOR PALETTE (Consistent Dark Theme) ---
  static const Color primaryColor = Color(0xFF5370F8); 
  static const Color darkBg = Color(0xFF1E1E1E); 
  static const Color cardColor = Color(0xFF1C1F2E); 
  static const Color lightText = Colors.white; 
  static const Color mutedText = Color(0xFFCCCCCC);
  static const Color activeColor = Color(0xFF10B981); 
  static const Color adminColor = Color(0xFFEF4444);

  // Function to fetch details for a single student UID
  Future<Map<String, dynamic>?> _fetchStudentDetails(String userId) async {
    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      return userDoc.data();
    } catch (e) {
      debugPrint('Error fetching student details for $userId: $e');
      return null;
    }
  }

  // FutureBuilder fetches the BATCH document (which contains the enrolled UIDs)
  Widget _buildStudentList(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('batches').doc(batchId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: primaryColor));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error loading batch data: ${snapshot.error}', style: const TextStyle(color: adminColor)));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('Batch not found.', style: TextStyle(color: mutedText)));
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        // Use the confirmed field name: 'enrolledStudentsList'
        final enrolledUids = data['enrolledStudentsList'] as List<dynamic>? ?? []; 

        if (enrolledUids.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                'This batch has no enrolled students yet.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: mutedText),
              ),
            ),
          );
        }

        // --- Fetch Student Details (Parallel Futures) ---
        // This maps the list of UIDs to a list of Future<Map> operations
        final futures = enrolledUids.map((uid) => _fetchStudentDetails(uid as String)).toList();

        return FutureBuilder<List<Map<String, dynamic>?>>(
          future: Future.wait(futures),
          builder: (context, studentSnapshot) {
            if (studentSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: primaryColor));
            }
            if (studentSnapshot.hasError) {
              return Center(child: Text('Error fetching student details: ${studentSnapshot.error}', style: const TextStyle(color: adminColor)));
            }

            // Filter out null results and cast to the correct type
            final students = studentSnapshot.data!
                .where((s) => s != null)
                .map((s) => s!) // Remove nullability after filtering
                .toList();

            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];
                final name = student['name'] ?? 'Name Missing';
                final email = student['email'] ?? 'Email Missing';
                final studentId = student['studentId'] ?? 'ID N/A';
                final uid = enrolledUids[index] as String; // Get the user ID for navigation

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    leading: const CircleAvatar(
                      backgroundColor: primaryColor,
                      child: Icon(Icons.person, color: lightText, size: 20),
                    ),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: lightText, fontSize: 16)),
                    subtitle: Text(email, style: const TextStyle(color: mutedText)),
                    trailing: const Icon(Icons.arrow_forward_ios, color: mutedText, size: 16),
                    onTap: () {
                      // Navigate to the detailed student profile
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => EnrolledStudentProfile(
                            studentId: uid, // Pass the Firestore document ID (UID)
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        title: Text(
          'Students in: $courseTitle', 
          style: const TextStyle(color: lightText, fontWeight: FontWeight.bold, fontSize: 18)
        ),
        iconTheme: const IconThemeData(color: lightText),
      ),
      body: _buildStudentList(context),
    );
  }
}