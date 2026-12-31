import 'package:material_ui/material_ui.dart';

class _MistakeRound {
  const _MistakeRound({
    required this.words,
    required this.mistakeIndex,
    required this.correctedSentence,
    required this.explanation,
  });

  final List<String> words;
  final int mistakeIndex;
  final String correctedSentence;
  final String explanation;
}

class FindMistakeScreen extends StatefulWidget {
  const FindMistakeScreen({super.key});

  @override
  State<FindMistakeScreen> createState() => _FindMistakeScreenState();
}

class _FindMistakeScreenState extends State<FindMistakeScreen> {
  static const List<_MistakeRound> _rounds = [
    _MistakeRound(
      words: ['She', "don't", 'like', 'drinking', 'cold', 'coffee.'],
      mistakeIndex: 1,
      correctedSentence: "She doesn't like drinking cold coffee.",
      explanation: 'With "he/she/it", use "doesn\'t" instead of "don\'t".',
    ),
    _MistakeRound(
      words: ['I', 'have', 'went', 'to', 'the', 'library.'],
      mistakeIndex: 2,
      correctedSentence: 'I have gone to the library.',
      explanation: 'Use the past participle "gone" after "have", not "went".',
    ),
    _MistakeRound(
      words: ['He', 'is', 'more', 'taller', 'than', 'his', 'brother.'],
      mistakeIndex: 2,
      correctedSentence: 'He is taller than his brother.',
      explanation: 'Do not use "more" together with "-er" comparatives like "taller".',
    ),
    _MistakeRound(
      words: ['They', 'was', 'excited', 'about', 'the', 'trip.'],
      mistakeIndex: 1,
      correctedSentence: 'They were excited about the trip.',
      explanation: 'With plural subject "they", use "were" instead of "was".',
    ),
    _MistakeRound(
      words: ['I', 'very', 'like', 'reading', 'adventure', 'stories.'],
      mistakeIndex: 1,
      correctedSentence: 'I really like reading adventure stories.',
      explanation: 'Use "really" before verbs like "like", not "very".',
    ),
  ];

  int _index = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _finished = false;

  void _pick(int wordIndex) {
    if (_selectedIndex != null) return;
    final round = _rounds[_index];
    setState(() {
      _selectedIndex = wordIndex;
      if (wordIndex == round.mistakeIndex) _score++;
    });
  }

  void _next() {
    setState(() {
      _selectedIndex = null;
      if (_index + 1 >= _rounds.length) {
        _finished = true;
      } else {
        _index++;
      }
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selectedIndex = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find the Mistake'),
        actions: [
          IconButton(
            tooltip: 'Restart activity',
            onPressed: _restart,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Chip(label: Text('Score: $_score / ${_rounds.length}')),
          const SizedBox(height: 16),
          if (_finished)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events_rounded, size: 48, color: colors.primary),
                    const SizedBox(height: 12),
                    Text(
                      'Activity Complete!',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You spotted $_score out of ${_rounds.length} mistakes.',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _restart,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Play Again'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            LinearProgressIndicator(
              value: (_index + 1) / _rounds.length,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final round = _rounds[_index];
                final answered = _selectedIndex != null;
                final correct = _selectedIndex == round.mistakeIndex;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Sentence ${_index + 1} / ${_rounds.length} · Tap the incorrect word',
                      style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      color: colors.surfaceContainerHigh,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 10,
                          children: [
                            for (var i = 0; i < round.words.length; i++)
                              ActionChip(
                                label: Text(
                                  round.words[i],
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                                backgroundColor: !answered
                                    ? null
                                    : i == round.mistakeIndex
                                        ? Colors.green.withOpacity(0.22)
                                        : i == _selectedIndex
                                            ? colors.error.withOpacity(0.22)
                                            : null,
                                side: BorderSide(
                                  color: !answered
                                      ? colors.outline
                                      : i == round.mistakeIndex
                                          ? Colors.green
                                          : i == _selectedIndex
                                              ? colors.error
                                              : colors.outlineVariant,
                                ),
                                onPressed: answered ? null : () => _pick(i),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (answered) ...[
                      const SizedBox(height: 16),
                      Card(
                        color: (correct ? Colors.green : colors.error).withOpacity(0.14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                correct ? 'Spot on!' : 'Good try — the mistake was "${round.words[round.mistakeIndex]}".',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: correct ? Colors.green.shade800 : colors.error,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Correct: ${round.correctedSentence}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(round.explanation),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _next,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(
                          _index + 1 >= _rounds.length ? 'See Results' : 'Next Sentence',
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
