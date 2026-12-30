import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/bookmark_button.dart';
import 'package:workterms/core/widgets/section_header.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';

/// Full explanation page for one glossary term.
class TermDetailScreen extends StatefulWidget {
  const TermDetailScreen({super.key, required this.termId});

  final String termId;

  @override
  State<TermDetailScreen> createState() => _TermDetailScreenState();
}

class _TermDetailScreenState extends State<TermDetailScreen> {
  bool _recorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_recorded) {
      _recorded = true;
      final String id = widget.termId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<LearningController>().markViewed(id);
      });
    }
  }

  Future<void> _copyTerm(GlossaryTerm term) async {
    final GlossaryCategory category = categoryById(term.categoryId);
    final String text = <String>[
      '${term.term} (${category.name})',
      '',
      'Definition: ${term.definition}',
      '',
      'In simple words: ${term.simpleExplanation}',
      '',
      'Practical example: ${term.example}',
      '',
      'Why it matters: ${term.importanceNote}',
      '',
      'Shared from WORKTERMS',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied “${term.term}” to clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final GlossaryTerm? term = termById(widget.termId);
    if (term == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Term not found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.search_off_rounded, size: 52, color: AppColors.gold),
                const SizedBox(height: 14),
                Text(
                  'We could not find that glossary term.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to glossary'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final AppPalette p = context.palette;
    final GlossaryCategory category = categoryById(term.categoryId);
    final List<GlossaryTerm> related = relatedTermsFor(term);
    final bool mastered = context.select<LearningController, bool>(
      (LearningController c) => c.isMastered(term.id),
    );

    return Scaffold(
      bottomNavigationBar: _MasteryBar(term: term, mastered: mastered),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            backgroundColor: category.accent,
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leadingWidth: 66,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Center(
                child: _GlassCircleButton(
                  tooltip: 'Back',
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            actions: <Widget>[
              Center(
                child: _GlassCircleButton(
                  tooltip: 'Copy term details',
                  icon: Icons.copy_all_rounded,
                  onTap: () => _copyTerm(term),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Center(
                  child: BookmarkButton(termId: term.id, onDark: true, size: 42),
                ),
              ),
            ],
            flexibleSpace: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double top = MediaQuery.paddingOf(context).top;
                final bool collapsed =
                    constraints.maxHeight <= kToolbarHeight + top + 14;
                return FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  titlePadding: const EdgeInsetsDirectional.only(
                    start: 66,
                    end: 60,
                    bottom: 16,
                  ),
                  title: collapsed
                      ? Text(
                          term.term,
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
                  background: _TermHero(term: term, category: category),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 38),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Reveal(
                        child: _MetaRow(term: term, category: category),
                      ),
                      const SizedBox(height: 18),
                      Reveal(
                        delay: const Duration(milliseconds: 60),
                        child: _DetailSection(
                          icon: Icons.menu_book_rounded,
                          iconColor: category.accent,
                          title: 'Definition',
                          child: Text(
                            term.definition,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  height: 1.75,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Reveal(
                        delay: const Duration(milliseconds: 110),
                        child: _DetailSection(
                          icon: Icons.lightbulb_rounded,
                          iconColor: p.gold,
                          title: 'In simple words',
                          tint: p.goldSoft,
                          borderColor: p.gold.withValues(alpha: 0.35),
                          child: Text(
                            term.simpleExplanation,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  height: 1.65,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Reveal(
                        delay: const Duration(milliseconds: 160),
                        child: _DetailSection(
                          icon: Icons.work_history_rounded,
                          iconColor: AppColors.royal,
                          title: 'Practical example',
                          child: _ExampleBlock(text: term.example),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Reveal(
                        delay: const Duration(milliseconds: 210),
                        child: _DetailSection(
                          icon: Icons.verified_user_rounded,
                          iconColor: p.success,
                          title: 'Why it matters to you',
                          child: Text(
                            term.importanceNote,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  height: 1.7,
                                ),
                          ),
                        ),
                      ),
                      if (term.keyPoints.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 14),
                        Reveal(
                          delay: const Duration(milliseconds: 260),
                          child: _DetailSection(
                            icon: Icons.fact_check_rounded,
                            iconColor: AppColors.gold,
                            title: 'Key points to remember',
                            child: Column(
                              children: <Widget>[
                                for (int i = 0; i < term.keyPoints.length; i++)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      bottom: i == term.keyPoints.length - 1 ? 0 : 10,
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Container(
                                          margin: const EdgeInsets.only(top: 5),
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: AppColors.gold,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Text(
                                            term.keyPoints[i],
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: p.textPrimary,
                                                  height: 1.6,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (related.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 26),
                        const SectionHeader(
                          title: 'Related terms',
                          subtitle: 'Keep exploring ideas connected to this one.',
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: related
                              .map((GlossaryTerm item) => _RelatedChip(term: item))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 26),
                      Container(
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
                                'WORKTERMS explains general workplace terms for learning. It is not legal advice. '
                                'Laws and company policies change, so check your contract and current rules for your situation.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
                              ),
                            ),
                          ],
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
}

class _TermHero extends StatelessWidget {
  const _TermHero({required this.term, required this.category});

  final GlossaryTerm term;
  final GlossaryCategory category;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                Color.lerp(category.accent, AppColors.navyDeep, 0.45)!,
                Color.lerp(category.accent, AppColors.navy, 0.6)!,
                AppColors.navyDeep,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: -70,
          right: -50,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1.4),
            ),
          ),
        ),
        Positioned(
          top: -10,
          right: 10,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
          ),
        ),
        Positioned(
          right: 22,
          bottom: 34,
          child: Icon(
            category.icon,
            size: 130,
            color: Colors.white.withValues(alpha: 0.09),
          ),
        ),
        Positioned(
          left: 22,
          right: 22,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PillBadge(
                label: category.name.toUpperCase(),
                icon: category.icon,
                background: Colors.white.withValues(alpha: 0.12),
                foreground: Colors.white,
                border: Colors.white.withValues(alpha: 0.22),
              ),
              const SizedBox(height: 13),
              Text(
                term.term,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 30,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.term, required this.category});

  final GlossaryTerm term;
  final GlossaryCategory category;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        PillBadge(
          label: category.shortName,
          icon: category.icon,
          background: category.accent.withValues(alpha: 0.12),
          foreground: category.accent,
          border: category.accent.withValues(alpha: 0.25),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: p.surfaceAlt,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.bookmark_added_outlined, size: 13, color: p.textSecondary),
              const SizedBox(width: 5),
              Text(
                'Save with the bookmark icon',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
    this.tint,
    this.borderColor,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;
  final Color? tint;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tint ?? p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor ?? p.border),
        boxShadow: tint == null
            ? <BoxShadow>[
                BoxShadow(
                  color: p.shadow,
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }
}

class _ExampleBlock extends StatelessWidget {
  const _ExampleBlock({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(15),
        border: Border(
          left: BorderSide(color: p.gold, width: 3.5),
        ),
      ),
      child: Text(
        '“$text”',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: p.textPrimary,
              fontStyle: FontStyle.italic,
              height: 1.65,
            ),
      ),
    );
  }
}

class _RelatedChip extends StatelessWidget {
  const _RelatedChip({required this.term});

  final GlossaryTerm term;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final GlossaryCategory category = categoryById(term.categoryId);
    return PressableScale(
      onTap: () => Navigator.of(context).pushNamed('/term', arguments: term.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(category.icon, size: 15, color: category.accent),
            const SizedBox(width: 7),
            Text(
              term.term,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(width: 5),
            Icon(Icons.arrow_outward_rounded, size: 13, color: p.textMuted),
          ],
        ),
      ),
    );
  }
}

class _MasteryBar extends StatelessWidget {
  const _MasteryBar({required this.term, required this.mastered});

  final GlossaryTerm term;
  final bool mastered;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: SizedBox(
                height: 54,
                width: double.infinity,
                child: mastered
                    ? OutlinedButton.icon(
                        onPressed: () => _toggle(context),
                        icon: Icon(
                          Icons.verified_rounded,
                          size: 20,
                          color: p.success,
                        ),
                        label: Text(
                          'Understood — tap to undo',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: p.success,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: p.successSoft,
                          side: BorderSide(color: p.success.withValues(alpha: 0.45)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      )
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.goldGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.28),
                              blurRadius: 18,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _toggle(context),
                            child: const Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 20,
                                    color: AppColors.navyDeep,
                                  ),
                                  SizedBox(width: 9),
                                  Text(
                                    'Mark as understood',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navyDeep,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context) async {
    final LearningController learning = context.read<LearningController>();
    await learning.toggleMastered(term.id);
    if (!context.mounted) return;
    final bool nowMastered = learning.isMastered(term.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1500),
          content: Text(
            nowMastered
                ? 'Added to your understood terms'
                : 'Removed from your understood terms',
          ),
        ),
      );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.22),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
