import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RevisionReminderScreen extends StatefulWidget {
  const RevisionReminderScreen({super.key});

  @override
  State<RevisionReminderScreen> createState() => _RevisionReminderScreenState();
}

class _RevisionReminderScreenState extends State<RevisionReminderScreen> {
  static const _enabledKey = 'rev_reminder_enabled';
  static const _hourKey = 'rev_reminder_hour';
  static const _minuteKey = 'rev_reminder_minute';
  static const _frequencyKey = 'rev_reminder_frequency';
  static const _focusKey = 'rev_reminder_focus';

  static const _frequencies = ['Daily', 'Weekdays', 'Every 2 days'];
  static const _focuses = ['Mixed', 'Vocabulary', 'Grammar', 'Speaking'];

  bool _enabled = true;
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);
  String _frequency = 'Daily';
  String _focus = 'Mixed';
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _enabled = prefs.getBool(_enabledKey) ?? true;
      _time = TimeOfDay(
        hour: prefs.getInt(_hourKey) ?? 20,
        minute: prefs.getInt(_minuteKey) ?? 0,
      );
      _frequency = prefs.getString(_frequencyKey) ?? 'Daily';
      _focus = prefs.getString(_focusKey) ?? 'Mixed';
      _loaded = true;
    });
  }

  Future<void> _save({bool notify = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, _enabled);
    await prefs.setInt(_hourKey, _time.hour);
    await prefs.setInt(_minuteKey, _time.minute);
    await prefs.setString(_frequencyKey, _frequency);
    await prefs.setString(_focusKey, _focus);
    if (notify && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _enabled
                ? 'Reminder set: $_frequency at ${_time.format(context)} ($_focus)'
                : 'Revision reminders paused',
          ),
        ),
      );
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked == null) return;
    setState(() => _time = picked);
    await _save(notify: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Revision Reminders'),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Card(
                  color: _enabled
                      ? colors.primaryContainer.withOpacity(0.5)
                      : colors.surfaceContainerHigh,
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    secondary: Icon(
                      _enabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_outlined,
                      color: _enabled ? colors.primary : colors.onSurfaceVariant,
                    ),
                    title: Text(
                      _enabled ? 'Reminders Active' : 'Reminders Paused',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      _enabled
                          ? '$_frequency · ${_time.format(context)} · $_focus'
                          : 'Turn on to stay consistent with daily revision',
                    ),
                    value: _enabled,
                    onChanged: (v) {
                      setState(() => _enabled = v);
                      _save(notify: true);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.schedule_rounded),
                    title: const Text('Reminder Time'),
                    subtitle: Text(_time.format(context)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _pickTime,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Frequency', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _frequencies
                      .map(
                        (f) => ChoiceChip(
                          label: Text(f),
                          selected: _frequency == f,
                          onSelected: (_) {
                            setState(() => _frequency = f);
                            _save();
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                Text('Focus Topic', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _focuses
                      .map(
                        (f) => ChoiceChip(
                          label: Text(f),
                          selected: _focus == f,
                          onSelected: (_) {
                            setState(() => _focus = f);
                            _save();
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => _save(notify: true),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save Reminder Settings'),
                ),
              ],
            ),
    );
  }
}
