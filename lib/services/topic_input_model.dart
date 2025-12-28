// lib/services/topic_input_model.dart

class TopicInput {
  String title = '';
  String content = ''; 
  String syntax = '';  
  bool isFree = false; 
  int order = 0; 

  TopicInput({required this.order, this.isFree = false, this.title = '', this.content = '', this.syntax = ''});
  // Ensure the constructor signature matches this!
}