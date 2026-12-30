import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/core/widgets/bookmark_button.dart';
import 'package:workterms/data/content/guide_data.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/state/learning_controller.dart';

/// Full learning page for an employee right or employer responsibility.
class GuideDetailScreen extends StatefulWidget {
  const GuideDetailScreen({super.key, required this.guideId});

  final String guideId;

  @override
  State<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends State<GuideDetailScreen> {
  bool _recorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_recorded) return;
    _recorded = true;
    final String id = widget.guideId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LearningController>().markGuideRead(id);
    });
  }

  Future<void> _copyGuide(GuideTopic topic) async {
    final String points = topic.points
        .map((String point) => '• $point')
        .join('\n');
    final String text = <String>[
      topic.title,
      '',
      'In simple words: ${topic.summary}',
      '',
      topic.isRight ? 'What you should know:' : 'What good employers do:',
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
          content: Text('Copied “${topic.title}” to clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final GuideTopic? topic = guideById(widget.guideId);
    if (topic == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Topic not found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.menu_book_rounded,
                  size: 52,
                  color: AppColors.gold,
                ),
                const SizedBox(height: 14),
                Text(
                  'We could not find that learning topic.',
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
    final Color accent = topic.isRight
        ? const Color(0xFF1F8A70)
        : const Color(0xFF2E5FA8);
    final bool read = context.select<LearningController, bool>(
      (LearningController c) => c.isGuideRead(topic.id),
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            expandedHeight: 268,
            backgroundColor: accent,
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leadingWidth: 66,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Center(
                child: _GlassButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            actions: <Widget>[
              Center(
                child: _GlassButton(
                  icon: Icons.copy_all_rounded,
                  tooltip: 'Copy topic summary',
                  onTap: () => _copyGuide(topic),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Center(
                  child: BookmarkButton(
                    termId: topic.id,
                    kind: BookmarkKind.guide,
                    onDark: true,
                    size: 42,
                  ),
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
                          topic.title,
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
                  background: _GuideHero(topic: topic, accent: accent),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Reveal(
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(topic.icon, size: 14, color: accent),
                                  const SizedBox(width: 6),
                                  Text(
                                    topic.isRight
                                        ? 'EMPLOYEE RIGHT'
                                        : 'EMPLOYER DUTY',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            if (read)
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
                                    'Marked as read',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: p.success,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Reveal(
                        delay: const Duration(milliseconds: 60),
                        child: _ContentCard(
                          icon: Icons.summarize_rounded,
                          iconColor: accent,
                          title: 'In simple words',
                          child: Text(
                            topic.summary,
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
                        child: _ContentCard(
                          icon: Icons.fact_check_rounded,
                          iconColor: p.gold,
                          title: topic.isRight
                              ? 'What you should know'
                              : 'What good employers do',
                          child: Column(
                            children: <Widget>[
                              for (int i = 0; i < topic.points.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == topic.points.length - 1
                                        ? 0
                                        : 12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Container(
                                        width: 24,
                                        height: 24,
                                        margin: const EdgeInsets.only(top: 1),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color:
                                              accent.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '${i + 1}',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: accent,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Text(
                                          topic.points[i],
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
                        delay: const Duration(milliseconds: 140),
                        child: _ContentCard(
                          icon: Icons.work_history_rounded,
                          iconColor: AppColors.royal,
                          title: 'Practical example',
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
                              topic.example,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: p.textPrimary,
                                    height: 1.65,
                                    fontStyle: FontStyle.italic,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.arrow_back_rounded, size: 18),
                              label: const Text('Back to learning'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _Disclaimer(p: p),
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

class _GuideHero extends StatelessWidget {
  const _GuideHero({required this.topic, required this.accent});

  final GuideTopic topic;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                Color.lerp(accent, AppColors.navyDeep, 0.45)!,
                accent,
                Color.lerp(accent, AppColors.navyDeep, 0.6)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: -40,
          right: -30,
          child: Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1.4,
              ),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 26,
          child: Icon(
            topic.icon,
            size: 112,
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        Positioned(
          left: 22,
          right: 22,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Text(
                  '${topic.category.toUpperCase()}  ·  ${topic.isRight ? 'EMPLOYEE RIGHTS' : 'EMPLOYER RESPONSIBILITIES'}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                topic.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 28,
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

class _ContentCard extends StatelessWidget {
  const _ContentCard({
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

class _GlassButton extends StatelessWidget {
  const _GlassButton({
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

class _Disclaimer extends StatelessWidget {
  const _Disclaimer({required this.p});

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
              'This learning guide explains general Indian employment protections in simple language. '
              'It is not legal advice, and rules can vary by state, establishment and your contract.',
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
