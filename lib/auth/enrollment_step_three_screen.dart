// lib/pages/auth/enrollment_step_three_screen.dart (FINAL WORKING VERSION with Batch Roster Update)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../students/home_screen.dart';

class EnrollmentStepThreeScreen extends StatefulWidget {
  final String userId;
  final List<Map<String, dynamic>> selectedCourses;

  const EnrollmentStepThreeScreen({
    super.key,
    required this.userId,
    required this.selectedCourses,
  });

  @override
  State<EnrollmentStepThreeScreen> createState() =>
      _EnrollmentStepThreeScreenState();
}

class _EnrollmentStepThreeScreenState extends State<EnrollmentStepThreeScreen> {
  // Razorpay instance
  late Razorpay _razorpay;

  // Global colors
  static const Color primaryColor = Color(0xFF5370F8);
  static const Color accentColor = Color(0xFF00C9A7);
  static const Color bgTop = Color(0xFF0B0F19);
  static const Color bgBottom = Color(0xFF1C1F2E);

  // State and Controllers
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isProcessingPayment = false;
  double _totalCourseFee = 0.0;
  String? _paymentErrorMessage;

  double _currentPayAmount = 0.0;

  // --- BATCH DATA (Extract from Step Two Data) ---
  // Since we enforced single selection in Step Two, we take the first item
  late final String _courseId;
  late final String _batchId;

  @override
  void initState() {
    super.initState();

    // --- EXTRACT BATCH & COURSE ID ---
    // Safely assumes selectedCourses list is NOT empty and contains batchId
    if (widget.selectedCourses.isNotEmpty) {
      _courseId = widget.selectedCourses.first['courseId'] as String;
      _batchId = widget.selectedCourses.first['batchId'] as String;
    } else {
      // Emergency fallback if list is empty (should not happen after Step Two)
      _courseId = 'error_course';
      _batchId = 'error_batch';
      _setErrorMessage("Error: Course/Batch data missing.");
    }
    // ---------------------------------

    // --- RAZORPAY INIT ---
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    // ---------------------

    // Calculate total fee and set initial amount
    _totalCourseFee = widget.selectedCourses.fold(
      0.0,
      (sum, course) => sum + (course['baseFee'] as num).toDouble(),
    );

    _amountController.text = _totalCourseFee.toStringAsFixed(2);
    _currentPayAmount = _totalCourseFee;

    _amountController.addListener(_updateCurrentPayAmount);
  }

  void _updateCurrentPayAmount() {
    final newAmount = double.tryParse(_amountController.text) ?? 0.0;
    if (newAmount != _currentPayAmount) {
      setState(() {
        _currentPayAmount = newAmount;
      });
    }
  }

  @override
  void dispose() {
    _amountController.removeListener(_updateCurrentPayAmount);
    _amountController.dispose();
    _razorpay.clear();
    super.dispose();
  }

  // --- RAZORPAY CORE FUNCTION: Initiates Payment Dialog ---
  void _openCheckout() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _isProcessingPayment = false);
      return;
    }

    final amountInPaisa = (_currentPayAmount * 100).round();

    var options = {
      // NOTE: Replace this test key with your production key before launch!
      'key': 'rzp_test_RkV4zGjB8rJcNP',
      'amount': amountInPaisa,
      'name': 'CodeGurucool Enrollment',
      'description': '${widget.selectedCourses.first['title']} Enrollment Fee',
      'prefill': {
        // NOTE: Replace these placeholders with actual user data from widget.userId's document!
        'contact': '9999999999',
        'email': 'test@example.com',
      },
      'currency': 'INR',
      'theme': {
        'color':
            '#${primaryColor.value.toRadixString(16).substring(2).toUpperCase()}',
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      _setErrorMessage("Error launching payment: ${e.toString()}");
      setState(() => _isProcessingPayment = false);
    }
  }

  // --- RAZORPAY CALLBACKS ---

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // 1. Stop loading before updating DB
    setState(() => _isProcessingPayment = false);

    // 2. Show Success Message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Payment Successful, Finalizing Enrollment..."),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 3),
      ),
    );

    // 3. CRITICAL FIX: Update Batch Roster and User Profile
    _finalizeEnrollmentTransaction(
      amountPaid: _currentPayAmount,
      paymentId: response.paymentId,
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _setErrorMessage(
      "Payment Failed ❌: ${response.code} - ${response.message}",
    );
    setState(() => _isProcessingPayment = false); // Stop loading
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _setErrorMessage("External Wallet: ${response.walletName} selected.");
    setState(() => _isProcessingPayment = false); // Stop loading
  }

  // --- NEW CORE LOGIC: Atomic Database Update (Transaction) ---
  // This ensures both the user profile and the batch roster are updated safely.
