import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/bookmark_button.dart';
import 'package:workterms/data/content/clause_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/agreement_clause.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';

/// Lesson view that turns one agreement clause into plain language.
class ClauseDetailScreen extends StatefulWidget {
  const ClauseDetailScreen({super.key, required this.clauseId});

  final String clauseId;

  @override
  State<ClauseDetailScreen> createState() => _ClauseDetailScreenState();
}

class _ClauseDetailScreenState extends State<ClauseDetailScreen> {
  bool _recorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_recorded) return;
    _recorded = true;
    final String id = widget.clauseId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LearningController>().markClauseRead(id);
    });
  }

  Future<void> _copyClause(AgreementClause clause) async {
    final String points = clause.keyPoints
        .map((String point) => '• $point')
        .join('\n');
    final String text = <String>[
      clause.title,
      '',
      'In simple words: ${clause.simpleMeaning}',
      '',
      'Example clause: ${clause.example}',
      '',
      'Key points to check:',
      points,
      '',
      'Shared from WORKTERMS',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied “${clause.title}” to clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AgreementClause? clause = clauseById(widget.clauseId);
    if (clause == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Clause not found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.balance_rounded,
                  size: 52,
                  color: AppColors.gold,
                ),
                const SizedBox(height: 14),
                Text(
                  'We could not find that agreement clause.',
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
    final GlossaryTerm? linkedTerm = termById(clause.termId);
    final bool read = context.select<LearningController, bool>(
      (LearningController c) => c.isClauseRead(clause.id),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agreement Clause'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Copy clause details',
            onPressed: () => _copyClause(clause),
            icon: const Icon(Icons.copy_all_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: BookmarkButton(
              termId: clause.id,
              kind: BookmarkKind.clause,
              size: 42,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Reveal(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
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
                          Row(
                            children: <Widget>[
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  clause.icon,
                                  color: AppColors.goldBright,
                                  size: 24,
                                ),
                              ),
                              const Spacer(),
                              if (read)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.check_circle_rounded,
                                        size: 13,
                                        color: AppColors.goldBright,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Read',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.goldBright,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            clause.title,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 25,
                              height: 1.18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'What this clause really means before you sign.',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Reveal(
                    delay: const Duration(milliseconds: 60),
                    child: _SectionCard(
                      icon: Icons.translate_rounded,
                      iconColor: p.gold,
                      title: 'In simple words',
                      child: Text(
                        clause.simpleMeaning,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(height: 1.7),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Reveal(
                    delay: const Duration(milliseconds: 100),
                    child: _SectionCard(
                      icon: Icons.format_quote_rounded,
                      iconColor: const Color(0xFF2E5FA8),
                      title: 'Example clause',
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surfaceAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border(
                            left: BorderSide(color: p.gold, width: 3.5),
                          ),
                        ),
                        child: Text(
                          clause.example,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: p.textPrimary,
                                fontStyle: FontStyle.italic,
                                height: 1.65,
                              ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Reveal(
                    delay: const Duration(milliseconds: 140),
                    child: _SectionCard(
                      icon: Icons.fact_check_rounded,
                      iconColor: const Color(0xFF1F8A70),
                      title: 'Key points to check',
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < clause.keyPoints.length; i++)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: i == clause.keyPoints.length - 1
                                    ? 0
                                    : 10,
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
                                      clause.keyPoints[i],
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
                  const SizedBox(height: 14),
                  Reveal(
                    delay: const Duration(milliseconds: 180),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: p.warningSoft,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: p.warning.withValues(alpha: 0.32),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 20,
                                color: p.warning,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Watch out for',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.warning,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 9),
                          Text(
                            clause.watchOut,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: p.textPrimary,
                                  height: 1.65,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (linkedTerm != null) ...<Widget>[
                    const SizedBox(height: 22),
                    Text(
                      'Related glossary term',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.term,
                        arguments: linkedTerm.id,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: p.goldSoft,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                Icons.menu_book_rounded,
                                color: p.gold,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    linkedTerm.term,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    linkedTerm.simpleExplanation,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: p.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back to learning'),
                  ),
                  const SizedBox(height: 16),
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
                        Icon(
                          Icons.info_outline_rounded,
                          size: 17,
                          color: p.textMuted,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'This lesson explains common contract wording for learning. '
                            'It is not legal advice — read your full agreement and seek professional help for important disputes.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 11.5),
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
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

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
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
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
