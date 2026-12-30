import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/bookmark_button.dart';
import 'package:workterms/data/content/clause_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/content/guide_data.dart';
import 'package:workterms/data/models/agreement_clause.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';

/// Locally persisted bookmarks for glossary terms, rights guides and clauses.
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    this.onBrowseGlossary,
    this.onBrowseLearn,
  });

  final VoidCallback? onBrowseGlossary;
  final VoidCallback? onBrowseLearn;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _filter = 0;
  String _query = '';

  static const List<String> _filters = <String>[
    'All',
    'Terms',
    'Rights & Duties',
    'Clauses',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(String haystack, String query) =>
      haystack.toLowerCase().contains(query);

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    LearningController learning,
    int total,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Clear all saved items?'),
          content: Text(
            'This removes all $total bookmarked terms, guides and clauses from this device. Learning progress and scores stay saved.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep saved'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: dialogContext.palette.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear all'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await learning.clearBookmarks();
    if (!context.mounted) return;
    _clearSearch();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('All saved items cleared.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final LearningController learning = context.watch<LearningController>();

    final List<String> termIds = learning.savedIdsOf(BookmarkKind.term);
    final List<String> guideIds = learning.savedIdsOf(BookmarkKind.guide);
    final List<String> clauseIds = learning.savedIdsOf(BookmarkKind.clause);

    final List<GlossaryTerm> savedTerms = termIds
        .map(termById)
        .whereType<GlossaryTerm>()
        .toList(growable: false);
    final List<GuideTopic> savedGuides = guideIds
        .map(guideById)
        .whereType<GuideTopic>()
        .toList(growable: false);
    final List<AgreementClause> savedClauses = clauseIds
        .map(clauseById)
        .whereType<AgreementClause>()
        .toList(growable: false);

    final String query = _query.trim().toLowerCase();
    final List<GlossaryTerm> filteredTerms = query.isEmpty
        ? savedTerms
        : savedTerms
            .where((GlossaryTerm term) => _matches(
                  '${term.term} ${term.simpleExplanation} ${term.definition} '
                  '${categoryById(term.categoryId).name}',
                  query,
                ))
            .toList(growable: false);
    final List<GuideTopic> filteredGuides = query.isEmpty
        ? savedGuides
        : savedGuides
            .where((GuideTopic guide) => _matches(
                  '${guide.title} ${guide.summary} ${guide.category}',
                  query,
                ))
            .toList(growable: false);
    final List<AgreementClause> filteredClauses = query.isEmpty
        ? savedClauses
        : savedClauses
            .where((AgreementClause clause) => _matches(
                  '${clause.title} ${clause.simpleMeaning} ${clause.example}',
                  query,
                ))
            .toList(growable: false);

    final int total =
        savedTerms.length + savedGuides.length + savedClauses.length;
    final int visibleCount = (_filter == 0 || _filter == 1
            ? filteredTerms.length
            : 0) +
        (_filter == 0 || _filter == 2 ? filteredGuides.length : 0) +
        (_filter == 0 || _filter == 3 ? filteredClauses.length : 0);
    final bool hasQuery = query.isNotEmpty;
    final bool showTerms = _filter == 0 || _filter == 1;
    final bool showGuides = _filter == 0 || _filter == 2;
    final bool showClauses = _filter == 0 || _filter == 3;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1140),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Reveal(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Saved',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineLarge
                                        ?.copyWith(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Your bookmarked terms, rights guides and clauses — stored on this device.',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (total > 0)
                              TextButton.icon(
                                onPressed: () =>
                                    _confirmClearAll(context, learning, total),
                                icon: const Icon(
                                  Icons.delete_sweep_rounded,
                                  size: 18,
                                ),
                                label: const Text('Clear'),
                                style: TextButton.styleFrom(
                                  foregroundColor: p.danger,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: p.goldSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: p.gold.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Column(
                                children: <Widget>[
                                  Text(
                                    '$total',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontSize: 18,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? p.gold
                                              : p.navy,
                                        ),
                                  ),
                                  Text(
                                    'saved',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? p.gold
                                              : p.navy,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        child: Row(
                          children: List<Widget>.generate(_filters.length, (int i) {
                            final bool active = _filter == i;
                            final List<int> counts = <int>[
                              total,
                              savedTerms.length,
                              savedGuides.length,
                              savedClauses.length,
                            ];
                            return Padding(
                              padding: EdgeInsets.only(
                                right: i == _filters.length - 1 ? 0 : 8,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(100),
                                onTap: () => setState(() => _filter = i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active ? AppColors.navy : p.surface,
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.gold
                                          : p.border,
                                      width: active ? 1.4 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    '${_filters[i]} (${counts[i]})',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? Colors.white
                                          : p.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      if (total > 0) ...<Widget>[
                        const SizedBox(height: 14),
                        _SavedSearchBox(
                          controller: _searchController,
                          hasQuery: hasQuery,
                          onChanged: (String value) =>
                              setState(() => _query = value),
                          onClear: _clearSearch,
                        ),
                        if (hasQuery) ...<Widget>[
                          const SizedBox(height: 9),
                          Text(
                            '$visibleCount ${visibleCount == 1 ? 'match' : 'matches'} for "${_query.trim()}"',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (total == 0)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _EmptyState(
                      onBrowseGlossary: widget.onBrowseGlossary,
                      onBrowseLearn: widget.onBrowseLearn,
                    ),
                  ),
                ),
              ),
            )
          else if ((_filter == 1 && savedTerms.isEmpty) ||
              (_filter == 2 && savedGuides.isEmpty) ||
              (_filter == 3 && savedClauses.isEmpty))
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _FilterEmpty(filter: _filters[_filter]),
                  ),
                ),
              ),
            )
          else if (hasQuery && visibleCount == 0)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _SavedNoMatches(query: _query.trim(), onClear: _clearSearch),
                  ),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (showTerms && filteredTerms.isNotEmpty) ...<Widget>[
                          _GroupLabel(
                            icon: Icons.menu_book_rounded,
                            label: 'Glossary terms',
                            count: filteredTerms.length,
                          ),
                          const SizedBox(height: 10),
                          for (int i = 0; i < filteredTerms.length; i++) ...<Widget>[
                            _SavedTermTile(term: filteredTerms[i]),
                            if (i != filteredTerms.length - 1)
                              const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 22),
                        ],
                        if (showGuides && filteredGuides.isNotEmpty) ...<Widget>[
                          _GroupLabel(
                            icon: Icons.verified_user_rounded,
                            label: 'Rights & responsibilities',
                            count: filteredGuides.length,
                          ),
                          const SizedBox(height: 10),
                          for (int i = 0; i < filteredGuides.length; i++) ...<Widget>[
                            _SavedGuideTile(topic: filteredGuides[i]),
                            if (i != filteredGuides.length - 1)
                              const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 22),
                        ],
                        if (showClauses && filteredClauses.isNotEmpty) ...<Widget>[
                          _GroupLabel(
                            icon: Icons.balance_rounded,
                            label: 'Agreement clauses',
                            count: filteredClauses.length,
                          ),
                          const SizedBox(height: 10),
                          for (int i = 0; i < filteredClauses.length; i++) ...<Widget>[
                            _SavedClauseTile(clause: filteredClauses[i]),
                            if (i != filteredClauses.length - 1)
                              const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 22),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 36)),
        ],
      ),
    );
  }
}

class _SavedSearchBox extends StatelessWidget {
  const _SavedSearchBox({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: p.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search your saved terms, guides and clauses…',
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 6, right: 2),
            child: Icon(Icons.search_rounded, size: 21),
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  tooltip: 'Clear saved search',
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 18),
                )
              : null,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        ),
      ),
    );
  }
}

