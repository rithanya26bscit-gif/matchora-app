import 'dart:math';

import 'package:material_ui/material_ui.dart';

class _ScramblePuzzle {
  const _ScramblePuzzle({
    required this.answer,
    required this.clue,
  });

  final String answer;
  final String clue;
}

class WordScrambleScreen extends StatefulWidget {
  const WordScrambleScreen({super.key});

  @override
  State<WordScrambleScreen> createState() => _WordScrambleScreenState();
}

class _WordScrambleScreenState extends State<WordScrambleScreen> {
  static const List<_ScramblePuzzle> _puzzles = [
    _ScramblePuzzle(
      answer: 'journey',
      clue: 'An act of traveling from one place to another.',
    ),
    _ScramblePuzzle(
      answer: 'courage',
      clue: 'Strength to face something difficult or scary.',
    ),
    _ScramblePuzzle(
      answer: 'horizon',
      clue: 'The line where the earth appears to meet the sky.',
    ),
    _ScramblePuzzle(
      answer: 'lantern',
      clue: 'A portable light with a protective cover.',
    ),
    _ScramblePuzzle(
      answer: 'whisper',
      clue: 'To speak very softly using the breath.',
    ),
    _ScramblePuzzle(
      answer: 'discover',
      clue: 'To find or learn something for the first time.',
    ),
  ];

  final _controller = TextEditingController();
  final _random = Random();
  int _index = 0;
  int _score = 0;
  int _streak = 0;
  bool _showHint = false;
  bool? _isCorrect;
  bool _finished = false;
  late List<String> _scrambledLetters;

  @override
  void initState() {
    super.initState();
    _scrambledLetters = _shuffleWord(_puzzles[_index].answer);
  }

  List<String> _shuffleWord(String word) {
    final chars = word.toUpperCase().split('');
    if (chars.length <= 1) return chars;
    final original = chars.join();
    for (var attempt = 0; attempt < 10; attempt++) {
      chars.shuffle(_random);
      if (chars.join() != original) break;
    }
    return chars;
  }

  void _reshuffle() {
    setState(() {
      _scrambledLetters = _shuffleWord(_puzzles[_index].answer);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    if (_isCorrect != null) return;
    final guess = _controller.text.trim().toLowerCase();
    if (guess.isEmpty) return;

    final correct = guess == _puzzles[_index].answer;
    setState(() {
      _isCorrect = correct;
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
      _controller.clear();
      _showHint = false;
      _isCorrect = null;
      if (_index + 1 >= _puzzles.length) {
        _finished = true;
      } else {
        _index++;
        _scrambledLetters = _shuffleWord(_puzzles[_index].answer);
      }
    });
  }

  void _restart() {
    setState(() {
      _controller.clear();
      _index = 0;
      _score = 0;
      _streak = 0;
      _showHint = false;
      _isCorrect = null;
      _finished = false;
      _scrambledLetters = _shuffleWord(_puzzles[_index].answer);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Scramble Puzzle'),
        actions: [
          IconButton(
            tooltip: 'Restart puzzle',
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
                      'Puzzle Complete!',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You unscrambled $_score out of ${_puzzles.length} words.',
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
                final answered = _isCorrect != null;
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
                              answered ? puzzle.answer.toUpperCase() : _scrambledLetters.join(' '),
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.0,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (!answered) ...[
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: _reshuffle,
                                icon: const Icon(Icons.shuffle_rounded, size: 18),
                                label: const Text('Reshuffle'),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              puzzle.clue,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_showHint && !answered) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Hint: Starts with "${puzzle.answer[0].toUpperCase()}" (${puzzle.answer.length} letters)',
                                style: textTheme.labelMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _controller,
                      enabled: !answered,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _check(),
                      decoration: InputDecoration(
                        hintText: 'Type the unscrambled word...',
                        filled: true,
                        fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!answered)
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => setState(() => _showHint = true),
                            icon: const Icon(Icons.lightbulb_outline),
                            label: const Text('Hint'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _check,
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Check Answer'),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      Card(
                        color: (_isCorrect! ? Colors.green : colors.error).withOpacity(0.14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            _isCorrect!
                                ? 'Correct! Great job unscrambling "${puzzle.answer}".'
                                : 'Not quite — the correct word is "${puzzle.answer}".',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: _isCorrect! ? Colors.green.shade800 : colors.error,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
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
