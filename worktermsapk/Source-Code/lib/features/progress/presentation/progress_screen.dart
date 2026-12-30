import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/utils/validators.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/apk_download_button.dart';
import 'package:workterms/core/widgets/app_buttons.dart';
import 'package:workterms/core/widgets/section_header.dart';
import 'package:workterms/data/content/category_data.dart';
import 'package:workterms/data/content/clause_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/content/glossary_practice_data.dart';
import 'package:workterms/data/content/guide_data.dart';
import 'package:workterms/data/models/agreement_clause.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/data/models/user_account.dart';
import 'package:workterms/data/models/work_scenario.dart';
import 'package:workterms/data/content/scenario_data.dart';
import 'package:workterms/state/auth_controller.dart';
import 'package:workterms/state/learning_controller.dart';

/// Learning progress dashboard plus profile and app settings.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AuthController auth = context.watch<AuthController>();
    final LearningController learning = context.watch<LearningController>();
    final UserAccount? user = auth.user;

    final int totalGuides = kAllGuides.length;
    final int readGuides = kAllGuides
        .where((GuideTopic g) => learning.isGuideRead(g.id))
        .length;
    final int totalClauses = kAgreementClauses.length;
    final int readClauses = kAgreementClauses
        .where((AgreementClause c) => learning.isClauseRead(c.id))
        .length;
    final int totalScenarios = kWorkScenarios.length;
    final int doneScenarios = kWorkScenarios
        .where((WorkScenario s) => learning.isScenarioDone(s.id))
        .length;
    final int mastered = learning.masteredCount;
    final int totalTerms = totalGlossaryCount;

    final int completedTopics = readGuides + readClauses + doneScenarios;
    final int totalTopics = totalGuides + totalClauses + totalScenarios;
    final int savedTotal = learning.bookmarkCount;

    final int overallDone = mastered + completedTopics;
    final int overallTotal = totalTerms + totalTopics;
    final double overallProgress =
        overallTotal == 0 ? 0 : overallDone / overallTotal;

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
                          'Progress & Profile',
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
                        'Track what you have learned, manage your account and tune the app.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      Reveal(
                        delay: const Duration(milliseconds: 60),
                        child: _ProfileCard(
                          user: user,
                          onEdit: () => _openEditProfile(context),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const SectionHeader(
                        title: 'Learning overview',
                        subtitle: 'Your overall progress across every module.',
                      ),
                      const SizedBox(height: 12),
                      Reveal(
                        delay: const Duration(milliseconds: 100),
                        child: _OverviewCard(
                          progress: overallProgress,
                          done: overallDone,
                          total: overallTotal,
                          completedTopics: completedTopics,
                          totalTopics: totalTopics,
                          mastered: mastered,
                          totalTerms: totalTerms,
                          saved: savedTotal,
                          quizBest: learning.quizBest,
                          quizAttempts: learning.quizAttempts,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _QuizScoreCard(learning: learning),
                      const SizedBox(height: 12),
                      _PracticeScoreCard(learning: learning),
                      const SizedBox(height: 24),
                      const SectionHeader(
                        title: 'Completed topics',
                        subtitle: 'Module-by-module completion percentages.',
                      ),
                      const SizedBox(height: 12),
                      _ModuleProgressCard(
                        rows: <_ProgressRow>[
                          _ProgressRow(
                            label: 'Employee Rights',
                            icon: Icons.verified_user_rounded,
                            color: const Color(0xFF1F8A70),
                            done: kEmployeeRights
                                .where((GuideTopic g) =>
                                    learning.isGuideRead(g.id))
                                .length,
                            total: kEmployeeRights.length,
                          ),
                          _ProgressRow(
                            label: 'Employer Responsibilities',
                            icon: Icons.handshake_rounded,
                            color: const Color(0xFF2E5FA8),
                            done: kEmployerResponsibilities
                                .where((GuideTopic g) =>
                                    learning.isGuideRead(g.id))
                                .length,
                            total: kEmployerResponsibilities.length,
                          ),
                          _ProgressRow(
                            label: 'Agreement Clauses',
                            icon: Icons.balance_rounded,
                            color: const Color(0xFFB8892B),
                            done: readClauses,
                            total: totalClauses,
                          ),
                          _ProgressRow(
                            label: 'Real-life Scenarios',
                            icon: Icons.psychology_alt_rounded,
                            color: const Color(0xFF6A5AA8),
                            done: doneScenarios,
                            total: totalScenarios,
                          ),
                          _ProgressRow(
                            label: 'Glossary mastery',
                            icon: Icons.menu_book_rounded,
                            color: AppColors.royal,
                            done: mastered,
                            total: totalTerms,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const SectionHeader(
                        title: 'Category mastery',
                        subtitle: 'Terms marked as understood in each collection.',
                      ),
                      const SizedBox(height: 12),
                      _CategoryMastery(learning: learning),
                      const SizedBox(height: 24),
                      const SectionHeader(
                        title: 'Achievements',
                        subtitle: 'Milestones unlocked as you learn.',
                      ),
                      const SizedBox(height: 12),
                      _Achievements(
                        learning: learning,
                        readGuides: readGuides,
                        readClauses: readClauses,
                        doneScenarios: doneScenarios,
                        savedTotal: savedTotal,
                      ),
                      const SizedBox(height: 26),
                      const SectionHeader(
                        title: 'Settings',
                        subtitle: 'Appearance, notifications and account.',
                      ),
                      const SizedBox(height: 12),
                      _AppearanceCard(learning: learning),
                      const SizedBox(height: 12),
                      _NotificationsCard(learning: learning),
                      const SizedBox(height: 12),
                      _AccountCard(
                        user: user,
                        onEdit: () => _openEditProfile(context),
                        onLogout: () => _confirmLogout(context),
                      ),
                      const SizedBox(height: 12),
                      _ResetProgressCard(
                        onReset: () => _confirmResetProgress(context),
                      ),
                      const ApkDownloadButton(topSpacing: 16),
                      const SizedBox(height: 20),
                      _AboutCard(p: p),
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

  Future<void> _openEditProfile(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) => const _EditProfileSheet(),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final AuthController auth = context.read<AuthController>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Sign out?'),
          content: const Text(
            'Your saved terms, progress and quiz scores stay on this device. You can sign back in anytime.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: context.palette.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await auth.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final LearningController learning = context.read<LearningController>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Reset learning progress?'),
          content: const Text(
            'This clears mastered terms, completed guides, clauses and scenarios, '
            'recently viewed terms, and quiz and practice scores. '
            'Your bookmarks, account, appearance and search history stay saved.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep progress'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: dialogContext.palette.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset progress'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await learning.resetLearningProgress();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Learning progress reset. Your bookmarks are still saved.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

String _formatDate(DateTime date) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final DateTime local = date.toLocal();
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user, required this.onEdit});

  final UserAccount? user;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final String name = user?.name ?? 'WORKTERMS Learner';
    final String email = user?.email ?? 'Local account';
    final String initials = user?.initials ?? 'W';
    final String joined =
        user == null ? '' : 'Member since ${_formatDate(user!.createdAt)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.26),
            blurRadius: 28,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            top: -70,
            right: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    AppColors.gold.withValues(alpha: 0.22),
                    AppColors.gold.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 62,
                    height: 62,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyDeep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.74),
                          ),
                        ),
                        if (joined.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 3),
                          Text(
                            joined,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10.5,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded, size: 17),
                  label: const Text('Edit profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                    minimumSize: const Size(0, 46),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.progress,
    required this.done,
    required this.total,
    required this.completedTopics,
    required this.totalTopics,
    required this.mastered,
    required this.totalTerms,
    required this.saved,
    required this.quizBest,
    required this.quizAttempts,
  });

  final double progress;
  final int done;
  final int total;
  final int completedTopics;
  final int totalTopics;
  final int mastered;
  final int totalTerms;
  final int saved;
  final int quizBest;
  final int quizAttempts;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final int percent = (progress * 100).round();

    final Widget ring = SizedBox(
      width: 142,
      height: 142,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, _) {
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(
                width: 142,
                height: 142,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 11,
                  strokeCap: StrokeCap.round,
                  backgroundColor: p.surfaceAlt,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.gold,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '${(value * 100).round()}%',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    'complete',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                        ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    final Widget stats = Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _StatBox(
                icon: Icons.task_alt_rounded,
                color: const Color(0xFF1F8A70),
                value: '$completedTopics',
                suffix: '/$totalTopics',
                label: 'Topics done',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatBox(
                icon: Icons.menu_book_rounded,
                color: AppColors.royal,
                value: '$mastered',
                suffix: '/$totalTerms',
                label: 'Terms mastered',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _StatBox(
                icon: Icons.bookmark_rounded,
                color: p.gold,
                value: '$saved',
                label: 'Saved items',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatBox(
                icon: Icons.emoji_events_rounded,
                color: const Color(0xFFB05A4A),
                value: quizAttempts == 0 ? '—' : '$quizBest%',
                label: 'Best quiz score',
              ),
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool narrow = constraints.maxWidth < 560;
          if (narrow) {
            return Column(
              children: <Widget>[
                ring,
                const SizedBox(height: 14),
                Text(
                  '$done of $total learning items completed',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                stats,
              ],
            );
          }
          return Row(
            children: <Widget>[
              Column(
                children: <Widget>[
                  ring,
                  const SizedBox(height: 10),
                  Text(
                    '$percent% overall',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$done learning items completed',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Includes understood glossary terms, guides read, clauses read and scenarios solved.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    stats,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.suffix = '',
  });

  final IconData icon;
  final Color color;
  final String value;
  final String suffix;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                      children: <InlineSpan>[
                        TextSpan(text: value),
                        if (suffix.isNotEmpty)
                          TextSpan(
                            text: suffix,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: p.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizScoreCard extends StatelessWidget {
  const _QuizScoreCard({required this.learning});

  final LearningController learning;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool hasAttempts = learning.quizAttempts > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.goldSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.quiz_rounded, size: 20, color: p.gold),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Knowledge Quiz',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      hasAttempts
                          ? '${learning.quizAttempts} ${learning.quizAttempts == 1 ? 'attempt' : 'attempts'} completed'
                          : 'Not attempted yet',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.quiz),
                child: Text(hasAttempts ? 'Retake' : 'Start'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _MiniScore(
                  label: 'Best score',
                  value: hasAttempts ? '${learning.quizBest}%' : '—',
                  color: p.gold,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniScore(
                  label: 'Last score',
                  value: hasAttempts ? '${learning.quizLast}%' : '—',
                  color: const Color(0xFF2E5FA8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniScore(
                  label: 'Out of 20',
                  value: hasAttempts
                      ? '${(learning.quizBest * 20 / 100).round()}'
                      : '—',
                  color: const Color(0xFF1F8A70),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PracticeScoreCard extends StatelessWidget {
  const _PracticeScoreCard({required this.learning});

  final LearningController learning;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool hasAttempts = learning.practiceAttempts > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.goldSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fitness_center_rounded,
                  size: 20,
                  color: p.gold,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Glossary Practice',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      hasAttempts
                          ? '${learning.practiceAttempts} ${learning.practiceAttempts == 1 ? 'session' : 'sessions'} completed'
                          : 'Not practised yet',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.practice),
                child: Text(hasAttempts ? 'Practise' : 'Start'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _MiniScore(
                  label: 'Best score',
                  value: hasAttempts ? '${learning.practiceBest}%' : '—',
                  color: p.gold,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniScore(
                  label: 'Last score',
                  value: hasAttempts ? '${learning.practiceLast}%' : '—',
                  color: const Color(0xFF2E5FA8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniScore(
                  label: 'Question bank',
                  value: '${kGlossaryPracticeQuestions.length}',
                  color: const Color(0xFF1F8A70),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniScore extends StatelessWidget {
  const _MiniScore({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10.5,
                  color: p.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _ModuleProgressCard extends StatelessWidget {
  const _ModuleProgressCard({required this.rows});

  final List<_ProgressRow> rows;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            _ProgressBarRow(row: rows[i]),
            if (i != rows.length - 1) const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _ProgressRow {
  const _ProgressRow({
    required this.label,
    required this.icon,
    required this.color,
    required this.done,
    required this.total,
  });

  final String label;
  final IconData icon;
  final Color color;
  final int done;
  final int total;
}

class _ProgressBarRow extends StatelessWidget {
  const _ProgressBarRow({required this.row});

  final _ProgressRow row;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final double value = row.total == 0 ? 0 : row.done / row.total;
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: row.color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(row.icon, size: 15, color: row.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                row.label,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              '${row.done}/${row.total}  ·  ${(value * 100).round()}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: p.textSecondary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double v, _) {
              return LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: p.surfaceAlt,
                valueColor: AlwaysStoppedAnimation<Color>(row.color),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryMastery extends StatelessWidget {
  const _CategoryMastery({required this.learning});

  final LearningController learning;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < kCategories.length; i++) ...<Widget>[
            Builder(
              builder: (BuildContext context) {
                final GlossaryCategory category = kCategories[i];
                final int total = categoryTermCount(category.id);
                final int done = termsInCategory(category.id)
                    .where((GlossaryTerm t) => learning.isMastered(t.id))
                    .length;
                final double value = total == 0 ? 0 : done / total;
                return Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: category.accent.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            category.icon,
                            size: 14,
                            color: category.accent,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            category.name,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: p.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        Text(
                          '$done/$total',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: p.surfaceAlt,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(category.accent),
                      ),
                    ),
                  ],
                );
              },
            ),
            if (i != kCategories.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _AchievementData {
  const _AchievementData({
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
}

class _Achievements extends StatelessWidget {
  const _Achievements({
    required this.learning,
    required this.readGuides,
    required this.readClauses,
    required this.doneScenarios,
    required this.savedTotal,
  });

  final LearningController learning;
  final int readGuides;
  final int readClauses;
  final int doneScenarios;
  final int savedTotal;

  @override
  Widget build(BuildContext context) {
    final List<_AchievementData> items = <_AchievementData>[
      _AchievementData(
        title: 'First Steps',
        description: 'Mark your first glossary term as understood.',
        icon: Icons.flag_rounded,
        unlocked: learning.masteredCount >= 1,
      ),
      _AchievementData(
        title: 'Term Explorer',
        description: 'Understand 10 glossary terms.',
        icon: Icons.explore_rounded,
        unlocked: learning.masteredCount >= 10,
      ),
      _AchievementData(
        title: 'Rights Champion',
        description: 'Read all 5 employee rights guides.',
        icon: Icons.verified_user_rounded,
        unlocked: kEmployeeRights.every(
          (GuideTopic g) => learning.isGuideRead(g.id),
        ),
      ),
      _AchievementData(
        title: 'Fair Employer',
        description: 'Read all 5 employer responsibility guides.',
        icon: Icons.handshake_rounded,
        unlocked: kEmployerResponsibilities.every(
          (GuideTopic g) => learning.isGuideRead(g.id),
        ),
      ),
      _AchievementData(
        title: 'Clause Reader',
        description: 'Read at least 5 agreement-clause lessons.',
        icon: Icons.balance_rounded,
        unlocked: readClauses >= 5,
      ),
      _AchievementData(
        title: 'Scenario Solver',
        description: 'Complete 5 real-life workplace scenarios.',
        icon: Icons.psychology_alt_rounded,
        unlocked: doneScenarios >= 5,
      ),
      _AchievementData(
        title: 'Quiz Starter',
        description: 'Complete the 20-question knowledge quiz.',
        icon: Icons.quiz_rounded,
        unlocked: learning.quizAttempts >= 1,
      ),
      _AchievementData(
        title: 'High Scorer',
        description: 'Score 75% or higher in the quiz.',
        icon: Icons.emoji_events_rounded,
        unlocked: learning.quizBest >= 75,
      ),
      _AchievementData(
        title: 'Bookmark Collector',
        description: 'Save 5 items for later revision.',
        icon: Icons.bookmark_rounded,
        unlocked: savedTotal >= 5,
      ),
      _AchievementData(
        title: 'Quiz Master',
        description: 'Score 90% or higher in the quiz.',
        icon: Icons.workspace_premium_rounded,
        unlocked: learning.quizBest >= 90,
      ),
    ];

    final int unlockedCount =
        items.where((_AchievementData a) => a.unlocked).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.workspace_premium_rounded, size: 16, color: context.palette.gold),
            const SizedBox(width: 6),
            Text(
              '$unlockedCount of ${items.length} achievements unlocked',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int columns = constraints.maxWidth >= 860 ? 3 : 2;
            const double gap = 10;
            final double width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: items
                  .map(
                    (_AchievementData item) => SizedBox(
                      width: width,
                      child: _AchievementTile(data: item),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.data});

  final _AchievementData data;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool unlocked = data.unlocked;
    final Color accent = unlocked ? p.gold : p.textMuted;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: unlocked ? p.surface : p.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked ? p.gold.withValues(alpha: 0.4) : p.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: unlocked ? 0.16 : 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  unlocked ? data.icon : Icons.lock_outline_rounded,
                  size: 18,
                  color: accent,
                ),
              ),
              const Spacer(),
              if (unlocked)
                Icon(Icons.check_circle_rounded, size: 16, color: p.success)
              else
                Icon(Icons.lock_rounded, size: 14, color: p.textMuted),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            data.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: unlocked ? p.textPrimary : p.textSecondary,
                ),
          ),
          const SizedBox(height: 3),
          Text(
            data.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10.8,
                  height: 1.45,
                ),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({required this.learning});

  final LearningController learning;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    const List<(ThemeMode, String, IconData, String)> options =
        <(ThemeMode, String, IconData, String)>[
      (ThemeMode.system, 'System', Icons.brightness_auto_rounded, 'Follow device'),
      (ThemeMode.light, 'Light', Icons.light_mode_rounded, 'Ivory & navy'),
      (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded, 'Midnight navy'),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: p.goldSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(Icons.palette_rounded, size: 18, color: p.gold),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'App theme',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Choose how WORKTERMS looks on this device.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: options.map((option) {
              final bool active = learning.themeMode == option.$1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: option.$1 == ThemeMode.dark ? 0 : 8,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => learning.setThemeMode(option.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? (Theme.of(context).brightness == Brightness.dark
                                ? p.gold.withValues(alpha: 0.16)
                                : AppColors.navy.withValues(alpha: 0.07))
                            : p.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: active ? p.gold : p.border,
                          width: active ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            option.$3,
                            size: 20,
                            color: active ? p.gold : p.textSecondary,
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              option.$2,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? p.textPrimary
                                    : p.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 1),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              option.$4,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 9.5,
                                color: p.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _NotificationsCard extends StatelessWidget {
  const _NotificationsCard({required this.learning});

  final LearningController learning;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 10, 8),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: p.goldSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    size: 18,
                    color: p.gold,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Notification preferences',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Saved on this device and applied to your reminders.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            value: learning.dailyReminder,
            onChanged: learning.setDailyReminder,
            title: Text(
              'Daily term reminder',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            subtitle: Text(
              'A gentle nudge to learn the term of the day.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            secondary: Icon(
              Icons.wb_sunny_outlined,
              size: 20,
              color: p.textSecondary,
            ),
          ),
          Divider(height: 1, color: p.border),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            value: learning.practiceReminder,
            onChanged: learning.setPracticeReminder,
            title: Text(
              'Practice reminder',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            subtitle: Text(
              'Suggest a scenario or quiz when you have not practised.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            secondary: Icon(
              Icons.fitness_center_rounded,
              size: 20,
              color: p.textSecondary,
            ),
          ),
          Divider(height: 1, color: p.border),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            value: learning.progressSummary,
            onChanged: learning.setProgressSummary,
            title: Text(
              'Progress summary',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            subtitle: Text(
              'Receive a recap of completed topics and quiz scores.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            secondary: Icon(
              Icons.insights_rounded,
              size: 20,
              color: p.textSecondary,
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.user,
    required this.onEdit,
    required this.onLogout,
  });

  final UserAccount? user;
  final VoidCallback onEdit;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: p.goldSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.manage_accounts_rounded,
                  size: 19,
                  color: p.gold,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Account',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Signed in as ${user?.email ?? 'local learner'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Edit profile details'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: p.danger,
                side: BorderSide(color: p.danger.withValues(alpha: 0.45)),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sign out'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResetProgressCard extends StatelessWidget {
  const _ResetProgressCard({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: p.dangerSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.restart_alt_rounded, size: 20, color: p.danger),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Reset learning progress',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Start fresh with mastery, completed topics and scores. Bookmarks and account details remain untouched.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onReset,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.danger,
                    side: BorderSide(color: p.danger.withValues(alpha: 0.4)),
                  ),
                  icon: const Icon(Icons.restart_alt_rounded, size: 17),
                  label: const Text('Reset progress'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.p});

  final AppPalette p;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline_rounded, size: 18, color: p.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'WORKTERMS · Version 1.0.0',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'An offline-first learning guide for employment terms, employee rights, employer responsibilities, agreement clauses and workplace scenarios. '
                  'Your account, bookmarks, quiz scores and progress are stored only on this device.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final UserAccount? user = context.read<AuthController>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final AuthController auth = context.read<AuthController>();
    final bool success = await auth.updateProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );
    if (!mounted || !success) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AuthController auth = context.watch<AuthController>();
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Edit profile',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Update the name and email shown on your WORKTERMS profile.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                if (auth.error != null) ...<Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.dangerSoft,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: p.danger.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      auth.error!,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: p.danger,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  'Full name',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: _nameController,
                  enabled: !auth.busy,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.name,
                  onChanged: (_) => auth.clearError(),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Meera Sharma',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Email address',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: _emailController,
                  enabled: !auth.busy,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  validator: Validators.email,
                  onChanged: (_) => auth.clearError(),
                  onFieldSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    hintText: 'you@example.com',
                    prefixIcon: Icon(Icons.alternate_email_rounded, size: 19),
                  ),
                ),
                const SizedBox(height: 22),
                GoldButton(
                  label: 'Save Changes',
                  loading: auth.busy,
                  onPressed: auth.busy ? null : _save,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed:
                        auth.busy ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
