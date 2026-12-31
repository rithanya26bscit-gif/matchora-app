import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  static const _tracks = [
    'Vocabulary Master',
    'Grammar Explorer',
    'Daily Fluency Streak',
    'Word Game Champion',
  ];

  final _nameController = TextEditingController(text: 'English Learner');
  String _selectedTrack = _tracks.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _formattedDate {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  Future<void> _copySummary() async {
    final name = _nameController.text.trim().isEmpty
        ? 'English Learner'
        : _nameController.text.trim();
    final text = 'Certificate of Achievement\n'
        'Awarded to: $name\n'
        'Track: $_selectedTrack\n'
        'Date: $_formattedDate\n'
        'Issued by Matchora English Learning';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Certificate details copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final name = _nameController.text.trim().isEmpty
        ? 'English Learner'
        : _nameController.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievement Certificate'),
        actions: [
          IconButton(
            tooltip: 'Copy certificate text',
            onPressed: _copySummary,
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          TextField(
            controller: _nameController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Learner Name',
              filled: true,
              fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _tracks
                .map(
                  (track) => ChoiceChip(
                    label: Text(track),
                    selected: _selectedTrack == track,
                    onSelected: (_) => setState(() => _selectedTrack = track),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colors.primary, width: 2.5),
            ),
            child: Column(
              children: [
                Icon(Icons.workspace_premium_rounded, size: 54, color: colors.primary),
                const SizedBox(height: 10),
                Text(
                  'CERTIFICATE OF ACHIEVEMENT',
                  style: textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Divider(height: 24),
                Text(
                  'This certificate is proudly presented to',
                  style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'for outstanding dedication in completing the',
                  style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  _selectedTrack,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DATE', style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
                        Text(_formattedDate, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('ISSUED BY', style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
                        Text('Matchora', style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _copySummary,
            icon: const Icon(Icons.share_outlined),
            label: const Text('Copy Certificate Details'),
          ),
        ],
      ),
    );
  }
}