// Inside _EnrollmentStepThreeScreenState
// Inside _EnrollmentStepThreeScreenState

Future<void> _enrollStudentInBatchTransaction({
  required double amountPaid, 
  String? paymentId,
}) async {
  // CRITICAL VALIDATION CHECK
  if (_batchId == 'error_batch' || _batchId.isEmpty || widget.userId.isEmpty) {
    throw Exception("CRITICAL: Enrollment data is missing (Batch ID or User ID). Cannot proceed.");
  }
  
  final batchRef = FirebaseFirestore.instance.collection('batches').doc(_batchId);
  final userRef = FirebaseFirestore.instance.collection('users').doc(widget.userId);
  
  final balanceDue = _totalCourseFee - amountPaid;
  final enrollmentStatus = balanceDue <= 0.0 ? 'enrolled' : 'partially_enrolled';

  try {
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      
      // --- 1. Batch Update Logic (Read before write) ---
      DocumentSnapshot batchSnapshot = await transaction.get(batchRef);

      if (!batchSnapshot.exists) {
        // Log this failure clearly, as it indicates a setup issue in the Admin panel.
        print("TRANSACTION ERROR: Batch document does not exist for ID: $_batchId");
        throw Exception("Batch document does not exist. Please contact support.");
      }

      List<dynamic> currentEnrolledUids = 
          (batchSnapshot.data() as Map<String, dynamic>?)?['enrolledStudentsList'] ?? [];
      
      // Only add student if not already present
      if (!currentEnrolledUids.contains(widget.userId)) {
          currentEnrolledUids.add(widget.userId);
      }

      // Update batch roster and enrollment count
      transaction.update(batchRef, {
        'enrolledStudentsList': currentEnrolledUids,
        'studentsEnrolled': currentEnrolledUids.length, 
      });

      // --- 2. User Profile Update Logic ---
      transaction.set(userRef, {
        'totalFee': _totalCourseFee,
        'feePaid': FieldValue.increment(amountPaid), 
        'balanceDue': balanceDue > 0 ? balanceDue : 0,
        'enrollmentStatus': enrollmentStatus,
        'enrollmentDate': FieldValue.serverTimestamp(),
        'lastPaymentId': paymentId,
        'batchId': _batchId, 
        'courseId': _courseId,
      }, SetOptions(merge: true));
      
    }); // End Transaction

    print("SUCCESS: Transaction completed for user ${widget.userId} in batch $_batchId.");

  } on FirebaseException catch (e) {
    // This catches Firestore-specific errors (including PERMISSION_DENIED)
    print("FATAL FIREBASE ERROR (Code ${e.code}): Failed to complete enrollment transaction. This is likely a SECURITY RULE issue.");
    throw Exception('Enrollment failed (Code: ${e.code}). Please check security rules.');
  } catch (e) {
    print("UNEXPECTED ERROR: $e");
    throw Exception('An unexpected error occurred during enrollment: ${e.toString()}');
  }
}

  // Wrapper function to call the transaction and handle navigation
  void _finalizeEnrollmentTransaction({
    required double amountPaid,
    String? paymentId,
  }) async {
    try {
      await _enrollStudentInBatchTransaction(
        amountPaid: amountPaid,
        paymentId: paymentId,
      );

      // SUCCESS NAVIGATION
      if (mounted) {
        final balanceDue = _totalCourseFee - amountPaid;
        final enrollmentStatus = balanceDue <= 0.0
            ? 'enrolled'
            : 'partially_enrolled';
        final successMessage = enrollmentStatus == 'enrolled'
            ? 'Payment Complete! You are fully enrolled.'
            : 'Payment Successful! Balance due: ₹${balanceDue.toStringAsFixed(2)}.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: accentColor,
            duration: const Duration(seconds: 3),
          ),
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } on Exception catch (e) {
      _setErrorMessage(e.toString().replaceFirst('Exception: ', ''));
      setState(() => _isProcessingPayment = false);
    }
  }

  void _setErrorMessage(String message) {
    setState(() {
      _paymentErrorMessage = message;
    });
  }

  // --- UI Helper Widgets (Unchanged) ---
  Widget _buildCourseItem(Map<String, dynamic> course) {
    // We update this to show the selected batch name
    final batchName = course['batchName'] ?? 'Batch N/A';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.code_rounded, color: primaryColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  course['title'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '₹${(course['baseFee'] as num).toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 30.0, top: 2),
            child: Text(
              'Batch: $batchName',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeeRow(
    String title,
    String amount,
    Color color, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: isTotal ? 20 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: isTotal ? 20 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remainingBalance = _totalCourseFee - _currentPayAmount;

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
              // --- TOP BAR ---
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Payment & Enrollment',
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
                      '3/3',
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
              if (_paymentErrorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  child: Text(
                    _paymentErrorMessage!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              // --- CONTENT: Review & Payment Form ---
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    children: [
                      const Text(
                        'Enrollment Summary:',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 15),

                      ...widget.selectedCourses.map(
                        (course) => _buildCourseItem(course),
                      ),

                      const Divider(color: Colors.white12, height: 40),

                      _buildFeeRow(
                        'Total Course Fee',
                        '₹${_totalCourseFee.toStringAsFixed(2)}',
                        Colors.white,
                        isTotal: true,
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        'Amount to Pay Now:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        cursorColor: primaryColor,
                        decoration: InputDecoration(
                          prefixText: '₹ ',
                          prefixStyle: TextStyle(
                            color: primaryColor,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          hintText: 'Enter amount...',
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 20,
                            horizontal: 15,
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.08),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(
                              color: primaryColor.withOpacity(0.5),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: primaryColor,
                              width: 2,
                            ),
                          ),
                        ),
                        validator: (value) {
                          final amount = double.tryParse(value ?? '');
                          if (amount == null || amount <= 0) {
                            return 'Please enter a valid amount greater than ₹0.00.';
                          }
                          if (amount > _totalCourseFee + 0.01) {
                            return 'Amount cannot exceed the Total Fee of ₹${_totalCourseFee.toStringAsFixed(2)}.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Remaining Balance Due: ₹${remainingBalance.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: remainingBalance <= 0.0
                              ? accentColor
                              : Colors.redAccent.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // --- BOTTOM BUTTON: Pay Now (Initiates Razorpay) ---
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: GestureDetector(
                  onTap: _isProcessingPayment
                      ? null
                      : () {
                          setState(() => _isProcessingPayment = true);
                          _openCheckout(); // CALLS THE PROVEN RAZORPAY LOGIC
                        },
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient:
                          _isProcessingPayment ||
                              remainingBalance == _totalCourseFee
                          ? null
                          : const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                primaryColor,
                                Color(0xFF8B5CF6),
                                accentColor,
                              ],
                            ),
                      color:
                          _isProcessingPayment ||
                              remainingBalance == _totalCourseFee
                          ? Colors.grey.withOpacity(0.5)
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _isProcessingPayment
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : Text(
                              "Pay Now (₹${_currentPayAmount.toStringAsFixed(2)})",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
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
