import 'package:flutter/material.dart';

import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/repositories/learning_repository.dart';

/// What kind of learning item is being bookmarked.
enum BookmarkKind { term, guide, clause }

/// Local, offline learning state: bookmarks, mastery, recents and theme.
class LearningController extends ChangeNotifier {
  LearningController(this._repository) {
    _load();
  }

  final LearningRepository _repository;

  ThemeMode _themeMode = ThemeMode.system;
  final Set<String> _bookmarks = <String>{};
  final Set<String> _mastered = <String>{};
  final Set<String> _readGuides = <String>{};
  final Set<String> _readClauses = <String>{};
  final Set<String> _completedScenarios = <String>{};
  final List<String> _recentlyViewed = <String>[];
  final List<String> _searchHistory = <String>[];

  bool _dailyReminder = true;
  bool _practiceReminder = true;
  bool _progressSummary = false;
  int _quizBest = 0;
  int _quizAttempts = 0;
  int _quizLast = 0;
  int _practiceBest = 0;
  int _practiceAttempts = 0;
  int _practiceLast = 0;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get dailyReminder => _dailyReminder;
  bool get practiceReminder => _practiceReminder;
  bool get progressSummary => _progressSummary;
  int get quizBest => _quizBest;
  int get quizAttempts => _quizAttempts;
  int get quizLast => _quizLast;
  int get practiceBest => _practiceBest;
  int get practiceAttempts => _practiceAttempts;
  int get practiceLast => _practiceLast;
  Set<String> get bookmarks => Set<String>.unmodifiable(_bookmarks);
  Set<String> get mastered => Set<String>.unmodifiable(_mastered);
  Set<String> get readGuides => Set<String>.unmodifiable(_readGuides);
  Set<String> get readClauses => Set<String>.unmodifiable(_readClauses);
  Set<String> get completedScenarios =>
      Set<String>.unmodifiable(_completedScenarios);
  List<String> get recentlyViewed => List<String>.unmodifiable(_recentlyViewed);
  List<String> get searchHistory => List<String>.unmodifiable(_searchHistory);

  int get bookmarkCount => _bookmarks.length;
  int get masteredCount => _mastered.length;

  double get masteryProgress {
    if (kGlossaryTerms.isEmpty) return 0;
    return (_mastered.length / kGlossaryTerms.length).clamp(0.0, 1.0);
  }

