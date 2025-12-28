// lib/services/domain_input_model.dart (NEW FILE)

import 'topic_input_model.dart';

class DomainInput {
  String domainTitle = '';
  // List of topics nested inside this domain
  List<TopicInput> topics = [
    // Start every new domain with one default topic
    TopicInput(order: 1, isFree: false) 
  ];

  DomainInput({required this.domainTitle});
}