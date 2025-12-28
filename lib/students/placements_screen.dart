import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PlacedStudentsScreen extends StatelessWidget {
  const PlacedStudentsScreen({super.key});

  static const bgColor = Color(0xFF0F1117);
  static const cardGradientStart = Color(0xFF1A1F2E);
  static const cardGradientEnd = Color(0xFF111827);
  static const primary = Color(0xFF6366F1);
  static const secondary = Color(0xFF3B82F6);
  static const textMuted = Color(0xFF9CA3AF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          "Placed Students",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('placed', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No placements yet",
                style: TextStyle(color: textMuted),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          docs.sort((a, b) {
            final aTime = a['placementInfo']?['placedAt'];
            final bTime = b['placementInfo']?['placedAt'];
            if (aTime == null || bTime == null) return 0;
            return bTime.compareTo(aTime);
          });

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              return _PlacedCard(data: docs[index]);
            },
          );
        },
      ),
    );
  }
}

// ===================== PLACED CARD =====================

class _PlacedCard extends StatelessWidget {
  final QueryDocumentSnapshot data;
  const _PlacedCard({required this.data});

  static const cardGradientStart = Color(0xFF1A1F2E);
  static const cardGradientEnd = Color(0xFF111827);
  static const primary = Color(0xFF6366F1);
  static const secondary = Color(0xFF3B82F6);
  static const textMuted = Color(0xFF9CA3AF);

  @override
  Widget build(BuildContext context) {
    final placementInfo = data['placementInfo'] ?? {};
    final mobile = data['mobile'] ?? 'N/A';
    final experience = placementInfo['experience'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cardGradientStart, cardGradientEnd],
        ),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.55),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER =====
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: primary,
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['name'] ?? 'Student Name',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      placementInfo['role'] ?? 'Role not mentioned',
                      style: const TextStyle(
                        color: textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.verified,
                  color: Colors.greenAccent, size: 18),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: Colors.white10),

          // ===== DETAILS =====
          _infoRow(
            icon: Icons.business_center,
            label: "Company",
            value: placementInfo['company'] ?? 'N/A',
          ),
          _infoRow(
            icon: Icons.currency_rupee,
            label: "Package",
            value: placementInfo['ctc'] ?? 'N/A',
            valueColor: secondary,
            bold: true,
          ),
          _infoRow(
            icon: Icons.location_on,
            label: "Location",
            value: placementInfo['location'] ?? 'N/A',
          ),
          _infoRow(
            icon: Icons.phone,
            label: "Mobile",
            value: mobile,
          ),

          // ===== EXPERIENCE =====
          if (experience.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              "Experience about class",
              style: TextStyle(
                color: textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              experience,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],

          const SizedBox(height: 14),

          // ===== STATUS =====
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: primary.withOpacity(0.5)),
              ),
              child: const Text(
                "PLACED",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== INFO ROW =====
  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = Colors.white,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: textMuted, size: 18),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: textMuted,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: valueColor,
                fontSize: 14,
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
