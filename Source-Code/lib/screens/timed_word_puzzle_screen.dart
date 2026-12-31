import 'dart:async';

import 'package:material_ui/material_ui.dart';

class _TimedWordClue {
  const _TimedWordClue({
    required this.word,
    required this.clue,
    required this.options,
  });

  final String word;
  final String clue;
  final List<String> options;
}

class TimedWordPuzzleScreen extends StatefulWidget {
  const TimedWordPuzzleScreen({super.key});

  @override
  State<TimedWordPuzzleScreen> createState() => _TimedWordPuzzleScreenState();
}

class _TimedWordPuzzleScreenState extends State<TimedWordPuzzleScreen> {
  static const int _totalSeconds = 30;
  static const List<_TimedWordClue> _clues = [
    _TimedWordClue(
      word: 'Resilient',
      clue: 'Able to recover quickly from difficulties.',
      options: ['Resilient', 'Fragile', 'Silent', 'Distant'],
    ),
    _TimedWordClue(
      word: 'Curious',
      clue: 'Eager to learn or know something new.',
      options: ['Bored', 'Curious', 'Sleepy', 'Crowded'],
    ),
    _TimedWordClue(
      word: 'Itinerary',
      clue: 'A planned route or schedule for a trip.',
      options: ['Recipe', 'Itinerary', 'Blanket', 'Horizon'],
    ),
    _TimedWordClue(
      word: 'Gratitude',
      clue: 'The feeling of being thankful.',
      options: ['Gratitude', 'Silence', 'Doubt', 'Hurry'],
    ),
    _TimedWordClue(
      word: 'Elaborate',
      clue: 'To explain something in more detail.',
      options: ['Ignore', 'Shrink', 'Elaborate', 'Forget'],
    ),
    _TimedWordClue(
      word: 'Articulate',
      clue: 'Able to express thoughts clearly.',
      options: ['Vague', 'Articulate', 'Sudden', 'Timid'],
    ),
  ];

  Timer? _timer;
  int _secondsLeft = _totalSeconds;
  int _index = 0;
  int _score = 0;
  bool _running = false;
  bool _finished = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = _totalSeconds;
      _index = 0;
      _score = 0;
      _running = true;
      _finished = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          _running = false;
          _finished = true;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _pick(String option) {
    if (!_running) return;
    final current = _clues[_index % _clues.length];
    setState(() {
      if (option == current.word) {
        _score++;
      }
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final current = _clues[_index % _clues.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timed Word Puzzle'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          if (!_running && !_finished)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.timer_outlined, size: 52, color: colors.primary),
                    const SizedBox(height: 12),
                    Text(
                      '30-Second Word Blitz',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Match as many words to their meanings as you can before time runs out.',
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _start,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start Timer'),
                    ),
                  ],
                ),
              ),
            )
          else if (_finished)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events_rounded, size: 52, color: colors.primary),
                    const SizedBox(height: 10),
                    Text(
                      "Time's Up!",
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You scored $_score points in $_totalSeconds seconds.',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _start,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Play Again'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Row(
              children: [
                Chip(
                  avatar: const Icon(Icons.timer, size: 18),
                  label: Text('${_secondsLeft}s'),
                ),
                const SizedBox(width: 8),
                Chip(label: Text('Score: $_score')),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: _secondsLeft / _totalSeconds,
              borderRadius: BorderRadius.circular(8),
              color: _secondsLeft <= 10 ? colors.error : colors.primary,
            ),
            const SizedBox(height: 18),
            Card(
              color: colors.primaryContainer.withOpacity(0.5),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Text(
                  current.clue,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final option in current.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  onPressed: () => _pick(option),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    option,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
