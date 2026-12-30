import 'package:workterms/data/services/storage_service.dart';

/// Persistent storage keys owned by the learning/progress domain.
abstract final class LearningKeys {
  static const String themeMode = 'workterms.theme_mode';
  static const String bookmarks = 'workterms.bookmarks';
  static const String mastered = 'workterms.mastered';
  static const String recentlyViewed = 'workterms.recently_viewed';
  static const String searchHistory = 'workterms.search_history';
  static const String guideRead = 'workterms.guides_read';
  static const String clauseRead = 'workterms.clauses_read';
  static const String scenariosDone = 'workterms.scenarios_done';
  static const String dailyReminder = 'workterms.pref.daily_reminder';
  static const String practiceReminder = 'workterms.pref.practice_reminder';
  static const String progressSummary = 'workterms.pref.progress_summary';
  static const String quizBest = 'workterms.quiz_best';
  static const String quizAttempts = 'workterms.quiz_attempts';
  static const String quizLast = 'workterms.quiz_last';
  static const String practiceBest = 'workterms.practice_best';
  static const String practiceAttempts = 'workterms.practice_attempts';
  static const String practiceLast = 'workterms.practice_last';
}

/// Contract for persisting learning progress, preferences and bookmarks.
abstract interface class LearningRepository {
  String? readString(String key);
  bool? readBool(String key);
  int? readInt(String key);
  List<String> readList(String key);

  Future<void> writeString(String key, String value);
  Future<void> writeBool(String key, bool value);
  Future<void> writeInt(String key, int value);
  Future<void> writeList(String key, Iterable<String> values);
}

/// Offline implementation backed by [StorageService] (`shared_preferences`).
class LocalLearningRepository implements LearningRepository {
  const LocalLearningRepository(this._storage);

  final StorageService _storage;

  @override
  String? readString(String key) => _storage.prefs.getString(key);

  @override
  bool? readBool(String key) => _storage.prefs.getBool(key);

  @override
  int? readInt(String key) => _storage.prefs.getInt(key);

  @override
  List<String> readList(String key) => _storage.readList(key);

  @override
  Future<void> writeString(String key, String value) async {
    await _storage.prefs.setString(key, value);
  }

  @override
  Future<void> writeBool(String key, bool value) async {
    await _storage.prefs.setBool(key, value);
  }

  @override
  Future<void> writeInt(String key, int value) async {
    await _storage.prefs.setInt(key, value);
  }

  @override
  Future<void> writeList(String key, Iterable<String> values) =>
      _storage.writeList(key, values);
}
