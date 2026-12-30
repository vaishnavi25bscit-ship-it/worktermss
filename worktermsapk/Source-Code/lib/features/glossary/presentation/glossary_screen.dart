import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/data/content/category_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';
import 'package:workterms/features/glossary/presentation/widgets/term_card.dart';

/// Searchable, filterable glossary with suggestions and recent searches.
class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  String _query = '';
  String? _selectedCategory;
  bool _searchFocused = false;
  bool _bookmarkedOnly = false;
  bool _masteredOnly = false;
  _ResultSort _sort = _ResultSort.relevance;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _searchFocus.removeListener(_onFocusChanged);
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_searchFocus.hasFocus != _searchFocused) {
      setState(() => _searchFocused = _searchFocus.hasFocus);
    }
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
  }

  void _applySearch(String value) {
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _searchFocus.unfocus();
    setState(() => _query = value);
    context.read<LearningController>().addSearch(value);
  }

  void _submitSearch(String value) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      context.read<LearningController>().addSearch(trimmed);
    }
    setState(() => _query = value);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _resetFilters() {
    _clearSearch();
    setState(() {
      _selectedCategory = null;
      _bookmarkedOnly = false;
      _masteredOnly = false;
      _sort = _ResultSort.relevance;
    });
  }

  Future<void> _confirmClearSearchHistory() async {
    final LearningController learning = context.read<LearningController>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Clear recent searches?'),
          content: const Text(
            'This removes your saved search phrases from this device. Your bookmarks and learning progress stay intact.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep history'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear history'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await learning.clearSearchHistory();
  }

  List<GlossaryTerm> get _results {
    final List<GlossaryTerm> base;
    if (_query.trim().isNotEmpty) {
      final List<GlossaryTerm> found = searchGlossary(_query);
      base = _selectedCategory == null
          ? found
          : found
              .where((GlossaryTerm t) => t.categoryId == _selectedCategory)
              .toList(growable: false);
    } else if (_selectedCategory != null) {
      base = termsInCategory(_selectedCategory!);
    } else {
      base = List<GlossaryTerm>.of(kGlossaryTerms)
        ..sort((GlossaryTerm a, GlossaryTerm b) => a.term.compareTo(b.term));
    }
    if (_sort == _ResultSort.relevance) return base;
    final List<GlossaryTerm> sorted = List<GlossaryTerm>.of(base)
      ..sort((GlossaryTerm a, GlossaryTerm b) => a.term.compareTo(b.term));
    if (_sort == _ResultSort.za) {
      return sorted.reversed.toList(growable: false);
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final LearningController learning = context.watch<LearningController>();
    final bool hasQuery = _query.trim().isNotEmpty;
    final List<String> suggestions =
        hasQuery ? searchSuggestions(_query, limit: 5) : const <String>[];
    final List<GlossaryTerm> allResults = _results;
    final List<GlossaryTerm> results = allResults
        .where((GlossaryTerm term) =>
            (!_bookmarkedOnly || learning.isBookmarked(term.id)) &&
            (!_masteredOnly || learning.isMastered(term.id)))
        .toList(growable: false);
    final bool showSuggestions =
        hasQuery && suggestions.isNotEmpty && _searchFocused;
    final bool hasFilters = hasQuery ||
        _selectedCategory != null ||
        _bookmarkedOnly ||
        _masteredOnly;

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
                        child: _Header(
                          total: totalGlossaryCount,
                          savedCount: learning.savedIdsOf(BookmarkKind.term).length,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Reveal(
                        delay: const Duration(milliseconds: 80),
                        child: _SearchBox(
                          controller: _searchController,
                          focusNode: _searchFocus,
                          hasQuery: _query.isNotEmpty,
                          onChanged: _onQueryChanged,
                          onSubmitted: _submitSearch,
                          onClear: _clearSearch,
                        ),
                      ),
                      if (showSuggestions) ...<Widget>[
                        const SizedBox(height: 8),
                        _SuggestionPanel(
                          suggestions: suggestions,
                          query: _query,
                          onSelected: _applySearch,
                        ),
                      ],
                      if (!hasQuery) ...<Widget>[
                        const SizedBox(height: 12),
                        _QuickSearchChips(
                          onSelected: _applySearch,
                          onCategorySelected: (String id) {
                            setState(() => _selectedCategory = id);
                          },
                        ),
                      ],
                      if (!hasQuery &&
                          learning.searchHistory.isNotEmpty &&
                          (_searchFocused || _selectedCategory == null)) ...<Widget>[
                        const SizedBox(height: 16),
                        _RecentSearches(
                          history: learning.searchHistory,
                          onSelected: _applySearch,
                          onRemove: (String q) => learning.removeSearch(q),
                          onClearAll: _confirmClearSearchHistory,
                        ),
                      ],
                      const SizedBox(height: 22),
                      _CategoryStrip(
                        onOpen: (String id) =>
                            AppNavigator.toCategory(context, id),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              hasQuery
                                  ? '${results.length} ${results.length == 1 ? 'result' : 'results'} for "$_query"'
                                  : _selectedCategory == null
                                      ? 'All terms'
                                      : '${categoryById(_selectedCategory!).name} · ${results.length} terms',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          PopupMenuButton<_ResultSort>(
                            tooltip: 'Sort results',
                            initialValue: _sort,
                            onSelected: ( _ResultSort value) =>
                                setState(() => _sort = value),
                            itemBuilder: (BuildContext context) =>
                                const <PopupMenuEntry<_ResultSort>>[
                              PopupMenuItem<_ResultSort>(
                                value: _ResultSort.relevance,
                                child: Text('Best match'),
                              ),
                              PopupMenuItem<_ResultSort>(
                                value: _ResultSort.az,
                                child: Text('A to Z'),
                              ),
                              PopupMenuItem<_ResultSort>(
                                value: _ResultSort.za,
                                child: Text('Z to A'),
                              ),
                            ],
                            icon: Icon(
                              _sort == _ResultSort.za
                                  ? Icons.arrow_downward_rounded
                                  : Icons.sort_by_alpha_rounded,
                              size: 20,
                              color: p.textMuted,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                          ),
                          if (hasFilters)
                            TextButton.icon(
                              onPressed: _resetFilters,
                              icon: const Icon(Icons.restart_alt_rounded, size: 16),
                              label: const Text('Reset'),
                              style: TextButton.styleFrom(
                                foregroundColor: p.gold,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: const Size(0, 34),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          FilterChip(
                            selected: _bookmarkedOnly,
                            onSelected: (bool value) =>
                                setState(() => _bookmarkedOnly = value),
                            avatar: Icon(
                              _bookmarkedOnly
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 16,
                              color: _bookmarkedOnly ? p.gold : p.textMuted,
                            ),
                            label: Text(
                              'Saved terms (${learning.savedIdsOf(BookmarkKind.term).length})',
                            ),
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            selectedColor: p.goldSoft,
                            side: BorderSide(
                              color: _bookmarkedOnly
                                  ? p.gold.withValues(alpha: 0.5)
                                  : p.border,
                            ),
                          ),
                          FilterChip(
                            selected: _masteredOnly,
                            onSelected: (bool value) =>
                                setState(() => _masteredOnly = value),
                            avatar: Icon(
                              _masteredOnly
                                  ? Icons.check_circle_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 16,
                              color:
                                  _masteredOnly ? p.success : p.textMuted,
                            ),
                            label: Text(
                              'Understood (${learning.masteredCount})',
                            ),
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            selectedColor: p.successSoft,
                            side: BorderSide(
                              color: _masteredOnly
                                  ? p.success.withValues(alpha: 0.5)
                                  : p.border,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (results.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _NoResults(
                      query: _query,
                      suggestions: didYouMeanTitles(_query),
                      onClear: _resetFilters,
                      onSuggestion: _applySearch,
                    ),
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
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        if (constraints.maxWidth >= 800) {
                          return _TwoColumnResults(
                            results: results,
                            query: hasQuery ? _query : null,
                            highlight: hasQuery ? _query.trim() : null,
                            onOpen: _recordSearchOnOpen,
                          );
                        }
                        return Column(
                          children: <Widget>[
                            for (int i = 0; i < results.length; i++) ...<Widget>[
                              GlossaryTermCard(
                                term: results[i],
                                highlight: hasQuery ? _query.trim() : null,
                                onOpen: _recordSearchOnOpen,
                              ),
                              if (i != results.length - 1) const SizedBox(height: 12),
                            ],
                          ],
                        );
                      },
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

  void _recordSearchOnOpen() {
    final String trimmed = _query.trim();
    if (trimmed.isNotEmpty) {
      context.read<LearningController>().addSearch(trimmed);
    }
  }
}

enum _ResultSort { relevance, az, za }

class _Header extends StatelessWidget {
  const _Header({required this.total, required this.savedCount});

  final int total;
  final int savedCount;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Glossary',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Plain-language meanings for the words in your offer, payslip and rulebook.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.goldSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.gold.withValues(alpha: 0.28)),
          ),
          child: Column(
            children: <Widget>[
              Text(
                '$total',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 18,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? p.gold
                          : p.navy,
                    ),
              ),
              Text(
                'terms',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? p.gold
                          : p.navy,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.controller,
    required this.focusNode,
    required this.hasQuery,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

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
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: p.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search CTC, probation, notice period, POSH…',
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 6, right: 2),
            child: Icon(Icons.search_rounded, size: 22),
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  tooltip: 'Clear search',
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 19),
                )
              : null,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 17),
        ),
      ),
    );
  }
}

class _SuggestionPanel extends StatelessWidget {
  const _SuggestionPanel({
    required this.suggestions,
    required this.query,
    required this.onSelected,
  });

  final List<String> suggestions;
  final String query;
  final ValueChanged<String> onSelected;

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
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: <Widget>[
                Icon(Icons.auto_awesome_rounded, size: 14, color: p.gold),
                const SizedBox(width: 6),
                Text(
                  'SUGGESTIONS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1,
                        color: p.gold,
                      ),
                ),
              ],
            ),
          ),
          for (final String suggestion in suggestions)
            InkWell(
              onTap: () => onSelected(suggestion),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.north_west_rounded, size: 15, color: p.textMuted),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        suggestion,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, size: 15, color: p.textMuted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentSearches extends StatelessWidget {
  const _RecentSearches({
    required this.history,
    required this.onSelected,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<String> history;
  final ValueChanged<String> onSelected;
  final ValueChanged<String> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.history_rounded, size: 16, color: p.textMuted),
            const SizedBox(width: 6),
            Text(
              'Recent searches',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const Spacer(),
            TextButton(
              onPressed: onClearAll,
              style: TextButton.styleFrom(
                foregroundColor: p.textMuted,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 30),
                textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Clear all'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: history
              .map(
                (String query) => InkWell(
                  borderRadius: BorderRadius.circular(100),
                  onTap: () => onSelected(query),
                  child: Container(
                    padding: const EdgeInsets.only(left: 12, right: 4, top: 6, bottom: 6),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          query,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(width: 2),
                        Semantics(
                          button: true,
                          label: 'Remove $query from recent searches',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(100),
                            onTap: () => onRemove(query),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.close_rounded,
                                size: 13,
                                color: p.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Explore by category',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              '${kCategories.length} collections',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Pick a collection to see every term inside it, with descriptions and examples.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            final int columns = width >= 980 ? 3 : (width >= 620 ? 2 : 1);
            const double gap = 12;
            final double cardWidth = (width - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: kCategories.map((GlossaryCategory category) {
                return SizedBox(
                  width: cardWidth,
                  child: _CategoryExploreCard(
                    category: category,
                    count: categoryTermCount(category.id),
                    onTap: () => onOpen(category.id),
                  ),
                );
              }).toList(growable: false),
            );
          },
        ),
      ],
    );
  }
}

class _CategoryExploreCard extends StatelessWidget {
  const _CategoryExploreCard({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final GlossaryCategory category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color accent = category.accent;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color.lerp(p.surface, accent, 0.10)!,
              p.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent.withValues(alpha: 0.24)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: p.shadow,
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(category.icon, size: 21, color: accent),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '$count terms',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 5),
            Text(
              category.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    height: 1.45,
                    color: p.textSecondary,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Text(
                  'Explore terms',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 15, color: accent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class _QuickSearchChips extends StatelessWidget {
  const _QuickSearchChips({
    required this.onSelected,
    required this.onCategorySelected,
  });

  final ValueChanged<String> onSelected;
  final ValueChanged<String> onCategorySelected;

  static const List<String> _quickTerms = <String>[
    'Salary',
    'Probation',
    'Notice Period',
    'PF',
    'Leave',
    'POSH',
  ];

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Try a keyword or phrase',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 0.6,
                color: p.textMuted,
              ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: <Widget>[
              for (final String term in _quickTerms) ...<Widget>[
                InkWell(
                  borderRadius: BorderRadius.circular(100),
                  onTap: () => onSelected(term),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.search_rounded, size: 13, color: p.gold),
                        const SizedBox(width: 5),
                        Text(
                          term,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              TextButton(
                onPressed: () => onCategorySelected('salary'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text('Salary category'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TwoColumnResults extends StatelessWidget {
  const _TwoColumnResults({
    required this.results,
    required this.query,
    required this.highlight,
    required this.onOpen,
  });

  final List<GlossaryTerm> results;
  final String? query;
  final String? highlight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final int half = (results.length / 2).ceil();
    final List<GlossaryTerm> left = results.sublist(0, half);
    final List<GlossaryTerm> right = results.sublist(half);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            children: <Widget>[
              for (int i = 0; i < left.length; i++) ...<Widget>[
                GlossaryTermCard(
                  term: left[i],
                  highlight: highlight,
                  onOpen: onOpen,
                ),
                if (i != left.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: <Widget>[
              for (int i = 0; i < right.length; i++) ...<Widget>[
                GlossaryTermCard(
                  term: right[i],
                  highlight: highlight,
                  onOpen: onOpen,
                ),
                if (i != right.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({
    required this.query,
    required this.suggestions,
    required this.onClear,
    required this.onSuggestion,
  });

  final String query;
  final List<String> suggestions;
  final VoidCallback onClear;
  final ValueChanged<String> onSuggestion;

  static const List<String> _popular = <String>['Salary', 'Leave', 'Notice', 'Safety'];

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: p.goldSoft,
              shape: BoxShape.circle,
              border: Border.all(color: p.gold.withValues(alpha: 0.3)),
            ),
            child: Icon(Icons.search_off_rounded, size: 34, color: p.gold),
          ),
          const SizedBox(height: 18),
          Text(
            query.trim().isEmpty
                ? 'No terms match these filters'
                : 'No terms matched "${query.trim()}"',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Text(
              query.trim().isEmpty
                  ? 'No terms in this view match the saved or understood filters yet. Bookmark or mark terms as understood, or reset the filters to browse everything.'
                  : 'We could not find that word or phrase in the glossary. Try a shorter keyword, check the spelling, or explore one of these popular terms.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (suggestions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Text(
              'Did you mean?',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: p.gold,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: suggestions
                  .map(
                    (String title) => ActionChip(
                      label: Text(title),
                      avatar: const Icon(
                        Icons.auto_fix_high_rounded,
                        size: 14,
                        color: AppColors.gold,
                      ),
                      onPressed: () => onSuggestion(title),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _popular
                .map(
                  (String word) => ActionChip(
                    label: Text(word),
                    avatar: Icon(Icons.north_east_rounded, size: 14, color: p.gold),
                    onPressed: () => onSuggestion(word),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 210,
            child: FilledButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: const Text('Clear search'),
            ),
          ),
        ],
      ),
    );
  }
}
