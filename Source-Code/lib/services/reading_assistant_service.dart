class ReadingAnalysisResult {
  const ReadingAnalysisResult({
    required this.summary,
    required this.keyPoints,
    required this.readingTimeMinutes,
    required this.wordCount,
    required this.sentenceCount,
    required this.comprehensionQuestion,
  });

  final String summary;
  final List<String> keyPoints;
  final int readingTimeMinutes;
  final int wordCount;
  final int sentenceCount;
  final String comprehensionQuestion;
}

class ReadingAssistantService {
  const ReadingAssistantService();

  static const String samplePassage =
      'Consistent daily reading is one of the most effective ways to improve English fluency. '
      'When learners read short articles every day, they naturally absorb new vocabulary and sentence patterns in context. '
      'Instead of stopping at every unfamiliar word, try guessing the meaning from the surrounding sentence first. '
      'Finally, summarizing what you just read in your own words strengthens both memory and speaking confidence.';

  static const Set<String> _stopWords = {
    'the', 'and', 'for', 'that', 'with', 'this', 'from', 'have', 'been',
    'were', 'your', 'they', 'their', 'what', 'when', 'where', 'which',
    'about', 'into', 'more', 'some', 'such', 'than', 'then', 'very',
    'will', 'would', 'could', 'should', 'also', 'just', 'most', 'only',
  };

  ReadingAnalysisResult analyze(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const ReadingAnalysisResult(
        summary: '',
        keyPoints: [],
        readingTimeMinutes: 0,
        wordCount: 0,
        sentenceCount: 0,
        comprehensionQuestion: 'Paste an article or paragraph to generate a summary.',
      );
    }

    final sentences = trimmed
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final words = RegExp(r"[A-Za-z']+")
        .allMatches(trimmed)
        .map((m) => m.group(0)!)
        .toList();

    final readingMinutes = (words.length / 200).ceil().clamp(1, 999);

    final summary = sentences.length <= 2
        ? sentences.join(' ')
        : '${sentences.first} ${sentences.last}';

    final freq = <String, int>{};
    for (final raw in words) {
      final w = raw.toLowerCase().replaceAll("'", '');
      if (w.length < 5 || _stopWords.contains(w)) continue;
      freq[w] = (freq[w] ?? 0) + 1;
    }

    final sortedKeys = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final keyPoints = sortedKeys.take(5).map((e) => e.key).toList();

    final topic = keyPoints.isNotEmpty ? keyPoints.first : 'this passage';
    final question =
        'In your own words, what is the main idea the author shares about "$topic"?';

    return ReadingAnalysisResult(
      summary: summary,
      keyPoints: keyPoints,
      readingTimeMinutes: readingMinutes,
      wordCount: words.length,
      sentenceCount: sentences.length,
      comprehensionQuestion: question,
    );
  }
}
