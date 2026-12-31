import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LearningCalendarScreen extends StatefulWidget {
  const LearningCalendarScreen({super.key});

  @override
  State<LearningCalendarScreen> createState() => _LearningCalendarScreenState();
}

class _LearningCalendarScreenState extends State<LearningCalendarScreen> {
  static const _storageKey = 'learning_calendar_days';
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  Set<String> _completedDays = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _keyFor(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_storageKey) ?? [];
    if (!mounted) return;
    setState(() {
      _completedDays = saved.toSet();
      _loaded = true;
    });
  }

  Future<void> _toggleDay(DateTime date) async {
    final key = _keyFor(date);
    setState(() {
      if (_completedDays.contains(key)) {
        _completedDays.remove(key);
      } else {
        _completedDays.add(key);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, _completedDays.toList());
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  int _computeStreak() {
    var streak = 0;
    var cursor = DateTime.now();
    while (_completedDays.contains(_keyFor(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now();
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday - 1;

    final monthPrefix =
        '${_visibleMonth.year}-${_visibleMonth.month.toString().padLeft(2, '0')}-';
    final thisMonthCount =
        _completedDays.where((k) => k.startsWith(monthPrefix)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Calendar'),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text('This Month: $thisMonthCount')),
                    Chip(label: Text('Streak: ${_computeStreak()} days')),
                    Chip(label: Text('Total: ${_completedDays.length} days')),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => _changeMonth(-1),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Text(
                              '${_months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            IconButton(
                              onPressed: () => _changeMonth(1),
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: _weekdays
                              .map(
                                (d) => Expanded(
                                  child: Center(
                                    child: Text(
                                      d,
                                      style: textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: leadingBlanks + daysInMonth,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                          ),
                          itemBuilder: (context, index) {
                            if (index < leadingBlanks) {
                              return const SizedBox.shrink();
                            }
                            final day = index - leadingBlanks + 1;
                            final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
                            final done = _completedDays.contains(_keyFor(date));
                            final isToday = date.year == today.year &&
                                date.month == today.month &&
                                date.day == today.day;

                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _toggleDay(date),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: done
                                      ? colors.primary
                                      : isToday
                                          ? colors.primaryContainer
                                          : null,
                                  borderRadius: BorderRadius.circular(12),
                                  border: isToday && !done
                                      ? Border.all(color: colors.primary, width: 1.5)
                                      : null,
                                ),
                                child: Text(
                                  '$day',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: done
                                        ? colors.onPrimary
                                        : isToday
                                            ? colors.onPrimaryContainer
                                            : colors.onSurface,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap any day to mark or unmark your completed study session.',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }
}
