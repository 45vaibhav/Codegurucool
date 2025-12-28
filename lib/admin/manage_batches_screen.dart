// lib/pages/admin/manage_batches_screen.dart (PROFESSIONAL UI REDESIGN)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'create_batch_screen.dart'; 
import 'view_enrolled_students_screen.dart'; 

class ManageBatchesScreen extends StatelessWidget {
  final String courseId;
  final String courseTitle;

  const ManageBatchesScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  // --- COLOR PALETTE (Consistent Dark Theme) ---
  static const Color primaryColor = Color(0xFF5370F8); 
  static const Color darkBg = Color(0xFF1E1E1E); 
  static const Color cardColor = Color(0xFF1C1F2E); 
  static const Color lightText = Colors.white; 
  static const Color mutedText = Color(0xFFCCCCCC);
  static const Color activeColor = Color(0xFF10B981); // Green for Active
  static const Color inactiveColor = Color(0xFFEF4444); // Red for Inactive

  // Helper function to navigate to the batch creation screen
  void _navigateToAddBatch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateBatchScreen(
          courseId: courseId,
          courseTitle: courseTitle,
        ),
      ),
    );
  }

  // Helper Widget for a single professional Batch Card
  Widget _buildBatchCard(BuildContext context, DocumentSnapshot batchDocument) {
    final batchData = batchDocument.data() as Map<String, dynamic>;
    final batchId = batchDocument.id;
    final batchName = batchData['batchName'] ?? 'Batch N/A';
    final isActive = batchData['isActive'] ?? false;
    final capacity = batchData['capacity'] ?? 0;
    final enrolled = batchData['studentsEnrolled'] ?? 0;
    final startTime = batchData['startTime'] ?? 'TBD';

    final statusColor = isActive ? activeColor : inactiveColor;
    final statusText = isActive ? 'Active' : 'Inactive';
    final progress = capacity > 0 ? enrolled / capacity : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2), 
            blurRadius: 5, 
            offset: const Offset(0, 2)
          )
        ],
      ),
      child: InkWell(
        onTap: () {
          // Navigate to Student List
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ViewEnrolledStudentsScreen(
                courseId: courseId,
                batchId: batchId, // Passing batchId is CRITICAL for the next screen's filtering
                courseTitle: '$courseTitle: $batchName', 
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      batchName,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20, color: Colors.white12),

              // Batch Details
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailItem(Icons.schedule, 'Start Time', startTime),
                  _buildDetailItem(Icons.group, 'Enrolled', enrolled.toString()),
                  _buildDetailItem(Icons.bar_chart, 'Capacity', capacity.toString()),
                ],
              ),
              const SizedBox(height: 15),

              // Enrollment Progress Bar
              Text(
                'Enrollment Progress: ${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 12, color: mutedText),
              ),
              const SizedBox(height: 5),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation<Color>(progress > 0.9 ? inactiveColor : primaryColor),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper for detail items within the batch card
  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: primaryColor, size: 16),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(fontSize: 12, color: mutedText)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: lightText)),
      ],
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
          'Batches: $courseTitle',
          style: const TextStyle(color: lightText, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: lightText),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Query Firestore to get only batches linked to this specific courseId
        stream: FirebaseFirestore.instance
            .collection('batches')
            .where('courseId', isEqualTo: courseId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryColor));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading batches: ${snapshot.error}', style: const TextStyle(color: inactiveColor)));
          }
          
          final batches = snapshot.data?.docs ?? [];
          
          if (batches.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.group_add, size: 60, color: mutedText),
                    const SizedBox(height: 10),
                    const Text(
                      'No active batches found for this course.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: mutedText),
                    ),
                    const SizedBox(height: 20),
                    // Show the Add Batch button here if the list is empty
                    ElevatedButton.icon(
                      onPressed: () => _navigateToAddBatch(context),
                      icon: const Icon(Icons.add_circle, color: lightText),
                      label: const Text('CREATE FIRST BATCH', style: TextStyle(color: lightText)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else {
            // List of existing batches
            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: batches.length,
              itemBuilder: (context, index) {
                return _buildBatchCard(context, batches[index]);
              },
            );
          }
        },
      ),
      // Floating Action Button to add a new batch (standard placement)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddBatch(context),
        icon: const Icon(Icons.add, color: lightText),
        label: const Text('Add New Batch', style: TextStyle(color: lightText)),
        backgroundColor: primaryColor,
      ),
    );
  }
}