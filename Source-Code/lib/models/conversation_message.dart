class PracticeScenario {
  const PracticeScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.greeting,
    required this.starterPrompts,
  });

  final String id;
  final String title;
  final String subtitle;
  final String greeting;
  final List<String> starterPrompts;
}

class ConversationFeedback {
  const ConversationFeedback({
    required this.tip,
    this.correction,
    this.vocabulary,
  });

  final String tip;
  final String? correction;
  final String? vocabulary;
}

class ConversationMessage {
  const ConversationMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.feedback,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final ConversationFeedback? feedback;
}
