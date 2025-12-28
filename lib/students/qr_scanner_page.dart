// lib/students/qr_scanner_page.dart

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class QRScannerPage extends StatefulWidget {
  final String selectedBatch;
  const QRScannerPage({super.key, required this.selectedBatch});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  bool isScanning = true;
  MobileScannerController cameraController = MobileScannerController();

  Future<void> _processAttendance(String qrCode) async {
    // Basic verification: QR code content must match the selected batch name
    if (qrCode.trim().toLowerCase() != widget.selectedBatch.trim().toLowerCase()) {
      _showResultDialog(
        title: "Invalid QR Code",
        message: "This QR is not for ${widget.selectedBatch}. Please scan the correct code.",
        isSuccess: false,
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String dateId = DateFormat('yyyy-MM-dd').format(DateTime.now());

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('attendance_records')
          .doc(dateId)
          .set({
        'batch': widget.selectedBatch,
        'status': 'Present',
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _showResultDialog(
          title: "Attendance Marked!",
          message: "You have been marked present for ${widget.selectedBatch} today.",
          isSuccess: true,
        );
      }
    } catch (e) {
      debugPrint("Error marking attendance: $e");
    }
  }

  void _showResultDialog({required String title, required String message, required bool isSuccess}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C1F2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Icon(
          isSuccess ? Icons.check_circle_outline : Icons.error_outline,
          color: isSuccess ? Colors.greenAccent : Colors.redAccent,
          size: 64,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                if (isSuccess) {
                  Navigator.pop(context); // Exit scanner
                } else {
                  setState(() => isScanning = true); // Allow retry
                }
              },
              child: Text(isSuccess ? "Done" : "Try Again", 
                style: const TextStyle(color: Color(0xFF5370F8), fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Scan Batch QR", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (isScanning) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  if (barcode.rawValue != null) {
                    setState(() => isScanning = false);
                    _processAttendance(barcode.rawValue!);
                    break;
                  }
                }
              }
            },
          ),
          // Scanner Overlay
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF5370F8), width: 2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Stack(
                children: [
                  _buildCorner(0, 0), // Top left
                  _buildCorner(0, null, right: 0), // Top right
                  _buildCorner(null, 0, bottom: 0), // Bottom left
                  _buildCorner(null, null, bottom: 0, right: 0), // Bottom right
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Text(
              "Scanning for ${widget.selectedBatch}...",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCorner(double? top, double? left, {double? right, double? bottom}) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF5370F8),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(top == 0 && left == 0 ? 25 : 0),
            topRight: Radius.circular(top == 0 && right == 0 ? 25 : 0),
            bottomLeft: Radius.circular(bottom == 0 && left == 0 ? 25 : 0),
            bottomRight: Radius.circular(bottom == 0 && right == 0 ? 25 : 0),
          ),
        ),
      ),
    );
  }
}