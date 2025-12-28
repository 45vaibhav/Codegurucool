// lib/pages/student/course_content_screen.dart (Fixed Keys & Enhanced UI)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';
import '../auth/login_screen.dart'; 
import 'topic_reader_screen.dart'; 

class CourseContentScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;

  const CourseContentScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<CourseContentScreen> createState() => _CourseContentScreenState();
}

class _CourseContentScreenState extends State<CourseContentScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<String> _completedTopicIds = []; 

  // --- BRAND COLORS ---
  static const Color primaryColor = Color(0xFF5370F8);
  static const Color accentColor = Color(0xFF8B5CF6);
  static const Color darkBg = Color(0xFF0B0F19);
  static const Color glassCard = Color(0xFF1C1F2E);
  static const Color successColor = Color(0xFF10B981);

  // --- LOGIC: TOPIC READER NAVIGATION ---
  void _openTopicReader(BuildContext context, Map<String, dynamic> topicData, int topicIndex) async {
    final title = topicData['title'] as String? ?? 'Untitled Lesson';
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;
    
    // Safety check: allow first 3 topics as free previews
    final isFreeTopic = topicIndex < 3; 
    final isLockedForUser = !isFreeTopic && !isLoggedIn; 

    if (isLockedForUser) {
      _showLockedDialog();
      return;
    }
    
    final completedTopicId = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TopicReaderScreen(
          topicTitle: title,
          topicData: topicData,
          courseId: widget.courseId,
        ),
      ),
    );

    if (completedTopicId != null && mounted) {
      setState(() {
        if (!_completedTopicIds.contains(completedTopicId)) {
          _completedTopicIds.add(completedTopicId);
        }
      });
    }
  }

  void _showLockedDialog() {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: glassCard,
shape: RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(24), 
  side: const BorderSide(color: Colors.white10), // Corrected property
),
          title: const Row(
            children: [
              Icon(Icons.lock_person_rounded, color: primaryColor),
              SizedBox(width: 10),
              Text("Premium Content", style: TextStyle(color: Colors.white)),
            ],
          ),
          content: const Text("Unlock full access to all coding lessons and certificates by logging in.", style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Maybe Later", style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const LoginScreen())),
              child: const Text("Log In Now"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: Stack(
        children: [
          // Background Glow Decoration
          Positioned(top: -50, right: -50, child: _buildGlow(accentColor)),
          Positioned(bottom: 100, left: -50, child: _buildGlow(primaryColor)),

          StreamBuilder<DocumentSnapshot>(
            stream: _db.collection('courses').doc(widget.courseId).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: primaryColor));

              final data = snapshot.data!.data() as Map<String, dynamic>;
              final List domainsRaw = data['domains'] ?? [];
              
              List<Map<String, dynamic>> allTopicsFlat = [];
              for (var domain in domainsRaw) {
                final List topics = domain['topics'] ?? [];
                for (var t in topics) {
                  allTopicsFlat.add(Map<String, dynamic>.from(t));
                }
              }

              final progress = allTopicsFlat.isEmpty ? 0.0 : _completedTopicIds.length / allTopicsFlat.length;

              return CustomScrollView(
                slivers: [
                  // --- 1. SLIVER APP BAR ---
                  SliverAppBar(
                    expandedHeight: 120,
                    floating: true,
                    pinned: true,
                    backgroundColor: darkBg.withOpacity(0.8),
                    elevation: 0,
                    flexibleSpace: FlexibleSpaceBar(
                      centerTitle: true,
                      title: Text(widget.courseTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

                  // --- 2. PROGRESS CARD ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildProgressCard(progress, _completedTopicIds.length, allTopicsFlat.length),
                    ),
                  ),

                  // --- 3. DOMAINS & TOPICS LIST ---
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildDomainSection(domainsRaw[index], index),
                        childCount: domainsRaw.length,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGlow(Color color) {
    return Container(
      width: 250, height: 250,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.08)),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: Container()),
    );
  }

  Widget _buildProgressCard(double progress, int completed, int total) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: glassCard.withOpacity(0.7),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Course Progress", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 14)),
                  Text("${(progress * 100).toInt()}%", style: const TextStyle(color: primaryColor, fontWeight: FontWeight.w900, fontSize: 18)),
                ],
              ),
              const SizedBox(height: 15),
              Stack(
                children: [
                  Container(height: 8, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10))),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    height: 8,
                    width: (MediaQuery.of(context).size.width - 88) * progress,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [primaryColor, accentColor]),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 10)],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text("$completed of $total lessons mastered", style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDomainSection(Map domain, int dIndex) {
    final List topics = domain['topics'] ?? [];
    // FIX APPLIED: Using 'domainTitle' key as per your Firestore structure
    final String domainTitle = domain['domainTitle'] ?? "Untitled Chapter";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 16, top: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(6)),
                child: Text("${dIndex + 1}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  domainTitle.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        ...topics.asMap().entries.map((topicEntry) {
          return _buildTopicBentoTile(topicEntry.value, topicEntry.key);
        }).toList(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildTopicBentoTile(Map topic, int index) {
    final bool isCompleted = _completedTopicIds.contains(topic['topicId']);
    final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;
    final bool isLocked = index >= 3 && !isLoggedIn;

    return GestureDetector(
      onTap: () => _openTopicReader(context, Map<String, dynamic>.from(topic), index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isCompleted ? successColor.withOpacity(0.05) : glassCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: isCompleted ? successColor.withOpacity(0.3) : Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            // Number or Icon Indicator
            Container(
              height: 40, width: 40,
              decoration: BoxDecoration(
                color: isLocked ? Colors.white.withOpacity(0.05) : (isCompleted ? successColor.withOpacity(0.2) : primaryColor.withOpacity(0.1)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isLocked ? Icons.lock_rounded : (isCompleted ? Icons.check_circle_rounded : Icons.play_arrow_rounded),
                color: isLocked ? Colors.white24 : (isCompleted ? successColor : primaryColor),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic['title'] ?? "Untitled Topic",
                    style: TextStyle(color: isLocked ? Colors.white30 : Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 12, color: Colors.white38),
                      const SizedBox(width: 4),
                      Text(topic['readingTime'] ?? "10 min", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            if (!isLocked) const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white12, size: 14),
          ],
        ),
      ),
    );
  }
}