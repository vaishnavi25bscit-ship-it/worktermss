import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/section_header.dart';
import 'package:workterms/data/content/category_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';
import 'package:workterms/features/glossary/presentation/widgets/term_card.dart';

/// Lists every glossary term inside one category, with in-category search.
class CategoryTermsScreen extends StatefulWidget {
  const CategoryTermsScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  State<CategoryTermsScreen> createState() => _CategoryTermsScreenState();
}

class _CategoryTermsScreenState extends State<CategoryTermsScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  bool _needsReviewOnly = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String categoryId = widget.categoryId;
    final GlossaryCategory category =
        kCategories.firstWhere((GlossaryCategory c) => c.id == categoryId);
    final List<GlossaryTerm> allTerms = termsInCategory(categoryId);
    final LearningController learning = context.watch<LearningController>();
    final List<GlossaryTerm> baseTerms = _query.trim().isEmpty
        ? allTerms
        : searchGlossary(_query, categoryId: categoryId);
    final List<GlossaryTerm> terms = _needsReviewOnly
        ? baseTerms
            .where((GlossaryTerm t) => !learning.isMastered(t.id))
            .toList(growable: false)
        : baseTerms;
    final int mastered = allTerms
        .where((GlossaryTerm t) => learning.isMastered(t.id))
        .length;
    final double progress =
        allTerms.isEmpty ? 0 : mastered / allTerms.length;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            expandedHeight: 236,
            backgroundColor: Color.lerp(category.accent, AppColors.navyDeep, 0.35),
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ),
            flexibleSpace: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double top = MediaQuery.paddingOf(context).top;
                final bool collapsed =
                    constraints.maxHeight <= kToolbarHeight + top + 14;
                return FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  titlePadding: const EdgeInsetsDirectional.only(
                    start: 64,
                    end: 20,
                    bottom: 16,
                  ),
                  title: collapsed
                      ? Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        )
                      : null,
                  background: _CategoryHero(category: category, count: allTerms.length),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Reveal(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: context.palette.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: context.palette.border),
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: category.accent.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  Icons.insights_rounded,
                                  color: category.accent,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Category mastery',
                                      style: Theme.of(context).textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 7,
                                        backgroundColor: context.palette.surfaceAlt,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          category.accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                '$mastered/${allTerms.length}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Reveal(
                        delay: const Duration(milliseconds: 60),
                        child: TextField(
                          controller: _controller,
                          onChanged: (String value) =>
                              setState(() => _query = value),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search ${category.shortName.toLowerCase()} terms…',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: category.accent,
                            ),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () {
                                      _controller.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilterChip(
                        selected: _needsReviewOnly,
                        onSelected: (bool value) =>
                            setState(() => _needsReviewOnly = value),
                        avatar: Icon(
                          _needsReviewOnly
                              ? Icons.school_rounded
                              : Icons.school_outlined,
                          size: 16,
                          color: _needsReviewOnly
                              ? category.accent
                              : context.palette.textMuted,
                        ),
                        label: Text(
                          'Needs review (${allTerms.length - mastered})',
                        ),
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        selectedColor:
                            category.accent.withValues(alpha: 0.13),
                        side: BorderSide(
                          color: _needsReviewOnly
                              ? category.accent.withValues(alpha: 0.45)
                              : context.palette.border,
                        ),
                      ),
                      const SizedBox(height: 22),
                      SectionHeader(
                        title: _query.trim().isEmpty
                            ? 'Terms in this category'
                            : '${terms.length} ${terms.length == 1 ? 'match' : 'matches'} for "$_query"',
                        subtitle: _query.trim().isEmpty
                            ? '${terms.length} entries · tap any card to learn more'
                            : 'Searching inside ${category.name}',
                      ),
                      const SizedBox(height: 14),
                      if (terms.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 32,
                          ),
                          decoration: BoxDecoration(
                            color: context.palette.surface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: context.palette.border),
                          ),
                          child: Column(
                            children: <Widget>[
                              Icon(
                                Icons.search_off_rounded,
                                size: 36,
                                color: category.accent,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _query.trim().isEmpty
                                    ? 'Nothing left to review'
                                    : 'No terms match "$_query" in ${category.name}.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _query.trim().isEmpty
                                    ? 'You have marked every term in ${category.name} as understood. Turn off the review filter to browse them again.'
                                    : 'Try a shorter keyword or clear the search to see all ${allTerms.length} terms.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              TextButton.icon(
                                onPressed: () {
                                  _controller.clear();
                                  setState(() {
                                    _query = '';
                                    _needsReviewOnly = false;
                                  });
                                },
                                icon: const Icon(Icons.restart_alt_rounded),
                                label: const Text('Show all terms'),
                              ),
                            ],
                          ),
                        )
                      else
                        for (int i = 0; i < terms.length; i++) ...<Widget>[
                          Reveal(
                            delay: Duration(milliseconds: 30 * (i % 8)),
                            child: GlossaryTermCard(
                              term: terms[i],
                              highlight: _query.trim().isEmpty
                                  ? null
                                  : _query.trim(),
                              showCategory: false,
                            ),
                          ),
                          if (i != terms.length - 1) const SizedBox(height: 12),
                        ],
                      const SizedBox(height: 28),
                      Text(
                        'Explore other categories',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kCategories
                            .where((GlossaryCategory c) => c.id != categoryId)
                            .map(
                              (GlossaryCategory other) => ActionChip(
                                avatar: Icon(
                                  other.icon,
                                  size: 16,
                                  color: other.accent,
                                ),
                                label: Text(
                                  '${other.shortName} · ${categoryTermCount(other.id)}',
                                ),
                                onPressed: () => Navigator.of(context)
                                    .pushReplacementNamed(
                                  AppRoutes.category,
                                  arguments: other.id,
                                ),
                              ),
                            )
                            .toList(growable: false),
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
}

class _CategoryHero extends StatelessWidget {
  const _CategoryHero({required this.category, required this.count});

  final GlossaryCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                Color.lerp(category.accent, AppColors.navyDeep, 0.4)!,
                category.accent,
                Color.lerp(category.accent, AppColors.navy, 0.55)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          right: -30,
          top: -30,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1.4),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 22,
          child: Icon(
            category.icon,
            size: 128,
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        Positioned(
          left: 22,
          right: 150,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PillBadge(
                label: '$count TERMS',
                icon: Icons.auto_stories_rounded,
                background: Colors.white.withValues(alpha: 0.14),
                foreground: Colors.white,
                border: Colors.white.withValues(alpha: 0.24),
              ),
              const SizedBox(height: 12),
              Text(
                category.name,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                category.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
