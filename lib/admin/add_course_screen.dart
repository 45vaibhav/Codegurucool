// lib/pages/admin/add_course_screen.dart (UI IMPROVED for Rich Content)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/topic_input_model.dart'; 
import '../../services/domain_input_model.dart';

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String _title = '';
  String _description = '';
  double _baseFee = 0.0;
  String _duration = '';
  String _level = 'Beginner';
  bool _isLoading = false;
  
  List<DomainInput> _domains = [
    DomainInput(domainTitle: 'Core Fundamentals')
  ]; 
  
  int _totalFreeTopics = 0; 

  // --- Domain Management (Logic Unchanged) ---
  void _addDomain() {
    setState(() {
      _domains.add(DomainInput(domainTitle: 'New Domain ${_domains.length + 1}'));
    });
  }

  void _removeDomain(int index) {
    if (_domains.length > 1) {
      setState(() {
        _domains.removeAt(index);
        _revalidateFreeTopics(); // Recheck free status after removal
      });
    }
  }

  // --- Topic Management (Logic Unchanged) ---
  void _addTopic(DomainInput domain) {
    setState(() {
      // Logic for first 2 topics being free remains globally checked
      domain.topics.add(
        TopicInput(
          order: domain.topics.length + 1,
          isFree: _totalFreeTopics < 2 
        )
      );
      if (_totalFreeTopics < 2) {
          _totalFreeTopics++;
      }
    });
  }
  
  void _removeTopic(DomainInput domain, int index) {
    if (domain.topics.length > 1) {
      setState(() {
        domain.topics.removeAt(index);
        
        // Re-order remaining topics in the domain
        for (int i = 0; i < domain.topics.length; i++) {
          domain.topics[i].order = i + 1;
        }
        
        _revalidateFreeTopics();
      });
    }
  }
  
  void _revalidateFreeTopics() {
    _totalFreeTopics = 0;
    // Iterate through all domains and topics to apply free logic globally
    for (var domain in _domains) {
      for (var topic in domain.topics) {
        if (_totalFreeTopics < 2) {
          topic.isFree = true;
          _totalFreeTopics++;
        } else {
          topic.isFree = false;
        }
      }
    }
  }

  // --- Firestore Logic to SAVE DATA (Unchanged) ---
  Future<void> _saveCourse() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    _revalidateFreeTopics(); 

    setState(() => _isLoading = true);

    final List<Map<String, dynamic>> domainsListMap = _domains.map((domain) {
      return {
        'domainTitle': domain.domainTitle,
        'topics': domain.topics.map((topic) => {
          'title': topic.title,
          'content': topic.content,
          'syntax': topic.syntax, 
          'isFree': topic.isFree,
          'order': topic.order,
          'videoUrl': '', 
          'readingTime': '30 min',
        }).toList(),
      };
    }).toList();
    
    final courseData = {
      'title': _title,
      'description': _description,
      'baseFee': _baseFee,
      'duration': _duration,
      'level': _level,
      'domains': domainsListMap, 
      'enrolledStudents': [], 
    };

    try {
      await _db.collection('courses').add(courseData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Course "$_title" added successfully with domains!')),
        );
        Navigator.of(context).pop(); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add course: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- UI Builder Widgets ---
  Widget _buildTopicCard(DomainInput domain, int index, TopicInput topic) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12.0),
      color: topic.isFree ? Colors.green.shade50 : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header & Delete Button ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Topic ${topic.order}: ${topic.isFree ? 'FREE ACCESS' : 'PAID CONTENT'}', 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: topic.isFree ? Colors.green.shade700 : Colors.blueGrey),
                ),
                if (domain.topics.length > 1) 
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red, size: 20),
                    onPressed: () => _removeTopic(domain, index),
                  ),
              ],
            ),
            const Divider(height: 10),

            // --- Topic Title (Single Line) ---
            TextFormField(
              initialValue: topic.title,
              decoration: const InputDecoration(
                labelText: 'Topic Title (e.g., Introduction to OOP)',
                border: OutlineInputBorder(), // Clearer border
                isDense: true, 
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              ),
              onChanged: (value) => topic.title = value,
              validator: (value) => value!.isEmpty ? 'Title required.' : null,
            ),
            const SizedBox(height: 12),

            // --- Full Description / Content (Paragraph Input) ---
            TextFormField(
              initialValue: topic.content,
              decoration: const InputDecoration(
                labelText: 'Full Description / Theory (Supports Paragraphs)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true, // Label aligns with start of multiline input
              ),
              keyboardType: TextInputType.multiline,
              maxLines: null, // *** FIX: Allows unlimited vertical expansion ***
              minLines: 3, // Start with 3 visible lines
              onChanged: (value) => topic.content = value,
              validator: (value) => value!.isEmpty ? 'Content required.' : null,
            ),
            const SizedBox(height: 12),
            
            // --- Syntax / Code Snippet (Code Block Input) ---
            TextFormField(
              initialValue: topic.syntax,
              decoration: const InputDecoration(
                labelText: 'Syntax / Code Snippet (Optional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              keyboardType: TextInputType.multiline,
              maxLines: null, // *** FIX: Allows unlimited vertical expansion ***
              minLines: 2, // Start with 2 visible lines
              onChanged: (value) => topic.syntax = value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDomainCard(int index, DomainInput domain) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20.0),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: domain.domainTitle,
                    decoration: InputDecoration(
                      labelText: 'Domain Title (e.g., Core Java)',
                      border: const UnderlineInputBorder(),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(top: 15, right: 10),
                        child: Text('DOMAIN ${index + 1}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    onChanged: (value) => domain.domainTitle = value,
                    validator: (value) => value!.isEmpty ? 'Domain title required.' : null,
                  ),
                ),
                if (_domains.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    onPressed: () => _removeDomain(index),
                  ),
              ],
            ),
            const SizedBox(height: 15),
            
            // List of Topics within this Domain
            ...domain.topics.asMap().entries.map((topicEntry) {
              return _buildTopicCard(domain, topicEntry.key, topicEntry.value);
            }).toList(),
            
            // Add Topic Button for this specific domain
            Center(
              child: TextButton.icon(
                onPressed: () => _addTopic(domain),
                icon: const Icon(Icons.add_circle, size: 18),
                label: Text('Add Topic to ${domain.domainTitle.isNotEmpty ? domain.domainTitle : 'this Domain'}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _revalidateFreeTopics(); 
    
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Course (Nested)')),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24.0),
                children: <Widget>[
                  // --- Static Course Details ---
                  TextFormField(decoration: const InputDecoration(labelText: 'Course Title', border: OutlineInputBorder()), onSaved: (value) => _title = value ?? '', validator: (value) => value!.isEmpty ? 'Title cannot be empty.' : null),
                  const SizedBox(height: 16),
                  TextFormField(decoration: const InputDecoration(labelText: 'Description (Course Overview)', border: OutlineInputBorder()), keyboardType: TextInputType.multiline, maxLines: 3, onSaved: (value) => _description = value ?? '', validator: (value) => value!.length < 20 ? 'Description is too short.' : null),
                  const SizedBox(height: 16),
                  TextFormField(decoration: const InputDecoration(labelText: 'Base Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number, onSaved: (value) => _baseFee = double.tryParse(value ?? '0.0') ?? 0.0, validator: (value) => value == null || double.tryParse(value) == null ? 'Enter a valid number.' : null),
                  const SizedBox(height: 16),
                  TextFormField(decoration: const InputDecoration(labelText: 'Duration (e.g., 8 Weeks)', border: OutlineInputBorder()), onSaved: (value) => _duration = value ?? ''),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Course Level', border: OutlineInputBorder()),
                    value: _level,
                    items: ['Beginner', 'Intermediate', 'Advanced'].map((label) => DropdownMenuItem(child: Text(label), value: label)).toList(),
                    onChanged: (value) { setState(() { _level = value!; }); },
                    onSaved: (value) => _level = value ?? 'Beginner',
                  ),
                  const SizedBox(height: 30),
                  
                  // --- Dynamic Domain List ---
                  const Text('📚 Course Domains / Modules', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                  const Divider(),
                  
                  ..._domains.asMap().entries.map((domainEntry) {
                    return _buildDomainCard(domainEntry.key, domainEntry.value);
                  }).toList(),
                  
                  // --- Add Domain Button ---
                  ElevatedButton.icon(
                    onPressed: _addDomain,
                    icon: const Icon(Icons.add),
                    label: const Text('Add New Domain / Module'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
            
            // --- Submit Button Section (Fixed at Bottom) ---
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _saveCourse,
                      icon: const Icon(Icons.save),
                      label: const Text('SAVE ENTIRE COURSE', style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}