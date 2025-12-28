// lib/pages/students/course_detail_screen_v2.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'course_content_screen.dart';
import 'dart:ui'; // Required for the Blur effect

class CourseDetailScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;

  const CourseDetailScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _isDescriptionExpanded = false;

  static const Color primaryColor = Color(0xFF5370F8);
  static const Color darkBg = Color(0xFF0B0F19);
  static const Color glassCard = Color(0xFF1C1F2E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: CircleAvatar(
            backgroundColor: glassCard,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _db.collection('courses').doc(widget.courseId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final topics = (data['domains'] as List? ?? []).expand((d) => d['topics'] as List? ?? []).toList();

          return Stack(
            children: [
              // --- Background Decorative Gradients ---
              Positioned(
                top: -100,
                right: -50,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primaryColor.withOpacity(0.15),
                  ),
                  child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100), child: Container()),
                ),
              ),

              ListView(
                padding: const EdgeInsets.fromLTRB(20, 120, 20, 120),
                children: [
                  // 1. HERO TITLE
                  Text(
                    data['title'] ?? widget.courseTitle,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1),
                  ),
                  const SizedBox(height: 10),
                  const Text("CodeGurucool Academy Certified", style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600)),
                  
                  const SizedBox(height: 30),

                  // 2. BENTO STATS ROW
                  Row(
                    children: [
                      _buildBentoStat(Icons.bar_chart_rounded,  "8 Months", "Duration"),
                      const SizedBox(width: 15),
                      _buildBentoStat(Icons.bar_chart_rounded, "18,000", "Course Fee"),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // 3. DESCRIPTION GLASS CARD
                  _buildGlassContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Overview", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 10),
                        Text(
                          data['description'] ?? "",
                          maxLines: _isDescriptionExpanded ? null : 3,
                          style: TextStyle(color: Colors.white.withOpacity(0.6), height: 1.5),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _isDescriptionExpanded = !_isDescriptionExpanded),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(_isDescriptionExpanded ? "Show Less" : "Read Full Description", style: const TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 4. TOPICS / CURRICULUM BENTO
                  const Text("Curriculum Highlights", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  ...topics.take(5).map((t) => _buildTopicTile(t['title'] ?? "")).toList(),
                ],
              ),

              // 5. FLOATING BOTTOM BAR
              _buildFloatingAction(data['title'] ?? widget.courseTitle),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBentoStat(IconData icon, String val, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: glassCard,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: primaryColor, size: 28),
            const SizedBox(height: 15),
            Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicTile(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.play_circle_fill_rounded, color: primaryColor, size: 20),
          const SizedBox(width: 15),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: glassCard,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: child,
    );
  }

  Widget _buildFloatingAction(String title) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 55,
        width: 300,
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF5370F8),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CourseContentScreen(courseId: widget.courseId, courseTitle: title))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text("BEGIN LEARNING", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2)),
              SizedBox(width: 10),
              Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}