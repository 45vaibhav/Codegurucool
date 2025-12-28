// lib/pages/student/topic_reader_screen.dart (Final Optimized & Corrected Version)

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'dart:ui';

class TopicReaderScreen extends StatelessWidget {
  final String topicTitle;
  final String courseId;
  final Map<String, dynamic> topicData;

  const TopicReaderScreen({
    super.key,
    required this.topicTitle,
    required this.topicData,
    required this.courseId,
  });

  // --- BRAND COLORS ---
  static const Color primaryColor = Color(0xFF5370F8);
  static const Color accentColor = Color(0xFF8B5CF6);
  static const Color darkBg = Color(0xFF0B0F19);
  static const Color glassCard = Color(0xFF1C1F2E);
  static const Color codeGreen = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    // Fetching dynamic data from Firestore map
    final String topicId = topicData['topicId'] ?? 'no_id';
    final String content = topicData['content'] ?? 'No content available.';
    final String time = topicData['readingTime'] ?? '5 min';

    return Scaffold(
      backgroundColor: darkBg,
      body: Stack(
        children: [
          // 1. Background Glows for Depth
          Positioned(top: -50, right: -50, child: _buildGlow(accentColor)),
          Positioned(bottom: 100, left: -50, child: _buildGlow(primaryColor)),

          Column(
            children: [
              // 2. PINNED GLASS HEADER
              _buildGlassHeader(context, time),

              // 3. MARKDOWN CONTENT AREA
              Expanded(
                child: Markdown(
                  data: content,
                  selectable: true,
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                  styleSheet: _buildMarkdownTheme(context),
                ),
              ),
            ],
          ),

          // 4. FLOATING ACTION BUTTON
          _buildBottomAction(context, topicId),
        ],
      ),
    );
  }

  // --- UI COMPONENT: BACKGROUND GLOW ---
  Widget _buildGlow(Color color) {
    return Container(
      width: 250, height: 250,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.08)),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: Container()),
    );
  }

  // --- UI COMPONENT: GLASS APP BAR ---
  Widget _buildGlassHeader(BuildContext context, String time) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 50, 20, 15),
          decoration: BoxDecoration(
            color: darkBg.withOpacity(0.7),
            border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(topicTitle.toUpperCase(), 
                      style: const TextStyle(color: primaryColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    Text(time, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.bookmark_border_rounded, color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI COMPONENT: BOTTOM BUTTON ---
  Widget _buildBottomAction(BuildContext context, String id) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [darkBg.withOpacity(0), darkBg],
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [primaryColor, accentColor]),
              boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, id),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text(
                "COMPLETE & CONTINUE",
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.2),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- MARKDOWN THEME CONFIGURATION ---
  MarkdownStyleSheet _buildMarkdownTheme(BuildContext context) {
    return MarkdownStyleSheet(
      // Headings
      h1: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1),
      h2: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      h3: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      
      // Paragraph & Text
      p: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16, height: 1.7),
      strong: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      
      // Blockquotes (The Theory Boxes)
      // CORRECTED: TextStyle here, BoxDecoration in blockquoteDecoration
      blockquote: TextStyle(
        color: Colors.white.withOpacity(0.9),
        fontSize: 15,
        fontStyle: FontStyle.italic,
      ),
      blockquoteDecoration: BoxDecoration(
        color: primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: const Border(left: BorderSide(color: primaryColor, width: 4)),
      ),
      blockquotePadding: const EdgeInsets.all(16),
      
      // Code Styles
      code: const TextStyle(
        color: codeGreen,
        backgroundColor: Colors.transparent,
        fontFamily: 'monospace',
        fontSize: 14,
      ),
      codeblockDecoration: BoxDecoration(
        color: glassCard,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      codeblockPadding: const EdgeInsets.all(20),
      
      // Lists & Spacing
      listBullet: const TextStyle(color: primaryColor, fontSize: 18),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1)),
      ),
      blockSpacing: 20,
    );
  }
}