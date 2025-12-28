// lib/pages/admin/update_course_screen.dart (Final Version with Batch Management)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/topic_input_model.dart';
import '../../services/domain_input_model.dart';
import 'manage_batches_screen.dart'; // NEW IMPORT for Batch Management List

class UpdateCourseScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;

  const UpdateCourseScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<UpdateCourseScreen> createState() => _UpdateCourseScreenState();
}

class _UpdateCourseScreenState extends State<UpdateCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Course properties
  String _title = '';
  String _description = '';
  double _baseFee = 0.0;
  String _duration = '';
  String _level = 'Beginner';
  bool _isLoading = true; // Start loading data
  
  // Dynamic Domains and Topics
  List<DomainInput> _domains = []; 
  int _totalFreeTopics = 0; 

  @override
  void initState() {
    super.initState();
    _fetchCourseData();
  }

  // --- Data Fetching Logic (READ - ULTRA SAFE VERSION) ---
  Future<void> _fetchCourseData() async {
    try {
      final doc = await _db.collection('courses').doc(widget.courseId).get();
      if (!doc.exists) {
        throw Exception("Course not found.");
      }
      
      final data = doc.data()!;
      
      final List<DomainInput> tempDomains = [];
      final domainListRaw = data['domains'];

      if (domainListRaw is List) {
          for (var domainMapRaw in domainListRaw) {
              if (domainMapRaw is Map<String, dynamic>) {
                  final domainTitle = domainMapRaw['domainTitle'] as String? ?? 'New Domain';
                  final domainInput = DomainInput(domainTitle: domainTitle);
                  
                  final List<TopicInput> tempTopics = [];
                  final topicListRaw = domainMapRaw['topics'];
                  
                  if (topicListRaw is List) {
                      for (var topicMapRaw in topicListRaw) {
                          if (topicMapRaw is Map<String, dynamic>) {
                              // Safely extract topic fields
                              final String title = topicMapRaw['title'] as String? ?? '';
                              final String content = topicMapRaw['content'] as String? ?? '';
                              final String syntax = topicMapRaw['syntax'] as String? ?? '';
                              final int order = (topicMapRaw['order'] as num?)?.toInt() ?? 0;
                              final bool isFree = topicMapRaw['isFree'] as bool? ?? false;
                              
                              final topicInput = TopicInput(
                                order: order,
                                isFree: isFree,
                                title: title,
                                content: content,
                                syntax: syntax,
                              );
                              tempTopics.add(topicInput);
                          }
                      }
                  }
                  
                  domainInput.topics = tempTopics;
                  tempDomains.add(domainInput);
              }
          }
      }

      setState(() {
        _title = data['title'] as String? ?? '';
        _description = data['description'] as String? ?? '';
        _baseFee = (data['baseFee'] as num?)?.toDouble() ?? 0.0;
        _duration = data['duration'] as String? ?? '';
        _level = data['level'] as String? ?? 'Beginner';
        _domains = tempDomains.isNotEmpty ? tempDomains : [DomainInput(domainTitle: 'New Domain')];
        _isLoading = false;
        _revalidateFreeTopics(); 
      });

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading course: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  // --- Domain and Topic Management Logic ---

  void _addDomain() {
    setState(() {
      _domains.add(DomainInput(domainTitle: 'New Domain ${_domains.length + 1}'));
    });
  }

  void _removeDomain(int index) {
    if (_domains.length > 1) {
      setState(() {
        _domains.removeAt(index);
        _revalidateFreeTopics();
      });
    }
  }

  void _addTopic(DomainInput domain) {
    setState(() {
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
        for (int i = 0; i < domain.topics.length; i++) {
          domain.topics[i].order = i + 1;
        }
        _revalidateFreeTopics();
      });
    }
  }
  
  void _revalidateFreeTopics() {
    _totalFreeTopics = 0;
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

  // --- Firestore Update Logic (UPDATE) ---
  Future<void> _updateCourse() async {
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
      // Keep other fields like enrolledStudents untouched via SetOptions(merge: true)
    };

    try {
      await _db.collection('courses').doc(widget.courseId).set(courseData, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Course "${_title}" updated successfully!')),
        );
        Navigator.of(context).pop(); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update course: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- UI Helper Widgets ---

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

            TextFormField(
              initialValue: topic.title,
              decoration: const InputDecoration(labelText: 'Topic Title', border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
              onChanged: (value) => topic.title = value,
              validator: (value) => value!.isEmpty ? 'Title required.' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              initialValue: topic.content,
              decoration: const InputDecoration(labelText: 'Full Description / Theory (Supports Paragraphs)', border: OutlineInputBorder(), alignLabelWithHint: true),
              keyboardType: TextInputType.multiline, maxLines: null, minLines: 3,
              onChanged: (value) => topic.content = value,
              validator: (value) => value!.isEmpty ? 'Content required.' : null,
            ),
            const SizedBox(height: 12),
            
            TextFormField(
              initialValue: topic.syntax,
              decoration: const InputDecoration(labelText: 'Syntax / Code Snippet (Optional)', border: OutlineInputBorder(), alignLabelWithHint: true),
              keyboardType: TextInputType.multiline, maxLines: null, minLines: 2,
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
    if (!_isLoading) {
      _revalidateFreeTopics(); // Final visual check
    }

    return Scaffold(
      appBar: AppBar(title: Text('Manage Course: ${widget.courseTitle}')),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(value: null))
        : Form(
        key: _formKey,
        child: Column(
          children: [
            // --- New Batch Management and Save Buttons ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
              ),
              child: Column(
                children: [
                   // 1. Manage Batches Button (Navigation to the batch list screen)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ManageBatchesScreen(
                            courseId: widget.courseId,
                            courseTitle: widget.courseTitle,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.group_add),
                    label: const Text('MANAGE/ADD BATCHES', style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 45),
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // 2. Save Course Structure Button
                  ElevatedButton.icon(
                    onPressed: _updateCourse, 
                    icon: const Icon(Icons.save),
                    label: const Text('SAVE COURSE STRUCTURE', style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 45),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            
            // --- Course Structure Editor (Main Body) ---
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24.0),
                children: <Widget>[
                  // Static course detail fields
                  TextFormField(initialValue: _title, decoration: const InputDecoration(labelText: 'Course Title', border: OutlineInputBorder()), onSaved: (value) => _title = value ?? '', validator: (value) => value!.isEmpty ? 'Title cannot be empty.' : null),
                  const SizedBox(height: 16),
                  TextFormField(initialValue: _description, decoration: const InputDecoration(labelText: 'Description (Course Overview)', border: OutlineInputBorder()), keyboardType: TextInputType.multiline, maxLines: 3, onSaved: (value) => _description = value ?? '', validator: (value) => value!.length < 20 ? 'Description is too short.' : null),
                  const SizedBox(height: 16),
                  TextFormField(initialValue: _baseFee.toString(), decoration: const InputDecoration(labelText: 'Base Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number, onSaved: (value) => _baseFee = double.tryParse(value ?? '0.0') ?? 0.0, validator: (value) => value == null || double.tryParse(value) == null ? 'Enter a valid number.' : null),
                  const SizedBox(height: 16),
                  TextFormField(initialValue: _duration, decoration: const InputDecoration(labelText: 'Duration (e.g., 8 Weeks)', border: OutlineInputBorder()), onSaved: (value) => _duration = value ?? ''),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Course Level', border: OutlineInputBorder()), value: _level, items: ['Beginner', 'Intermediate', 'Advanced'].map((label) => DropdownMenuItem(child: Text(label), value: label)).toList(), onChanged: (value) { setState(() { _level = value!; }); }, onSaved: (value) => _level = value ?? 'Beginner',),
                  const SizedBox(height: 30),
                  
                  // Dynamic Domain List
                  const Text('📚 Course Domains / Modules', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                  const Divider(),
                  
                  ..._domains.asMap().entries.map((domainEntry) {
                    return _buildDomainCard(domainEntry.key, domainEntry.value);
                  }).toList(),
                  
                  // Add Domain Button
                  ElevatedButton.icon(onPressed: _addDomain, icon: const Icon(Icons.add), label: const Text('Add New Domain / Module'), style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white)),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}