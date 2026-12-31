import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/story_generator_service.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  final _service = const StoryGeneratorService();
  final _wordController = TextEditingController();

  final List<String> _words = ['curious', 'journey', 'horizon'];
  StoryGenre _genre = StoryGenre.adventure;
  StoryLength _length = StoryLength.short;
  GeneratedStory? _story;
  int _seed = 0;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  void _addWord([String? value]) {
    final word = (value ?? _wordController.text).trim();
    if (word.isEmpty) return;
    if (_words.any((w) => w.toLowerCase() == word.toLowerCase())) {
      _wordController.clear();
      return;
    }
    setState(() {
      _words.add(word);
      _wordController.clear();
    });
  }

  void _removeWord(String word) {
    setState(() => _words.remove(word));
  }

  void _generate() {
    setState(() {
      _seed++;
      _story = _service.generate(
        vocabulary: _words,
        genre: _genre,
        length: _length,
        seed: _seed,
      );
    });
  }

  Future<void> _copyStory() async {
    final story = _story;
    if (story == null) return;
    await Clipboard.setData(ClipboardData(text: story.fullText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Story copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final story = _story;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Story Generator'),
        actions: [
          if (story != null)
            IconButton(
              tooltip: 'Copy story',
              onPressed: _copyStory,
              icon: const Icon(Icons.copy_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Turn your learned vocabulary into a custom story.',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _wordController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addWord(),
                  decoration: InputDecoration(
                    hintText: 'Add a vocabulary word...',
                    filled: true,
                    fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Add word',
                onPressed: _addWord,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_words.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _words
                  .map(
                    (word) => InputChip(
                      label: Text(word),
                      onDeleted: () => _removeWord(word),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 12),
          Text(
            'Quick add',
            style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: StoryGeneratorService.starterVocabulary
                .where((w) => !_words.any((e) => e.toLowerCase() == w.toLowerCase()))
                .map(
                  (word) => ActionChip(
                    label: Text('+ $word'),
                    onPressed: () => _addWord(word),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          Text('Genre', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: StoryGenre.values
                .map(
                  (genre) => ChoiceChip(
                    label: Text(genre.label),
                    selected: _genre == genre,
                    onSelected: (_) => setState(() => _genre = genre),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          SegmentedButton<StoryLength>(
            segments: StoryLength.values
                .map((len) => ButtonSegment(value: len, label: Text(len.label)))
                .toList(),
            selected: {_length},
            onSelectionChanged: (values) => setState(() => _length = values.first),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _generate,
            icon: const Icon(Icons.auto_stories_rounded),
            label: const Text('Generate Story'),
          ),
          if (story != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title,
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${story.genre.label} · ${story.usedWords.length} words practiced',
                      style: textTheme.labelMedium?.copyWith(color: colors.primary),
                    ),
                    const Divider(height: 24),
                    for (final paragraph in story.paragraphs) ...[
                      _HighlightedText(
                        text: paragraph,
                        words: story.usedWords,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.words,
  });

  final String text;
  final List<String> words;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (words.isEmpty) {
      return Text(text, style: const TextStyle(fontSize: 15.5, height: 1.55));
    }

    final escaped = words.map(RegExp.escape).join('|');
    final pattern = RegExp('\\b($escaped)\\b', caseSensitive: false);
    final spans = <TextSpan>[];
    var start = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: colors.primary,
            backgroundColor: colors.primaryContainer.withOpacity(0.55),
          ),
        ),
      );
      start = match.end;
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 15.5,
          height: 1.55,
          color: colors.onSurface,
        ),
        children: spans,
      ),
    );
  }
}
