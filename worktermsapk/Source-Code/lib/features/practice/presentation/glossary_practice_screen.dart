import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/app_buttons.dart';
import 'package:workterms/data/content/category_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/content/glossary_practice_data.dart';
import 'package:workterms/data/models/glossary_practice_question.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';
import 'package:workterms/features/practice/presentation/practice_result_screen.dart';

/// Interactive multiple-choice practice built from the employment glossary.
///
/// Learners can practise all six term collections together or focus on one
/// collection. Every answer reveals the correct option and an explanation
/// before the next question, and progress is visible throughout the session.
class GlossaryPracticeScreen extends StatefulWidget {
  const GlossaryPracticeScreen({super.key, this.initialCategoryId});

  final String? initialCategoryId;

  @override
  State<GlossaryPracticeScreen> createState() => _GlossaryPracticeScreenState();
}

class _GlossaryPracticeScreenState extends State<GlossaryPracticeScreen> {
  late String? _categoryId = widget.initialCategoryId;
  bool _started = false;
  List<GlossaryPracticeQuestion> _questions = const <GlossaryPracticeQuestion>[];
  final Map<int, int> _answers = <int, int>{};

  int _index = 0;
  int? _selected;
  bool _answered = false;
  bool _submitting = false;

  GlossaryPracticeQuestion get _question => _questions[_index];

  int get _correctCount => _answers.entries
      .where((MapEntry<int, int> entry) =>
          entry.value == _questions[entry.key].correctIndex)
      .length;

  List<GlossaryPracticeQuestion> _pool() {
    if (_categoryId == null) return kGlossaryPracticeQuestions;
    return glossaryPracticeQuestionsForCategory(_categoryId!);
  }

  void _start() {
    final List<GlossaryPracticeQuestion> questions = _pool();
    if (questions.isEmpty) return;
    setState(() {
      _questions = questions;
      _answers.clear();
      _index = 0;
      _selected = null;
      _answered = false;
      _submitting = false;
      _started = true;
    });
  }

  void _selectOption(int optionIndex) {
    if (_answered) return;
    setState(() {
      _selected = optionIndex;
      _answered = true;
      _answers[_index] = optionIndex;
    });
  }

