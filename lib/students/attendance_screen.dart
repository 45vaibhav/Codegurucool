// lib/students/attendance_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import 'qr_scanner_page.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  // State variables
  String? activeBatchForScan;
  String? viewingBatchHistory;
  DateTime calendarMonth = DateTime.now();

  final Color primaryColor = const Color(0xFF5370F8);
  final String? uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      body: Stack(
        children: [
          _buildBackgroundGlow(),
          SafeArea(
            child: uid == null
                ? const Center(child: Text("Please Login", style: TextStyle(color: Colors.white)))
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 15, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Attendance",
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                        const SizedBox(height: 25),

                        // --- 1. SCANNING SECTION ---
                        const Text("Select Batch to Mark Attendance",
                            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 12),
                        _buildScanBatchSelector(),
                        const SizedBox(height: 20),
                        _buildScanButton(context),

                        const SizedBox(height: 40),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 20),

                        // --- 2. HISTORY NAVIGATION ---
                        const Text("View Detailed Calendar",
                            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 15),
                        _buildHistoryBatchList(),

                        const SizedBox(height: 25),

                        // --- 3. THE CALENDAR GRID ---
                        if (viewingBatchHistory != null)
                          _buildMonthlyCalendar(viewingBatchHistory!)
                        else
                          _buildEmptyCalendarPlaceholder(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // --- BATCH SELECTOR FOR SCANNING ---
  Widget _buildScanBatchSelector() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('batches')
          .where('enrolledStudentsList', arrayContains: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        return Wrap(
          spacing: 10,
          children: snapshot.data!.docs.map((doc) {
            String name = doc['batchName'];
            bool isSelected = activeBatchForScan == name;
            return ChoiceChip(
              label: Text(name),
              selected: isSelected,
              onSelected: (val) => setState(() => activeBatchForScan = val ? name : null),
              selectedColor: primaryColor,
              backgroundColor: const Color(0xFF1C1F2E),
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontSize: 12),
            );
          }).toList(),
        );
      },
    );
  }

  // --- BATCH LIST FOR HISTORY ---
  Widget _buildHistoryBatchList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('batches')
          .where('enrolledStudentsList', arrayContains: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final docs = snapshot.data!.docs;
        
        return SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            itemBuilder: (context, index) {
              String name = docs[index]['batchName'];
              bool isViewing = viewingBatchHistory == name;
              return GestureDetector(
                onTap: () => setState(() => viewingBatchHistory = name),
                child: Container(
                  width: 110,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isViewing ? primaryColor.withOpacity(0.15) : const Color(0xFF1C1F2E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isViewing ? primaryColor : Colors.white.withOpacity(0.05)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome_motion_rounded, color: isViewing ? primaryColor : Colors.white24, size: 24),
                      const SizedBox(height: 8),
                      Text(name, style: TextStyle(color: isViewing ? Colors.white : Colors.white60, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // --- MONTHLY CALENDAR GRID ---
  Widget _buildMonthlyCalendar(String batchName) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('attendance_records')
          .where('batch', isEqualTo: batchName)
          .snapshots(),
      builder: (context, snapshot) {
        Set<String> presentDates = {};
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            presentDates.add(doc.id); // Firestore IDs are yyyy-MM-dd
          }
        }

        int daysInMonth = DateTime(calendarMonth.year, calendarMonth.month + 1, 0).day;
        String monthLabel = DateFormat('MMMM yyyy').format(calendarMonth);

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1F2E).withOpacity(0.6),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              // Calendar Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _calendarNavButton(Icons.chevron_left, () {
                    setState(() => calendarMonth = DateTime(calendarMonth.year, calendarMonth.month - 1));
                  }),
                  Text(monthLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  _calendarNavButton(Icons.chevron_right, () {
                    setState(() => calendarMonth = DateTime(calendarMonth.year, calendarMonth.month + 1));
                  }),
                ],
              ),
              const SizedBox(height: 25),
              
              // Weekday Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((day) => 
                  Text(day, style: const TextStyle(color: Colors.white24, fontSize: 12, fontWeight: FontWeight.bold))
                ).toList(),
              ),
              const SizedBox(height: 15),

              // Days Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7, mainAxisSpacing: 10, crossAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  int day = index + 1;
                  String dateKey = "${calendarMonth.year}-${calendarMonth.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}";
                  bool isPresent = presentDates.contains(dateKey);
                  bool isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) == dateKey;

                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isPresent ? Colors.greenAccent.withOpacity(0.2) : Colors.white.withOpacity(0.02),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isPresent ? Colors.greenAccent : isToday ? primaryColor : Colors.white10,
                        width: isToday ? 2 : 1,
                      ),
                    ),
                    child: Text("$day", 
                      style: TextStyle(
                        color: isPresent ? Colors.greenAccent : isToday ? primaryColor : Colors.white38,
                        fontSize: 12,
                        fontWeight: isPresent || isToday ? FontWeight.bold : FontWeight.normal,
                      )),
                  );
                },
              ),
              const SizedBox(height: 20),
              Text("Total: ${presentDates.length} Days Found", style: const TextStyle(color: Colors.white24, fontSize: 11)),
            ],
          ),
        );
      },
    );
  }

  Widget _calendarNavButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildScanButton(BuildContext context) {
    return GestureDetector(
      onTap: activeBatchForScan == null 
        ? null 
        : () => Navigator.push(context, MaterialPageRoute(builder: (c) => QRScannerPage(selectedBatch: activeBatchForScan!))),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: activeBatchForScan == null 
            ? null 
            : LinearGradient(colors: [primaryColor, const Color(0xFF8B5CF6)]),
          color: activeBatchForScan == null ? Colors.white.withOpacity(0.05) : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            activeBatchForScan == null ? "Select Batch Above" : "Scan QR for $activeBatchForScan",
            style: TextStyle(color: activeBatchForScan == null ? Colors.white24 : Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCalendarPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.05), style: BorderStyle.solid),
      ),
      child: const Column(
        children: [
          Icon(Icons.calendar_month_outlined, color: Colors.white10, size: 50),
          SizedBox(height: 15),
          Text("Select a batch history to view", style: TextStyle(color: Colors.white24, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildBackgroundGlow() {
    return Positioned(top: -50, right: -50, child: Container(height: 300, width: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: primaryColor.withOpacity(0.08)), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), child: Container())));
  }
}