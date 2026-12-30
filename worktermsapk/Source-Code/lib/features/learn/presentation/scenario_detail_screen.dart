import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/app_buttons.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/data/models/work_scenario.dart';
import 'package:workterms/data/content/scenario_data.dart';
import 'package:workterms/state/learning_controller.dart';

/// Interactive workplace scenario with a decision, feedback and explanation.
class ScenarioDetailScreen extends StatefulWidget {
  const ScenarioDetailScreen({super.key, required this.scenarioId});

  final String scenarioId;

  @override
  State<ScenarioDetailScreen> createState() => _ScenarioDetailScreenState();
}

class _ScenarioDetailScreenState extends State<ScenarioDetailScreen> {
  int? _selected;
  bool _checked = false;
  bool _saving = false;

  Future<void> _check(WorkScenario scenario) async {
    if (_selected == null || _checked) return;
    setState(() => _checked = true);
    if (_selected == scenario.bestChoiceIndex) {
      setState(() => _saving = true);
      await context.read<LearningController>().markScenarioDone(scenario.id);
      if (mounted) setState(() => _saving = false);
    }
  }

  void _reset() {
    setState(() {
      _selected = null;
      _checked = false;
    });
  }

  Future<void> _copyScenario(WorkScenario scenario) async {
    final StringBuffer buffer = StringBuffer()
      ..writeln(scenario.title)
      ..writeln('(${scenario.category})')
      ..writeln()
      ..writeln('Situation: ${scenario.situation}')
      ..writeln()
      ..writeln(scenario.question);
    for (int i = 0; i < scenario.choices.length; i++) {
      buffer.writeln('${String.fromCharCode(65 + i)}. ${scenario.choices[i]}');
    }
    buffer
      ..writeln()
      ..writeln('Shared from WORKTERMS');
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied “${scenario.title}” to clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final WorkScenario? scenario = scenarioById(widget.scenarioId);
    if (scenario == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Scenario not found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.psychology_alt_rounded,
                  size: 52,
                  color: AppColors.gold,
                ),
                const SizedBox(height: 14),
                Text(
                  'We could not find that workplace scenario.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Go back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final AppPalette p = context.palette;
    final bool correct = _checked && _selected == scenario.bestChoiceIndex;
    final bool done = context.select<LearningController, bool>(
      (LearningController c) => c.isScenarioDone(scenario.id),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-life Scenario'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Copy scenario',
            onPressed: () => _copyScenario(scenario),
            icon: const Icon(Icons.copy_all_rounded),
          ),
          if (done)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.successSoft,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.check_circle_rounded,
                        size: 13,
                        color: p.success,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Completed',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: p.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Reveal(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: AppColors.heroGradient,
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: AppColors.navy.withValues(alpha: 0.24),
                                  blurRadius: 24,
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
                                    color:
                                        AppColors.gold.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: AppColors.gold
                                          .withValues(alpha: 0.36),
                                    ),
                                  ),
                                  child: Text(
                                    scenario.category.toUpperCase(),
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.9,
                                      color: AppColors.goldBright,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  scenario.title,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 23,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  scenario.situation,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    height: 1.65,
                                    color: Colors.white.withValues(alpha: 0.82),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Reveal(
                          delay: const Duration(milliseconds: 60),
                          child: Text(
                            scenario.question,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (int i = 0; i < scenario.choices.length; i++) ...<Widget>[
                          _ChoiceTile(
                            letter: String.fromCharCode(65 + i),
                            text: scenario.choices[i],
                            state: _stateFor(i, scenario),
                            enabled: !_checked,
                            onTap: () {
                              if (_checked) return;
                              setState(() => _selected = i);
                            },
                          ),
                          if (i != scenario.choices.length - 1)
                            const SizedBox(height: 11),
                        ],
                        if (_checked) ...<Widget>[
                          const SizedBox(height: 18),
                          Reveal(
                            child: _FeedbackPanel(
                              correct: correct,
                              bestAnswer:
                                  scenario.choices[scenario.bestChoiceIndex],
                              explanation: scenario.explanation,
                              takeaway: scenario.takeaway,
                            ),
                          ),
                          if (scenario.relatedTerms.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 18),
                            Text(
                              'Related terms',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 9),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: scenario.relatedTerms
                                  .map(termById)
                                  .whereType<GlossaryTerm>()
                                  .map(
                                    (GlossaryTerm term) => ActionChip(
                                      avatar: Icon(
                                        Icons.menu_book_rounded,
                                        size: 14,
                                        color: p.gold,
                                      ),
                                      label: Text(term.term),
                                      onPressed: () =>
                                          Navigator.of(context).pushNamed(
                                        AppRoutes.term,
                                        arguments: term.id,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: _checked
                          ? (correct
                              ? GoldButton(
                                  label: _saving
                                      ? 'Saving progress…'
                                      : 'Completed — Back to Scenarios',
                                  icon: Icons.check_circle_rounded,
                                  loading: _saving,
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                )
                              : GhostButton(
                                  label: 'Try Again',
                                  icon: Icons.refresh_rounded,
                                  expand: true,
                                  onPressed: _reset,
                                ))
                          : GoldButton(
                              label: 'Check My Answer',
                              icon: Icons.fact_check_rounded,
                              onPressed: _selected == null
                                  ? null
                                  : () => _check(scenario),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _ChoiceState _stateFor(int index, WorkScenario scenario) {
    if (!_checked) {
      return _selected == index ? _ChoiceState.selected : _ChoiceState.idle;
    }
    if (index == scenario.bestChoiceIndex) return _ChoiceState.correct;
    if (index == _selected) return _ChoiceState.wrong;
    return _ChoiceState.dimmed;
  }
}

enum _ChoiceState { idle, selected, correct, wrong, dimmed }

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.letter,
    required this.text,
    required this.state,
    required this.enabled,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _ChoiceState state;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    Color border = p.border;
    Color bg = p.surface;
    Color badgeBg = p.surfaceAlt;
    Color badgeFg = p.textSecondary;
    Color textColor = p.textPrimary;
    IconData? trailing;
    Color? trailingColor;

    switch (state) {
      case _ChoiceState.idle:
        break;
      case _ChoiceState.selected:
        border = p.gold;
        bg = p.goldSoft;
        badgeBg = p.gold;
        badgeFg = AppColors.navyDeep;
        break;
      case _ChoiceState.correct:
        border = p.success;
        bg = p.successSoft;
        badgeBg = p.success;
        badgeFg = Colors.white;
        trailing = Icons.check_circle_rounded;
        trailingColor = p.success;
        break;
      case _ChoiceState.wrong:
        border = p.danger;
        bg = p.dangerSoft;
        badgeBg = p.danger;
        badgeFg = Colors.white;
        trailing = Icons.cancel_rounded;
        trailingColor = p.danger;
        break;
      case _ChoiceState.dimmed:
        textColor = p.textMuted;
        if (Theme.of(context).brightness == Brightness.dark) {
          bg = p.surface.withValues(alpha: 0.55);
        }
        break;
    }

    return Semantics(
      button: true,
      selected: state == _ChoiceState.selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: border,
            width: state == _ChoiceState.idle ? 1 : 1.6,
          ),
          boxShadow: state == _ChoiceState.idle
              ? <BoxShadow>[
                  BoxShadow(
                    color: p.shadow,
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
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
                        fontSize: 13.2,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (trailing != null) ...<Widget>[
                    const SizedBox(width: 8),
                    Icon(trailing, color: trailingColor, size: 21),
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

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.correct,
    required this.bestAnswer,
    required this.explanation,
    required this.takeaway,
  });

  final bool correct;
  final String bestAnswer;
  final String explanation;
  final String takeaway;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color accent = correct ? p.success : p.warning;
    final Color bg = correct ? p.successSoft : p.warningSoft;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent.withValues(alpha: 0.32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                correct
                    ? Icons.celebration_rounded
                    : Icons.lightbulb_rounded,
                size: 20,
                color: accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  correct
                      ? 'Good decision — that is the best choice.'
                      : 'Not the best choice — here is why',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          if (!correct) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              'Best answer: $bestAnswer',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                    height: 1.55,
                  ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            explanation,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: p.textPrimary,
                  height: 1.65,
                ),
          ),
          if (takeaway.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: p.surface.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.push_pin_rounded, size: 15, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      takeaway,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: p.textPrimary,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
