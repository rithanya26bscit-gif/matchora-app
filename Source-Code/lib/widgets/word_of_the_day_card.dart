import 'package:material_ui/material_ui.dart';

import '../services/word_of_the_day_service.dart';

class WordOfTheDayCard extends StatefulWidget {
  const WordOfTheDayCard({super.key});

  @override
  State<WordOfTheDayCard> createState() => _WordOfTheDayCardState();
}

class _WordOfTheDayCardState extends State<WordOfTheDayCard> {
  final _service = const WordOfTheDayService();
  late final WordOfTheDay _word;
  bool _notificationsEnabled = true;
  bool _dismissed = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _word = _service.forDate(DateTime.now());
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final enabled = await _service.isNotificationEnabled();
    final dismissed = await _service.isDismissedToday(DateTime.now());
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
      _dismissed = dismissed;
      _loaded = true;
    });
  }

  Future<void> _toggleNotification() async {
    final next = !_notificationsEnabled;
    await _service.setNotificationEnabled(next);
    if (!mounted) return;
    setState(() => _notificationsEnabled = next);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          next
              ? 'Daily Word of the Day notification enabled'
              : 'Daily Word of the Day notification paused',
        ),
      ),
    );
  }

  Future<void> _dismiss() async {
    await _service.dismissToday(DateTime.now());
    if (!mounted) return;
    setState(() => _dismissed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _dismissed) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colors.primaryContainer.withOpacity(0.5),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications_active_outlined, size: 18, color: colors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'AI WORD OF THE DAY',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: colors.primary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _notificationsEnabled ? 'Mute daily alert' : 'Enable daily alert',
                  visualDensity: VisualDensity.compact,
                  onPressed: _toggleNotification,
                  icon: Icon(
                    _notificationsEnabled
                        ? Icons.notifications_on_outlined
                        : Icons.notifications_off_outlined,
                    size: 20,
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss for today',
                  visualDensity: VisualDensity.compact,
                  onPressed: _dismiss,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _word.word,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 8),
                Text(
                  _word.pronunciation,
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
            Text(
              _word.partOfSpeech,
              style: textTheme.labelMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(_word.meaning, style: textTheme.bodyMedium),
            const SizedBox(height: 6),
            Text(
              '"${_word.example}"',
              style: textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tip: ${_word.tip}',
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
