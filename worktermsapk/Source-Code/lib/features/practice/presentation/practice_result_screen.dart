import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/app_buttons.dart';
import 'package:workterms/core/widgets/section_header.dart';
import 'package:workterms/data/content/category_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/glossary_practice_question.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';
import 'package:workterms/features/practice/presentation/glossary_practice_screen.dart';

/// Completion summary for one glossary practice session.
///
/// Shows the score, persisted best result, collection-by-collection breakdown
/// and a full answer review with explanations and glossary links.
class PracticeResultScreen extends StatelessWidget {
  const PracticeResultScreen({
    super.key,
    required this.questions,
    required this.answers,
    required this.isNewBest,
    this.categoryName,
    this.categoryId,
  });

  final List<GlossaryPracticeQuestion> questions;
  final Map<int, int> answers;
  final bool isNewBest;
  final String? categoryName;
  final String? categoryId;

  int get _correctCount => questions.asMap().entries
      .where((MapEntry<int, GlossaryPracticeQuestion> entry) =>
          answers[entry.key] == entry.value.correctIndex)
      .length;

  int get _percentage =>
      questions.isEmpty ? 0 : ((_correctCount / questions.length) * 100).round();

  String get _headline {
    if (_percentage == 100) return 'Perfect practice!';
    if (_percentage >= 80) return 'Strong work!';
    if (_percentage >= 50) return 'Good progress!';
    return 'Keep building your vocabulary.';
  }

  String get _message {
    if (_percentage == 100) {
      return 'You recognised every term correctly. Review the explanations below or try another collection to keep sharpening your workplace vocabulary.';
    }
    if (_percentage >= 80) {
      return 'You have a confident grasp of these terms. Revisit the questions you missed and open their glossary entries to close the gap.';
    }
    if (_percentage >= 50) {
      return 'You are getting the core ideas. Read each explanation below carefully and review the linked terms before your next practice session.';
    }
    return 'Every attempt builds familiarity. Use the answer review below, explore the linked glossary terms, and try this set again when ready.';
  }

  Color _accent(BuildContext context) {
    final AppPalette p = context.palette;
    if (_percentage >= 80) return p.success;
    if (_percentage >= 50) return p.gold;
    return p.warning;
  }

