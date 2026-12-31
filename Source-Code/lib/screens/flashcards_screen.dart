import 'package:material_ui/material_ui.dart';

import '../models/flashcard.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  static const _topics = ['All', 'Daily', 'Work', 'Travel', 'Academic'];

  String _selectedTopic = 'All';
  int _currentIndex = 0;
  bool _showBack = false;

  final List<VocabularyFlashcard> _cards = [
    const VocabularyFlashcard(
      word: 'Resilient',
      meaning: 'Able to recover quickly from difficulties.',
      example: 'She stayed resilient after facing a tough setback.',
      topic: 'Daily',
    ),
    const VocabularyFlashcard(
      word: 'Collaborate',
      meaning: 'To work jointly with others on a task or project.',
      example: 'Our design and engineering teams collaborate every week.',
      topic: 'Work',
    ),
    const VocabularyFlashcard(
      word: 'Itinerary',
      meaning: 'A planned route or schedule for a journey.',
      example: 'I printed our travel itinerary before heading to the airport.',
      topic: 'Travel',
    ),
    const VocabularyFlashcard(
      word: 'Synthesize',
      meaning: 'To combine ideas or information into a coherent whole.',
      example: 'Her essay synthesizes three different research studies.',
      topic: 'Academic',
    ),
    const VocabularyFlashcard(
      word: 'Articulate',
      meaning: 'Able to express thoughts clearly and effectively.',
      example: 'He gave an articulate summary during the meeting.',
      topic: 'Work',
    ),
    const VocabularyFlashcard(
      word: 'Gratitude',
      meaning: 'The feeling of being thankful and appreciative.',
      example: 'Writing down three moments of gratitude improves your mood.',
      topic: 'Daily',
    ),
  ];

  List<VocabularyFlashcard> get _filteredCards {
    if (_selectedTopic == 'All') return _cards;
    return _cards.where((c) => c.topic == _selectedTopic).toList();
  }

  void _selectTopic(String topic) {
    setState(() {
      _selectedTopic = topic;
      _currentIndex = 0;
      _showBack = false;
    });
  }

  void _markMastered(VocabularyFlashcard card, bool mastered) {
    final idx = _cards.indexOf(card);
    if (idx == -1) return;
    setState(() {
      _cards[idx] = card.copyWith(mastered: mastered);
      _showBack = false;
      if (_filteredCards.isNotEmpty) {
        _currentIndex = (_currentIndex + 1) % _filteredCards.length;
      }
    });
  }

  void _move(int delta) {
    final list = _filteredCards;
    if (list.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex + delta + list.length) % list.length;
      _showBack = false;
    });
  }

  Future<void> _showAddCardDialog() async {
    final wordCtrl = TextEditingController();
    final meaningCtrl = TextEditingController();
    final exampleCtrl = TextEditingController();
    var topic = 'Daily';

    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Flashcard'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: wordCtrl,
                  decoration: const InputDecoration(labelText: 'Word'),
                ),
                TextField(
                  controller: meaningCtrl,
                  decoration: const InputDecoration(labelText: 'Meaning'),
                ),
                TextField(
                  controller: exampleCtrl,
                  decoration: const InputDecoration(labelText: 'Example sentence'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: topic,
                  items: _topics
                      .where((t) => t != 'All')
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) topic = v;
                  },
                  decoration: const InputDecoration(labelText: 'Topic'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (added == true &&
        wordCtrl.text.trim().isNotEmpty &&
        meaningCtrl.text.trim().isNotEmpty) {
      setState(() {
        _cards.insert(
          0,
          VocabularyFlashcard(
            word: wordCtrl.text.trim(),
            meaning: meaningCtrl.text.trim(),
            example: exampleCtrl.text.trim().isEmpty
                ? 'Practice using "${wordCtrl.text.trim()}" in a sentence today.'
                : exampleCtrl.text.trim(),
            topic: topic,
          ),
        );
        _selectedTopic = 'All';
        _currentIndex = 0;
        _showBack = false;
      });
    }

    wordCtrl.dispose();
    meaningCtrl.dispose();
    exampleCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final deck = _filteredCards;
    final masteredCount = _cards.where((c) => c.mastered).length;
    final progress = _cards.isEmpty ? 0.0 : masteredCount / _cards.length;

    final current = deck.isEmpty ? null : deck[_currentIndex % deck.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Flashcards'),
        actions: [
          IconButton(
            tooltip: 'Add custom flashcard',
            onPressed: _showAddCardDialog,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            '$masteredCount of ${_cards.length} words mastered',
            style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _topics.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final topic = _topics[index];
                return ChoiceChip(
                  label: Text(topic),
                  selected: _selectedTopic == topic,
                  onSelected: (_) => _selectTopic(topic),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          if (current == null)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No flashcards in this topic yet. Tap + to add one.'),
              ),
            )
          else ...[
            GestureDetector(
              onTap: () => setState(() => _showBack = !_showBack),
              child: Card(
                color: _showBack
                    ? colors.primaryContainer.withOpacity(0.55)
                    : colors.surfaceContainerHigh,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 220),
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        current.topic.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!_showBack) ...[
                        Text(
                          current.word,
                          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tap to reveal meaning',
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ] else ...[
                        Text(
                          current.meaning,
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '"${current.example}"',
                          style: textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.outlined(
                  tooltip: 'Previous card',
                  onPressed: () => _move(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Text(
                  '${(_currentIndex % deck.length) + 1} / ${deck.length}',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                IconButton.outlined(
                  tooltip: 'Next card',
                  onPressed: () => _move(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _markMastered(current, false),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Review Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _markMastered(current, true),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Mastered'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
