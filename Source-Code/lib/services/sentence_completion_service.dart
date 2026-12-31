class SentenceCompletion {
  const SentenceCompletion({
    required this.style,
    required this.text,
  });

  final String style;
  final String text;
}

class SentenceCompletionResult {
  const SentenceCompletionResult({
    required this.completions,
    required this.tip,
  });

  final List<SentenceCompletion> completions;
  final String tip;
}

class SentenceCompletionService {
  const SentenceCompletionService();

  static const List<String> starterPrompts = [
    'I am looking forward to',
    'Could you please help me',
    'In my opinion,',
    'Yesterday I decided to',
    'Thank you so much for',
  ];

  SentenceCompletionResult complete(String input) {
    final starter = input.trim();
    if (starter.isEmpty) {
      return const SentenceCompletionResult(
        completions: [],
        tip: 'Type the beginning of a sentence to generate natural completions.',
      );
    }

    final lower = starter.toLowerCase();

    if (lower.contains('looking forward to')) {
      return SentenceCompletionResult(
        completions: [
          SentenceCompletion(style: 'Natural', text: '$starter seeing you soon.'),
          SentenceCompletion(style: 'Professional', text: '$starter our upcoming meeting and collaboration.'),
          SentenceCompletion(style: 'Friendly', text: '$starter catching up over coffee this weekend!'),
        ],
        tip: 'Always follow "looking forward to" with a noun or -ing verb (e.g., "meeting", "hearing").',
      );
    }

    if (lower.contains('help me')) {
      return SentenceCompletionResult(
        completions: [
          SentenceCompletion(style: 'Natural', text: '$starter with this task when you have a moment?'),
          SentenceCompletion(style: 'Polite', text: '$starter review this document before tomorrow morning?'),
          SentenceCompletion(style: 'Clear', text: '$starter understand how this feature works?'),
        ],
        tip: 'Adding "when you have a moment" or "if possible" makes requests sound more polite.',
      );
    }

    if (lower.contains('in my opinion')) {
      return SentenceCompletionResult(
        completions: [
          SentenceCompletion(style: 'Natural', text: '$starter practicing a little every day makes the biggest difference.'),
          SentenceCompletion(style: 'Academic', text: '$starter a structured approach yields the most reliable results.'),
          SentenceCompletion(style: 'Friendly', text: '$starter trying something new is always worth it.'),
        ],
        tip: 'Follow "In my opinion," with a comma and a clear supporting reason using "because".',
      );
    }

    if (lower.contains('thank you')) {
      return SentenceCompletionResult(
        completions: [
          SentenceCompletion(style: 'Natural', text: '$starter your time and support.'),
          SentenceCompletion(style: 'Professional', text: '$starter your prompt response and helpful feedback.'),
          SentenceCompletion(style: 'Warm', text: '$starter always being so kind and encouraging!'),
        ],
        tip: 'Follow "thank you for" with a noun or -ing verb (e.g., "helping", "your patience").',
      );
    }

    return SentenceCompletionResult(
      completions: [
        SentenceCompletion(style: 'Natural', text: '$starter because it felt like the right next step.'),
        SentenceCompletion(style: 'Professional', text: '$starter in order to achieve a clear and lasting outcome.'),
        SentenceCompletion(style: 'Expressive', text: '$starter and honestly, it turned out even better than expected!'),
      ],
      tip: 'Try adding a reason ("because..."), purpose ("to..."), or example ("for instance...") to complete your thought.',
    );
  }
}
