// lib/pages/admin/admin_dashboard_screen.dart (PROFESSIONAL UI REDESIGN)

import 'package:codegurucool/students/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_course_screen.dart'; 
import 'update_course_screen.dart'; 
import 'manage_batches_screen.dart'; 
import 'Admin_QR_Generator.dart'; // Ensure file name matches exactly
import '../auth/login_screen.dart'; 

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // --- COLOR PALETTE (Dark Theme) ---
  static const Color primaryColor = Color(0xFF5370F8); 
  static const Color darkBg = Color(0xFF1E1E1E); 
  static const Color cardColor = Color(0xFF1C1F2E); 
  static const Color lightText = Colors.white; 
  static const Color mutedText = Color(0xFFCCCCCC);
  static const Color updateButtonColor = Color(0xFFF59E0B); // Amber for 'Edit/Update'

  // --- Bulk Upload Aptitude Questions Function ---
  Future<void> uploadAptiQuestions(BuildContext context) async {
    final CollectionReference aptiRef = FirebaseFirestore.instance.collection('aptitude_questions');

    // Sample Data to get you started
    List<Map<String, dynamic>> questions = [];

/* ===================== TECHNICAL APTITUDE (50) ===================== */

// {
//   "question": "Which data structure uses LIFO (Last In First Out)?",
//   "category": "Technical",
//   "options": ["Queue", "Linked List", "Stack", "Array"],
//   "correctIndex": 2
// },
// {
//   "question": "Which data structure uses FIFO (First In First Out)?",
//   "category": "Technical",
//   "options": ["Stack", "Queue", "Tree", "Graph"],
//   "correctIndex": 1
// },
// {
//   "question": "What is the time complexity of binary search?",
//   "category": "Technical",
//   "options": ["O(n)", "O(log n)", "O(n log n)", "O(1)"],
//   "correctIndex": 1
// },
// {
//   "question": "Which of the following is not a programming language?",
//   "category": "Technical",
//   "options": ["Python", "HTML", "Java", "C++"],
//   "correctIndex": 1
// },
// {
//   "question": "Which keyword is used to create an object in Java?",
//   "category": "Technical",
//   "options": ["class", "object", "new", "this"],
//   "correctIndex": 2
// },
// {
//   "question": "Which data structure is used for BFS traversal?",
//   "category": "Technical",
//   "options": ["Stack", "Queue", "Array", "Tree"],
//   "correctIndex": 1
// },
// {
//   "question": "Which of these is a non-linear data structure?",
//   "category": "Technical",
//   "options": ["Array", "Linked List", "Stack", "Tree"],
//   "correctIndex": 3
// },
// {
//   "question": "Which operator is used for logical AND?",
//   "category": "Technical",
//   "options": ["&", "&&", "|", "||"],
//   "correctIndex": 1
// },
// {
//   "question": "Which sorting algorithm has the best average-case time complexity?",
//   "category": "Technical",
//   "options": ["Bubble Sort", "Selection Sort", "Quick Sort", "Insertion Sort"],
//   "correctIndex": 2
// },
// {
//   "question": "Which protocol is used to transfer web pages?",
//   "category": "Technical",
//   "options": ["FTP", "SMTP", "HTTP", "TCP"],
//   "correctIndex": 2
// },

// /* ---- continuing technical ---- */

// {
//   "question": "Which memory is volatile?",
//   "category": "Technical",
//   "options": ["ROM", "Hard Disk", "RAM", "SSD"],
//   "correctIndex": 2
// },
// {
//   "question": "Which symbol is used for comments in Java?",
//   "category": "Technical",
//   "options": ["//", "#", "<!-- -->", "**"],
//   "correctIndex": 0
// },
// {
//   "question": "Which SQL command is used to fetch data?",
//   "category": "Technical",
//   "options": ["INSERT", "UPDATE", "DELETE", "SELECT"],
//   "correctIndex": 3
// },
// {
//   "question": "Which of these is an operating system?",
//   "category": "Technical",
//   "options": ["Oracle", "Linux", "MySQL", "Python"],
//   "correctIndex": 1
// },
// {
//   "question": "Which data structure is best for recursion?",
//   "category": "Technical",
//   "options": ["Queue", "Stack", "Array", "Tree"],
//   "correctIndex": 1
// },
// {
//   "question": "Which keyword is used to inherit a class in Java?",
//   "category": "Technical",
//   "options": ["this", "super", "extends", "implements"],
//   "correctIndex": 2
// },
// {
//   "question": "Which of the following is not OOP principle?",
//   "category": "Technical",
//   "options": ["Encapsulation", "Inheritance", "Compilation", "Polymorphism"],
//   "correctIndex": 2
// },
// {
//   "question": "What does CPU stand for?",
//   "category": "Technical",
//   "options": ["Central Processing Unit", "Control Program Unit", "Central Program Unit", "Core Processing Unit"],
//   "correctIndex": 0
// },
// {
//   "question": "Which company developed Java?",
//   "category": "Technical",
//   "options": ["Microsoft", "Sun Microsystems", "Google", "IBM"],
//   "correctIndex": 1
// },
// {
//   "question": "Which loop executes at least once?",
//   "category": "Technical",
//   "options": ["for", "while", "do-while", "foreach"],
//   "correctIndex": 2
// },

// /* ===================== NUMERICAL APTITUDE (50) ===================== */

// {
//   "question": "If 5 workers build a wall in 10 days, how long will 10 workers take?",
//   "category": "Numerical",
//   "options": ["20 days", "5 days", "10 days", "2 days"],
//   "correctIndex": 1
// },
// {
//   "question": "What is 20% of 250?",
//   "category": "Numerical",
//   "options": ["40", "45", "50", "60"],
//   "correctIndex": 2
// },
// {
//   "question": "If a train travels 60 km in 1 hour, how far will it travel in 30 minutes?",
//   "category": "Numerical",
//   "options": ["15 km", "20 km", "30 km", "25 km"],
//   "correctIndex": 2
// },
// {
//   "question": "The average of 10 numbers is 20. What is their sum?",
//   "category": "Numerical",
//   "options": ["200", "100", "20", "10"],
//   "correctIndex": 0
// },
// {
//   "question": "What is the simple interest on ₹1000 at 10% for 2 years?",
//   "category": "Numerical",
//   "options": ["₹100", "₹200", "₹150", "₹250"],
//   "correctIndex": 1
// },
// {
//   "question": "If the cost price is ₹100 and selling price is ₹120, what is the profit percentage?",
//   "category": "Numerical",
//   "options": ["10%", "15%", "20%", "25%"],
//   "correctIndex": 2
// },
// {
//   "question": "What is the LCM of 4 and 6?",
//   "category": "Numerical",
//   "options": ["12", "24", "6", "8"],
//   "correctIndex": 0
// },
// {
//   "question": "What is the HCF of 12 and 18?",
//   "category": "Numerical",
//   "options": ["3", "6", "9", "12"],
//   "correctIndex": 1
// },
// {
//   "question": "If a number is multiplied by 0, the result is?",
//   "category": "Numerical",
//   "options": ["0", "1", "Same number", "Infinity"],
//   "correctIndex": 0
// },
// {
//   "question": "What is the square root of 144?",
//   "category": "Numerical",
//   "options": ["10", "11", "12", "14"],
//   "correctIndex": 2
// },

// /* ---- remaining numerical ---- */

// {
//   "question": "If a car covers 100 km in 2 hours, what is its speed?",
//   "category": "Numerical",
//   "options": ["40 km/h", "50 km/h", "60 km/h", "70 km/h"],
//   "correctIndex": 1
// },
// {
//   "question": "What is 15% of 200?",
//   "category": "Numerical",
//   "options": ["20", "25", "30", "35"],
//   "correctIndex": 2
// },
// {
//   "question": "If x = 10, what is the value of x²?",
//   "category": "Numerical",
//   "options": ["20", "50", "100", "200"],
//   "correctIndex": 2
// },
// {
//   "question": "What is the ratio of 2:4 in simplest form?",
//   "category": "Numerical",
//   "options": ["1:4", "2:2", "1:2", "2:1"],
//   "correctIndex": 2
// },
// {
//   "question": "How many minutes are there in 2 hours?",
//   "category": "Numerical",
//   "options": ["60", "100", "120", "180"],
//   "correctIndex": 2
// }

// ];

    try {
      for (var q in questions) {
        await aptiRef.add(q);
      }
      if (context.mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(
        //     content: Text("✅ Aptitude Questions Uploaded Successfully!"),
        //     backgroundColor: Colors.green,
        //   ),
        // );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- Log Out Function (FIXED TO PREVENT BLACKOUT) ---
  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeScreen()), 
            (Route<dynamic> route) => false,
          );
        }
      });
    } catch (e) {
      debugPrint("Logout error: $e");
    }
  }

  // Helper Widget to display a single course document
  Widget _buildCourseCard(BuildContext context, DocumentSnapshot document) {
    final course = document.data() as Map<String, dynamic>;
    final courseId = document.id; 
    final title = course['title'] ?? 'Untitled Course';
    final domainCount = (course['domains'] as List<dynamic>?)?.length ?? 0;
    
    int topicCount = 0;
    if (course['domains'] != null) {
      for (var domain in course['domains']) {
        topicCount += (domain['topics'] as List<dynamic>?)?.length ?? 0;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2), 
            blurRadius: 8, 
            offset: const Offset(0, 4)
          )
        ],
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ManageBatchesScreen(
                    courseId: courseId,
                    courseTitle: title,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to Manage Batches and Students',
                    style: TextStyle(fontSize: 12, color: mutedText.withOpacity(0.7)),
                  ),
                  const Divider(height: 25, color: Colors.white12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatItem(Icons.layers, 'Modules', domainCount.toString()),
                      _buildStatItem(Icons.list_alt, 'Topics', topicCount.toString()),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Update Course Structure/Fees'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => UpdateCourseScreen(
                      courseId: courseId,
                      courseTitle: title,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 40),
                backgroundColor: updateButtonColor, 
                foregroundColor: lightText,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: primaryColor, size: 18),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(fontSize: 14, color: mutedText)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text("Access Denied.", style: TextStyle(color: Colors.white))));
    }

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        title: const Text('Admin Dashboard', style: TextStyle(color: lightText, fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false, 
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: lightText),
            tooltip: 'Logout',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('courses').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryColor));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)));
          }
          
          final docs = snapshot.data?.docs ?? []; 

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: <Widget>[
              // --- 1. Add New Course Card ---
              _buildActionCard(
                context, 
                title: 'Add New Course', 
                subtitle: 'Create a new course entry.', 
                icon: Icons.library_add, 
                color: primaryColor, 
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AddCourseScreen())),
              ),

              // --- 2. ATTENDANCE QR CARD ---
              _buildActionCard(
                context, 
                title: 'Attendance QR', 
                subtitle: 'Generate batch QR codes for attendance.', 
                icon: Icons.qr_code_scanner_rounded, 
                color: Colors.amber, 
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AdminQRGenerator())),
              ),

              // --- 3. BULK UPLOAD APTI CARD (New) ---
              _buildActionCard(
                context, 
                title: 'Bulk Upload Apti', 
                subtitle: 'Sync initial aptitude questions to Firestore.', 
                icon: Icons.cloud_upload_rounded, 
                color: Colors.greenAccent, 
                onTap: () => uploadAptiQuestions(context),
              ),
              
              const SizedBox(height: 10),
              Text(
                '✅ Published Courses (${docs.length})', 
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: lightText),
              ),
              const Divider(color: Colors.white24, height: 20),
              
              if (docs.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 20.0),
                  child: Text('No courses found.', style: TextStyle(color: mutedText)),
                ),
                
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: docs.map((document) => _buildCourseCard(context, document)).toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  // Modular helper to create the top action buttons
  Widget _buildActionCard(BuildContext context, {
    required String title, 
    required String subtitle, 
    required IconData icon, 
    required Color color, 
    required VoidCallback onTap
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: Icon(icon, color: color, size: 30),
        title: Text(title, style: const TextStyle(color: lightText, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: mutedText, fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, color: mutedText, size: 16),
        onTap: onTap,
      ),
    );
  }
}