import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NotebookEntry {
  const _NotebookEntry({
    required this.word,
    required this.meaning,
    required this.example,
    this.isFavorite = false,
  });

  final String word;
  final String meaning;
  final String example;
  final bool isFavorite;

  _NotebookEntry copyWith({bool? isFavorite}) => _NotebookEntry(
        word: word,
        meaning: meaning,
        example: example,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  Map<String, dynamic> toJson() => {
        'word': word,
        'meaning': meaning,
        'example': example,
        'isFavorite': isFavorite,
      };

  factory _NotebookEntry.fromJson(Map<String, dynamic> json) => _NotebookEntry(
        word: (json['word'] ?? '').toString(),
        meaning: (json['meaning'] ?? '').toString(),
        example: (json['example'] ?? '').toString(),
        isFavorite: json['isFavorite'] == true,
      );
}

class VocabularyNotebookScreen extends StatefulWidget {
  const VocabularyNotebookScreen({super.key});

  @override
  State<VocabularyNotebookScreen> createState() => _VocabularyNotebookScreenState();
}

class _VocabularyNotebookScreenState extends State<VocabularyNotebookScreen> {
  static const _storageKey = 'personal_vocab_notebook';
  final _searchController = TextEditingController();

  List<_NotebookEntry> _entries = [];
  String _query = '';
  bool _favoritesOnly = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<_NotebookEntry> items = [];
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      items = decoded
          .whereType<Map<String, dynamic>>()
          .map(_NotebookEntry.fromJson)
          .toList();
    } else {
      items = const [
        _NotebookEntry(
          word: 'Resilient',
          meaning: 'Able to recover quickly from difficulties.',
          example: 'She stayed resilient through the busy week.',
        ),
        _NotebookEntry(
          word: 'Articulate',
          meaning: 'Able to express thoughts clearly and effectively.',
          example: 'He gave an articulate answer in class.',
        ),
      ];
    }
    if (!mounted) return;
    setState(() {
      _entries = items;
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

  Future<void> _addEntry() async {
    final wordCtrl = TextEditingController();
    final meaningCtrl = TextEditingController();
    final exampleCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Word to Notebook'),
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
                decoration: const InputDecoration(labelText: 'Example (optional)'),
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

    if (confirmed == true &&
        wordCtrl.text.trim().isNotEmpty &&
        meaningCtrl.text.trim().isNotEmpty) {
      setState(() {
        _entries.insert(
          0,
          _NotebookEntry(
            word: wordCtrl.text.trim(),
            meaning: meaningCtrl.text.trim(),
            example: exampleCtrl.text.trim(),
          ),
        );
      });
      await _save();
    }

    wordCtrl.dispose();
    meaningCtrl.dispose();
    exampleCtrl.dispose();
  }

  Future<void> _toggleFavorite(_NotebookEntry entry) async {
    final idx = _entries.indexOf(entry);
    if (idx == -1) return;
    setState(() {
      _entries[idx] = entry.copyWith(isFavorite: !entry.isFavorite);
    });
    await _save();
  }

  Future<void> _deleteEntry(_NotebookEntry entry) async {
    setState(() => _entries.remove(entry));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _entries.where((e) {
      if (_favoritesOnly && !e.isFavorite) return false;
      if (_query.isEmpty) return true;
      return e.word.toLowerCase().contains(_query) ||
          e.meaning.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Notebook'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEntry,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Word'),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                    decoration: InputDecoration(
                      hintText: 'Search saved words...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      FilterChip(
                        avatar: Icon(
                          _favoritesOnly ? Icons.bookmark : Icons.bookmark_border,
                          size: 18,
                        ),
                        label: const Text('Favorites'),
                        selected: _favoritesOnly,
                        onSelected: (v) => setState(() => _favoritesOnly = v),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'No words found. Tap "Add Word" to save one.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final entry = filtered[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                                  title: Text(
                                    entry.word,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(entry.meaning),
                                      if (entry.example.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          '"${entry.example}"',
                                          style: textTheme.bodySmall?.copyWith(
                                            fontStyle: FontStyle.italic,
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: entry.isFavorite
                                            ? 'Remove bookmark'
                                            : 'Bookmark word',
                                        onPressed: () => _toggleFavorite(entry),
                                        icon: Icon(
                                          entry.isFavorite
                                              ? Icons.bookmark_rounded
                                              : Icons.bookmark_border_rounded,
                                          color: entry.isFavorite ? colors.primary : null,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete word',
                                        onPressed: () => _deleteEntry(entry),
                                        icon: const Icon(Icons.delete_outline_rounded),
                                      ),
                                    ],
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
