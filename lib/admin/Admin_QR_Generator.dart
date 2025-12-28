// lib/admin/admin_qr_generator.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';

class AdminQRGenerator extends StatefulWidget {
  const AdminQRGenerator({super.key});

  @override
  State<AdminQRGenerator> createState() => _AdminQRGeneratorState();
}

class _AdminQRGeneratorState extends State<AdminQRGenerator> {
  String? selectedBatch;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19), // Dark Theme
      appBar: AppBar(
        title: const Text("QR Generator", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select a Batch",
              style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            
            // Fetch batches from Firestore
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('batches').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final docs = snapshot.data!.docs;

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: docs.map((doc) {
                    final bName = doc['batchName'] ?? "Unknown";
                    bool isSelected = selectedBatch == bName;
                    return ChoiceChip(
                      label: Text(bName),
                      selected: isSelected,
                      onSelected: (val) => setState(() => selectedBatch = val ? bName : null),
                      selectedColor: const Color(0xFF5370F8),
                      backgroundColor: const Color(0xFF1C1F2E),
                      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white60),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    );
                  }).toList(),
                );
              },
            ),

            const Spacer(),

            // QR Display Area
            if (selectedBatch != null)
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF5370F8).withOpacity(0.4),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          )
                        ],
                      ),
                      child: QrImageView(
                        data: selectedBatch!, // The data in QR is just the Batch Name
                        version: QrVersions.auto,
                        size: 260.0,
                        gapless: false,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      "Scanning for: $selectedBatch",
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      "Display this code for students to scan",
                      style: TextStyle(color: Colors.white38, fontSize: 14),
                    ),
                  ],
                ),
              )
            else
              const Center(
                child: Text(
                  "Tap a batch above to generate code",
                  style: TextStyle(color: Colors.white24, fontSize: 16),
                ),
              ),
            
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}