  Future<void> _next() async {
    if (!_answered) return;
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
      });
      return;
    }
    if (_submitting) return;
    setState(() => _submitting = true);
    final int correct = _correctCount;
    final bool newBest = await context
        .read<LearningController>()
        .recordPracticeResult(correct, _questions.length);
    if (!mounted) return;
    final String? categoryName = _categoryId == null
        ? null
        : categoryById(_categoryId!).name;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PracticeResultScreen(
          questions: List<GlossaryPracticeQuestion>.of(_questions),
          answers: Map<int, int>.of(_answers),
          isNewBest: newBest,
          categoryName: categoryName,
          categoryId: _categoryId,
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    if (!_started || _answers.isEmpty) {
      if (_started) {
        setState(() {
          _started = false;
          _answers.clear();
          _selected = null;
          _answered = false;
        });
      } else {
        Navigator.of(context).maybePop();
      }
      return;
    }
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Leave this practice?'),
        content: const Text(
          'Your answers in this session will not be saved. You can start a fresh practice set anytime.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep practising'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave practice'),
          ),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    setState(() {
      _started = false;
      _answers.clear();
      _selected = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_started || _answers.isEmpty,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close practice',
            onPressed: _confirmExit,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(_started ? 'Practice in Progress' : 'Glossary Practice'),
        ),
        body: SafeArea(
          child: _started ? _buildSession(context) : _buildSetup(context),
        ),
      ),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final AppPalette p = context.palette;
    final LearningController learning = context.watch<LearningController>();
    final List<GlossaryPracticeQuestion> pool = _pool();
    final bool hasAttempts = learning.practiceAttempts > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.24),
                      blurRadius: 26,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.38),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.fitness_center_rounded,
                            size: 13,
                            color: AppColors.goldBright,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'INTERACTIVE TERMINOLOGY PRACTICE',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.goldBright,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Learn the language of work,\none question at a time.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 23,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      'Choose the best answer, then read why it is right before moving on. '
                      'Every question links back to a glossary term so you can keep learning.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        height: 1.55,
                        color: Colors.white.withValues(alpha: 0.74),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SetupStat(
                            value: '${kGlossaryPracticeQuestions.length}',
                            label: 'questions',
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _SetupStat(
                            value: hasAttempts ? '${learning.practiceBest}%' : '—',
                            label: 'best score',
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _SetupStat(
                            value: '${learning.practiceAttempts}',
                            label: 'sessions',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Choose a focus',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Practise across all collections or concentrate on one area.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: <Widget>[
                  _FocusChip(
                    label: 'All collections',
                    count: kGlossaryPracticeQuestions.length,
                    icon: Icons.auto_awesome_rounded,
                    color: p.gold,
                    selected: _categoryId == null,
                    onTap: () => setState(() => _categoryId = null),
                  ),
                  for (final GlossaryCategory category in kCategories)
                    _FocusChip(
                      label: category.shortName,
                      count: glossaryPracticeQuestionsForCategory(category.id)
                          .length,
                      icon: category.icon,
                      color: category.accent,
                      selected: _categoryId == category.id,
                      onTap: () => setState(() => _categoryId = category.id),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.lightbulb_outline_rounded, size: 19, color: p.gold),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'You are about to practise ${pool.length} '
                        '${pool.length == 1 ? 'question' : 'questions'}'
                        '${_categoryId == null ? ' across all six collections' : ' in ${categoryById(_categoryId!).name}'}. '
                        'There is no timer — take a moment to think.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.5,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GoldButton(
                label: 'Start Practice',
                icon: Icons.play_arrow_rounded,
                onPressed: _start,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSession(BuildContext context) {
    final AppPalette p = context.palette;
    final double progress = (_index + 1) / _questions.length;
    final bool isCorrect = _selected == _question.correctIndex;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        'Question ${_index + 1} of ${_questions.length}',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.goldSoft,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          '$_correctCount correct',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: p.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeOutCubic,
                      builder: (BuildContext context, double value, _) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: p.surfaceAlt,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            categoryById(_question.categoryId).accent,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: <Widget>[
                      Text(
                        'Learning progress',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 10.5,
                            ),
                      ),
                      const Spacer(),
                      Text(
                        '${(progress * 100).round()}% complete',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: Column(
                    key: ValueKey<String>(_question.id),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _QuestionCategoryPill(question: _question),
                      const SizedBox(height: 12),
                      Text(
                        _question.question,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                      ),
                      const SizedBox(height: 16),
                      for (int i = 0; i < _question.options.length; i++) ...<Widget>[
                        _PracticeOptionCard(
                          letter: String.fromCharCode(65 + i),
                          text: _question.options[i],
                          state: _optionState(i),
                          onTap: _answered ? null : () => _selectOption(i),
                        ),
                        if (i != _question.options.length - 1)
                          const SizedBox(height: 10),
                      ],
                      if (_answered) ...<Widget>[
                        const SizedBox(height: 16),
                        _AnswerFeedback(
                          isCorrect: isCorrect,
                          question: _question,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
              child: _answered
                  ? GoldButton(
                      label: _index == _questions.length - 1
                          ? 'See Practice Results'
                          : 'Next Question',
                      onPressed: _submitting ? null : _next,
                      loading: _submitting,
                      trailingArrow: !_submitting,
                    )
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.touch_app_rounded, size: 18, color: p.gold),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Pick an answer to reveal the explanation.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  _PracticeOptionState _optionState(int index) {
    if (!_answered) {
      return _selected == index
          ? _PracticeOptionState.selected
          : _PracticeOptionState.idle;
    }
    if (index == _question.correctIndex) return _PracticeOptionState.correct;
    if (index == _selected) return _PracticeOptionState.wrong;
    return _PracticeOptionState.dimmed;
  }
}

enum _PracticeOptionState { idle, selected, correct, wrong, dimmed }

class _SetupStat extends StatelessWidget {
  const _SetupStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.68),
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusChip extends StatelessWidget {
  const _FocusChip({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count questions',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.16) : p.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? color : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 15, color: selected ? color : p.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    '$label · $count',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? p.textPrimary : p.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionCategoryPill extends StatelessWidget {
  const _QuestionCategoryPill({required this.question});

  final GlossaryPracticeQuestion question;

  @override
  Widget build(BuildContext context) {
    final GlossaryCategory category = categoryById(question.categoryId);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: category.accent.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(category.icon, size: 13, color: category.accent),
          const SizedBox(width: 6),
          Text(
            category.name.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: category.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeOptionCard extends StatelessWidget {
  const _PracticeOptionCard({
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _PracticeOptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    Color border = p.border;
    Color background = p.surface;
    Color badgeBg = p.surfaceAlt;
    Color badgeFg = p.textSecondary;
    Color textColor = p.textPrimary;
    IconData? trailing;
    Color? trailingColor;

    switch (state) {
      case _PracticeOptionState.idle:
        break;
      case _PracticeOptionState.selected:
        border = p.gold;
        background = p.goldSoft;
        break;
      case _PracticeOptionState.correct:
        border = p.success;
        background = p.successSoft;
        badgeBg = p.success;
        badgeFg = Colors.white;
        trailing = Icons.check_circle_rounded;
        trailingColor = p.success;
        break;
      case _PracticeOptionState.wrong:
        border = p.danger;
        background = p.dangerSoft;
        badgeBg = p.danger;
        badgeFg = Colors.white;
        trailing = Icons.cancel_rounded;
        trailingColor = p.danger;
        break;
      case _PracticeOptionState.dimmed:
        background = p.surface.withValues(alpha: 0.72);
        textColor = p.textMuted;
        break;
    }

    return Semantics(
      button: true,
      selected: state == _PracticeOptionState.selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: border,
            width: state == _PracticeOptionState.idle ? 1 : 1.6,
          ),
          boxShadow: state == _PracticeOptionState.idle
              ? <BoxShadow>[
                  BoxShadow(
                    color: p.shadow,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      letter,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: badgeFg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (trailing != null) ...<Widget>[
                    const SizedBox(width: 8),
                    Icon(trailing, color: trailingColor, size: 20),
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

class _AnswerFeedback extends StatelessWidget {
  const _AnswerFeedback({
    required this.isCorrect,
    required this.question,
  });

  final bool isCorrect;
  final GlossaryPracticeQuestion question;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color accent = isCorrect ? p.success : p.warning;
    final Color bg = isCorrect ? p.successSoft : p.warningSoft;
    final String answerLine = isCorrect
        ? 'Correct: ${question.correctOption}'
        : 'Correct answer: ${question.correctOption}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.34)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                isCorrect ? Icons.celebration_rounded : Icons.lightbulb_rounded,
                size: 19,
                color: accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isCorrect ? 'Correct!' : 'Not quite — here is why',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            answerLine,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              height: 1.45,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            question.explanation,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5,
              height: 1.6,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.term,
                arguments: question.termId,
              );
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: accent,
            ),
            icon: const Icon(Icons.menu_book_rounded, size: 15),
            label: const Text('Review this term'),
          ),
        ],
      ),
    );
  }
}
