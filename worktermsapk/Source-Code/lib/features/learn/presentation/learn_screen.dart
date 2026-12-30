import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/bookmark_button.dart';
import 'package:workterms/data/content/clause_data.dart';
import 'package:workterms/data/content/guide_data.dart';
import 'package:workterms/data/models/agreement_clause.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/data/models/work_scenario.dart';
import 'package:workterms/data/content/scenario_data.dart';
import 'package:workterms/state/learning_controller.dart';

/// Learning hub with four tracks: rights, responsibilities, clauses, scenarios.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key, this.initialSection = 0});

  final int initialSection;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  late int _section;

  static const List<String> _labels = <String>[
    'Rights',
    'Duties',
    'Clauses',
    'Scenarios',
  ];

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection.clamp(0, _labels.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final LearningController learning = context.watch<LearningController>();

    final int total = _totalFor(_section);
    final int done = _doneFor(_section, learning);
    final double progress = total == 0 ? 0 : done / total;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1140),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Reveal(
                        child: Text(
                          'Learn',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Know your rights, understand employer duties, decode clauses and practise real situations.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      const _AwarenessBanner(),
                      const SizedBox(height: 12),
                      const _ResponsibilitiesBanner(),
                      const SizedBox(height: 12),
                      const _PracticeBanner(),
                      const SizedBox(height: 14),
                      const _QuizBanner(),
                      const SizedBox(height: 22),
                      _SectionTabs(
                        labels: _labels,
                        selected: _section,
                        onSelected: (int value) {
                          setState(() => _section = value);
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              _titleFor(_section),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            '$done / $total complete',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: progress),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (BuildContext context, double value, _) {
                            return LinearProgressIndicator(
                              value: value,
                              minHeight: 7,
                              backgroundColor: p.surfaceAlt,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.gold,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: KeyedSubtree(
                          key: ValueKey<int>(_section),
                          child: _buildSection(learning),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(LearningController learning) {
    switch (_section) {
      case 0:
        return _GuideList(
          topics: kEmployeeRights,
          learning: learning,
          accent: const Color(0xFF1F8A70),
        );
      case 1:
        return _GuideList(
          topics: kEmployerResponsibilities,
          learning: learning,
          accent: const Color(0xFF2E5FA8),
        );
      case 2:
        return _ClauseList(clauses: kAgreementClauses, learning: learning);
      default:
        return _ScenarioList(
          scenarios: kWorkScenarios,
          learning: learning,
        );
    }
  }

  int _totalFor(int section) => switch (section) {
        0 => kEmployeeRights.length,
        1 => kEmployerResponsibilities.length,
        2 => kAgreementClauses.length,
        _ => kWorkScenarios.length,
      };

  int _doneFor(int section, LearningController learning) => switch (section) {
        0 => kEmployeeRights
            .where((GuideTopic g) => learning.isGuideRead(g.id))
            .length,
        1 => kEmployerResponsibilities
            .where((GuideTopic g) => learning.isGuideRead(g.id))
            .length,
        2 => kAgreementClauses
            .where((AgreementClause c) => learning.isClauseRead(c.id))
            .length,
        _ => kWorkScenarios
            .where((WorkScenario s) => learning.isScenarioDone(s.id))
            .length,
      };

  String _titleFor(int section) => switch (section) {
        0 => 'Employee Rights',
        1 => 'Employer Responsibilities',
        2 => 'Work Agreement Clauses',
        _ => 'Real-life Scenarios',
      };
}

class _AwarenessBanner extends StatelessWidget {
  const _AwarenessBanner();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return PressableScale(
      onTap: () => AppNavigator.toAwareness(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              const Color(0xFF1F8A70).withValues(alpha: 0.16),
              p.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF1F8A70).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF1F8A70).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.verified_user_rounded,
                color: Color(0xFF1F8A70),
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Employee Rights Awareness',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Pay, leave, working hours, safety and protection in simple sections.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ResponsibilitiesBanner extends StatelessWidget {
  const _ResponsibilitiesBanner();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return PressableScale(
      onTap: () => AppNavigator.toResponsibilities(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              const Color(0xFF2E5FA8).withValues(alpha: 0.14),
              p.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF2E5FA8).withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF2E5FA8).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.handshake_rounded,
                color: Color(0xFF2E5FA8),
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Employee Responsibilities',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Agreements, policies, attendance, performance and safety.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _PracticeBanner extends StatelessWidget {
  const _PracticeBanner();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final LearningController learning = context.watch<LearningController>();
    final bool hasAttempts = learning.practiceAttempts > 0;
    return PressableScale(
      onTap: () => AppNavigator.toPractice(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.goldSoft,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.gold.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: p.gold.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.fitness_center_rounded,
                color: p.gold,
                size: 22,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Glossary Practice',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hasAttempts
                        ? 'Best ${learning.practiceBest}% · ${learning.practiceAttempts} ${learning.practiceAttempts == 1 ? 'session' : 'sessions'} · Test your term knowledge'
                        : 'Multiple-choice term practice with instant answers and explanations.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              hasAttempts ? Icons.refresh_rounded : Icons.play_arrow_rounded,
              size: 20,
              color: p.gold,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizBanner extends StatelessWidget {
  const _QuizBanner();

  @override
  Widget build(BuildContext context) {
    final LearningController learning = context.watch<LearningController>();
    final bool hasAttempt = learning.quizAttempts > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool narrow = constraints.maxWidth < 560;
          final Widget text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.quiz_rounded,
                      size: 13,
                      color: AppColors.goldBright,
                    ),
                    SizedBox(width: 5),
                    Text(
                      '20-QUESTION KNOWLEDGE CHECK',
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
              const SizedBox(height: 11),
              const Text(
                'Test what you know',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                hasAttempt
                    ? 'Best score ${learning.quizBest}% · Last ${learning.quizLast}% · ${learning.quizAttempts} ${learning.quizAttempts == 1 ? 'attempt' : 'attempts'}'
                    : 'Instant feedback, explanations and a full performance summary at the end.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.74),
                ),
              ),
            ],
          );

          final Widget button = FilledButton.icon(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.quiz),
            style: FilledButton.styleFrom(backgroundColor: AppColors.gold),
            icon: Icon(
              hasAttempt ? Icons.refresh_rounded : Icons.play_arrow_rounded,
              size: 20,
            ),
            label: Text(hasAttempt ? 'Try Again' : 'Start Quiz'),
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                text,
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: button),
              ],
            );
          }
          return Row(
            children: <Widget>[
              Expanded(child: text),
              const SizedBox(width: 18),
              button,
            ],
          );
        },
      ),
    );
  }
}

