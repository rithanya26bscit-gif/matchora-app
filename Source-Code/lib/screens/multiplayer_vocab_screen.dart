import 'package:material_ui/material_ui.dart';

class _ChallengeQuestion {
  const _ChallengeQuestion({
    required this.word,
    required this.options,
    required this.correctIndex,
  });

  final String word;
  final List<String> options;
  final int correctIndex;
}

class MultiplayerVocabScreen extends StatefulWidget {
  const MultiplayerVocabScreen({super.key});

  @override
  State<MultiplayerVocabScreen> createState() => _MultiplayerVocabScreenState();
}

class _MultiplayerVocabScreenState extends State<MultiplayerVocabScreen> {
  static const List<_ChallengeQuestion> _questions = [
    _ChallengeQuestion(
      word: 'Resilient',
      options: ['Quick to recover', 'Very quiet', 'Hard to see', 'Always late'],
      correctIndex: 0,
    ),
    _ChallengeQuestion(
      word: 'Articulate',
      options: ['Expresses clearly', 'Feels sleepy', 'Forgets easily', 'Moves slowly'],
      correctIndex: 0,
    ),
    _ChallengeQuestion(
      word: 'Itinerary',
      options: ['Travel schedule', 'Grocery list', 'Weather report', 'Song lyric'],
      correctIndex: 0,
    ),
    _ChallengeQuestion(
      word: 'Gratitude',
      options: ['Thankfulness', 'Confusion', 'Impatience', 'Silence'],
      correctIndex: 0,
    ),
    _ChallengeQuestion(
      word: 'Momentum',
      options: ['Forward drive', 'Heavy rain', 'Soft whisper', 'Deep sleep'],
      correctIndex: 0,
    ),
    _ChallengeQuestion(
      word: 'Elaborate',
      options: ['Explain in detail', 'Hide away', 'Speak loudly', 'Rush through'],
      correctIndex: 0,
    ),
  ];

  String _p1Name = 'Player 1';
  String _p2Name = 'Player 2';
  int _p1Score = 0;
  int _p2Score = 0;
  int _questionIndex = 0;
  int _activePlayer = 0; // 0 = P1, 1 = P2
  int? _selectedOption;
  bool _finished = false;

  void _answer(int optionIndex) {
    if (_selectedOption != null) return;
    final correct = optionIndex == _questions[_questionIndex].correctIndex;
    setState(() {
      _selectedOption = optionIndex;
      if (correct) {
        if (_activePlayer == 0) {
          _p1Score++;
        } else {
          _p2Score++;
        }
      }
    });
  }

  void _nextTurn() {
    setState(() {
      _selectedOption = null;
      if (_questionIndex + 1 >= _questions.length) {
        _finished = true;
      } else {
        _questionIndex++;
        _activePlayer = _activePlayer == 0 ? 1 : 0;
      }
    });
  }

  void _rematch() {
    setState(() {
      _p1Score = 0;
      _p2Score = 0;
      _questionIndex = 0;
      _activePlayer = 0;
      _selectedOption = null;
      _finished = false;
    });
  }

  Future<void> _editNames() async {
    final c1 = TextEditingController(text: _p1Name);
    final c2 = TextEditingController(text: _p2Name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Player Names'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: c1, decoration: const InputDecoration(labelText: 'Player 1')),
            TextField(controller: c2, decoration: const InputDecoration(labelText: 'Player 2')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        if (c1.text.trim().isNotEmpty) _p1Name = c1.text.trim();
        if (c2.text.trim().isNotEmpty) _p2Name = c2.text.trim();
      });
    }
    c1.dispose();
    c2.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final activeName = _activePlayer == 0 ? _p1Name : _p2Name;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multiplayer Challenge'),
        actions: [
          IconButton(
            tooltip: 'Edit player names',
            onPressed: _editNames,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Restart match',
            onPressed: _rematch,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: _ScoreTile(
                  name: _p1Name,
                  score: _p1Score,
                  active: !_finished && _activePlayer == 0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ScoreTile(
                  name: _p2Name,
                  score: _p2Score,
                  active: !_finished && _activePlayer == 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (_finished)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events_rounded, size: 52, color: colors.primary),
                    const SizedBox(height: 10),
                    Text(
                      _p1Score == _p2Score
                          ? "It's a Draw!"
                          : _p1Score > _p2Score
                              ? '$_p1Name Wins!'
                              : '$_p2Name Wins!',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$_p1Name: $_p1Score  ·  $_p2Name: $_p2Score',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _rematch,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Rematch'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            LinearProgressIndicator(
              value: (_questionIndex + 1) / _questions.length,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 14),
            Builder(
              builder: (context) {
                final q = _questions[_questionIndex];
                final answered = _selectedOption != null;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      color: colors.primaryContainer.withOpacity(0.55),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          children: [
                            Text(
                              "$activeName's Turn · Round ${_questionIndex + 1}/${_questions.length}",
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              q.word,
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pick the best meaning',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < q.options.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OutlinedButton(
                          onPressed: answered ? null : () => _answer(i),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            backgroundColor: !answered
                                ? null
                                : i == q.correctIndex
                                    ? Colors.green.withOpacity(0.2)
                                    : i == _selectedOption
                                        ? colors.error.withOpacity(0.2)
                                        : null,
                            side: BorderSide(
                              color: !answered
                                  ? colors.outline
                                  : i == q.correctIndex
                                      ? Colors.green
                                      : i == _selectedOption
                                          ? colors.error
                                          : colors.outlineVariant,
                            ),
                          ),
                          child: Text(
                            q.options[i],
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    if (answered) ...[
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: _nextTurn,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(
                          _questionIndex + 1 >= _questions.length ? 'See Winner' : 'Next Turn',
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

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.name,
    required this.score,
    required this.active,
  });

  final String name;
  final int score;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: active ? colors.primaryContainer : colors.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          children: [
            Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: active ? colors.onPrimaryContainer : colors.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '$score',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: active ? colors.onPrimaryContainer : colors.onSurface,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
