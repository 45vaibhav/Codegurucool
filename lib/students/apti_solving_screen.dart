import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AptiSolvingScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;
  const AptiSolvingScreen({super.key, required this.docId, required this.data});

  @override
  State<AptiSolvingScreen> createState() => _AptiSolvingScreenState();
}

class _AptiSolvingScreenState extends State<AptiSolvingScreen> {
  int? selectedIdx;
  bool isCorrect = false;
  bool isSaving = false; 

  // --- OPTION SELECTION LOGIC ---
  void _onOptionTap(int index) {
    if (isSaving) return; // Prevent changing answer while saving
    setState(() {
      selectedIdx = index;
      isCorrect = index == widget.data['correctIndex'];
    });
  }

  // --- SAVE PROGRESS & EXIT ---
  Future<void> _saveAndProceed() async {
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to save progress")),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      // Save to the user's specific solved_apti collection
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('solved_apti')
          .doc(widget.docId)
          .set({
        'solvedAt': FieldValue.serverTimestamp(),
        'category': widget.data['category'] ?? 'General',
      });

      if (mounted) {
        Navigator.pop(context); // Return to list screen
      }
    } catch (e) {
      if (mounted) {
        setState(() => isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List options = widget.data['options'] ?? [];
    int correctIdx = widget.data['correctIndex'] ?? -1;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Solve Question", style: TextStyle(fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              "QUESTION",
              style: TextStyle(
                  color: Color(0xFF5370F8),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  fontSize: 12),
            ),
            const SizedBox(height: 12),
            Text(
              widget.data['question'] ?? 'No Question',
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.4),
            ),
            const SizedBox(height: 40),
            
            // --- OPTIONS GENERATION ---
            Column(
              children: List.generate(options.length, (i) {
                bool isThisSelected = selectedIdx == i;

                Color borderColor = Colors.white.withOpacity(0.05);
                Color bgColor = const Color(0xFF1C1F2E);
                Color textColor = Colors.white70;

                if (isThisSelected) {
                  if (isCorrect) {
                    borderColor = Colors.greenAccent;
                    bgColor = Colors.greenAccent.withOpacity(0.1);
                    textColor = Colors.greenAccent;
                  } else {
                    borderColor = Colors.redAccent;
                    bgColor = Colors.redAccent.withOpacity(0.1);
                    textColor = Colors.redAccent;
                  }
                }

                return GestureDetector(
                  onTap: () => _onOptionTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor, width: 2),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 30, width: 30,
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8)),
                          child: Center(
                              child: Text(String.fromCharCode(65 + i),
                                  style: const TextStyle(
                                      color: Colors.white54,
                                      fontWeight: FontWeight.bold))),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(options[i],
                              style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500)),
                        ),
                        if (isThisSelected && isCorrect)
                          const Icon(Icons.check_circle, color: Colors.greenAccent),
                        if (isThisSelected && !isCorrect)
                          const Icon(Icons.refresh_rounded, color: Colors.redAccent, size: 20),
                      ],
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 30),

            // --- FEEDBACK & ACTION BUTTON ---
            if (selectedIdx != null)
              Center(
                child: Column(
                  children: [
                    if (!isCorrect)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Text(
                          "❌ Wrong Answer! Try another option.",
                          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                        ),
                      ),
                    
                    if (isCorrect) ...[
                      const Text(
                        "🎉 Correct! Tap below to save progress.",
                        style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: isSaving ? null : _saveAndProceed,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF5370F8), Color(0xFF8B5CF6)]),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF5370F8).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              )
                            ],
                          ),
                          child: Center(
                            child: isSaving 
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text("Save & Proceed", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}