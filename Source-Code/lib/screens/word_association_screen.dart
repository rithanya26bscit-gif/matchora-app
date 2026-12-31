import 'package:material_ui/material_ui.dart';

class _AssociationRound {
  const _AssociationRound({
    required this.category,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String category;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class WordAssociationScreen extends StatefulWidget {
  const WordAssociationScreen({super.key});

  @override
  State<WordAssociationScreen> createState() => _WordAssociationScreenState();
}

class _WordAssociationScreenState extends State<WordAssociationScreen> {
  static const List<_AssociationRound> _rounds = [
    _AssociationRound(
      category: 'Synonym',
      prompt: 'Resilient',
      options: ['Fragile', 'Adaptable', 'Silent', 'Distant'],
      correctIndex: 1,
      explanation: 'Resilient means able to recover and adapt after difficulty.',
    ),
    _AssociationRound(
      category: 'Collocation',
      prompt: 'Make a ___',
      options: ['Homework', 'Mistake', 'Coffee shop', 'Weather'],
      correctIndex: 1,
      explanation: 'In natural English, we say "make a mistake" (not "do a mistake").',
    ),
    _AssociationRound(
      category: 'Antonym',
      prompt: 'Generous',
      options: ['Kind', 'Selfish', 'Helpful', 'Bright'],
      correctIndex: 1,
      explanation: 'The opposite of generous is selfish.',
    ),
    _AssociationRound(
      category: 'Context',
      prompt: 'Itinerary',
      options: ['Airport schedule', 'Kitchen recipe', 'Music album', 'Sports rule'],
      correctIndex: 0,
      explanation: 'An itinerary is a planned route or schedule for a trip.',
    ),
    _AssociationRound(
      category: 'Synonym',
      prompt: 'Articulate',
      options: ['Confusing', 'Eloquent', 'Crowded', 'Sudden'],
      correctIndex: 1,
      explanation: 'Articulate and eloquent both describe clear, expressive speech.',
    ),
    _AssociationRound(
      category: 'Collocation',
      prompt: 'Pay ___',
      options: ['Attention', 'Friendship', 'Hobby', 'Dinner'],
      correctIndex: 0,
      explanation: 'We commonly pair "pay" with "attention" in everyday English.',
    ),
  ];

  int _roundIndex = 0;
  int _score = 0;
  int _streak = 0;
  int? _selectedIndex;
  bool _finished = false;

  void _choose(int index) {
    if (_selectedIndex != null) return;
    final round = _rounds[_roundIndex];
    final isCorrect = index == round.correctIndex;
    setState(() {
      _selectedIndex = index;
      if (isCorrect) {
        _score++;
        _streak++;
      } else {
        _streak = 0;
      }
    });
  }

  void _next() {
    setState(() {
      if (_roundIndex + 1 >= _rounds.length) {
        _finished = true;
      } else {
        _roundIndex++;
        _selectedIndex = null;
      }
    });
  }

  void _restart() {
    setState(() {
      _roundIndex = 0;
      _score = 0;
      _streak = 0;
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
        title: const Text('Word Association Game'),
        actions: [
          IconButton(
            tooltip: 'Restart game',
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
              Chip(label: Text('Score: $_score / ${_rounds.length}')),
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
                      'Round Complete!',
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You scored $_score out of ${_rounds.length}.',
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
              value: (_roundIndex + 1) / _rounds.length,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final round = _rounds[_roundIndex];
                final answered = _selectedIndex != null;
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
                              '${round.category.toUpperCase()} · ROUND ${_roundIndex + 1}/${_rounds.length}',
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              round.prompt,
                              style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < round.options.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OutlinedButton(
                          onPressed: answered ? null : () => _choose(i),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            backgroundColor: !answered
                                ? null
                                : i == round.correctIndex
                                    ? Colors.green.withOpacity(0.18)
                                    : i == _selectedIndex
                                        ? colors.error.withOpacity(0.18)
                                        : null,
                            side: BorderSide(
                              color: !answered
                                  ? colors.outline
                                  : i == round.correctIndex
                                      ? Colors.green
                                      : i == _selectedIndex
                                          ? colors.error
                                          : colors.outlineVariant,
                            ),
                          ),
                          child: Text(
                            round.options[i],
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    if (answered) ...[
                      const SizedBox(height: 8),
                      Card(
                        color: colors.secondaryContainer.withOpacity(0.55),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            round.explanation,
                            style: TextStyle(color: colors.onSecondaryContainer),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _next,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(
                          _roundIndex + 1 >= _rounds.length ? 'See Results' : 'Next Round',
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
