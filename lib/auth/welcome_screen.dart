// lib/pages/auth/welcome_screen.dart (Enhanced Aesthetic + Guest Navigation)

import 'package:flutter/material.dart';

// Import the correct screen names
import 'login_screen.dart'; 
import 'signup_screen.dart'; 
import '../students/home_screen.dart'; // Import the destination Home Screen

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  // Helper methods remain the same... (omitted for brevity)

  // --- CORE NAVIGATION FUNCTION: Browse as Guest ---
  void _navigateToHome(BuildContext context) {
    // Navigate to the main home screen, clearing the authentication stack
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Aligned colors with the app's established theme
    const Color primaryColor = Color(0xFF5370F8);
    const Color bgTop = Color(0xFF0B0F19); 
    const Color bgBottom = Color(0xFF1C1F2E); 

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [bgTop, bgBottom],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 80),

                          // --- 1. Logo & App Title ---
                          Column(
                            children: [
                              // Logo circle
                              Container(
                                width: 85,
                                height: 85,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: primaryColor.withOpacity(0.35),
                                ),
                                child: const Center(
                                  child: Text(
                                    '<>',
                                    style: TextStyle(
                                      fontSize: 28,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 36),

                              const Text(
                                'CodeGurucool',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 34,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                'Learn. Build. Excel. Unlock Your Coding Potential.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 70),

                          // --- 2. Action Buttons ---
                          
                          // Log In Button (Primary Action - Gradient)
                          _mainButton(
                            text: 'Log In',
                            useGradient: true, 
                            textColor: Colors.white,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(), 
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 16),

                          // Sign Up Button (Secondary Action - Transparent/Ghost)
                          _mainButton(
                            text: 'Sign Up',
                            bgColor: Colors.transparent, 
                            textColor: Colors.white,
                            borderColor: Colors.white.withOpacity(0.18),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SignUpScreen(), 
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 30),

                          // 'or' Divider
                          Row(
                            children: [
                              Expanded(child: _dividerLine()),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'or',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Expanded(child: _dividerLine()),
                            ],
                          ),

                          const SizedBox(height: 25),

                          _googleButton(),

                          const SizedBox(height: 30),
                          
                          // --- NEW: Browse as Guest Button ---
                          TextButton(
                            onPressed: () => _navigateToHome(context),
                            child: Text(
                              'Browse Courses as Guest',
                              style: TextStyle(
                                color: primaryColor, // Highlighted in the primary blue
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          // --- END NEW ---

                          const SizedBox(height: 10),

                          // Terms and Privacy
                          Text.rich(
                            TextSpan(
                              text: 'By continuing, you agree to our ',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 12,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Terms of Service',
                                  style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(text: ' & '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
          ),
        ),
      ),
    );
  }

  // --- Helper Methods (omitted for brevity but assume they are correctly placed) ---
  
  static Widget _mainButton({
    required String text,
    required Color textColor,
    Color? bgColor,
    Color? borderColor, 
    required VoidCallback onTap,
    bool useGradient = false,
  }) {
    // Gradient colors for primary action button
    const Color gradientStart = Color(0xFF5370F8);
    const Color gradientEnd = Color(0xFF8B5CF6);
    
    return Container(
      width: double.infinity,
      height: 54, 
      decoration: BoxDecoration(
        color: useGradient ? null : bgColor,
        gradient: useGradient 
            ? const LinearGradient(colors: [gradientStart, gradientEnd]) 
            : null,
        borderRadius: BorderRadius.circular(32),
        boxShadow: useGradient
            ? [
                BoxShadow(
                  color: gradientStart.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
            side: borderColor != null ? BorderSide(color: borderColor, width: 1.5) : BorderSide.none,
          ),
          elevation: 0,
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static Widget _googleButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.08), 
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
            side: BorderSide(color: Colors.white.withOpacity(0.18)),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.g_mobiledata, color: Colors.white, size: 30), 
            const SizedBox(width: 10),
            const Text(
              'Continue with Google',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _dividerLine() => Container(
        height: 1,
        color: Colors.white.withOpacity(0.28),
      );
}