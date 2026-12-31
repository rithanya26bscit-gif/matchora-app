import '../models/conversation_message.dart';

class CoachReply {
  const CoachReply({
    required this.text,
    required this.feedback,
    required this.suggestions,
  });

  final String text;
  final ConversationFeedback feedback;
  final List<String> suggestions;
}

class EnglishCoachService {
  const EnglishCoachService();

  static const List<PracticeScenario> scenarios = [
    PracticeScenario(
      id: 'daily',
      title: 'Daily Chat',
      subtitle: 'Casual everyday English',
      greeting: 'Hey! How is your day going so far? Tell me one thing you did today.',
      starterPrompts: [
        'My day is going well, I worked on a project.',
        'I feel a bit tired today.',
        'I went for a walk in the morning.',
      ],
    ),
    PracticeScenario(
      id: 'interview',
      title: 'Job Interview',
      subtitle: 'Professional speaking',
      greeting: 'Welcome! Thanks for joining today. Could you tell me a little about yourself?',
      starterPrompts: [
        'I am a software developer who loves solving problems.',
        'I have experience working in teams and building apps.',
        'My biggest strength is staying calm under pressure.',
      ],
    ),
    PracticeScenario(
      id: 'travel',
      title: 'Travel',
      subtitle: 'Airport & directions',
      greeting: 'Good morning! May I see your passport and boarding pass, please?',
      starterPrompts: [
        'Sure, here is my passport and ticket.',
        'Excuse me, where is gate B12?',
        'How long does it take to get to the city center?',
      ],
    ),
    PracticeScenario(
      id: 'restaurant',
      title: 'Restaurant',
      subtitle: 'Ordering & polite requests',
      greeting: 'Welcome in! Can I get you started with something to drink?',
      starterPrompts: [
        'I would like a glass of water, please.',
        'Could I see the menu, please?',
        'What do you recommend for lunch?',
      ],
    ),
  ];

  CoachReply generateReply({
    required PracticeScenario scenario,
    required String userText,
    required int turnCount,
  }) {
    final lower = userText.trim().toLowerCase();
    final feedback = _analyzeMessage(userText, lower);
    final reply = _buildContextualReply(scenario.id, lower, turnCount);
    final suggestions = _buildSuggestions(scenario.id, turnCount);

    return CoachReply(
      text: reply,
      feedback: feedback,
      suggestions: suggestions,
    );
  }

  ConversationFeedback _analyzeMessage(String original, String lower) {
    final words = original.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    String? correction;
    if (RegExp(r'\bi am go\b').hasMatch(lower)) {
      correction = 'Try "I am going" instead of "I am go".';
    } else if (RegExp(r'\bdidn\'t went\b').hasMatch(lower)) {
      correction = 'Use the base verb after "didn\'t": "didn\'t go".';
    } else if (RegExp(r'\bi very like\b').hasMatch(lower)) {
      correction = 'Try "I really like" instead of "I very like".';
    } else if (RegExp(r'\bi have (\d+) years\b').hasMatch(lower)) {
      correction = 'In English, say "I am [age] years old" instead of "I have [age] years".';
    } else if (words.length >= 2 && original == original.toLowerCase()) {
      correction = 'Remember to capitalize the first letter and the pronoun "I".';
    }

    String tip;
    if (words.length < 4) {
      tip = 'Good start! Try answering with a full sentence to build fluency.';
    } else if (lower.contains('because') || lower.contains('so') || lower.contains('however')) {
      tip = 'Nice use of linking words — that makes your English sound more natural.';
    } else if (lower.endsWith('?')) {
      tip = 'Great question! Asking follow-up questions keeps a conversation flowing.';
    } else {
      tip = 'Clear sentence! You can add a reason using "because" or an example next.';
    }

    String? vocabulary;
    if (lower.contains('good') || lower.contains('nice')) {
      vocabulary = 'Upgrade: try "great", "wonderful", or "rewarding".';
    } else if (lower.contains('tired')) {
      vocabulary = 'Upgrade: try "exhausted", "worn out", or "drained".';
    } else if (lower.contains('work') || lower.contains('job')) {
      vocabulary = 'Phrase: "collaborate on a project" or "meet a deadline".';
    } else if (lower.contains('food') || lower.contains('lunch') || lower.contains('dinner')) {
      vocabulary = 'Phrase: "I\'m in the mood for..." or "That sounds delicious".';
    }

    return ConversationFeedback(
      tip: tip,
      correction: correction,
      vocabulary: vocabulary,
    );
  }

  String _buildContextualReply(String scenarioId, String lower, int turnCount) {
    if (lower.contains('?')) {
      switch (scenarioId) {
        case 'travel':
          return 'Gate B12 is just past security on your left, about a five-minute walk. Do you have any bags to check in?';
        case 'restaurant':
          return 'Today\'s special is grilled herb chicken with roasted vegetables. Would you like to try that, or something lighter?';
        case 'interview':
          return 'Great question! Our team values clear communication and curiosity. What kind of team environment helps you do your best work?';
        default:
          return 'That\'s a good question! I\'m doing well, thanks for asking. What are you looking forward to most this week?';
      }
    }

    switch (scenarioId) {
      case 'interview':
        const prompts = [
          'That sounds impressive. Can you share an example of a challenge you solved recently?',
          'Thank you for explaining that clearly. Why are you interested in this role?',
          'Great answer! How do you usually prioritize tasks when you have multiple deadlines?',
        ];
        return prompts[turnCount % prompts.length];
      case 'travel':
        const prompts = [
          'Everything looks good here. Would you prefer a window seat or an aisle seat?',
          'Your flight boards in 45 minutes at Gate B12. Do you need help finding anything in the terminal?',
          'Have a wonderful flight! Is there anything else I can assist you with today?',
        ];
        return prompts[turnCount % prompts.length];
      case 'restaurant':
        const prompts = [
          'Of course! I\'ll bring that right away. Are you ready to order your main course?',
          'Wonderful choice. Would you like any sides or appetizers with that?',
          'Sounds great! I\'ll put that order in now. Can I get you anything else while you wait?',
        ];
        return prompts[turnCount % prompts.length];
      default:
        const prompts = [
          'That sounds interesting! How did you feel about how it went?',
          'I see! What do you usually like to do after that to relax?',
          'Nice! Do you have any fun plans for the rest of the day?',
        ];
        return prompts[turnCount % prompts.length];
    }
  }

  List<String> _buildSuggestions(String scenarioId, int turnCount) {
    switch (scenarioId) {
      case 'interview':
        return [
          'Recently, I fixed a difficult bug by breaking it into smaller steps.',
          'I am excited to learn new skills and contribute to the team.',
          'I usually make a short priority list every morning.',
        ];
      case 'travel':
        return [
          'I would prefer a window seat, please.',
          'Thank you, where can I buy a bottle of water?',
          'No, that is everything. Thank you very much!',
        ];
      case 'restaurant':
        return [
          'I would like to order the grilled chicken, please.',
          'Could I have a side salad as well?',
          'That will be all for now, thank you.',
        ];
      default:
        return [
          'It went really well because I stayed focused.',
          'I like listening to music or reading a book.',
          'I plan to meet a friend for coffee later.',
        ];
    }
  }
}