class _SavedNoMatches extends StatelessWidget {
  const _SavedNoMatches({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 32,
              color: p.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No saved items match "$query"',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 7),
          Text(
            'Try a shorter word, a different term, or clear the search to see everything you saved.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Clear search'),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Row(
      children: <Widget>[
        Icon(icon, size: 17, color: p.gold),
        const SizedBox(width: 7),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 6),
        Text(
          '· $count',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SavedTermTile extends StatelessWidget {
  const _SavedTermTile({required this.term});

  final GlossaryTerm term;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final GlossaryCategory category = categoryById(term.categoryId);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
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
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: category.accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(category.icon, color: category.accent, size: 21),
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
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        category.name,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: category.accent,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        term.simpleExplanation,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                BookmarkButton(termId: term.id, size: 38),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedGuideTile extends StatelessWidget {
  const _SavedGuideTile({required this.topic});

  final GuideTopic topic;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color accent =
        topic.isRight ? const Color(0xFF1F8A70) : const Color(0xFF2E5FA8);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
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
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(topic.icon, color: accent, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        topic.isRight ? 'EMPLOYEE RIGHT' : 'EMPLOYER DUTY',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        topic.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topic.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                BookmarkButton(
                  termId: topic.id,
                  kind: BookmarkKind.guide,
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

class _SavedClauseTile extends StatelessWidget {
  const _SavedClauseTile({required this.clause});

  final AgreementClause clause;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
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
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: p.goldSoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(clause.icon, color: p.gold, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        clause.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        clause.simpleMeaning,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    this.onBrowseGlossary,
    this.onBrowseLearn,
  });

  final VoidCallback? onBrowseGlossary;
  final VoidCallback? onBrowseLearn;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: p.goldSoft,
              shape: BoxShape.circle,
              border: Border.all(color: p.gold.withValues(alpha: 0.3)),
            ),
            child: Icon(
              Icons.bookmark_border_rounded,
              size: 36,
              color: p.gold,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Nothing saved yet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Text(
              'Tap the bookmark icon on any glossary term, employee rights guide or agreement clause to keep it here for quick revision.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              if (onBrowseGlossary != null)
                FilledButton.icon(
                  onPressed: onBrowseGlossary,
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: const Text('Browse glossary'),
                ),
              if (onBrowseLearn != null)
                OutlinedButton.icon(
                  onPressed: onBrowseLearn,
                  icon: const Icon(Icons.school_rounded, size: 18),
                  label: const Text('Explore learning'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterEmpty extends StatelessWidget {
  const _FilterEmpty({required this.filter});

  final String filter;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.bookmark_border_rounded, size: 36, color: p.textMuted),
          const SizedBox(height: 10),
          Text(
            'No saved items in "$filter" yet.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Bookmark something from this category and it will appear here.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
