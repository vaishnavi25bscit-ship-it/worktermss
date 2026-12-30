import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/theme/app_tokens.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/apk_download_button.dart';
import 'package:workterms/core/widgets/app_buttons.dart';
import 'package:workterms/core/widgets/bookmark_button.dart';
import 'package:workterms/core/widgets/section_header.dart';
import 'package:workterms/data/content/category_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/data/models/user_account.dart';
import 'package:workterms/state/auth_controller.dart';
import 'package:workterms/state/learning_controller.dart';

/// Interactive home dashboard with daily term, categories and quick learning.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onSelectTab,
    this.onOpenLearn,
  });

  final ValueChanged<int> onSelectTab;
  final ValueChanged<int>? onOpenLearn;

  Future<void> _confirmClearRecents(
    BuildContext context,
    LearningController learning,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Clear recently viewed?'),
          content: const Text(
            'This removes your recently viewed terms shelf. Your mastered terms and bookmarks stay saved.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await learning.clearRecentlyViewed();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Recently viewed terms cleared.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _greeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final UserAccount? user = context.watch<AuthController>().user;
    final LearningController learning = context.watch<LearningController>();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final GlossaryTerm daily = termOfTheDay();
    final GlossaryCategory dailyCategory = categoryById(daily.categoryId);
    final List<GlossaryTerm> featured = featuredGlossaryTerms();
    final List<GlossaryTerm> recents = learning.recentlyViewed
        .map(termById)
        .whereType<GlossaryTerm>()
        .toList(growable: false);
    final double gutter = AppBreakpoints.horizontalPadding(
      MediaQuery.sizeOf(context).width,
    );

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1140),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 18, gutter, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Reveal(
                        child: _Header(
                          greeting: _greeting(),
                          user: user,
                          isDark: isDark,
                          onToggleTheme: () => learning.setThemeMode(
                            isDark ? ThemeMode.light : ThemeMode.dark,
                          ),
                          onAvatarTap: () => onSelectTab(4),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Reveal(
                        delay: const Duration(milliseconds: 60),
                        child: _HeroCard(
                          firstName: user?.firstName ?? 'Learner',
                          learning: learning,
                          onSearchTap: () => onSelectTab(1),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Reveal(
                        delay: const Duration(milliseconds: 110),
                        child: _SearchShortcut(
                          onTap: () => onSelectTab(1),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _PopularChips(),
                      const SizedBox(height: 26),
                      SectionHeader(
                        title: 'Term of the day',
                        subtitle: 'A new employment term to learn every day.',
                        actionLabel: 'Glossary',
                        onAction: () => onSelectTab(1),
                      ),
                      const SizedBox(height: 12),
                      Reveal(
                        delay: const Duration(milliseconds: 140),
                        child: _DailyTermCard(
                          term: daily,
                          category: dailyCategory,
                        ),
                      ),
                      if (featured.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 26),
                        SectionHeader(
                          title: 'Featured terms',
                          subtitle:
                              'Essential salary, probation and notice terms at a glance.',
                          actionLabel: 'Search',
                          onAction: () => onSelectTab(1),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 122,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            itemCount: featured.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (BuildContext context, int index) {
                              return _FeaturedTermCard(term: featured[index]);
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 26),
                      SectionHeader(
                        title: 'Explore by category',
                        subtitle: '${kCategories.length} focused collections, $totalGlossaryCount terms.',
                        actionLabel: 'View all',
                        onAction: () => onSelectTab(1),
                      ),
                      const SizedBox(height: 12),
                      _CategoryGrid(
                        learning: learning,
                        onOpen: (GlossaryCategory category) {
                          Navigator.of(context).pushNamed(
                            AppRoutes.category,
                            arguments: category.id,
                          );
                        },
                      ),
                      if (recents.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 26),
                        SectionHeader(
                          title: 'Recently viewed',
                          subtitle: 'Pick up where you left off.',
                          actionLabel: 'Clear',
                          onAction: () => _confirmClearRecents(context, learning),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 128,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            itemCount: recents.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (BuildContext context, int index) {
                              return _RecentTermCard(term: recents[index]);
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 26),
                      SectionHeader(
                        title: 'Learn & practise',
                        subtitle: 'Rights, responsibilities, contract clauses and real scenarios.',
                        actionLabel: 'Open Learn',
                        onAction: () => onSelectTab(2),
                      ),
                      const SizedBox(height: 12),
                      _QuickLearnGrid(
                        onSelectTab: onSelectTab,
                        onOpenLearn: onOpenLearn,
                      ),
                      const ApkDownloadButton(topSpacing: 22),
                      const SizedBox(height: 24),
                      _LegalNote(p: p),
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
}

class _Header extends StatelessWidget {
  const _Header({
    required this.greeting,
    required this.user,
    required this.isDark,
    required this.onToggleTheme,
    required this.onAvatarTap,
  });

  final String greeting;
  final UserAccount? user;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '$greeting,',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 1),
              Text(
                user?.firstName ?? 'Learner',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ),
        _IconCircleButton(
          tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onTap: onToggleTheme,
        ),
        const SizedBox(width: 10),
        Semantics(
          button: true,
          label: 'Open profile and settings',
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onAvatarTap,
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: p.gold.withValues(alpha: 0.32),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                user?.initials ?? 'W',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyDeep,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IconCircleButton extends StatelessWidget {
  const _IconCircleButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Widget button = InkWell(
      borderRadius: BorderRadius.circular(23),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: p.surface,
          shape: BoxShape.circle,
          border: Border.all(color: p.border),
        ),
        child: Icon(icon, size: 20, color: p.textSecondary),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.firstName,
    required this.learning,
    required this.onSearchTap,
  });

  final String firstName;
  final LearningController learning;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.28),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            top: -70,
            right: -58,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    AppColors.gold.withValues(alpha: 0.26),
                    AppColors.gold.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: -26,
            child: Icon(
              Icons.balance_rounded,
              size: 118,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 12,
                      color: AppColors.goldBright,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'WORKTERMS DAILY',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: AppColors.goldBright,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Know your terms,\n$firstName.',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 27,
                  height: 1.18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Read your offer, payslip and policies with confidence — in plain language.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  height: 1.55,
                  color: Colors.white.withValues(alpha: 0.74),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _HeroStat(
                    value: '$totalGlossaryCount',
                    label: 'terms',
                    icon: Icons.menu_book_rounded,
                  ),
                  _HeroStat(
                    value: '${learning.masteredCount}',
                    label: 'understood',
                    icon: Icons.verified_rounded,
                  ),
                  _HeroStat(
                    value: '${learning.quizBest}%',
                    label: 'quiz best',
                    icon: Icons.emoji_events_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GoldButton(
                label: 'Search the glossary',
                icon: Icons.search_rounded,
                onPressed: onSearchTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: AppColors.goldBright),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.66),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchShortcut extends StatelessWidget {
  const _SearchShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: <Widget>[
                Icon(Icons.search_rounded, size: 22, color: p.textMuted),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Search CTC, probation, notice period…',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: p.textMuted,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.goldSoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    'Search',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? p.gold
                          : p.navy,
                    ),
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

class _PopularChips extends StatelessWidget {
  const _PopularChips();

  static const List<String> _wordIds = <String>[
    'ctc',
    'notice-period',
    'provident-fund',
    'posh',
    'overtime',
    'probation-period',
  ];

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final List<GlossaryTerm> terms = _wordIds
        .map(termById)
        .whereType<GlossaryTerm>()
        .toList(growable: false);
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: terms.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final GlossaryTerm term = terms[index];
          return ActionChip(
            label: Text(term.term),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            backgroundColor: p.surface,
            side: BorderSide(color: p.border),
            labelStyle: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.term,
                arguments: term.id,
              );
            },
          );
        },
      ),
    );
  }
}

class _DailyTermCard extends StatelessWidget {
  const _DailyTermCard({required this.term, required this.category});

  final GlossaryTerm term;
  final GlossaryCategory category;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.term,
            arguments: term.id,
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: category.accent.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        category.icon,
                        color: category.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            term.term,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            category.name,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: category.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    BookmarkButton(termId: term.id, size: 38),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  term.simpleExplanation,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: p.textPrimary,
                        height: 1.6,
                      ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border(
                      left: BorderSide(color: p.gold, width: 3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          term.example,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: p.textSecondary,
                                height: 1.55,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Text(
                      'Read full explanation',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.gold,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: p.gold),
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

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.learning, required this.onOpen});

  final LearningController learning;
  final ValueChanged<GlossaryCategory> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final int columns = width >= 900 ? 3 : (width >= 560 ? 2 : 2);
        const double gap = 12;
        final double cardWidth =
            (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: kCategories.map((GlossaryCategory category) {
            final List<GlossaryTerm> terms = termsInCategory(category.id);
            final int mastered = terms
                .where((GlossaryTerm t) => learning.isMastered(t.id))
                .length;
            return SizedBox(
              width: cardWidth,
              child: _CategoryCard(
                category: category,
                count: terms.length,
                mastered: mastered,
                onTap: () => onOpen(category),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.mastered,
    required this.onTap,
  });

  final GlossaryCategory category;
  final int count;
  final int mastered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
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
                    color: category.accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(category.icon, color: category.accent, size: 20),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '$count terms',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: p.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              category.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    height: 1.45,
                  ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: count == 0 ? 0 : mastered / count,
                minHeight: 4,
                backgroundColor: p.surfaceAlt,
                valueColor: AlwaysStoppedAnimation<Color>(category.accent),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              mastered == 0
                  ? 'Tap to explore'
                  : '$mastered of $count understood',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedTermCard extends StatelessWidget {
  const _FeaturedTermCard({required this.term});

  final GlossaryTerm term;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final GlossaryCategory category = categoryById(term.categoryId);
    return PressableScale(
      onTap: () => AppNavigator.toTerm(context, term.id),
      child: Container(
        width: 208,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadii.extraLarge,
          border: Border.all(color: p.border),
          boxShadow: AppShadows.soft(p.shadow),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: category.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    category.icon,
                    size: 14,
                    color: category.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category.shortName.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          letterSpacing: 0.8,
                          color: category.accent,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              term.term,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 3),
            Expanded(
              child: Text(
                term.simpleExplanation,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10.5,
                      height: 1.35,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTermCard extends StatelessWidget {
  const _RecentTermCard({required this.term});

  final GlossaryTerm term;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final GlossaryCategory category = categoryById(term.categoryId);
    return PressableScale(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.term,
        arguments: term.id,
      ),
      child: Container(
        width: 212,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: category.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    category.icon,
                    size: 15,
                    color: category.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    term.term,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              term.simpleExplanation,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    height: 1.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLearnGrid extends StatelessWidget {
  const _QuickLearnGrid({
    required this.onSelectTab,
    this.onOpenLearn,
  });

  final ValueChanged<int> onSelectTab;
  final ValueChanged<int>? onOpenLearn;

  @override
  Widget build(BuildContext context) {
    final List<_QuickLearnData> items = <_QuickLearnData>[
      const _QuickLearnData(
        title: 'Employee Rights',
        subtitle: 'Wages, hours, leave & safety',
        icon: Icons.verified_user_rounded,
        color: Color(0xFF1F8A70),
        section: 0,
      ),
      const _QuickLearnData(
        title: 'Employer Duties',
        subtitle: 'Fair pay, safety & benefits',
        icon: Icons.handshake_rounded,
        color: Color(0xFF2E5FA8),
        section: 1,
      ),
      const _QuickLearnData(
        title: 'Agreement Clauses',
        subtitle: 'Decode contract language',
        icon: Icons.balance_rounded,
        color: Color(0xFFB8892B),
        section: 2,
      ),
      const _QuickLearnData(
        title: 'Real-life Scenarios',
        subtitle: 'Practise workplace decisions',
        icon: Icons.psychology_alt_rounded,
        color: Color(0xFF6A5AA8),
        section: 3,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final int columns = width >= 900 ? 4 : 2;
        const double gap = 12;
        final double cardWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final _QuickLearnData item in items)
              SizedBox(
                width: cardWidth,
                child: _QuickLearnCard(
                  data: item,
                  onTap: () {
                    if (onOpenLearn != null) {
                      onOpenLearn!(item.section);
                    } else {
                      onSelectTab(2);
                    }
                  },
                ),
              ),
            SizedBox(
              width: cardWidth,
              child: _QuickLearnCard(
                data: const _QuickLearnData(
                  title: 'Knowledge Quiz',
                  subtitle: '20 questions, instant feedback',
                  icon: Icons.quiz_rounded,
                  color: Color(0xFFB05A4A),
                  section: 0,
                ),
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.quiz),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _QuickLearnCard(
                data: const _QuickLearnData(
                  title: 'Rights Awareness',
                  subtitle: 'Pay, leave & protections',
                  icon: Icons.verified_user_rounded,
                  color: Color(0xFF1F8A70),
                  section: 0,
                ),
                onTap: () => AppNavigator.toAwareness(context),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _QuickLearnCard(
                data: const _QuickLearnData(
                  title: 'Your Responsibilities',
                  subtitle: 'Agreements, policies & conduct',
                  icon: Icons.handshake_rounded,
                  color: Color(0xFF2E5FA8),
                  section: 0,
                ),
                onTap: () => AppNavigator.toResponsibilities(context),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _QuickLearnCard(
                data: const _QuickLearnData(
                  title: 'Glossary Practice',
                  subtitle: 'MCQs with instant explanations',
                  icon: Icons.fitness_center_rounded,
                  color: Color(0xFFB8892B),
                  section: 0,
                ),
                onTap: () => AppNavigator.toPractice(context),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuickLearnData {
  const _QuickLearnData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.section,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int section;
}

class _QuickLearnCard extends StatelessWidget {
  const _QuickLearnCard({required this.data, required this.onTap});

  final _QuickLearnData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: p.border),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: p.shadow,
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(data.icon, size: 19, color: data.color),
            ),
            const SizedBox(height: 11),
            Text(
              data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 3),
            Text(
              data.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10.8,
                    height: 1.4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalNote extends StatelessWidget {
  const _LegalNote({required this.p});

  final AppPalette p;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline_rounded, size: 17, color: p.textMuted),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'WORKTERMS is an educational guide, not legal advice. '
              'Laws and company policies vary — always check your own contract and current rules.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
