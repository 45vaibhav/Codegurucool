import 'package:codegurucool/students/apti_solving_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';

class AptiQuestionListScreen extends StatelessWidget {
  final String category;
  const AptiQuestionListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        title: Text("$category Aptitude", style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // 1. Fetch only questions belonging to the selected category (Technical or Numerical)
        stream: FirebaseFirestore.instance
            .collection('aptitude_questions')
            .where('category', isEqualTo: category)
            .snapshots(),
        builder: (context, qSnapshot) {
          if (!qSnapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF5370F8)));

          if (qSnapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No questions yet! Stay tuned.", style: TextStyle(color: Colors.white54)));
          }

          // Total questions available in THIS specific category
          final totalInThisCategory = qSnapshot.data!.docs.length;
          final List<String> questionIdsInThisCategory = qSnapshot.data!.docs.map((doc) => doc.id).toList();

          return StreamBuilder<QuerySnapshot>(
            // 2. Fetch the user's solved questions progress
            stream: user != null 
                ? FirebaseFirestore.instance.collection('users').doc(user.uid).collection('solved_apti').snapshots()
                : const Stream.empty(),
            builder: (context, progressSnapshot) {
              
              // We only count solved IDs that actually belong to the current category
              int solvedInThisCategory = 0;
              Set<String> solvedIdsSet = {};

              if (progressSnapshot.hasData) {
                final solvedDocs = progressSnapshot.data!.docs.map((d) => d.id).toSet();
                
                for (var id in questionIdsInThisCategory) {
                  if (solvedDocs.contains(id)) {
                    solvedInThisCategory++;
                    solvedIdsSet.add(id);
                  }
                }
              }

              final double progressPercent = totalInThisCategory > 0 
                  ? (solvedInThisCategory / totalInThisCategory) 
                  : 0;

              return Column(
                children: [
                  // --- GLASS PROGRESS HEADER (Shows category-specific progress) ---
                  _buildProgressHeader(progressPercent, solvedInThisCategory, totalInThisCategory),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: totalInThisCategory,
                      itemBuilder: (context, index) {
                        var qDoc = qSnapshot.data!.docs[index];
                        bool isSolved = solvedIdsSet.contains(qDoc.id);

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            color: isSolved ? const Color(0xFF141A2E) : const Color(0xFF1C1F2E),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSolved ? Colors.greenAccent.withOpacity(0.5) : Colors.white.withOpacity(0.05),
                              width: 1.5
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            leading: Container(
                              height: 40, width: 40,
                              decoration: BoxDecoration(
                                color: isSolved ? Colors.greenAccent.withOpacity(0.1) : Colors.white.withOpacity(0.05),
                                shape: BoxShape.circle
                              ),
                              child: Center(
                                child: Text("${index + 1}", 
                                  style: TextStyle(color: isSolved ? Colors.greenAccent : Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            title: Text(qDoc['question'] ?? 'Question',
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                            subtitle: Text(isSolved ? "Completed" : "Tap to Solve", 
                              style: TextStyle(color: isSolved ? Colors.greenAccent : Colors.white38, fontSize: 12)),
                            trailing: Icon(
                              isSolved ? Icons.check_circle_rounded : Icons.play_arrow_rounded, 
                              color: isSolved ? Colors.greenAccent : Colors.white24),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (c) => AptiSolvingScreen(
                                    docId: qDoc.id,
                                    data: qDoc.data() as Map<String, dynamic>,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProgressHeader(double percent, int solved, int total) {
    return Container(
      margin: const EdgeInsets.all(20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 60,
                      width: 60,
                      child: CircularProgressIndicator(
                        value: percent,
                        backgroundColor: Colors.white10,
                        color: const Color(0xFF5370F8),
                        strokeWidth: 6,
                      ),
                    ),
                    Text(
                      "${(percent * 100).toInt()}%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$category Progress",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Solved $solved / $total items",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}