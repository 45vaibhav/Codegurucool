// lib/pages/admin/create_batch_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateBatchScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;

  const CreateBatchScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<CreateBatchScreen> createState() => _CreateBatchScreenState();
}

class _CreateBatchScreenState extends State<CreateBatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String _batchName = '';
  int _capacity = 50;
  bool _isActive = true;
  String _startTime = '9:00 AM'; // Example time field
  
  bool _isLoading = false;

  Future<void> _createBatch() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    final batchData = {
      'courseId': widget.courseId, // CRITICAL: Link to the course
      'courseTitle': widget.courseTitle,
      'batchName': _batchName,
      'capacity': _capacity,
      'isActive': _isActive,
      'startTime': _startTime,
      'studentsEnrolled': 0,
      'enrolledStudentsList': [], // For future tracking
      'createdAt': FieldValue.serverTimestamp(),
    };

    try {
      await _db.collection('batches').add(batchData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Batch "$_batchName" created successfully for ${widget.courseTitle}!')),
        );
        Navigator.of(context).pop(); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create batch: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Batch for: ${widget.courseTitle}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Batch Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              
              TextFormField(
                decoration: const InputDecoration(labelText: 'Batch Name (e.g., 2026-A, Evening-Java)'),
                onSaved: (value) => _batchName = value ?? '',
                validator: (value) => value!.isEmpty ? 'Batch name required.' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                decoration: const InputDecoration(labelText: 'Batch Capacity (Max Students)'),
                keyboardType: TextInputType.number,
                initialValue: _capacity.toString(),
                onSaved: (value) => _capacity = int.tryParse(value ?? '50') ?? 50,
                validator: (value) => value == null || int.tryParse(value) == null ? 'Enter a valid number.' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Start Date '),
                initialValue: _startTime,
                onSaved: (value) => _startTime = value ?? '10-10-2025',
              ),
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Batch Active Status', style: TextStyle(fontSize: 16)),
                  Switch(
                    value: _isActive,
                    onChanged: (bool value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 30),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _createBatch,
                      icon: const Icon(Icons.add_circle),
                      label: const Text('CREATE NEW BATCH'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}