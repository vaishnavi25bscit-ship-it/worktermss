import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/repositories/learning_repository.dart';
import 'package:workterms/data/services/auth_service.dart';
import 'package:workterms/data/services/storage_service.dart';
import 'package:workterms/state/learning_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Local authentication', () {
    late SharedPreferences prefs;
    late AuthService auth;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      prefs = await SharedPreferences.getInstance();
      auth = AuthService(prefs);
    });

    test('register creates a session and never stores the plain password', () async {
      final account = await auth.register(
        name: '  Meera   Sharma ',
        email: 'Meera@Example.com ',
        password: 'SecretPass1',
      );

      expect(account.name, 'Meera Sharma');
      expect(account.email, 'meera@example.com');
      expect(account.firstName, 'Meera');
      expect(account.initials, 'MS');
      expect(auth.currentUser()?.id, account.id);

      final String raw = prefs.getString('workterms.auth.users.v1') ?? '';
      expect(raw, isNotEmpty);
      expect(raw.contains('SecretPass1'), isFalse);
      final List<dynamic> users = jsonDecode(raw) as List<dynamic>;
      final Map<String, dynamic> stored = users.first as Map<String, dynamic>;
      expect(stored['passwordHash'], isA<String>());
      expect((stored['passwordHash'] as String).isNotEmpty, isTrue);
      expect((stored['salt'] as String).isNotEmpty, isTrue);
      expect(stored['iterations'], 12000);
    });

    test('login accepts correct credentials and rejects wrong password', () async {
      await auth.register(
        name: 'Ravi Kumar',
        email: 'ravi@example.com',
        password: 'StrongPass1',
      );
      await auth.logout();
      expect(auth.currentUser(), isNull);

      await expectLater(
        () => auth.login(email: 'ravi@example.com', password: 'WrongPass9'),
        throwsA(isA<AuthException>()),
      );
      expect(auth.currentUser(), isNull);

      final account = await auth.login(
        email: 'RAVI@example.com',
        password: 'StrongPass1',
      );
      expect(account.email, 'ravi@example.com');
      expect(auth.currentUser()?.id, account.id);
    });

    test('duplicate emails are rejected case-insensitively', () async {
      await auth.register(
        name: 'First User',
        email: 'person@example.com',
        password: 'StrongPass1',
      );
      await expectLater(
        () => auth.register(
          name: 'Second User',
          email: 'PERSON@example.com',
          password: 'AnotherPass1',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('two accounts with the same password use different salts and hashes',
        () async {
      await auth.register(
        name: 'One User',
        email: 'one@example.com',
        password: 'SamePass1',
      );
      await auth.logout();
      await auth.register(
        name: 'Two User',
        email: 'two@example.com',
        password: 'SamePass1',
      );
      final List<dynamic> users =
          jsonDecode(prefs.getString('workterms.auth.users.v1')!) as List<dynamic>;
      final Map<String, dynamic> first = users[0] as Map<String, dynamic>;
      final Map<String, dynamic> second = users[1] as Map<String, dynamic>;
      expect(first['salt'], isNot(second['salt']));
      expect(first['passwordHash'], isNot(second['passwordHash']));
    });

    test('register and profile updates reject invalid input directly', () async {
      await expectLater(
        () => auth.register(name: 'A', email: 'a@example.com', password: 'StrongPass1'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        () => auth.register(name: 'Meera', email: 'not-an-email', password: 'StrongPass1'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        () => auth.register(name: 'Meera', email: 'meera@example.com', password: 'weak'),
        throwsA(isA<AuthException>()),
      );

      final account = await auth.register(
        name: 'Meera Sharma',
        email: 'meera@example.com',
        password: 'StrongPass1',
      );
      await expectLater(
        () => auth.updateProfile(
          userId: account.id,
          name: ' ',
          email: 'meera@example.com',
        ),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        () => auth.updateProfile(
          userId: account.id,
          name: 'Meera Sharma',
          email: 'broken',
        ),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        () => auth.updateProfile(
          userId: 'missing-user',
          name: 'Meera Sharma',
          email: 'meera@example.com',
        ),
        throwsA(isA<AuthException>()),
      );

      await auth.logout();
      await expectLater(
        () => auth.login(email: 'unknown@example.com', password: 'StrongPass1'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        () => auth.login(email: 'meera@example.com', password: ''),
        throwsA(isA<AuthException>()),
      );
    });

    test('updateProfile edits details and blocks email clashes', () async {
      final first = await auth.register(
        name: 'Meera Sharma',
        email: 'meera@example.com',
        password: 'StrongPass1',
      );
      await auth.logout();
      await auth.register(
        name: 'Other Person',
        email: 'other@example.com',
        password: 'StrongPass1',
      );
      await auth.logout();
      await auth.login(email: 'meera@example.com', password: 'StrongPass1');

      final updated = await auth.updateProfile(
        userId: first.id,
        name: 'Meera S. Verma',
        email: 'meera.verma@example.com',
      );
      expect(updated.name, 'Meera S. Verma');
      expect(updated.email, 'meera.verma@example.com');
      expect(auth.currentUser()?.name, 'Meera S. Verma');
      expect(auth.currentUser()?.initials, 'MV');

      await expectLater(
        () => auth.updateProfile(
          userId: first.id,
          name: 'Meera S. Verma',
          email: 'other@example.com',
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('Local learning data storage', () {
    late SharedPreferences prefs;
    late StorageService storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      prefs = await SharedPreferences.getInstance();
      storage = StorageService(prefs);
    });

    test('bookmarks for terms, guides and clauses persist separately', () async {
      final LearningController learning = LearningController(LocalLearningRepository(storage));
      await learning.toggleBookmark('ctc');
      await learning.toggleBookmark('right-wages', kind: BookmarkKind.guide);
      await learning.toggleBookmark('clause-salary-benefits',
          kind: BookmarkKind.clause);

      expect(learning.isBookmarked('ctc'), isTrue);
      expect(learning.isBookmarked('ctc', kind: BookmarkKind.guide), isFalse);
      expect(learning.savedIdsOf(BookmarkKind.term), <String>['ctc']);
      expect(learning.savedIdsOf(BookmarkKind.guide), <String>['right-wages']);
      expect(learning.savedIdsOf(BookmarkKind.clause),
          <String>['clause-salary-benefits']);
      expect(learning.bookmarkCount, 3);

      // A fresh controller reads the same persisted store.
      final LearningController reloaded = LearningController(LocalLearningRepository(storage));
      expect(reloaded.isBookmarked('ctc'), isTrue);
      expect(reloaded.isBookmarked('right-wages', kind: BookmarkKind.guide),
          isTrue);
      expect(
          reloaded.isBookmarked('clause-salary-benefits',
              kind: BookmarkKind.clause),
          isTrue);

      // Removing one bookmark does not affect the others.
      await reloaded.toggleBookmark('ctc');
      expect(reloaded.isBookmarked('ctc'), isFalse);
      expect(reloaded.savedIdsOf(BookmarkKind.guide), <String>['right-wages']);
      expect(prefs.getStringList(StorageService.bookmarksKey),
          isNot(contains('ctc')));
    });

    test('mastery, guide/clause reading and scenarios persist', () async {
      final LearningController learning = LearningController(LocalLearningRepository(storage));
      await learning.toggleMastered('ctc');
      await learning.toggleMastered('gratuity');
      await learning.markGuideRead('right-wages');
      await learning.markClauseRead('clause-probation');
      await learning.markScenarioDone('scenario-offer-mismatch');

      final LearningController reloaded = LearningController(LocalLearningRepository(storage));
      expect(reloaded.isMastered('ctc'), isTrue);
      expect(reloaded.isMastered('gratuity'), isTrue);
      expect(reloaded.masteredCount, 2);
      expect(reloaded.isGuideRead('right-wages'), isTrue);
      expect(reloaded.isClauseRead('clause-probation'), isTrue);
      expect(reloaded.isScenarioDone('scenario-offer-mismatch'), isTrue);
      expect(
        reloaded.masteryProgress,
        closeTo(2 / totalGlossaryCount, 0.0001),
      );

      await reloaded.toggleMastered('ctc');
      expect(reloaded.isMastered('ctc'), isFalse);
    });

    test('recently viewed stays unique, ordered and capped at 12', () async {
      final LearningController learning = LearningController(LocalLearningRepository(storage));
      await learning.markViewed('ctc');
      await learning.markViewed('gratuity');
      await learning.markViewed('ctc');
      expect(learning.recentlyViewed.take(3).toList(),
          <String>['ctc', 'gratuity']);
      expect(learning.recentlyViewed.length, 2);

      for (int i = 0; i < 15; i++) {
        await learning.markViewed('term-$i');
      }
      expect(learning.recentlyViewed.length, 12);

      final LearningController reloaded = LearningController(LocalLearningRepository(storage));
      expect(reloaded.recentlyViewed.length, 12);

      await reloaded.clearRecentlyViewed();
      expect(reloaded.recentlyViewed, isEmpty);
    });

    test('search history trims, deduplicates and can be cleared', () async {
      final LearningController learning = LearningController(LocalLearningRepository(storage));
      await learning.addSearch('  notice   period ');
      expect(learning.searchHistory, <String>['notice period']);

      await learning.addSearch('Notice Period');
      expect(learning.searchHistory, <String>['Notice Period']);

      await learning.addSearch('c');
      expect(learning.searchHistory.length, 1);

      for (int i = 0; i < 12; i++) {
        await learning.addSearch('query $i');
      }
      expect(learning.searchHistory.length, 8);
      expect(learning.searchHistory.first, 'query 11');

      final LearningController reloaded = LearningController(LocalLearningRepository(storage));
      expect(reloaded.searchHistory.length, 8);

      await reloaded.removeSearch('query 11');
      expect(reloaded.searchHistory.contains('query 11'), isFalse);

      await reloaded.clearSearchHistory();
      expect(reloaded.searchHistory, isEmpty);
      expect(LearningController(LocalLearningRepository(storage)).searchHistory, isEmpty);
    });

    test('glossary practice scores track best, latest and attempts', () async {
      final LearningController learning =
          LearningController(LocalLearningRepository(storage));
      expect(learning.practiceBest, 0);
      expect(learning.practiceLast, 0);
      expect(learning.practiceAttempts, 0);

      final bool firstBest = await learning.recordPracticeResult(6, 6);
      expect(firstBest, isTrue);
      expect(learning.practiceBest, 100);
      expect(learning.practiceLast, 100);
      expect(learning.practiceAttempts, 1);

      final bool lowerBest = await learning.recordPracticeResult(3, 6);
      expect(lowerBest, isFalse);
      expect(learning.practiceBest, 100);
      expect(learning.practiceLast, 50);
      expect(learning.practiceAttempts, 2);

      final LearningController reloaded =
          LearningController(LocalLearningRepository(storage));
      expect(reloaded.practiceBest, 100);
      expect(reloaded.practiceLast, 50);
      expect(reloaded.practiceAttempts, 2);

      // Empty sessions are recorded safely without dividing by zero.
      await reloaded.recordPracticeResult(0, 0);
      expect(reloaded.practiceLast, 0);
      expect(reloaded.practiceAttempts, 3);
    });

    test('clearBookmarks removes all bookmarks or a single kind only', () async {
      final LearningController learning =
          LearningController(LocalLearningRepository(storage));
      await learning.toggleBookmark('ctc');
      await learning.toggleBookmark('notice-period');
      await learning.toggleBookmark('right-wages', kind: BookmarkKind.guide);
      await learning.toggleBookmark('clause-probation',
          kind: BookmarkKind.clause);

      await learning.clearBookmarks(kind: BookmarkKind.guide);
      expect(learning.isBookmarked('right-wages', kind: BookmarkKind.guide),
          isFalse);
      expect(learning.isBookmarked('ctc'), isTrue);
      expect(learning.isBookmarked('clause-probation',
          kind: BookmarkKind.clause), isTrue);

      final LearningController reloaded =
          LearningController(LocalLearningRepository(storage));
      expect(reloaded.isBookmarked('right-wages', kind: BookmarkKind.guide),
          isFalse);
      expect(reloaded.isBookmarked('ctc'), isTrue);

      await reloaded.clearBookmarks();
      expect(reloaded.bookmarks, isEmpty);
      final LearningController afterClear =
          LearningController(LocalLearningRepository(storage));
      expect(afterClear.bookmarks, isEmpty);
    });

    test('resetLearningProgress clears activity but keeps bookmarks and settings',
        () async {
      final LearningController learning =
          LearningController(LocalLearningRepository(storage));
      await learning.toggleBookmark('ctc');
      await learning.toggleMastered('ctc');
      await learning.markGuideRead('right-wages');
      await learning.markClauseRead('clause-probation');
      await learning.markScenarioDone('scenario-offer-mismatch');
      await learning.markViewed('ctc');
      await learning.addSearch('notice period');
      await learning.recordQuizResult(16, 20);
      await learning.recordPracticeResult(5, 6);
      await learning.setThemeMode(ThemeMode.dark);

      await learning.resetLearningProgress();
      expect(learning.mastered, isEmpty);
      expect(learning.readGuides, isEmpty);
      expect(learning.readClauses, isEmpty);
      expect(learning.completedScenarios, isEmpty);
      expect(learning.recentlyViewed, isEmpty);
      expect(learning.quizBest, 0);
      expect(learning.quizAttempts, 0);
      expect(learning.quizLast, 0);
      expect(learning.practiceBest, 0);
      expect(learning.practiceAttempts, 0);
      expect(learning.practiceLast, 0);

      // Unrelated local data survives the reset.
      expect(learning.isBookmarked('ctc'), isTrue);
      expect(learning.searchHistory, <String>['notice period']);
      expect(learning.themeMode, ThemeMode.dark);

      final LearningController reloaded =
          LearningController(LocalLearningRepository(storage));
      expect(reloaded.mastered, isEmpty);
      expect(reloaded.quizAttempts, 0);
      expect(reloaded.practiceAttempts, 0);
      expect(reloaded.isBookmarked('ctc'), isTrue);
      expect(reloaded.themeMode, ThemeMode.dark);
    });

    test('theme, notification preferences and quiz scores persist', () async {
      final LearningController learning = LearningController(LocalLearningRepository(storage));
      expect(learning.themeMode, ThemeMode.system);
      expect(learning.dailyReminder, isTrue);
      expect(learning.practiceReminder, isTrue);
      expect(learning.progressSummary, isFalse);

      await learning.setThemeMode(ThemeMode.dark);
      await learning.setDailyReminder(false);
      await learning.setPracticeReminder(false);
      await learning.setProgressSummary(true);

      final bool firstBest = await learning.recordQuizResult(16, 20);
      expect(firstBest, isTrue);
      expect(learning.quizBest, 80);
      expect(learning.quizLast, 80);
      expect(learning.quizAttempts, 1);

      final bool lowerBest = await learning.recordQuizResult(10, 20);
      expect(lowerBest, isFalse);
      expect(learning.quizBest, 80);
      expect(learning.quizLast, 50);
      expect(learning.quizAttempts, 2);

      final LearningController reloaded = LearningController(LocalLearningRepository(storage));
      expect(reloaded.themeMode, ThemeMode.dark);
      expect(reloaded.dailyReminder, isFalse);
      expect(reloaded.practiceReminder, isFalse);
      expect(reloaded.progressSummary, isTrue);
      expect(reloaded.quizBest, 80);
      expect(reloaded.quizLast, 50);
      expect(reloaded.quizAttempts, 2);

      await reloaded.setThemeMode(ThemeMode.light);
      expect(LearningController(LocalLearningRepository(storage)).themeMode, ThemeMode.light);
    });
  });
}
