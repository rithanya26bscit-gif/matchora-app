import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MistakeLogItem {
  const _MistakeLogItem({
    required this.category,
    required this.mistake,
    required this.correction,
    required this.note,
  });

  final String category;
  final String mistake;
  final String correction;
  final String note;

  Map<String, String> toJson() => {
        'category': category,
        'mistake': mistake,
        'correction': correction,
        'note': note,
      };

  factory _MistakeLogItem.fromJson(Map<String, dynamic> json) => _MistakeLogItem(
        category: (json['category'] ?? 'Grammar').toString(),
        mistake: (json['mistake'] ?? '').toString(),
        correction: (json['correction'] ?? '').toString(),
        note: (json['note'] ?? '').toString(),
      );
}

class MistakeHistoryScreen extends StatefulWidget {
  const MistakeHistoryScreen({super.key});

  @override
  State<MistakeHistoryScreen> createState() => _MistakeHistoryScreenState();
}

class _MistakeHistoryScreenState extends State<MistakeHistoryScreen> {
  static const _storageKey = 'mistake_history_log';
  static const _categories = ['All', 'Grammar', 'Spelling', 'Vocabulary'];

  List<_MistakeLogItem> _items = [];
  String _selectedCategory = 'All';
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<_MistakeLogItem> loaded;
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      loaded = decoded
          .whereType<Map<String, dynamic>>()
          .map(_MistakeLogItem.fromJson)
          .toList();
    } else {
      loaded = const [
        _MistakeLogItem(
          category: 'Grammar',
          mistake: "She don't like coffee.",
          correction: "She doesn't like coffee.",
          note: 'Use "doesn\'t" with he/she/it.',
        ),
        _MistakeLogItem(
          category: 'Spelling',
          mistake: 'Resilent',
          correction: 'Resilient',
          note: 'Remember the "i" after "l".',
        ),
        _MistakeLogItem(
          category: 'Vocabulary',
          mistake: 'Make a homework',
          correction: 'Do homework',
          note: 'Common collocation: "do homework".',
        ),
      ];
    }
    if (!mounted) return;
    setState(() {
      _items = loaded;
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _addMistake() async {
    final mistakeCtrl = TextEditingController();
    final correctionCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var category = 'Grammar';

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log a Mistake'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: category,
                items: _categories
                    .where((c) => c != 'All')
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) category = v;
                },
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              TextField(
                controller: mistakeCtrl,
                decoration: const InputDecoration(labelText: 'What you wrote'),
              ),
              TextField(
                controller: correctionCtrl,
                decoration: const InputDecoration(labelText: 'Correct form'),
              ),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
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
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (ok == true &&
        mistakeCtrl.text.trim().isNotEmpty &&
        correctionCtrl.text.trim().isNotEmpty) {
      setState(() {
        _items.insert(
          0,
          _MistakeLogItem(
            category: category,
            mistake: mistakeCtrl.text.trim(),
            correction: correctionCtrl.text.trim(),
            note: noteCtrl.text.trim(),
          ),
        );
      });
      await _save();
    }

    mistakeCtrl.dispose();
    correctionCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _delete(_MistakeLogItem item) async {
    setState(() => _items.remove(item));
    await _save();
  }

  Future<void> _clearAll() async {
    setState(_items.clear);
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _selectedCategory == 'All'
        ? _items
        : _items.where((i) => i.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mistake History'),
        actions: [
          if (_items.isNotEmpty)
            IconButton(
              tooltip: 'Clear all',
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMistake,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Mistake'),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      return ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'No mistakes logged in this category.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                                  title: Text(
                                    item.correction,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(
                                        'Before: ${item.mistake}',
                                        style: TextStyle(color: colors.error),
                                      ),
                                      if (item.note.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          item.note,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Chip(
                                        label: Text(item.category),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Delete entry',
                                    onPressed: () => _delete(item),
                                    icon: const Icon(Icons.delete_outline_rounded),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
