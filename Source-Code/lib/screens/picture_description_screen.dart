import 'package:material_ui/material_ui.dart';

class _ScenePrompt {
  const _ScenePrompt({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.hintWords,
    required this.guidingQuestion,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final List<String> hintWords;
  final String guidingQuestion;
}

class PictureDescriptionScreen extends StatefulWidget {
  const PictureDescriptionScreen({super.key});

  @override
  State<PictureDescriptionScreen> createState() => _PictureDescriptionScreenState();
}

class _PictureDescriptionScreenState extends State<PictureDescriptionScreen> {
  static const List<_ScenePrompt> _scenes = [
    _ScenePrompt(
      title: 'Morning Café',
      subtitle: 'Warm coffee, quiet sunlight, and notebooks on a wooden table.',
      icon: Icons.local_cafe_rounded,
      gradient: [Color(0xFF6D4C41), Color(0xFFD7CCC8)],
      hintWords: ['aroma', 'sunlight', 'relaxing', 'conversation', 'pastry'],
      guidingQuestion: 'What do you think the people at this café are talking about?',
    ),
    _ScenePrompt(
      title: 'Busy Airport',
      subtitle: 'Travelers checking departure boards with suitcases near Gate B12.',
      icon: Icons.flight_takeoff_rounded,
      gradient: [Color(0xFF1565C0), Color(0xFF90CAF9)],
      hintWords: ['luggage', 'departure', 'boarding', 'excited', 'announce'],
      guidingQuestion: 'Describe what happens during the last 30 minutes before a flight.',
    ),
    _ScenePrompt(
      title: 'Mountain Trail',
      subtitle: 'A winding path through pine trees leading toward a misty ridge.',
      icon: Icons.landscape_rounded,
      gradient: [Color(0xFF2E7D32), Color(0xFFA5D6A7)],
      hintWords: ['peaceful', 'breeze', 'horizon', 'adventure', 'trail'],
      guidingQuestion: 'How would you feel standing at the top of this ridge?',
    ),
    _ScenePrompt(
      title: 'Rainy City Street',
      subtitle: 'Colorful umbrellas reflecting in puddles beneath glowing shop signs.',
      icon: Icons.umbrella_rounded,
      gradient: [Color(0xFF37474F), Color(0xFF90A4AE)],
      hintWords: ['umbrella', 'reflection', 'crowded', 'cozy', 'evening'],
      guidingQuestion: 'Describe the sounds, colors, and mood of this rainy evening.',
    ),
  ];

  final _controller = TextEditingController();
  int _index = 0;
  String? _feedback;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkDescription() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _feedback = 'Write a few sentences describing the scene first.');
      return;
    }

    final scene = _scenes[_index];
    final lower = text.toLowerCase();
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final usedHints = scene.hintWords.where((w) => lower.contains(w)).toList();

    final lengthNote = words < 10
        ? 'Good start ($words words). Try adding details about colors, mood, or actions.'
        : 'Great detail ($words words)!';
    final hintNote = usedHints.isEmpty
        ? 'Challenge: try including one or two hint words like "${scene.hintWords.first}".'
        : 'Nice work using: ${usedHints.join(', ')}.';

    setState(() => _feedback = '$lengthNote $hintNote');
  }

  void _nextScene() {
    setState(() {
      _index = (_index + 1) % _scenes.length;
      _controller.clear();
      _feedback = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final scene = _scenes[_index];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Picture Description'),
        actions: [
          IconButton(
            tooltip: 'Next scene',
            onPressed: _nextScene,
            icon: const Icon(Icons.skip_next_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: scene.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(scene.icon, size: 52, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  scene.title,
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  scene.subtitle,
                  style: textTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            scene.guidingQuestion,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: scene.hintWords
                .map(
                  (word) => ActionChip(
                    label: Text(word),
                    onPressed: () {
                      final current = _controller.text;
                      _controller.text = current.isEmpty ? word : '$current $word';
                      _controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: _controller.text.length),
                      );
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 5,
            minLines: 3,
            decoration: InputDecoration(
              hintText: 'Describe what you see in English...',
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
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _checkDescription,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Check Description'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: _nextScene,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next'),
              ),
            ],
          ),
          if (_feedback != null) ...[
            const SizedBox(height: 16),
            Card(
              color: colors.secondaryContainer.withOpacity(0.55),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  _feedback!,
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
