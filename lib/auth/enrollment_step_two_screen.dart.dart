// lib/pages/auth/enrollment_step_two_screen.dart (Integrated Batch Selection)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'enrollment_step_three_screen.dart'; 

class EnrollmentStepTwoScreen extends StatefulWidget {
  final String userId; 

  const EnrollmentStepTwoScreen({
    super.key,
    required this.userId, 
  });

  @override
  State<EnrollmentStepTwoScreen> createState() => _EnrollmentStepTwoScreenState();
}

class _EnrollmentStepTwoScreenState extends State<EnrollmentStepTwoScreen> {
  // Global colors
  static const Color primaryColor = Color(0xFF5370F8);
  static const Color bgTop = Color(0xFF0B0F19); 
  
  // --- BATCH STATE ---
  String? _selectedCourseId;
  String? _selectedCourseTitle;
  String? _selectedBatchId; // Stores the selected Batch ID
  String? _selectedBatchName;
  List<Map<String, String>> _activeBatches = []; // Stores fetched batches {id, name}

  // Data State
  List<Map<String, dynamic>> _allCourses = [];
  List<Map<String, dynamic>> _filteredCourses = [];

  // UI State
  final TextEditingController _searchController = TextEditingController();
  bool _isLoadingData = true;
  bool _isProcessing = false;
  String? _dataErrorMessage;
  String? _batchErrorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCourses();
    _searchController.addListener(() => _runSearch(_searchController.text));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  // --- NEW LOGIC: Fetch Active Batches for Selected Course ---
  Future<void> _fetchBatchesForCourse(String courseId) async {
    setState(() {
      _activeBatches = [];
      _selectedBatchId = null;
      _selectedBatchName = null;
      _batchErrorMessage = null;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('batches')
          .where('courseId', isEqualTo: courseId)
          .where('isActive', isEqualTo: true) // Filter only active batches
          .get();
      
      final fetchedBatches = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['batchName'] as String? ?? 'Batch N/A',
        };
      }).toList();

