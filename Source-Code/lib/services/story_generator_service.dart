enum StoryGenre {
  adventure('Adventure'),
  sciFi('Sci-Fi'),
  mystery('Mystery'),
  everyday('Everyday');

  const StoryGenre(this.label);
  final String label;
}

enum StoryLength {
  short('Short'),
  medium('Medium');

  const StoryLength(this.label);
  final String label;
}

class GeneratedStory {
  const GeneratedStory({
    required this.title,
    required this.paragraphs,
    required this.usedWords,
    required this.genre,
  });

  final String title;
  final List<String> paragraphs;
  final List<String> usedWords;
  final StoryGenre genre;

  String get fullText => '$title\n\n${paragraphs.join('\n\n')}';
}

class StoryGeneratorService {
  const StoryGeneratorService();

  static const List<String> starterVocabulary = [
    'curious',
    'journey',
    'whisper',
    'discover',
    'horizon',
    'courage',
    'lantern',
    'echo',
  ];

  GeneratedStory generate({
    required List<String> vocabulary,
    required StoryGenre genre,
    required StoryLength length,
    int seed = 0,
  }) {
    final words = vocabulary
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty)
        .toSet()
        .toList();

    final used = words.isEmpty ? starterVocabulary.take(4).toList() : words;

    String pickWord(int index) => used[index % used.length];

    final title = switch (genre) {
      StoryGenre.adventure => 'The ${pickWord(0)} Beyond the Ridge',
      StoryGenre.sciFi => 'Signal from the ${pickWord(0)} Sector',
      StoryGenre.mystery => 'The Case of the ${pickWord(0)} Note',
      StoryGenre.everyday => 'A Small Lesson in ${pickWord(0)}',
    };

    final intro = switch (genre) {
      StoryGenre.adventure =>
        'Before dawn, Maya packed her compass and thought about ${pickWord(0)}. She knew this path would test her patience, yet every step felt like a fresh beginning.',
      StoryGenre.sciFi =>
        'Aboard the orbital station, Commander Leo adjusted the scanner and noticed a strange pattern linked to ${pickWord(0)}. The crew waited quietly for his next decision.',
      StoryGenre.mystery =>
        'On a rainy Tuesday evening, Inspector Rao found a folded paper near the library desk. Written in fading ink was a single clue about ${pickWord(0)}.',
      StoryGenre.everyday =>
        'On her way home from class, Anya noticed how a quiet afternoon could turn meaningful because of ${pickWord(0)}. She smiled and slowed her pace.',
    };

    final wovenSentences = <String>[];
    for (var i = 0; i < used.length; i++) {
      final word = used[i];
      wovenSentences.add(_sentenceFor(genre, word, i + seed));
    }

    final middle = wovenSentences.join(' ');

    final closing = switch (genre) {
      StoryGenre.adventure =>
        'By sunset, Maya looked back across the valley. She had learned more than any map could teach, carrying every lesson forward for the next chapter.',
      StoryGenre.sciFi =>
        'As the stars drifted past the viewport, Leo logged the final entry. Whatever waited further out in space, they were finally ready to meet it.',
      StoryGenre.mystery =>
        'When the pieces finally clicked together, Rao closed the notebook with a satisfied sigh. The truth had been hiding in plain sight all along.',
      StoryGenre.everyday =>
        'Later that night, Anya wrote the new words in her journal. Remembering them felt effortless now that they belonged to a story of her own.',
    };

    final paragraphs = <String>[
      intro,
      middle,
      if (length == StoryLength.medium)
        switch (genre) {
          StoryGenre.adventure =>
            'Along the winding trail, the wind shifted and reminded her to stay observant. Even unfamiliar places feel welcoming once you pay attention to the small details.',
          StoryGenre.sciFi =>
            'The ship hummed softly as the navigation computer recalculated. Technology made the crossing possible, but curiosity gave the mission its real purpose.',
          StoryGenre.mystery =>
            'Every witness remembered a slightly different version of the evening. Sorting fact from assumption took calm focus and careful questions.',
          StoryGenre.everyday =>
            'She shared the story with a friend over warm tea, laughing at how small moments often become the ones we remember most clearly.',
        },
      closing,
    ];

    return GeneratedStory(
      title: _titleCase(title),
      paragraphs: paragraphs,
      usedWords: used,
      genre: genre,
    );
  }

  String _sentenceFor(StoryGenre genre, String word, int variant) {
    final v = variant % 3;
    return switch (genre) {
      StoryGenre.adventure => switch (v) {
        0 => 'She relied on $word when the trail split unexpectedly.',
        1 => 'In the distance, $word seemed to guide her toward higher ground.',
        _ => 'Each traveler before her had left a reminder of $word on the stone markers.',
      },
      StoryGenre.sciFi => switch (v) {
        0 => 'The onboard AI flagged $word as a key detail in the transmission.',
        1 => 'Sensors around the airlock pulsed softly whenever $word appeared in the log.',
        _ => 'She realized that understanding $word might unlock the next star gate.',
      },
      StoryGenre.mystery => switch (v) {
        0 => 'Nobody in the hallway could explain why $word mattered so much.',
        1 => 'A second look at the ledger revealed a connection to $word.',
        _ => 'With $word in mind, the timeline finally began to make sense.',
      },
      StoryGenre.everyday => switch (v) {
        0 => 'She paused to notice how naturally $word fit into the conversation.',
        1 => 'A passing neighbor even brought up $word while waiting at the crosswalk.',
        _ => 'By practicing $word out loud, the phrase started to feel completely familiar.',
      },
    };
  }

  String _titleCase(String input) {
    return input
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
