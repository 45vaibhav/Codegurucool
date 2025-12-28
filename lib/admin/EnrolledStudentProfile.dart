// lib/pages/admin/enrolled_student_profile.dart (CORRECTED with _buildFeeRow definition)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EnrolledStudentProfile extends StatelessWidget {
  final String studentId; // This is the user's UID

  const EnrolledStudentProfile({
    super.key,
    required this.studentId,
  });

  // --- COLOR PALETTE (Consistent Dark Theme) ---
  static const Color primaryColor = Color(0xFF5370F8);
  static const Color darkBg = Color(0xFF1E1E1E); 
  static const Color cardColor = Color(0xFF1C1F2E); 
  static const Color lightText = Colors.white; 
  static const Color mutedText = Color(0xFFCCCCCC);
  static const Color successColor = Color(0xFF10B981);
  static const Color incompleteColor = Color(0xFFF59E0B); // Amber
  // Note: We rename adminColor to errorColor for clarity in a financial context
  static const Color errorColor = Color(0xFFEF4444); 

  // Helper Widget for a single info row
  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: mutedText, fontSize: 14),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? lightText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
  
  // --- FIX: ADDING THE MISSING _buildFeeRow HELPER ---
  Widget _buildFeeRow(String title, String amount, Color color, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: isTotal ? 20 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: isTotal ? 20 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  // --- END OF FIX ---

  // Helper to format currency
  String _formatCurrency(num amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        title: const Text('Student Profile', style: TextStyle(color: lightText, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: lightText),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('users').doc(studentId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryColor));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading student data: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Student profile not found.', style: TextStyle(color: mutedText)));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          // --- Extract Data Safely ---
          final name = data['name'] as String? ?? 'N/A';
          final email = data['email'] as String? ?? 'N/A';
          final mobile = data['mobile'] as String? ?? 'N/A';
          final studentIdNum = data['studentId'] as String? ?? 'N/A';
          final courseId = data['courseId'] as String? ?? 'N/A';
          final batchId = data['batchId'] as String? ?? 'N/A';
          final status = data['enrollmentStatus'] as String? ?? 'Pending';
          
          final totalFee = (data['totalFee'] as num?)?.toDouble() ?? 0.0;
          final feePaid = (data['feePaid'] as num?)?.toDouble() ?? 0.0;
          final balanceDue = (data['balanceDue'] as num?)?.toDouble() ?? totalFee;

          final statusColor = status == 'enrolled' ? successColor : (status == 'partially_enrolled' ? incompleteColor : mutedText);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. HEADER CARD (Identity) ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: primaryColor,
                        child: Icon(Icons.person, color: lightText, size: 40),
                      ),
                      const SizedBox(height: 10),
                      Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: lightText)),
                      Text('UID: $studentId', style: const TextStyle(fontSize: 12, color: mutedText)),
                      const SizedBox(height: 10),
                      Divider(color: Colors.white12),
                      _buildInfoRow('Student ID', studentIdNum, valueColor: primaryColor),
                      _buildInfoRow('Email', email),
                      _buildInfoRow('Mobile', mobile),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
                const Text('Enrollment Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText)),
                const Divider(color: Colors.white24),

                // --- 2. ENROLLMENT CARD ---
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
                  child: Column(
                    children: [
                      _buildInfoRow('Status', status.toUpperCase(), valueColor: statusColor),
                      _buildInfoRow('Course ID', courseId),
                      _buildInfoRow('Batch ID', batchId),
                      _buildInfoRow('Enrollment Date', (data['enrollmentDate'] as Timestamp?)?.toDate().toString().split(' ')[0] ?? 'N/A'),
                    ],
                  ),
                ),
                
                const SizedBox(height: 10),
                const Text('Financial Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText)),
                const Divider(color: Colors.white24),

                // --- 3. FINANCIAL CARD ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
                  child: Column(
                    children: [
                      _buildInfoRow('Total Course Fee', _formatCurrency(totalFee)),
                      _buildInfoRow('Fee Paid', _formatCurrency(feePaid), valueColor: successColor),
                      
                      // CRITICAL FIX: Now calls the newly defined helper
                      _buildFeeRow('Balance Due', _formatCurrency(balanceDue), balanceDue > 0 ? errorColor : successColor, isTotal: true),
                      
                      const SizedBox(height: 15),
                      // Action Button (e.g., Log Payment)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // TODO: Implement logic to manually log a payment or send a receipt
                          },
                          icon: const Icon(Icons.receipt, size: 20),
                          label: const Text('Log New Payment', style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: lightText,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}