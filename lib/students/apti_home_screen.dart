// lib/pages/students/apti_home_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';
import 'apti_question_list_screen.dart';

class AptiHomeScreen extends StatelessWidget {
  const AptiHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              height: 200, width: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF5370F8).withOpacity(0.1),
              ),
            ),
          ),
          
          SafeArea(
            child: StreamBuilder<QuerySnapshot>(
              // Stream 1: Get all solved question records for this user
              stream: user != null 
                  ? FirebaseFirestore.instance.collection('users').doc(user.uid).collection('solved_apti').snapshots()
                  : const Stream.empty(),
              builder: (context, solvedSnapshot) {
                return StreamBuilder<QuerySnapshot>(
                  // Stream 2: Get all available questions to calculate totals
                  stream: FirebaseFirestore.instance.collection('aptitude_questions').snapshots(),
                  builder: (context, totalSnapshot) {
                    
                    // --- CALCULATION LOGIC ---
                    Map<String, int> stats = _calculateProgress(solvedSnapshot, totalSnapshot);

                    return Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Aptitude Preparation",
                              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text("Master your placement exams",
                              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14)),
                          const SizedBox(height: 35),

                          // Technical Card
                          _buildGlassCategoryCard(
                            context,
                            title: "Technical Aptitude",
                            subtitle: "${stats['techSolved']}/${stats['techTotal']} Solved",
                            icon: Icons.terminal_rounded,
                            color: const Color(0xFF5370F8),
                            categoryName: "Technical",
                            progress: stats['techTotal'] == 0 ? 0 : stats['techSolved']! / stats['techTotal']!,
                          ),

                          const SizedBox(height: 20),

                          // Numerical Card
                          _buildGlassCategoryCard(
                            context,
                            title: "Numerical Reasoning",
                            subtitle: "${stats['numSolved']}/${stats['numTotal']} Solved",
                            icon: Icons.analytics_rounded,
                            color: Colors.orangeAccent,
                            categoryName: "Numerical",
                            progress: stats['numTotal'] == 0 ? 0 : stats['numSolved']! / stats['numTotal']!,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper to calculate counts for categories ---
  Map<String, int> _calculateProgress(AsyncSnapshot<QuerySnapshot> solved, AsyncSnapshot<QuerySnapshot> total) {
    int techTotal = 0, numTotal = 0, techSolved = 0, numSolved = 0;

    if (total.hasData) {
      for (var doc in total.data!.docs) {
        String cat = doc['category'] ?? '';
        if (cat == 'Technical') techTotal++;
        if (cat == 'Numerical') numTotal++;
      }
    }

    if (solved.hasData && total.hasData) {
      // Create a map of Question ID -> Category for quick lookup
      Map<String, String> questionMap = {for (var d in total.data!.docs) d.id : d['category']};
      
      for (var doc in solved.data!.docs) {
        String? cat = questionMap[doc.id];
        if (cat == 'Technical') techSolved++;
        if (cat == 'Numerical') numSolved++;
      }
    }

    return {
      'techTotal': techTotal, 'techSolved': techSolved,
      'numTotal': numTotal, 'numSolved': numSolved
    };
  }

  Widget _buildGlassCategoryCard(BuildContext context, {
    required String title, required String subtitle, required IconData icon, 
    required Color color, required String categoryName, required double progress,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 20)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AptiQuestionListScreen(category: categoryName))),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                color: Colors.white.withOpacity(0.05),
                border: Border.all(width: 1.5, color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(15)),
                        child: Icon(icon, color: color, size: 28),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
                          ],
                        ),
                      ),
                      Text("${(progress * 100).toInt()}%", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // --- NEON PROGRESS BAR ---
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.05),
                      color: color,
                      minHeight: 6,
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
}