      if (mounted) {
        setState(() {
          _activeBatches = fetchedBatches;
          if (_activeBatches.isNotEmpty) {
            // Optionally select the first batch by default
            _selectedBatchId = _activeBatches.first['id'];
            _selectedBatchName = _activeBatches.first['name'];
          } else {
            _batchErrorMessage = "No active batches available for this course.";
          }
        });
      }

    } catch (e) {
      if (mounted) {
        setState(() {
          _batchErrorMessage = "Failed to load batches.";
          print("Error fetching batches: $e");
        });
      }
    }
  }


  // --- CORE LOGIC: Fetch Courses (Existing Logic) ---
  Future<void> _fetchCourses() async {
    setState(() => _isLoadingData = true);
    // ... (Existing _fetchCourses logic remains the same) ...
    try {
      final snapshot = await FirebaseFirestore.instance.collection('courses').get();
      
      final fetchedCourses = snapshot.docs.map((doc) {
        final data = doc.data();
        final title = data['title'] as String? ?? 'Untitled Course (Check Firestore)';
        final baseFee = (data['baseFee'] as num?)?.toStringAsFixed(0) ?? '0'; 
        final imageUrl = data['imageUrl'] as String? ?? '';
        
        return {
          'id': doc.id,
          'title': title,
          'baseFee': baseFee,
          'imageUrl': imageUrl,
        };
      }).toList();

      setState(() {
        _allCourses = fetchedCourses;
        _filteredCourses = List.from(_allCourses);
        _isLoadingData = false;
        _dataErrorMessage = null;
      });

    } catch (e) {
      print("Error fetching courses: $e");
      setState(() {
        _isLoadingData = false;
        _dataErrorMessage = "Failed to load courses. Check your Firestore connection or structure.";
      });
    }
  }

  void _runSearch(String query) {
    final lower = query.toLowerCase();
    setState(() {
      if (query.trim().isEmpty) {
        _filteredCourses = List.from(_allCourses);
      } else {
        _filteredCourses = _allCourses.where((course) {
          final title = (course['title'] as String).toLowerCase();
          return title.contains(lower);
        }).toList();
      }
    });
  }

  // --- CORE LOGIC: Save Selection & Navigate (Modified) ---
  Future<void> _handleProceed() async {
    if (_selectedCourseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a course"), backgroundColor: Colors.red),
      );
      return;
    }
    if (_selectedBatchId == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an active batch"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // 1. Prepare details for the next screen
      final courseDetails = _allCourses.firstWhere((c) => c['id'] == _selectedCourseId);
      final num baseFee = num.tryParse(courseDetails['baseFee'] as String? ?? '0') ?? 0;
      
      // Details passed to the payment screen (Step 3)
      final List<Map<String, dynamic>> selectedDetails = [{
        'courseId': _selectedCourseId,
        'title': _selectedCourseTitle,
        'batchId': _selectedBatchId, // <-- NEW: Batch ID
        'batchName': _selectedBatchName, // <-- NEW: Batch Name
        'baseFee': baseFee,
      }];

      // 2. Save selected course & batch IDs to Firestore (pre-payment)
      await FirebaseFirestore.instance.collection('users').doc(widget.userId).update({
        'selectedCourseIds': [_selectedCourseId], // Store as a list of 1 for flexibility
        'selectedBatchId': _selectedBatchId,      // NEW: Store the batch ID
        'enrollmentStatus': 'Pending Payment',
      });

      // 3. Navigate to the final step (Review/Payment)
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => 
              EnrollmentStepThreeScreen(
                userId: widget.userId,
                selectedCourses: selectedDetails, 
              ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enrollment step failed. Please try again."), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  // Widget to display loading, error, or the list itself
  Widget _buildCourseList() {
    // ... (Loading/Error handling remains the same) ...
    if (_isLoadingData) {
      return const Center(child: CircularProgressIndicator(color: primaryColor));
    }
    if (_dataErrorMessage != null) {
      return Center(
        child: Text(
          _dataErrorMessage!,
          style: const TextStyle(color: Colors.redAccent, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (_filteredCourses.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.isEmpty
              ? "No courses found in the database."
              : "No results for '${_searchController.text}'",
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }
    
    return ListView.builder(
      itemCount: _filteredCourses.length,
      itemBuilder: (context, index) {
        final course = _filteredCourses[index];
        final String courseId = course['id'] as String;
        // Check if this specific course is the selected one
        final bool isSelected = _selectedCourseId == courseId; 

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: GestureDetector(
            onTap: () {
              // Toggle selection: if already selected, deselect. If deselected, select it.
              setState(() {
                if (isSelected) {
                  _selectedCourseId = null;
                  _selectedCourseTitle = null;
                  _activeBatches = [];
                  _selectedBatchId = null;
                } else {
                  _selectedCourseId = courseId;
                  _selectedCourseTitle = course['title'] as String?;
                  _fetchBatchesForCourse(courseId); // Fetch batches for the newly selected course
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05), 
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? primaryColor : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 0,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  // image box
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      course['imageUrl'].isNotEmpty ? course['imageUrl'] : "https://via.placeholder.com/80",
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80, 
                          height: 80, 
                          color: Colors.white.withOpacity(0.1),
                          alignment: Alignment.center,
                          child: const Icon(Icons.code, color: primaryColor, size: 30),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  // title + fee
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course['title'] as String,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Fee: ₹${course['baseFee']}", 
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Selection indicator (Checkmark instead of Checkbox)
                  isSelected 
                    ? const Icon(Icons.check_circle, color: primaryColor, size: 28)
                    : const Icon(Icons.radio_button_unchecked, color: Colors.grey, size: 28),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  
  // NEW: Batch Selection Dropdown Widget
  Widget _buildBatchSelector() {
    if (_selectedCourseId == null) {
      return Container(); // Hide until a course is selected
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Active Batch for $_selectedCourseTitle',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          
          if (_batchErrorMessage != null)
            Text(_batchErrorMessage!, style: const TextStyle(color: Colors.orangeAccent)),
            
          if (_isLoadingData)
            const LinearProgressIndicator(color: primaryColor),

          if (_activeBatches.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryColor.withOpacity(0.5)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedBatchId,
                  isExpanded: true,
                  dropdownColor: bgTop,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  icon: const Icon(Icons.arrow_drop_down, color: primaryColor),
                  items: _activeBatches.map((batch) {
                    return DropdownMenuItem<String>(
                      value: batch['id'],
                      child: Text(batch['name']!),
                    );
                  }).toList(),
                  onChanged: (String? newId) {
                    setState(() {
                      _selectedBatchId = newId;
                      _selectedBatchName = _activeBatches.firstWhere((b) => b['id'] == newId)['name'];
                    });
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    // Determine if the Proceed button should be disabled
    final bool isButtonDisabled = _isProcessing || _isLoadingData || _selectedCourseId == null || _selectedBatchId == null;

    return Scaffold(
      backgroundColor: bgTop, 
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Select Course & Batch",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: bgTop,
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                '2/3', 
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search bar
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08), 
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search for courses...",
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.white.withOpacity(0.7)),
                ),
              ),
            ),
          ),

          // 📜 List of courses
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: _buildCourseList(),
            ),
          ),

          // NEW: Batch Selector Widget
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildBatchSelector(),
          ),

          // 🔵 Proceed button
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 10),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: GestureDetector(
                onTap: isButtonDisabled ? null : _handleProceed,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: isButtonDisabled ? Colors.grey.withOpacity(0.5) : null,
                    gradient: isButtonDisabled 
                        ? null
                        : const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              primaryColor, 
                              Color(0xFF8B5CF6), 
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
                    child: _isProcessing
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                          )
                        : const Text(
                            "Proceed to Payment Review",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}