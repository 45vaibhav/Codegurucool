import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PlacementInfoScreen extends StatefulWidget {
  const PlacementInfoScreen({super.key});

  @override
  State<PlacementInfoScreen> createState() => _PlacementInfoScreenState();
}

class _PlacementInfoScreenState extends State<PlacementInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  final companyController = TextEditingController();
  final roleController = TextEditingController();
  final ctcController = TextEditingController();
  final locationController = TextEditingController();
  final experienceController = TextEditingController(); // ✅ NEW

  bool _isSaving = false;

  // ---------------- SAVE PLACEMENT INFO ----------------
  Future<void> _savePlacementInfo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      "placed": true,
      "placementInfo": {
        "company": companyController.text.trim(),
        "role": roleController.text.trim(),
        "ctc": ctcController.text.trim(),
        "location": locationController.text.trim(),
        "experience": experienceController.text.trim(), // ✅ NEW
        "placedAt": Timestamp.now(),
      }
    });

    if (mounted) Navigator.pop(context);
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF4F46E5), // Indigo
              Color(0xFF8B5CF6), // Violet
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- HEADER ----------
                Row(
                  children: const [
                    BackButton(color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      "Placement Details",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ---------- FORM CARD ----------
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _field(
                          label: "Company Name",
                          controller: companyController,
                          icon: Icons.business_center_outlined,
                        ),
                        _field(
                          label: "Job Role",
                          controller: roleController,
                          icon: Icons.work_outline,
                        ),
                        _field(
                          label: "Package (CTC)",
                          controller: ctcController,
                          icon: Icons.currency_rupee,
                          keyboardType: TextInputType.number,
                        ),
                        _field(
                          label: "Location",
                          controller: locationController,
                          icon: Icons.location_on_outlined,
                        ),

                        // ✅ EXPERIENCE FIELD
                        _field(
                          label: "Experience about class",
                          controller: experienceController,
                          icon: Icons.reviews_outlined,
                          maxLines: 3,
                        ),

                        const SizedBox(height: 30),

                        // ---------- SUBMIT BUTTON ----------
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _savePlacementInfo,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4F46E5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 8,
                              shadowColor:
                                  const Color(0xFF4F46E5).withOpacity(0.4),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 26,
                                    height: 26,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    "Submit Placement Info",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ---------- FOOTER ----------
                const Center(
                  child: Text(
                    "🎉 Congratulations on your achievement!",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- INPUT FIELD ----------------
  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (v) => v!.trim().isEmpty ? "Required" : null,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF111827),
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF6B7280)),
          prefixIcon: Icon(icon, color: const Color(0xFF4F46E5)),
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }
}
