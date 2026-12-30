import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workterms/core/theme/app_theme.dart';
import 'package:workterms/data/repositories/learning_repository.dart';
import 'package:workterms/data/services/storage_service.dart';
import 'package:workterms/features/practice/presentation/glossary_practice_screen.dart';
import 'package:workterms/state/learning_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('category practice gives instant feedback and shows results',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final LearningController learning =
        LearningController(LocalLearningRepository(StorageService(prefs)));

    await tester.pumpWidget(
      ChangeNotifierProvider<LearningController>.value(
        value: learning,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const GlossaryPracticeScreen(),
        ),
      ),
    );

    expect(find.text('Glossary Practice'), findsOneWidget);
    expect(find.text('All collections · 18'), findsOneWidget);

    await tester.ensureVisible(find.text('Salary · 3'));
    await tester.tap(find.text('Salary · 3'));
    await tester.pump();

    await tester.ensureVisible(find.text('Start Practice'));
    await tester.tap(find.text('Start Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 3'), findsOneWidget);
    expect(find.text('33% complete'), findsOneWidget);

    await tester.ensureVisible(
      find.text(
        'The total annual cost an employer incurs for employing you',
      ),
    );
    await tester.tap(
      find.text(
        'The total annual cost an employer incurs for employing you',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(
      find.textContaining('monthly take-home pay is lower'),
      findsOneWidget,
    );
    expect(find.text('1 correct'), findsOneWidget);

    await tester.ensureVisible(find.text('Next Question'));
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 3'), findsOneWidget);

    await tester.ensureVisible(find.text('Rs 45,000'));
    await tester.tap(find.text('Rs 45,000'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);

    await tester.ensureVisible(find.text('Next Question'));
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.text('Question 3 of 3'), findsOneWidget);

    final Finder serviceOption = find.text('Continuous service with the employer');
    await tester.ensureVisible(serviceOption);
    await tester.tap(serviceOption);
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);

    await tester.ensureVisible(find.text('See Practice Results'));
    await tester.tap(find.text('See Practice Results'));
    await tester.pumpAndSettle();

    expect(find.text('Practice Results'), findsOneWidget);
    expect(find.text('Perfect practice!'), findsOneWidget);
    expect(find.text('100%'), findsWidgets);
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('You answered 3 of 3 questions correctly in Salary & Benefits.'),
        findsOneWidget);
    expect(learning.practiceBest, 100);
    expect(learning.practiceLast, 100);
    expect(learning.practiceAttempts, 1);
  });
}
