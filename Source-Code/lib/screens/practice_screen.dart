import 'package:material_ui/material_ui.dart';

import '../models/conversation_message.dart';
import '../services/english_coach_service.dart';
import 'story_screen.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final _coach = const EnglishCoachService();
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  PracticeScenario _scenario = EnglishCoachService.scenarios.first;
  late List<ConversationMessage> _messages;
  late List<String> _suggestions;
  int _turnCount = 0;

  @override
  void initState() {
    super.initState();
    _resetConversation(_scenario);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _resetConversation(PracticeScenario scenario) {
    setState(() {
      _scenario = scenario;
      _turnCount = 0;
      _suggestions = scenario.starterPrompts;
      _messages = [
        ConversationMessage(
          id: 'greet-${scenario.id}',
          text: scenario.greeting,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ];
    });
  }

  void _sendMessage([String? presetText]) {
    final text = (presetText ?? _controller.text).trim();
    if (text.isEmpty) return;

    _controller.clear();
    final reply = _coach.generateReply(
      scenario: _scenario,
      userText: text,
      turnCount: _turnCount,
    );

    setState(() {
      _turnCount++;
      _messages = [
        ..._messages,
        ConversationMessage(
          id: 'u-$_turnCount',
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
          feedback: reply.feedback,
        ),
        ConversationMessage(
          id: 'a-$_turnCount',
          text: reply.text,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ];
      _suggestions = reply.suggestions;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'English Practice',
                        style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'AI conversation coach · ${_scenario.subtitle}',
                        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'AI Story Generator',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const StoryScreen()),
                    );
                  },
                  icon: const Icon(Icons.auto_stories_outlined),
                ),
                IconButton(
                  tooltip: 'Restart conversation',
                  onPressed: () => _resetConversation(_scenario),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: EnglishCoachService.scenarios.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final scenario = EnglishCoachService.scenarios[index];
                final selected = scenario.id == _scenario.id;
                return ChoiceChip(
                  label: Text(scenario.title),
                  selected: selected,
                  onSelected: (_) => _resetConversation(scenario),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _MessageBubble(message: message);
              },
            ),
          ),
          if (_suggestions.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return ActionChip(
                    label: Text(
                      suggestion,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onPressed: () => _sendMessage(suggestion),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Type your reply in English...',
                      filled: true,
                      fillColor: colors.surfaceContainerHighest.withOpacity(0.55),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Send message',
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ConversationMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isUser = message.isUser;
    final feedback = message.feedback;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isUser ? colors.primary : colors.surfaceContainerHigh,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isUser ? 20 : 6),
                bottomRight: Radius.circular(isUser ? 6 : 20),
              ),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: isUser ? colors.onPrimary : colors.onSurface,
                fontSize: 15,
              ),
            ),
          ),
          if (feedback != null)
            Container(
              constraints: const BoxConstraints(maxWidth: 320),
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.secondaryContainer.withOpacity(0.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 15, color: colors.onSecondaryContainer),
                      const SizedBox(width: 6),
                      Text(
                        'Coach Feedback',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    feedback.tip,
                    style: TextStyle(fontSize: 12.5, color: colors.onSecondaryContainer),
                  ),
                  if (feedback.correction != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Grammar: ${feedback.correction}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colors.error,
                      ),
                    ),
                  ],
                  if (feedback.vocabulary != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      feedback.vocabulary!,
                      style: TextStyle(fontSize: 12.5, color: colors.onSecondaryContainer),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
