import 'package:material_ui/material_ui.dart';

class _FormationRound {
  const _FormationRound({
    required this.root,
    required this.meaning,
    required this.prefixes,
    required this.suffixes,
    required this.validWords,
  });

  final String root;
  final String meaning;
  final List<String> prefixes;
  final List<String> suffixes;
  final Map<String, String> validWords;
}

class WordFormationScreen extends StatefulWidget {
  const WordFormationScreen({super.key});

  @override
  State<WordFormationScreen> createState() => _WordFormationScreenState();
}

class _WordFormationScreenState extends State<WordFormationScreen> {
  static const List<_FormationRound> _rounds = [
    _FormationRound(
      root: 'act',
      meaning: 'to do something',
      prefixes: ['re', 'in', 'inter'],
      suffixes: ['ion', 'ive', 'or'],
      validWords: {
        'action': 'the process of doing something',
        'active': 'engaging in physical or mental activity',
        'actor': 'a person who acts in a play or movie',
        'react': 'to respond to something',
        'interact': 'to communicate or work together',
      },
    ),
    _FormationRound(
      root: 'care',
      meaning: 'attention or concern',
      prefixes: ['un'],
      suffixes: ['ful', 'less', 'ing'],
      validWords: {
        'careful': 'making sure to avoid danger or mistakes',
        'careless': 'not giving enough attention or thought',
        'caring': 'displaying kindness and concern for others',
      },
    ),
    _FormationRound(
      root: 'create',
      meaning: 'to bring something into existence',
      prefixes: ['re'],
      suffixes: ['ion', 'ive', 'or'],
      validWords: {
        'creation': 'the act of making something new',
        'creative': 'having original and imaginative ideas',
        'creator': 'a person who creates something',
        'recreate': 'to make something again',
      },
    ),
    _FormationRound(
      root: 'help',
      meaning: 'to assist or make easier',
      prefixes: ['un'],
      suffixes: ['ful', 'less', 'er'],
      validWords: {
        'helpful': 'giving or ready to give help',
        'helpless': 'unable to defend or help oneself',
        'helper': 'a person who helps someone else',
      },
    ),
  ];

  int _roundIndex = 0;
  String _selectedPrefix = '';
  String _selectedSuffix = '';
  final Set<String> _found = {};
  int _totalScore = 0;
  String? _statusMessage;
  bool _statusIsGood = true;

  void _checkWord() {
    final round = _rounds[_roundIndex];
    var built = '$_selectedPrefix${round.root}';
    if (_selectedSuffix.isNotEmpty) {
      if (round.root.endsWith('e') &&
          (_selectedSuffix.startsWith('i') || _selectedSuffix.startsWith('o'))) {
        built = '${built.substring(0, built.length - 1)}$_selectedSuffix';
      } else {
        built = '$built$_selectedSuffix';
      }
    }

    if (built == round.root) {
      setState(() {
        _statusMessage = 'Pick a prefix or suffix first to form a new word.';
        _statusIsGood = false;
      });
      return;
    }

    if (_found.contains(built)) {
      setState(() {
        _statusMessage = 'You already found "$built"!';
        _statusIsGood = false;
      });
      return;
    }

    final meaning = round.validWords[built];
    if (meaning != null) {
      setState(() {
        _found.add(built);
        _totalScore += 10;
        _statusMessage = 'Great! "$built" — $meaning (+10 pts)';
        _statusIsGood = true;
        _selectedPrefix = '';
        _selectedSuffix = '';
      });
    } else {
      setState(() {
        _statusMessage = '"$built" is not in this round\'s target list. Try another combo!';
        _statusIsGood = false;
      });
    }
  }

  void _nextRound() {
    setState(() {
      _roundIndex = (_roundIndex + 1) % _rounds.length;
      _found.clear();
      _selectedPrefix = '';
      _selectedSuffix = '';
      _statusMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final round = _rounds[_roundIndex];
    final preview = _selectedPrefix.isEmpty && _selectedSuffix.isEmpty
        ? round.root
        : '${_selectedPrefix.isEmpty ? '' : '$_selectedPrefix-'}${round.root}${_selectedSuffix.isEmpty ? '' : '-$_selectedSuffix'}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Formation Challenge'),
        actions: [
          IconButton(
            tooltip: 'Next root word',
            onPressed: _nextRound,
            icon: const Icon(Icons.skip_next_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Chip(label: Text('Points: $_totalScore')),
              const SizedBox(width: 8),
              Chip(label: Text('Found: ${_found.length} / ${round.validWords.length}')),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: colors.primaryContainer.withOpacity(0.5),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'ROOT WORD ${_roundIndex + 1} / ${_rounds.length}',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    preview.toUpperCase(),
                    style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Base meaning: ${round.meaning}',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Prefix (optional)', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('None'),
                selected: _selectedPrefix.isEmpty,
                onSelected: (_) => setState(() => _selectedPrefix = ''),
              ),
              ...round.prefixes.map(
                (p) => ChoiceChip(
                  label: Text('$p-'),
                  selected: _selectedPrefix == p,
                  onSelected: (_) => setState(() => _selectedPrefix = p),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Suffix (optional)', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('None'),
                selected: _selectedSuffix.isEmpty,
                onSelected: (_) => setState(() => _selectedSuffix = ''),
              ),
              ...round.suffixes.map(
                (s) => ChoiceChip(
                  label: Text('-$s'),
                  selected: _selectedSuffix == s,
                  onSelected: (_) => setState(() => _selectedSuffix = s),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _checkWord,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Form Word'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: _nextRound,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next'),
              ),
            ],
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 14),
            Card(
              color: (_statusIsGood ? Colors.green : colors.error).withOpacity(0.14),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  _statusMessage!,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _statusIsGood ? Colors.green.shade800 : colors.error,
                  ),
                ),
              ),
            ),
          ],
          if (_found.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Words Discovered', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _found.map((w) => Chip(label: Text(w))).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
