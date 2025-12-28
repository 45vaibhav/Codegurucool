import 'package:flutter/material.dart';
// import 'CourseContentPage.dart'; // <--- IMPORTANT: Import the new file

class CourseDetailsPage extends StatelessWidget {
  final Map<String, dynamic> course;

  const CourseDetailsPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final String title = course['title'] ?? "Course Details";
    final String description = course['description'] ?? "No description.";
    final List<dynamic> topics = course['topics'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 30),
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF5370F8), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "with CodeGurucool Instructor",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildSectionCard(
                    title: "About this course",
                    content: Text(
                      description,
                      style: TextStyle(color: Colors.grey[400], height: 1.5, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSectionCard(
                    title: "What you will learn",
                    content: Column(
                      children: const [
                        _LearnPoint(text: "Fundamentals of programming."),
                        _LearnPoint(text: "Real-world project implementation."),
                        _LearnPoint(text: "Industry standard best practices."),
                        _LearnPoint(text: "Deployment and maintenance."),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- START LEARNING BUTTON ---
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF5370F8), Color(0xFF8B5CF6)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF5370F8).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        // 🚀 NAVIGATION LOGIC HERE
                        onPressed: () {
                          
                          
                            // MaterialPageRoute(
                            //   // Pass the course data to the content page
                            //   // builder: (context) => CourseContentPage(course: course),
                            // ),
                          
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text("Start Learning", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Course Content List
                  // const Align(
                  //   alignment: Alignment.centerLeft,
                  //   child: Text(
                  //     "Course Content",
                  //     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  //   ),
                  // ),
                  // const SizedBox(height: 20),
                  
                  // if (topics.isNotEmpty)
                  //   ...List.generate(topics.length, (index) {
                  //     final topic = topics[index];
                  //     return _TopicTile(
                  //       index: index + 1,
                  //       title: topic['title'],
                  //       duration: topic['readingTime'],
                  //       isLocked: !topic['isFree'],
                  //     );
                  //   })
                  // else
                  //   const Text("No topics available yet.", style: TextStyle(color: Colors.grey)),
                  // const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1F2E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }
}

class _LearnPoint extends StatelessWidget {
  final String text;
  const _LearnPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.2),
                shape: BoxShape.circle),
            child: const Icon(Icons.check, size: 10, color: Color(0xFF10B981)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: Colors.grey[400], height: 1.2)),
          ),
        ],
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  final int index;
  final String title;
  final String duration;
  final bool isLocked;

  const _TopicTile({
    required this.index,
    required this.title,
    required this.duration,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1F2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: Text(
              index.toString().padLeft(2, '0'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  duration,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(
            isLocked ? Icons.lock : Icons.play_circle_fill,
            color: isLocked ? Colors.grey[600] : const Color(0xFF5370F8),
            size: 28,
          ),
        ],
      ),
    );
  }
}