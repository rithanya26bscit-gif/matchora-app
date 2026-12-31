import 'package:material_ui/material_ui.dart';

import '../services/vocab_difficulty_service.dart';

class VocabAnalyzerScreen extends StatefulWidget {
  const VocabAnalyzerScreen({super.key});

  @override
  State<VocabAnalyzerScreen> createState() => _VocabAnalyzerScreenState();
}

class _VocabAnalyzerScreenState extends State<VocabAnalyzerScreen> {
  final _service = const VocabDifficultyService();
  final _controller = TextEditingController();
  VocabAnalysisResult? _result;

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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final result = _result;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Analyzer'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Estimate CEFR level and spot intermediate or advanced words.',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 5,
            minLines: 3,
            decoration: InputDecoration(
              hintText: 'Paste a word, sentence, or short paragraph...',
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
            icon: const Icon(Icons.analytics_outlined),
            label: const Text('Analyze Difficulty'),
          ),
          if (result != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'CEFR ${result.cefrLevel}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Difficulty Score: ${result.score}/100',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: result.score / 100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${result.totalWords} words · ${result.uniqueWords} unique · avg ${result.averageWordLength.toStringAsFixed(1)} chars',
                      style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Text(result.recommendation, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            if (result.advancedWords.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Advanced Words',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: result.advancedWords
                    .map((w) => Chip(label: Text(w)))
                    .toList(),
              ),
            ],
            if (result.intermediateWords.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Intermediate Words',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: result.intermediateWords
                    .map((w) => Chip(label: Text(w)))
                    .toList(),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
