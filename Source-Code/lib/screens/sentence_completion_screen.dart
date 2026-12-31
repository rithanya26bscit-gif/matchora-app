import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/sentence_completion_service.dart';

class SentenceCompletionScreen extends StatefulWidget {
  const SentenceCompletionScreen({super.key});

  @override
  State<SentenceCompletionScreen> createState() => _SentenceCompletionScreenState();
}

class _SentenceCompletionScreenState extends State<SentenceCompletionScreen> {
  final _service = const SentenceCompletionService();
  final _controller = TextEditingController();
  SentenceCompletionResult? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _generate([String? starter]) {
    if (starter != null) {
      _controller.text = starter;
    }
    setState(() {
      _result = _service.complete(_controller.text);
    });
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sentence copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final result = _result;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sentence Completion'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Start a sentence and get natural, polite, and professional ways to finish it.',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _generate(),
            decoration: InputDecoration(
              hintText: 'e.g., I am looking forward to...',
              filled: true,
              fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: SentenceCompletionService.starterPrompts
                .map(
                  (prompt) => ActionChip(
                    label: Text(prompt),
                    onPressed: () => _generate(prompt),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _generate,
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('Complete Sentence'),
          ),
          if (result != null && result.completions.isNotEmpty) ...[
            const SizedBox(height: 20),
            for (final item in result.completions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(
                      item.style,
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        item.text,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Copy sentence',
                      onPressed: () => _copy(item.text),
                      icon: const Icon(Icons.copy_rounded),
                    ),
                  ),
                ),
              ),
            Card(
              color: colors.secondaryContainer.withOpacity(0.55),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Tip: ${result.tip}',
                  style: TextStyle(color: colors.onSecondaryContainer),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
