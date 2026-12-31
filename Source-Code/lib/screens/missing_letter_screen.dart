import 'package:material_ui/material_ui.dart';

class _MissingLetterPuzzle {
  const _MissingLetterPuzzle({
    required this.masked,
    required this.answer,
    required this.fullWord,
    required this.clue,
    required this.options,
  });

  final String masked;
  final String answer;
  final String fullWord;
  final String clue;
  final List<String> options;
}

class MissingLetterScreen extends StatefulWidget {
  const MissingLetterScreen({super.key});

  @override
  State<MissingLetterScreen> createState() => _MissingLetterScreenState();
}

class _MissingLetterScreenState extends State<MissingLetterScreen> {
  static const List<_MissingLetterPuzzle> _puzzles = [
    _MissingLetterPuzzle(
      masked: 'R _ s i l i e n t',
      answer: 'e',
      fullWord: 'Resilient',
      clue: 'Able to recover quickly from difficulties.',
      options: ['a', 'e', 'i', 'o'],
    ),
    _MissingLetterPuzzle(
      masked: 'C u r _ o u s',
      answer: 'i',
      fullWord: 'Curious',
      clue: 'Eager to learn or know something new.',
      options: ['e', 'i', 'o', 'u'],
    ),
    _MissingLetterPuzzle(
      masked: 'A r t _ c u l a t e',
      answer: 'i',
      fullWord: 'Articulate',
      clue: 'Able to express thoughts clearly and effectively.',
      options: ['a', 'e', 'i', 'u'],
    ),
    _MissingLetterPuzzle(
      masked: 'G r a t _ t u d e',
      answer: 'i',
      fullWord: 'Gratitude',
      clue: 'The feeling of being thankful and appreciative.',
      options: ['a', 'e', 'i', 'o'],
    ),
    _MissingLetterPuzzle(
      masked: 'M o m _ n t u m',
      answer: 'e',
      fullWord: 'Momentum',
      clue: 'Strength gained as something keeps moving forward.',
      options: ['a', 'e', 'i', 'u'],
    ),
    _MissingLetterPuzzle(
      masked: 'J _ u r n e y',
      answer: 'o',
      fullWord: 'Journey',
      clue: 'An act of traveling from one place to another.',
      options: ['a', 'e', 'o', 'u'],
    ),
  ];

  int _index = 0;
  int _score = 0;
  int _streak = 0;
  String? _selected;
  bool _finished = false;

  void _pick(String letter) {
    if (_selected != null) return;
    final puzzle = _puzzles[_index];
    final correct = letter == puzzle.answer;
    setState(() {
      _selected = letter;
      if (correct) {
        _score++;
        _streak++;
      } else {
        _streak = 0;
      }
    });
  }

  void _next() {
    setState(() {
      if (_index + 1 >= _puzzles.length) {
        _finished = true;
      } else {
        _index++;
        _selected = null;
      }
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _streak = 0;
      _selected = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Missing Letter Challenge'),
        actions: [
          IconButton(
            tooltip: 'Restart challenge',
            onPressed: _restart,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Chip(label: Text('Score: $_score / ${_puzzles.length}')),
              const SizedBox(width: 8),
              Chip(label: Text('Streak: $_streak')),
            ],
          ),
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
                      'Challenge Complete!',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You spelled $_score out of ${_puzzles.length} correctly.',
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
              value: (_index + 1) / _puzzles.length,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final puzzle = _puzzles[_index];
                final answered = _selected != null;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      color: colors.primaryContainer.withOpacity(0.5),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              'WORD ${_index + 1} / ${_puzzles.length}',
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              answered ? puzzle.fullWord : puzzle.masked,
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              puzzle.clue,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: puzzle.options.map((letter) {
                        final isCorrect = letter == puzzle.answer;
                        final isSelected = letter == _selected;
                        return SizedBox(
                          width: 72,
                          height: 56,
                          child: OutlinedButton(
                            onPressed: answered ? null : () => _pick(letter),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: !answered
                                  ? null
                                  : isCorrect
                                      ? Colors.green.withOpacity(0.2)
                                      : isSelected
                                          ? colors.error.withOpacity(0.2)
                                          : null,
                              side: BorderSide(
                                color: !answered
                                    ? colors.outline
                                    : isCorrect
                                        ? Colors.green
                                        : isSelected
                                            ? colors.error
                                            : colors.outlineVariant,
                              ),
                            ),
                            child: Text(
                              letter.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (answered) ...[
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _next,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(
                          _index + 1 >= _puzzles.length ? 'See Results' : 'Next Word',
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
