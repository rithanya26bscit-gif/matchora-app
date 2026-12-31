class VocabAnalysisResult {
  const VocabAnalysisResult({
    required this.cefrLevel,
    required this.score,
    required this.totalWords,
    required this.uniqueWords,
    required this.averageWordLength,
    required this.advancedWords,
    required this.intermediateWords,
    required this.recommendation,
  });

  final String cefrLevel;
  final int score;
  final int totalWords;
  final int uniqueWords;
  final double averageWordLength;
  final List<String> advancedWords;
  final List<String> intermediateWords;
  final String recommendation;
}

class VocabDifficultyService {
  const VocabDifficultyService();

  static const Set<String> _commonWords = {
    'the', 'be', 'to', 'of', 'and', 'a', 'in', 'that', 'have', 'i',
    'it', 'for', 'not', 'on', 'with', 'he', 'as', 'you', 'do', 'at',
    'this', 'but', 'his', 'by', 'from', 'they', 'we', 'say', 'her', 'she',
    'or', 'an', 'will', 'my', 'one', 'all', 'would', 'there', 'their', 'what',
    'so', 'up', 'out', 'if', 'about', 'who', 'get', 'which', 'go', 'me',
    'when', 'make', 'can', 'like', 'time', 'no', 'just', 'him', 'know', 'take',
    'is', 'are', 'was', 'were', 'very', 'good', 'day', 'new', 'work', 'life',
  };

  VocabAnalysisResult analyze(String input) {
    final matches = RegExp(r"[A-Za-z']+").allMatches(input);
    final words = matches
        .map((m) => m.group(0)!.toLowerCase().replaceAll("'", ''))
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.isEmpty) {
      return const VocabAnalysisResult(
        cefrLevel: '—',
        score: 0,
        totalWords: 0,
        uniqueWords: 0,
        averageWordLength: 0,
        advancedWords: [],
        intermediateWords: [],
        recommendation: 'Enter a word, sentence, or paragraph to analyze its difficulty.',
      );
    }

    final unique = words.toSet();
    final avgLen = words.fold<int>(0, (sum, w) => sum + w.length) / words.length;

    final advanced = <String>[];
    final intermediate = <String>[];
    var totalDifficulty = 0;

    for (final word in unique) {
      final syllables = _estimateSyllables(word);
      if (_commonWords.contains(word) || (word.length <= 4 && syllables <= 1)) {
        totalDifficulty += 15;
      } else if (word.length >= 9 || syllables >= 4) {
        advanced.add(word);
        totalDifficulty += 90;
      } else if (word.length >= 6 || syllables >= 3) {
        intermediate.add(word);
        totalDifficulty += 60;
      } else {
        totalDifficulty += 35;
      }
    }

    final score = (totalDifficulty / unique.length).round().clamp(0, 100);
    final level = switch (score) {
      < 25 => 'A1',
      < 40 => 'A2',
      < 55 => 'B1',
      < 70 => 'B2',
      < 85 => 'C1',
      _ => 'C2',
    };

    final recommendation = switch (level) {
      'A1' || 'A2' => 'Beginner-friendly vocabulary. Great for building confidence and daily fluency.',
      'B1' || 'B2' => 'Intermediate range. Practice using the highlighted words in full sentences.',
      _ => 'Advanced vocabulary! Review the complex terms and try adding them to your story generator.',
    };

    advanced.sort();
    intermediate.sort();

    return VocabAnalysisResult(
      cefrLevel: level,
      score: score,
      totalWords: words.length,
      uniqueWords: unique.length,
      averageWordLength: avgLen,
      advancedWords: advanced,
      intermediateWords: intermediate,
      recommendation: recommendation,
    );
  }

  int _estimateSyllables(String word) {
    final cleaned = word.replaceAll(RegExp(r'(?:[^laeiouy]es|ed|[^laeiouy]e)$'), '');
    final groups = RegExp(r'[aeiouy]{1,2}').allMatches(cleaned).length;
    return groups == 0 ? 1 : groups;
  }
}
