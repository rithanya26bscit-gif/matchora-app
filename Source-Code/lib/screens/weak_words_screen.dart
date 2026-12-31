import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _WeakWordEntry {
  const _WeakWordEntry({
    required this.word,
    required this.misses,
    required this.hits,
  });

  final String word;
  final int misses;
  final int hits;

  int get score {
    final total = misses + hits;
    if (total == 0) return 50;
    return ((hits / total) * 100).round();
  }

  String get status {
    if (score < 50) return 'Needs Work';
    if (score < 80) return 'Improving';
    return 'Strong';
  }

  Map<String, dynamic> toJson() => {
        'word': word,
        'misses': misses,
        'hits': hits,
      };

  factory _WeakWordEntry.fromJson(Map<String, dynamic> json) => _WeakWordEntry(
        word: (json['word'] ?? '').toString(),
        misses: (json['misses'] as num?)?.toInt() ?? 0,
        hits: (json['hits'] as num?)?.toInt() ?? 0,
      );
}

class WeakWordsScreen extends StatefulWidget {
  const WeakWordsScreen({super.key});

  @override
  State<WeakWordsScreen> createState() => _WeakWordsScreenState();
}

class _WeakWordsScreenState extends State<WeakWordsScreen> {
  static const _storageKey = 'weak_words_tracker';
  List<_WeakWordEntry> _entries = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<_WeakWordEntry> items;
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      items = decoded
          .whereType<Map<String, dynamic>>()
          .map(_WeakWordEntry.fromJson)
          .toList();
    } else {
      items = const [
        _WeakWordEntry(word: 'Resilient', misses: 3, hits: 1),
        _WeakWordEntry(word: 'Perspective', misses: 2, hits: 2),
        _WeakWordEntry(word: 'Articulate', misses: 1, hits: 3),
      ];
    }
    if (!mounted) return;
    setState(() {
      _entries = items..sort((a, b) => a.score.compareTo(b.score));
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _record(_WeakWordEntry entry, {required bool correct}) async {
    final idx = _entries.indexOf(entry);
    if (idx == -1) return;
    setState(() {
      _entries[idx] = _WeakWordEntry(
        word: entry.word,
        misses: entry.misses + (correct ? 0 : 1),
        hits: entry.hits + (correct ? 1 : 0),
      );
      _entries.sort((a, b) => a.score.compareTo(b.score));
    });
    await _save();
  }

  Future<void> _addWord() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Track a Weak Word'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Word'),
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
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      setState(() {
        _entries.insert(
          0,
          _WeakWordEntry(word: ctrl.text.trim(), misses: 1, hits: 0),
        );
        _entries.sort((a, b) => a.score.compareTo(b.score));
      });
      await _save();
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final weakCount = _entries.where((e) => e.score < 50).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weak Word Identifier'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addWord,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Track Word'),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
              children: [
                Card(
                  color: colors.errorContainer.withOpacity(0.55),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      weakCount == 0
                          ? 'No weak words right now — great consistency!'
                          : '$weakCount word${weakCount == 1 ? '' : 's'} need extra review. Focus on the top items first.',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (final entry in _entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.word,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Chip(
                                  label: Text('${entry.status} · ${entry.score}%'),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: entry.score / 100,
                              borderRadius: BorderRadius.circular(8),
                              color: entry.score < 50
                                  ? colors.error
                                  : entry.score < 80
                                      ? Colors.orange
                                      : Colors.green,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  'Hits: ${entry.hits} · Misses: ${entry.misses}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: () => _record(entry, correct: false),
                                  icon: Icon(Icons.close_rounded, size: 18, color: colors.error),
                                  label: Text('Missed', style: TextStyle(color: colors.error)),
                                ),
                                TextButton.icon(
                                  onPressed: () => _record(entry, correct: true),
                                  icon: const Icon(Icons.check_rounded, size: 18, color: Colors.green),
                                  label: const Text('Got It', style: TextStyle(color: Colors.green)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
