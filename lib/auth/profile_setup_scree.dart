// lib/pages/auth/profile_setup_screen.dart (Integrated Profile Setup with Mobile Number)
//ProfileSetupScreen
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; 
import 'enrollment_step_two_screen.dart.dart';

// Import the next screen in your floimpo // Placeholder for the next screen (e.g., Payment)
// import 'enrollment_step_two_screen.dart.dart';
class ProfileSetupScreen extends StatefulWidget {
  final String userId;
  final String email;

  const ProfileSetupScreen({
    super.key,
    required this.userId,
    required this.email,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  // --- UPDATED: Added Mobile Number Controller ---
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController(); 
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _collegeController = TextEditingController();

  // Dropdown state variables
  String? _selectedYear;
  String? _selectedBranch;

  // State variables for UI logic
  bool _isLoading = false;
  String? _errorMessage;

  // Data lists
  final List<String> _years = ['1st Year', '2nd Year', '3rd Year', '4th Year'];
  final List<String> _branches = [
    'Computer Science', 'Information Technology', 'Electronics', 
    'Mechanical', 'Civil',
  ];

  // Global colors matching the app's established theme
  static const Color primaryColor = Color(0xFF5370F8);
  static const Color accentColor = Color(0xFF00C9A7); 
  static const Color bgTop = Color(0xFF0B0F19); 
  static const Color bgBottom = Color(0xFF1C1F2E); 
  static const Color inputBg = Color(0xFF151826); 
  static const Color iconBg = Color(0xFF1E2233); 


  @override
  void dispose() {
    _fullNameController.dispose();
    _mobileController.dispose(); // Dispose the new controller
    _addressController.dispose();
    _collegeController.dispose();
    super.dispose();
  }

  // --- CORE LOGIC: Save Profile Data to Firestore ---
  Future<void> _handleProfileSetup() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final name = _fullNameController.text.trim();
    final mobile = _mobileController.text.trim(); // New mobile variable
    final address = _addressController.text.trim();
    final college = _collegeController.text.trim();

    if (name.isEmpty || mobile.isEmpty || college.isEmpty || _selectedYear == null || _selectedBranch == null) {
      _setErrorMessage('Please fill in all required fields (Name, Mobile, College, Year, and Branch).');
      return;
    }
    
    // Basic mobile validation check
    if (mobile.length < 10) {
      _setErrorMessage('Please enter a valid mobile number (at least 10 digits).');
      return;
    }

    try {
      // 1. Save User Profile Data to Firestore
      await FirebaseFirestore.instance.collection('users').doc(widget.userId).set({
        'name': name,
        'email': widget.email,
        'mobile': mobile, // Save the new field
        'role': 'Student', 
        'address': address,
        'college': college,
        'year': _selectedYear,
        'branch': _selectedBranch,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)); // Use merge in case some data (like email) was already set during sign-up

      // 2. SUCCESS: Navigate to the next screen
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved! Proceeding to the next enrollment step.')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => EnrollmentStepTwoScreen(userId: widget.userId), 
          ),
        );
      }
    } on FirebaseException catch (e) {
      _setErrorMessage('Failed to save data: ${e.message}');
    } catch (e) {
      _setErrorMessage('An unexpected error occurred.');
      print('Firestore Profile Save Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _setErrorMessage(String message) {
    setState(() {
      _errorMessage = message;
      _isLoading = false;
    });
  }
  
  // --- UI Helpers (remain the same as previous response, omitted for brevity) ---
  
  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _iconTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    const double radius = 22;

    return Container(
      decoration: BoxDecoration(
        color: inputBg,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 56,
            decoration: const BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(radius),
                bottomLeft: Radius.circular(radius),
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
              cursorColor: primaryColor,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdownTile({
    required IconData icon,
    required String hint,
    required List<String> items,
    String? value,
    required ValueChanged<String?> onChanged,
  }) {
    const double radius = 22;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: inputBg,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            decoration: const BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(radius),
                bottomLeft: Radius.circular(radius),
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: Padding(
                padding: const EdgeInsets.only(left: 14.0, right: 10),
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: value,
                  dropdownColor: inputBg,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                  hint: Text(
                    hint,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 15,
                    ),
                  ),
                  onChanged: onChanged,
                  items: items
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e,
                          child: Text(e),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              // ----------- TOP BAR (Page Title and Progress) -----------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Student Profile',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '1/3', // Step 1 of 3
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // --- Error Message Display ---
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                  ),
                ),
                
              // ----------- FORM CONTENT -----------
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Display registered email for context
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20, top: 10),
                          child: Text(
                            'Registration Email: ${widget.email}',
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                      // 1. Full name
                      _label('Full Name'),
                      const SizedBox(height: 8),
                      _iconTextField(
                        controller: _fullNameController,
                        icon: Icons.person_outline,
                        hint: 'e.g., Ananya Sharma',
                      ),
                      const SizedBox(height: 22),

                      // 2. Mobile Number (NEW FIELD)
                      _label('Mobile Number'),
                      const SizedBox(height: 8),
                      _iconTextField(
                        controller: _mobileController,
                        icon: Icons.phone_android,
                        hint: 'Enter 10 digit mobile number',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 22), // Adjusted spacing

                      // 3. Home address
                      _label('Home Address (Optional)'),
                      const SizedBox(height: 8),
                      _iconTextField(
                        controller: _addressController,
                        icon: Icons.home_outlined,
                        hint: 'Enter your current address',
                      ),
                      const SizedBox(height: 22),

                      // 4. College
                      _label('College Name'),
                      const SizedBox(height: 8),
                      _iconTextField(
                        controller: _collegeController,
                        icon: Icons.school_outlined,
                        hint: 'e.g., Indian Institute of Technology',
                      ),
                      const SizedBox(height: 26),

                      // 5 & 6. Year & Branch
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Year of Study'),
                                const SizedBox(height: 8),
                                _dropdownTile(
                                  icon: Icons.calendar_today_outlined,
                                  value: _selectedYear,
                                  hint: 'Select',
                                  items: _years,
                                  onChanged: (val) {
                                    setState(() => _selectedYear = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Branch'),
                                const SizedBox(height: 8),
                                _dropdownTile(
                                  icon: Icons.code_outlined,
                                  value: _selectedBranch,
                                  hint: 'Select',
                                  items: _branches,
                                  onChanged: (val) {
                                    setState(() => _selectedBranch = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // ----------- NEXT BUTTON -----------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: GestureDetector(
                  onTap: _isLoading ? null : _handleProfileSetup,
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          primaryColor, 
                          Color(0xFF8B5CF6), 
                          accentColor, 
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                            )
                          : const Text(
                              'Next',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}