class _SectionTabs extends StatelessWidget {
  const _SectionTabs({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: List<Widget>.generate(labels.length, (int i) {
          final bool active = i == selected;
          return Padding(
            padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: () => onSelected(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: active ? AppColors.navy : p.surface,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: active ? AppColors.gold : p.border,
                    width: active ? 1.4 : 1,
                  ),
                  boxShadow: active
                      ? <BoxShadow>[
                          BoxShadow(
                            color: AppColors.navy.withValues(alpha: 0.22),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : p.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _GuideList extends StatelessWidget {
  const _GuideList({
    required this.topics,
    required this.learning,
    required this.accent,
  });

  final List<GuideTopic> topics;
  final LearningController learning;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < topics.length; i++) ...<Widget>[
          _GuideCard(
            topic: topics[i],
            read: learning.isGuideRead(topics[i].id),
            accent: accent,
          ),
          if (i != topics.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.topic,
    required this.read,
    required this.accent,
  });

  final GuideTopic topic;
  final bool read;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool saved = context.select<LearningController, bool>(
      (LearningController c) =>
          c.isBookmarked(topic.id, kind: BookmarkKind.guide),
    );
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.guide,
            arguments: topic.id,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(topic.icon, color: accent, size: 24),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 7,
                        runSpacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            topic.category.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: accent,
                            ),
                          ),
                          if (read)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 12,
                                  color: p.success,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Read',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.success,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topic.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        topic.summary,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.55,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  children: <Widget>[
                    BookmarkButton(
                      termId: topic.id,
                      kind: BookmarkKind.guide,
                      size: 38,
                    ),
                    const SizedBox(height: 8),
                    Icon(
                      saved
                          ? Icons.bookmark_rounded
                          : Icons.arrow_forward_rounded,
                      size: 16,
                      color: saved ? p.gold : p.textMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClauseList extends StatelessWidget {
  const _ClauseList({required this.clauses, required this.learning});

  final List<AgreementClause> clauses;
  final LearningController learning;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < clauses.length; i++) ...<Widget>[
          _ClauseCard(
            clause: clauses[i],
            read: learning.isClauseRead(clauses[i].id),
          ),
          if (i != clauses.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ClauseCard extends StatelessWidget {
  const _ClauseCard({required this.clause, required this.read});

  final AgreementClause clause;
  final bool read;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.clause,
            arguments: clause.id,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: p.goldSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(clause.icon, color: p.gold, size: 22),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              clause.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (read)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: p.success,
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        clause.simpleMeaning,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.55,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                BookmarkButton(
                  termId: clause.id,
                  kind: BookmarkKind.clause,
                  size: 38,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenarioList extends StatelessWidget {
  const _ScenarioList({required this.scenarios, required this.learning});

  final List<WorkScenario> scenarios;
  final LearningController learning;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < scenarios.length; i++) ...<Widget>[
          _ScenarioCard(
            scenario: scenarios[i],
            done: learning.isScenarioDone(scenarios[i].id),
          ),
          if (i != scenarios.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({required this.scenario, required this.done});

  final WorkScenario scenario;
  final bool done;

  static const List<Color> _accents = <Color>[
    Color(0xFF6A5AA8),
    Color(0xFF2E5FA8),
    Color(0xFFB8892B),
    Color(0xFF1F8A70),
    Color(0xFFB05A4A),
  ];

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color accent =
        _accents[scenario.id.hashCode.abs() % _accents.length];
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.scenario,
            arguments: scenario.id,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        scenario.category.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: accent,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (done)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: p.success,
                          ),
                          const SizedBox(width: 4),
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
                  ],
                ),
                const SizedBox(height: 11),
                Text(
                  scenario.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  scenario.situation,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.55,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Icon(Icons.touch_app_rounded, size: 15, color: accent),
                    const SizedBox(width: 5),
                    Text(
                      'Tap to decide what you would do',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: accent,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: accent),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
