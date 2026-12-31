class VocabularyFlashcard {
  const VocabularyFlashcard({
    required this.word,
    required this.meaning,
    required this.example,
    required this.topic,
    this.mastered = false,
  });

  final String word;
  final String meaning;
  final String example;
  final String topic;
  final bool mastered;

  VocabularyFlashcard copyWith({bool? mastered}) {
    return VocabularyFlashcard(
      word: word,
      meaning: meaning,
      example: example,
      topic: topic,
      mastered: mastered ?? this.mastered,
    );
  }
}
