import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/writing_assistant_service.dart';

class WritingAssistantScreen extends StatefulWidget {
  const WritingAssistantScreen({super.key});

  @override
  State<WritingAssistantScreen> createState() => _WritingAssistantScreenState();
}

class _WritingAssistantScreenState extends State<WritingAssistantScreen> {
  final _service = const WritingAssistantService();
  final _controller = TextEditingController();

  WritingTone _tone = WritingTone.professional;
  WritingReviewResult? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _analyze() {
    setState(() {
      _result = _service.review(input: _controller.text, tone: _tone);
    });
  }

  Future<void> _copyImproved() async {
    final text = _result?.improvedText ?? '';
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Improved text copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final result = _result;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Writing Assistant'),
        actions: [
          if (result != null && result.improvedText.isNotEmpty)
            IconButton(
              tooltip: 'Copy improved text',
              onPressed: _copyImproved,
              icon: const Icon(Icons.copy_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Polish grammar, clarity, and tone instantly.',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 6,
            minLines: 4,
            decoration: InputDecoration(
              hintText: 'Write or paste your English text here...',
              filled: true,
              fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 16),
          Text('Tone', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: WritingTone.values
                .map(
                  (tone) => ChoiceChip(
                    label: Text(tone.label),
                    selected: _tone == tone,
                    onSelected: (_) => setState(() => _tone = tone),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _analyze,
            icon: const Icon(Icons.auto_fix_high_rounded),
            label: const Text('Improve Writing'),
          ),
          if (result != null) ...[
            const SizedBox(height: 20),
            if (result.improvedText.isNotEmpty)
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
                              'Improved Version',
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Text(
                            '${result.wordCount} words · ${result.sentenceCount} sentences',
                            style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Text(
                        result.improvedText,
                        style: const TextStyle(fontSize: 15.5, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Card(
              color: colors.secondaryContainer.withOpacity(0.55),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, size: 18, color: colors.onSecondaryContainer),
                        const SizedBox(width: 6),
                        Text(
                          'Suggestions',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final tip in result.suggestions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• $tip',
                          style: TextStyle(color: colors.onSecondaryContainer),
                        ),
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
