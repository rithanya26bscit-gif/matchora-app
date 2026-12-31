import 'package:material_ui/material_ui.dart';

class _ArrangementPuzzle {
  const _ArrangementPuzzle({
    required this.hint,
    required this.correctWords,
    required this.shuffledWords,
  });

  final String hint;
  final List<String> correctWords;
  final List<String> shuffledWords;
}

class SentenceArrangementScreen extends StatefulWidget {
  const SentenceArrangementScreen({super.key});

  @override
  State<SentenceArrangementScreen> createState() => _SentenceArrangementScreenState();
}

class _SentenceArrangementScreenState extends State<SentenceArrangementScreen> {
  static const List<_ArrangementPuzzle> _puzzles = [
    _ArrangementPuzzle(
      hint: 'Daily practice habit',
      correctWords: ['I', 'practice', 'English', 'every', 'morning.'],
      shuffledWords: ['every', 'English', 'I', 'morning.', 'practice'],
    ),
    _ArrangementPuzzle(
      hint: 'Polite request',
      correctWords: ['Could', 'you', 'please', 'repeat', 'that?'],
      shuffledWords: ['repeat', 'you', 'that?', 'Could', 'please'],
    ),
    _ArrangementPuzzle(
      hint: 'Building confidence',
      correctWords: ['Reading', 'short', 'stories', 'improves', 'vocabulary.'],
      shuffledWords: ['improves', 'stories', 'vocabulary.', 'Reading', 'short'],
    ),
    _ArrangementPuzzle(
      hint: 'Sharing an opinion',
      correctWords: ['In', 'my', 'opinion,', 'teamwork', 'matters.'],
      shuffledWords: ['matters.', 'opinion,', 'teamwork', 'my', 'In'],
    ),
  ];

  int _index = 0;
  int _score = 0;
  final List<int> _selectedOrder = [];
  bool? _isCorrect;
  bool _finished = false;

  void _toggleWord(int shuffledIndex) {
    if (_isCorrect != null) return;
    setState(() {
      if (_selectedOrder.contains(shuffledIndex)) {
        _selectedOrder.remove(shuffledIndex);
      } else {
        _selectedOrder.add(shuffledIndex);
      }
    });
  }

  void _clearSelection() {
    if (_isCorrect != null) return;
    setState(_selectedOrder.clear);
  }

  void _check() {
    final puzzle = _puzzles[_index];
    if (_selectedOrder.length != puzzle.shuffledWords.length) return;
    final built = _selectedOrder.map((i) => puzzle.shuffledWords[i]).toList();
    final correct = built.join(' ') == puzzle.correctWords.join(' ');
    setState(() {
      _isCorrect = correct;
      if (correct) _score++;
    });
  }

  void _next() {
    setState(() {
      _selectedOrder.clear();
      _isCorrect = null;
      if (_index + 1 >= _puzzles.length) {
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
      _selectedOrder.clear();
      _isCorrect = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sentence Arrangement'),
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
          Chip(label: Text('Score: $_score / ${_puzzles.length}')),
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
                      'All Done!',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You arranged $_score out of ${_puzzles.length} sentences correctly.',
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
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
                final full = _selectedOrder.length == puzzle.shuffledWords.length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Sentence ${_index + 1} / ${_puzzles.length} · Hint: ${puzzle.hint}',
                      style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: colors.surfaceContainerHigh,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 84),
                        padding: const EdgeInsets.all(16),
                        child: _selectedOrder.isEmpty
                            ? Center(
                                child: Text(
                                  'Tap the words below in the correct order',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _selectedOrder
                                    .map(
                                      (i) => InputChip(
                                        label: Text(puzzle.shuffledWords[i]),
                                        onDeleted: answered ? null : () => _toggleWord(i),
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < puzzle.shuffledWords.length; i++)
                          ChoiceChip(
                            label: Text(puzzle.shuffledWords[i]),
                            selected: _selectedOrder.contains(i),
                            onSelected: answered ? null : (_) => _toggleWord(i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (!answered)
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: _selectedOrder.isEmpty ? null : _clearSelection,
                            icon: const Icon(Icons.clear_rounded),
                            label: const Text('Clear'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: full ? _check : null,
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Check Sentence'),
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
                                ? 'Correct! "${puzzle.correctWords.join(' ')}"'
                                : 'Correct order: "${puzzle.correctWords.join(' ')}"',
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
                          _index + 1 >= _puzzles.length ? 'See Results' : 'Next Sentence',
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
