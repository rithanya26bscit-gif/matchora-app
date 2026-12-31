enum WritingTone {
  professional('Professional'),
  casual('Casual'),
  friendly('Friendly'),
  academic('Academic');

  const WritingTone(this.label);
  final String label;
}

class WritingReviewResult {
  const WritingReviewResult({
    required this.improvedText,
    required this.suggestions,
    required this.wordCount,
    required this.sentenceCount,
  });

  final String improvedText;
  final List<String> suggestions;
  final int wordCount;
  final int sentenceCount;
}

class WritingAssistantService {
  const WritingAssistantService();

  WritingReviewResult review({
    required String input,
    required WritingTone tone,
  }) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const WritingReviewResult(
        improvedText: '',
        suggestions: ['Type or paste a sentence to receive feedback and a rewrite.'],
        wordCount: 0,
        sentenceCount: 0,
      );
    }

    final suggestions = <String>[];
    var text = trimmed.replaceAll(RegExp(r'\s+'), ' ');

    if (RegExp(r'\bi\b').hasMatch(text)) {
      text = text.replaceAll(RegExp(r'\bi\b'), 'I');
      suggestions.add('Capitalized the pronoun "I".');
    }

    if (text[0] == text[0].toLowerCase()) {
      text = '${text[0].toUpperCase()}${text.substring(1)}';
      suggestions.add('Capitalized the first letter of the sentence.');
    }

    final lower = text.toLowerCase();
    if (lower.contains('very good')) {
      text = text.replaceAll(RegExp('very good', caseSensitive: false), 'excellent');
      suggestions.add('Replaced "very good" with the stronger word "excellent".');
    }
    if (lower.contains('very bad')) {
      text = text.replaceAll(RegExp('very bad', caseSensitive: false), 'poor');
      suggestions.add('Replaced "very bad" with "poor" for clearer tone.');
    }
    if (lower.contains('a lot of')) {
      if (tone == WritingTone.professional || tone == WritingTone.academic) {
        text = text.replaceAll(RegExp('a lot of', caseSensitive: false), 'numerous');
        suggestions.add('Swapped "a lot of" for "numerous" to match the selected tone.');
      }
    }
    if (lower.contains('gonna')) {
      text = text.replaceAll(RegExp('gonna', caseSensitive: false), 'going to');
      suggestions.add('Expanded informal "gonna" to "going to".');
    }
    if (lower.contains('wanna')) {
      text = text.replaceAll(RegExp('wanna', caseSensitive: false), 'want to');
      suggestions.add('Expanded informal "wanna" to "want to".');
    }

    if (!RegExp(r'[.!?]$').hasMatch(text)) {
      text = '$text.';
      suggestions.add('Added ending punctuation.');
    }

    text = switch (tone) {
      WritingTone.professional => text,
      WritingTone.friendly =>
        lower.startsWith('hi') || lower.startsWith('hello') ? text : 'Hi! $text',
      WritingTone.casual =>
        text.replaceAll(RegExp(r'\bdo not\b', caseSensitive: false), "don't"),
      WritingTone.academic =>
        text.replaceAll(RegExp(r"\bdon't\b", caseSensitive: false), 'do not'),
    };

    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final sentences = text
        .split(RegExp(r'[.!?]+'))
        .where((s) => s.trim().isNotEmpty)
        .length;

    if (words > 28 && sentences == 1) {
      suggestions.add('Consider splitting this long sentence into two shorter ones for clarity.');
    }

    if (suggestions.isEmpty) {
      suggestions.add('Your writing looks clear and well-structured for this tone!');
    }

    return WritingReviewResult(
      improvedText: text,
      suggestions: suggestions,
      wordCount: words,
      sentenceCount: sentences,
    );
  }
}