  Future<void> _copySummary(BuildContext context) async {
    final StringBuffer buffer = StringBuffer()
      ..writeln('WORKTERMS — Glossary Practice Results')
      ..writeln(
        'Score: $_correctCount / ${questions.length} ($_percentage%)'
        '${categoryName == null ? ' · All collections' : ' · $categoryName'}',
      )
      ..writeln()
      ..writeln('Answer review:');
    for (int i = 0; i < questions.length; i++) {
      final GlossaryPracticeQuestion question = questions[i];
      final int? selected = answers[i];
      final bool correct = selected == question.correctIndex;
      buffer
        ..writeln('${i + 1}. ${question.question}')
        ..writeln('   ${correct ? 'Correct' : 'Incorrect'}: ${question.correctOption}');
      if (!correct && selected != null && selected < question.options.length) {
        buffer.writeln('   Your answer: ${question.options[selected]}');
      }
      buffer.writeln('   ${question.explanation}');
    }
    buffer
      ..writeln()
      ..writeln('Shared from WORKTERMS');
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Practice results copied to clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final LearningController learning = context.watch<LearningController>();
    final Color accent = _accent(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice Results'),
        automaticallyImplyLeading: false,
        actions: <Widget>[
          IconButton(
            tooltip: 'Copy practice summary',
            onPressed: () => _copySummary(context),
            icon: const Icon(Icons.copy_all_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 26,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.25),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      children: <Widget>[
                        if (isNewBest)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.5),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 14,
                                    color: AppColors.goldBright,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'NEW PERSONAL BEST',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                      color: AppColors.goldBright,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        _PracticeScoreRing(
                          percentage: _percentage,
                          score: _correctCount,
                          total: questions.length,
                          accent: accent,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _headline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'You answered $_correctCount of ${questions.length} questions correctly'
                          '${categoryName == null ? '' : ' in $categoryName'}.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12.5,
                            height: 1.5,
                            color: Colors.white.withValues(alpha: 0.74),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(_message, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _ResultStat(
                          icon: Icons.check_circle_rounded,
                          color: p.success,
                          value: '$_correctCount',
                          label: 'Correct',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ResultStat(
                          icon: Icons.cancel_rounded,
                          color: p.danger,
                          value: '${questions.length - _correctCount}',
                          label: 'Incorrect',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ResultStat(
                          icon: Icons.emoji_events_rounded,
                          color: p.gold,
                          value: '${learning.practiceBest}%',
                          label: 'Best score',
                        ),
                      ),
                    ],
                  ),
                  if (categoryId == null && questions.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 22),
                    const SectionHeader(
                      title: 'By collection',
                      subtitle: 'See where your terminology is strongest.',
                    ),
                    const SizedBox(height: 12),
                    _CategoryBreakdown(questions: questions, answers: answers),
                  ],
                  const SizedBox(height: 22),
                  GoldButton(
                    label: 'Practise Again',
                    icon: Icons.refresh_rounded,
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => GlossaryPracticeScreen(
                            initialCategoryId: categoryId,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  GhostButton(
                    label: 'Back to Glossary',
                    icon: Icons.arrow_back_rounded,
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(
                    title: 'Answer Review',
                    subtitle:
                        'Read every explanation and open linked terms for more detail.',
                  ),
                  const SizedBox(height: 14),
                  for (int i = 0; i < questions.length; i++) ...<Widget>[
                    _PracticeReviewCard(
                      number: i + 1,
                      question: questions[i],
                      selectedIndex: answers[i],
                    ),
                    if (i != questions.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PracticeScoreRing extends StatelessWidget {
  const _PracticeScoreRing({
    required this.percentage,
    required this.score,
    required this.total,
    required this.accent,
  });

  final int percentage;
  final int score;
  final int total;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      height: 156,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: percentage / 100),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, _) {
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(
                width: 156,
                height: 156,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 11,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '${(value * 100).round()}%',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 36,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$score / $total',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.64),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.questions, required this.answers});

  final List<GlossaryPracticeQuestion> questions;
  final Map<int, int> answers;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final List<Widget> rows = <Widget>[];
    for (final GlossaryCategory category in kCategories) {
      final List<int> indices = <int>[];
      for (int i = 0; i < questions.length; i++) {
        if (questions[i].categoryId == category.id) indices.add(i);
      }
      if (indices.isEmpty) continue;
      final int correct = indices
          .where((int i) => answers[i] == questions[i].correctIndex)
          .length;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: rows.isEmpty ? 0 : 8),
          child: Row(
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: category.accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(category.icon, size: 16, color: category.accent),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  category.name,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Text(
                '$correct/${indices.length}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: correct == indices.length ? p.success : p.warning,
                    ),
              ),
            ],
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Column(children: rows),
    );
  }
}

class _PracticeReviewCard extends StatelessWidget {
  const _PracticeReviewCard({
    required this.number,
    required this.question,
    required this.selectedIndex,
  });

  final int number;
  final GlossaryPracticeQuestion question;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool correct = selectedIndex == question.correctIndex;
    final GlossaryTerm? term = termById(question.termId);
    final String? selectedText = selectedIndex == null
        ? null
        : question.options[selectedIndex!];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: correct ? p.successSoft : p.dangerSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  correct ? Icons.check_rounded : Icons.close_rounded,
                  size: 17,
                  color: correct ? p.success : p.danger,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '$number. ${question.question}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!correct) ...<Widget>[
            _AnswerLine(
              label: 'Your answer',
              text: selectedText ?? 'Not answered',
              color: p.danger,
            ),
            const SizedBox(height: 6),
          ],
          _AnswerLine(
            label: 'Correct answer',
            text: question.correctOption,
            color: p.success,
          ),
          const SizedBox(height: 10),
          Text(
            question.explanation,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6),
          ),
          if (term != null) ...<Widget>[
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.term,
                arguments: question.termId,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.menu_book_rounded, size: 14, color: p.gold),
                    const SizedBox(width: 5),
                    Text(
                      'Review ${term.term}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: p.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.label,
    required this.text,
    required this.color,
  });

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 104,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontSize: 10.5,
                ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
          ),
        ),
      ],
    );
  }
}
