import 'package:shared_preferences/shared_preferences.dart';

class WordOfTheDay {
  const WordOfTheDay({
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.meaning,
    required this.example,
    required this.tip,
  });

  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final String meaning;
  final String example;
  final String tip;
}

class WordOfTheDayService {
  const WordOfTheDayService();

  static const _enabledKey = 'wotd_notification_enabled';
  static const _dismissedDateKey = 'wotd_dismissed_date';

  static const List<WordOfTheDay> words = [
    WordOfTheDay(
      word: 'Resilient',
      pronunciation: '/rɪˈzɪl.jənt/',
      partOfSpeech: 'adjective',
      meaning: 'Able to recover quickly from difficulties or setbacks.',
      example: 'She stayed resilient even after her first presentation did not go as planned.',
      tip: 'Try using "resilient" to describe a person, team, or habit.',
    ),
    WordOfTheDay(
      word: 'Curious',
      pronunciation: '/ˈkjʊə.ri.əs/',
      partOfSpeech: 'adjective',
      meaning: 'Eager to learn or know something new.',
      example: 'Being curious helps you ask better questions in English conversations.',
      tip: 'Pair it with "about": "I am curious about how this works."',
    ),
    WordOfTheDay(
      word: 'Articulate',
      pronunciation: '/ɑːˈtɪk.jə.lət/',
      partOfSpeech: 'adjective',
      meaning: 'Able to express thoughts and ideas clearly and effectively.',
      example: 'He gave an articulate answer during the job interview.',
      tip: 'Great word for describing confident speakers and clear writing.',
    ),
    WordOfTheDay(
      word: 'Perspective',
      pronunciation: '/pəˈspek.tɪv/',
      partOfSpeech: 'noun',
      meaning: 'A particular way of viewing or thinking about something.',
      example: 'Hearing her story gave me a fresh perspective on the problem.',
      tip: 'Common phrase: "From my perspective, ..."',
    ),
    WordOfTheDay(
      word: 'Momentum',
      pronunciation: '/məˈmen.təm/',
      partOfSpeech: 'noun',
      meaning: 'The strength or energy gained as something keeps moving forward.',
      example: 'Practicing for ten minutes every day builds real momentum.',
      tip: 'Often used with verbs like "build", "keep", or "gain".',
    ),
    WordOfTheDay(
      word: 'Elaborate',
      pronunciation: '/ɪˈlæb.ə.reɪt/',
      partOfSpeech: 'verb',
      meaning: 'To add more detail and explain something more fully.',
      example: 'Could you elaborate on that idea? I would love to hear more.',
      tip: 'Follow it with "on": "Let me elaborate on my point."',
    ),
    WordOfTheDay(
      word: 'Gratitude',
      pronunciation: '/ˈɡræt.ɪ.tjuːd/',
      partOfSpeech: 'noun',
      meaning: 'The feeling of being thankful and appreciating what you have.',
      example: 'Expressing gratitude makes everyday conversations warmer.',
      tip: 'Natural collocation: "show gratitude" or "deep gratitude".',
    ),
  ];

  WordOfTheDay forDate(DateTime date) {
    final dayIndex = date.year * 366 + date.month * 31 + date.day;
    return words[dayIndex % words.length];
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<bool> isNotificationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true;
  }

  Future<void> setNotificationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
  }

  Future<bool> isDismissedToday(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_dismissedDateKey) == _dateKey(date);
  }

  Future<void> dismissToday(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dismissedDateKey, _dateKey(date));
  }
}
