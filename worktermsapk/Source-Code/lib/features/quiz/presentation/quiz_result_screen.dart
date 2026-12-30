import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/app_buttons.dart';
import 'package:workterms/core/widgets/section_header.dart';
import 'package:workterms/data/models/quiz_question.dart';
import 'package:workterms/data/content/quiz_data.dart';
import 'package:workterms/state/learning_controller.dart';
import 'package:workterms/features/quiz/presentation/quiz_screen.dart';

/// Final performance summary with a full answer review.
class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.answers,
    required this.isNewBest,
  });

  final int score;
  final int total;
  final Map<int, int> answers;
  final bool isNewBest;

  int get _percentage => total == 0 ? 0 : ((score / total) * 100).round();

  String get _headline {
    if (_percentage >= 90) return 'Outstanding work!';
    if (_percentage >= 75) return 'Really well done!';
    if (_percentage >= 50) return 'Good progress!';
    return 'Keep building your knowledge.';
  }

  String get _message {
    if (_percentage >= 90) {
      return 'You have a strong grasp of employment terms, rights, duties and exit rules. Review any missed questions below to make it a perfect score.';
    }
    if (_percentage >= 75) {
      return 'You understand the essentials well. A quick review of the questions you missed will turn this into mastery.';
    }
    if (_percentage >= 50) {
      return 'You are on the right track. Revisit the explanations below and the linked glossary terms, then try again.';
    }
    return 'Every expert starts somewhere. Use the answer review below, explore the glossary, and retake the quiz when you feel ready.';
  }

  Color _accent(BuildContext context) {
    final AppPalette p = context.palette;
    if (_percentage >= 75) return p.success;
    if (_percentage >= 50) return p.gold;
    return p.warning;
  }

  Future<void> _copySummary(BuildContext context) async {
    final StringBuffer buffer = StringBuffer()
      ..writeln('WORKTERMS — Knowledge Check Results')
      ..writeln('Score: $score / $total ($_percentage%)')
      ..writeln()
      ..writeln('Answer review:');
    for (int i = 0; i < kQuizQuestions.length; i++) {
      final QuizQuestion question = kQuizQuestions[i];
      final int? selected = answers[i];
      final bool correct = selected == question.correctIndex;
      buffer
        ..writeln('${i + 1}. ${question.question}')
        ..writeln('   ${correct ? 'Correct' : 'Incorrect'}: ${question.options[question.correctIndex]}');
      if (!correct && selected != null) {
        buffer.writeln('   Your answer: ${question.options[selected]}');
      }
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
          content: Text('Quiz results copied to clipboard.'),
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
        title: const Text('Quiz Results'),
        automaticallyImplyLeading: false,
        actions: <Widget>[
          IconButton(
            tooltip: 'Copy quiz summary',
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
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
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
                            padding: const EdgeInsets.only(bottom: 16),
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
                        _ScoreRing(
                          percentage: _percentage,
                          score: score,
                          total: total,
                          accent: accent,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _headline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You answered $score of $total questions correctly.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    _message,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatTile(
                          icon: Icons.check_circle_rounded,
                          color: p.success,
                          value: '$score',
                          label: 'Correct',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.cancel_rounded,
                          color: p.danger,
                          value: '${total - score}',
                          label: 'Incorrect',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.emoji_events_rounded,
                          color: p.gold,
                          value: '${learning.quizBest}%',
                          label: 'Best score',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  GoldButton(
                    label: 'Retake Quiz',
                    icon: Icons.refresh_rounded,
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const QuizScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  GhostButton(
                    label: 'Back to Learn',
                    icon: Icons.arrow_back_rounded,
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 30),
                  const SectionHeader(
                    title: 'Answer Review',
                    subtitle: 'See every question, your choice and the correct answer.',
                  ),
                  const SizedBox(height: 14),
                  for (int i = 0; i < kQuizQuestions.length; i++) ...<Widget>[
                    _ReviewCard(
                      number: i + 1,
                      question: kQuizQuestions[i],
                      selectedIndex: answers[i],
                    ),
                    if (i != kQuizQuestions.length - 1)
                      const SizedBox(height: 12),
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

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({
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
      width: 164,
      height: 164,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: percentage / 100),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, _) {
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(
                width: 164,
                height: 164,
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
                      fontSize: 38,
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

class _StatTile extends StatelessWidget {
  const _StatTile({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 7),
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.number,
    required this.question,
    required this.selectedIndex,
  });

  final int number;
  final QuizQuestion question;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool correct = selectedIndex == question.correctIndex;
    final String? selectedText =
        selectedIndex == null ? null : question.options[selectedIndex!];
    final String correctText = question.options[question.correctIndex];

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
            text: correctText,
            color: p.success,
          ),
          const SizedBox(height: 10),
          Text(
            question.explanation,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6),
          ),
          if (question.termId != null) ...<Widget>[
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
                      'Read the related term',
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
                  color: context.palette.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
