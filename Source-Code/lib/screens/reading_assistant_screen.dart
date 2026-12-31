import 'package:material_ui/material_ui.dart';

import '../services/reading_assistant_service.dart';

class ReadingAssistantScreen extends StatefulWidget {
  const ReadingAssistantScreen({super.key});

  @override
  State<ReadingAssistantScreen> createState() => _ReadingAssistantScreenState();
}

class _ReadingAssistantScreenState extends State<ReadingAssistantScreen> {
  final _service = const ReadingAssistantService();
  final _controller = TextEditingController();
  ReadingAnalysisResult? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _analyze() {
    setState(() {
      _result = _service.analyze(_controller.text);
    });
  }

  void _loadSample() {
    _controller.text = ReadingAssistantService.samplePassage;
    _analyze();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final result = _result;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Reading Assistant'),
        actions: [
          TextButton(
            onPressed: _loadSample,
            child: const Text('Sample'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Summarize passages, extract key terms, and check comprehension.',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 7,
            minLines: 4,
            decoration: InputDecoration(
              hintText: 'Paste an article, paragraph, or story here...',
              filled: true,
              fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _analyze,
            icon: const Icon(Icons.menu_book_rounded),
            label: const Text('Summarize & Analyze'),
          ),
          if (result != null && result.summary.isNotEmpty) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Quick Summary',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Chip(
                          label: Text('${result.readingTimeMinutes} min read'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${result.wordCount} words · ${result.sentenceCount} sentences',
                      style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const Divider(height: 20),
                    Text(
                      result.summary,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            if (result.keyPoints.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Key Vocabulary',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: result.keyPoints.map((w) => Chip(label: Text(w))).toList(),
              ),
            ],
            const SizedBox(height: 14),
            Card(
              color: colors.secondaryContainer.withOpacity(0.55),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.help_outline_rounded, size: 18, color: colors.onSecondaryContainer),
                        const SizedBox(width: 6),
                        Text(
                          'Comprehension Check',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      result.comprehensionQuestion,
                      style: TextStyle(color: colors.onSecondaryContainer),
                    ),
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