  void _load() {
    final String theme = _repository.readString(LearningKeys.themeMode) ?? 'system';
    _themeMode = switch (theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _bookmarks.addAll(_repository.readList(LearningKeys.bookmarks));
    _mastered.addAll(_repository.readList(LearningKeys.mastered));
    _readGuides.addAll(_repository.readList(LearningKeys.guideRead));
    _readClauses.addAll(_repository.readList(LearningKeys.clauseRead));
    _completedScenarios.addAll(_repository.readList(LearningKeys.scenariosDone));
    _recentlyViewed.addAll(_repository.readList(LearningKeys.recentlyViewed));
    _searchHistory.addAll(_repository.readList(LearningKeys.searchHistory));
    _dailyReminder = _repository.readBool(LearningKeys.dailyReminder) ?? true;
    _practiceReminder =
        _repository.readBool(LearningKeys.practiceReminder) ?? true;
    _progressSummary =
        _repository.readBool(LearningKeys.progressSummary) ?? false;
    _quizBest = _repository.readInt(LearningKeys.quizBest) ?? 0;
    _quizAttempts = _repository.readInt(LearningKeys.quizAttempts) ?? 0;
    _quizLast = _repository.readInt(LearningKeys.quizLast) ?? 0;
    _practiceBest = _repository.readInt(LearningKeys.practiceBest) ?? 0;
    _practiceAttempts = _repository.readInt(LearningKeys.practiceAttempts) ?? 0;
    _practiceLast = _repository.readInt(LearningKeys.practiceLast) ?? 0;
  }

  Future<void> setDailyReminder(bool value) async {
    _dailyReminder = value;
    await _repository.writeBool(LearningKeys.dailyReminder, value);
    notifyListeners();
  }

  Future<void> setPracticeReminder(bool value) async {
    _practiceReminder = value;
    await _repository.writeBool(LearningKeys.practiceReminder, value);
    notifyListeners();
  }

  Future<void> setProgressSummary(bool value) async {
    _progressSummary = value;
    await _repository.writeBool(LearningKeys.progressSummary, value);
    notifyListeners();
  }

  /// Records a completed quiz. Returns true when the score is a new best.
  Future<bool> recordQuizResult(int correct, int total) async {
    final int percent = total == 0 ? 0 : ((correct / total) * 100).round();
    final bool newBest = percent > _quizBest;
    if (newBest) _quizBest = percent;
    _quizLast = percent;
    _quizAttempts++;
    await _repository.writeInt(LearningKeys.quizBest, _quizBest);
    await _repository.writeInt(LearningKeys.quizLast, _quizLast);
    await _repository.writeInt(LearningKeys.quizAttempts, _quizAttempts);
    notifyListeners();
    return newBest;
  }

  /// Records a completed glossary practice session. Returns true on a new best.
  Future<bool> recordPracticeResult(int correct, int total) async {
    final int percent = total == 0 ? 0 : ((correct / total) * 100).round();
    final bool newBest = percent > _practiceBest;
    if (newBest) _practiceBest = percent;
    _practiceLast = percent;
    _practiceAttempts++;
    await _repository.writeInt(LearningKeys.practiceBest, _practiceBest);
    await _repository.writeInt(LearningKeys.practiceLast, _practiceLast);
    await _repository.writeInt(
      LearningKeys.practiceAttempts,
      _practiceAttempts,
    );
    notifyListeners();
    return newBest;
  }

  /// Clears learning activity and scores while keeping bookmarks, search
  /// history, theme and account details intact.
  Future<void> resetLearningProgress() async {
    _mastered.clear();
    _readGuides.clear();
    _readClauses.clear();
    _completedScenarios.clear();
    _recentlyViewed.clear();
    _quizBest = 0;
    _quizAttempts = 0;
    _quizLast = 0;
    _practiceBest = 0;
    _practiceAttempts = 0;
    _practiceLast = 0;
    await _repository.writeList(LearningKeys.mastered, _mastered);
    await _repository.writeList(LearningKeys.guideRead, _readGuides);
    await _repository.writeList(LearningKeys.clauseRead, _readClauses);
    await _repository.writeList(LearningKeys.scenariosDone, _completedScenarios);
    await _repository.writeList(LearningKeys.recentlyViewed, _recentlyViewed);
    await _repository.writeInt(LearningKeys.quizBest, _quizBest);
    await _repository.writeInt(LearningKeys.quizAttempts, _quizAttempts);
    await _repository.writeInt(LearningKeys.quizLast, _quizLast);
    await _repository.writeInt(LearningKeys.practiceBest, _practiceBest);
    await _repository.writeInt(LearningKeys.practiceAttempts, _practiceAttempts);
    await _repository.writeInt(LearningKeys.practiceLast, _practiceLast);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _repository.writeString(
      LearningKeys.themeMode,
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
    notifyListeners();
  }

  static String _key(BookmarkKind kind, String id) => switch (kind) {
        BookmarkKind.term => id,
        BookmarkKind.guide => 'guide:$id',
        BookmarkKind.clause => 'clause:$id',
      };

  bool isBookmarked(String id, {BookmarkKind kind = BookmarkKind.term}) =>
      _bookmarks.contains(_key(kind, id));

  List<String> savedIdsOf(BookmarkKind kind) {
    final Set<String> result = <String>{};
    for (final String entry in _bookmarks) {
      switch (kind) {
        case BookmarkKind.term:
          if (!entry.startsWith('guide:') && !entry.startsWith('clause:')) {
            result.add(entry);
          }
          break;
        case BookmarkKind.guide:
          if (entry.startsWith('guide:')) {
            result.add(entry.substring('guide:'.length));
          }
          break;
        case BookmarkKind.clause:
          if (entry.startsWith('clause:')) {
            result.add(entry.substring('clause:'.length));
          }
          break;
      }
    }
    return result.toList(growable: false);
  }

  bool isMastered(String id) => _mastered.contains(id);
  bool isGuideRead(String id) => _readGuides.contains(id);
  bool isClauseRead(String id) => _readClauses.contains(id);
  bool isScenarioDone(String id) => _completedScenarios.contains(id);

  Future<void> toggleBookmark(
    String id, {
    BookmarkKind kind = BookmarkKind.term,
  }) async {
    final String key = _key(kind, id);
    if (_bookmarks.contains(key)) {
      _bookmarks.remove(key);
    } else {
      _bookmarks.add(key);
    }
    await _repository.writeList(LearningKeys.bookmarks, _bookmarks);
    notifyListeners();
  }

  /// Clears every saved bookmark, or only one kind when [kind] is given.
  Future<void> clearBookmarks({BookmarkKind? kind}) async {
    if (kind == null) {
      _bookmarks.clear();
    } else {
      final String prefix = switch (kind) {
        BookmarkKind.term => '',
        BookmarkKind.guide => 'guide:',
        BookmarkKind.clause => 'clause:',
      };
      if (kind == BookmarkKind.term) {
        _bookmarks.removeWhere(
          (String entry) =>
              !entry.startsWith('guide:') && !entry.startsWith('clause:'),
        );
      } else {
        _bookmarks.removeWhere((String entry) => entry.startsWith(prefix));
      }
    }
    await _repository.writeList(LearningKeys.bookmarks, _bookmarks);
    notifyListeners();
  }

  Future<void> toggleMastered(String id) async {
    if (_mastered.contains(id)) {
      _mastered.remove(id);
    } else {
      _mastered.add(id);
    }
    await _repository.writeList(LearningKeys.mastered, _mastered);
    notifyListeners();
  }

  Future<void> markGuideRead(String id) async {
    if (!_readGuides.add(id)) return;
    await _repository.writeList(LearningKeys.guideRead, _readGuides);
    notifyListeners();
  }

  Future<void> markClauseRead(String id) async {
    if (!_readClauses.add(id)) return;
    await _repository.writeList(LearningKeys.clauseRead, _readClauses);
    notifyListeners();
  }

  Future<void> markScenarioDone(String id) async {
    if (!_completedScenarios.add(id)) return;
    await _repository.writeList(LearningKeys.scenariosDone, _completedScenarios);
    notifyListeners();
  }

  /// Records a term view for the "Recently viewed" shelf.
  Future<void> markViewed(String id) async {
    _recentlyViewed.remove(id);
    _recentlyViewed.insert(0, id);
    if (_recentlyViewed.length > 12) {
      _recentlyViewed.removeRange(12, _recentlyViewed.length);
    }
    await _repository.writeList(LearningKeys.recentlyViewed, _recentlyViewed);
    notifyListeners();
  }

  Future<void> clearRecentlyViewed() async {
    _recentlyViewed.clear();
    await _repository.writeList(LearningKeys.recentlyViewed, _recentlyViewed);
    notifyListeners();
  }

  /// Adds a search phrase to the front of history, case-insensitively unique.
  Future<void> addSearch(String rawQuery) async {
    final String query = rawQuery.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (query.length < 2) return;
    _searchHistory.removeWhere(
      (String item) => item.toLowerCase() == query.toLowerCase(),
    );
    _searchHistory.insert(0, query);
    if (_searchHistory.length > 8) {
      _searchHistory.removeRange(8, _searchHistory.length);
    }
    await _repository.writeList(LearningKeys.searchHistory, _searchHistory);
    notifyListeners();
  }

  Future<void> removeSearch(String query) async {
    _searchHistory.remove(query);
    await _repository.writeList(LearningKeys.searchHistory, _searchHistory);
    notifyListeners();
  }

  Future<void> clearSearchHistory() async {
    _searchHistory.clear();
    await _repository.writeList(LearningKeys.searchHistory, _searchHistory);
    notifyListeners();
  }
}
