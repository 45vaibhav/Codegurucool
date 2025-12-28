// lib/students/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsScreen extends StatelessWidget {
  final bool isDarkMode; // Still passed to keep colors consistent

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
  });

  // --- BRAND COLORS ---
  static const Color primaryColor = Color(0xFF5370F8);

  @override
  Widget build(BuildContext context) {
    // Dynamic colors based on parent theme
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final cardColor = isDarkMode ? const Color(0xFF1C1F2E) : Colors.white;
    final subTitleColor = isDarkMode ? Colors.white54 : Colors.black54;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      children: [
        // --- SECTION: PROFILE SUMMARY ---
        _buildSectionHeader("Account Information", textColor),
        _buildSettingsCard(
          cardColor: cardColor,
          isDarkMode: isDarkMode,
          child: Column(
            children: [
              _buildActionTile(
                icon: Icons.person_outline_rounded,
                title: "Edit Profile",
                textColor: textColor,
                onTap: () {
                  // Navigate to profile edit
                },
              ),
              _buildDivider(isDarkMode),
              _buildActionTile(
                icon: Icons.lock_outline_rounded,
                title: "Security & Password",
                textColor: textColor,
                onTap: () {
                  // Navigate to security
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        // --- SECTION: PREFERENCES ---
        _buildSectionHeader("Preferences", textColor),
        _buildSettingsCard(
          cardColor: cardColor,
          isDarkMode: isDarkMode,
          child: Column(
            children: [
              _buildActionTile(
                icon: Icons.notifications_none_rounded,
                title: "Notification Settings",
                textColor: textColor,
                onTap: () {},
              ),
              _buildDivider(isDarkMode),
              _buildActionTile(
                icon: Icons.language_rounded,
                title: "App Language",
                textColor: textColor,
                onTap: () {},
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        // --- SECTION: EXIT ---
        _buildSettingsCard(
          cardColor: cardColor,
          isDarkMode: isDarkMode,
          child: _buildActionTile(
            icon: Icons.logout_rounded,
            title: "Log Out",
            textColor: Colors.redAccent,
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              // Returns to welcome/login screen
              Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (route) => false);
            },
          ),
        ),

        const SizedBox(height: 40),
        Center(
          child: Text(
            "CodeGurucool v1.0.4",
            style: TextStyle(color: subTitleColor, fontSize: 12, letterSpacing: 1),
          ),
        ),
      ],
    );
  }

  // --- UI HELPERS ---

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: color.withOpacity(0.5),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required Widget child, required Color cardColor, required bool isDarkMode}) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
        ),
        boxShadow: isDarkMode 
            ? [] 
            : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: child,
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required Color textColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: textColor == Colors.redAccent ? Colors.redAccent.withOpacity(0.1) : primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: textColor == Colors.redAccent ? Colors.redAccent : primaryColor, size: 22),
      ),
      title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 14),
    );
  }

  Widget _buildDivider(bool isDarkMode) {
    return Divider(
      height: 1,
      indent: 70,
      endIndent: 20,
      color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
    );
  }
}