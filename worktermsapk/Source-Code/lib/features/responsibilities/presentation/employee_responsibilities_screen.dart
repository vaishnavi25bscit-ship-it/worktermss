import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:workterms/app/routing/app_routes.dart';
import 'package:workterms/core/theme/app_colors.dart';
import 'package:workterms/core/widgets/animated_reveal.dart';
import 'package:workterms/data/content/employee_responsibilities_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/models/employee_responsibility.dart';

/// Structured educational hub for employee obligations and responsibilities.
class EmployeeResponsibilitiesScreen extends StatefulWidget {
  const EmployeeResponsibilitiesScreen({super.key});

  @override
  State<EmployeeResponsibilitiesScreen> createState() =>
      _EmployeeResponsibilitiesScreenState();
}

class _EmployeeResponsibilitiesScreenState
    extends State<EmployeeResponsibilitiesScreen> {
  final ScrollController _scrollController = ScrollController();
  late final List<GlobalKey> _sectionKeys = List<GlobalKey>.generate(
    kEmployeeResponsibilitySections.length,
    (_) => GlobalKey(),
  );

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _jumpTo(int index) async {
    final BuildContext? sectionContext = _sectionKeys[index].currentContext;
    if (sectionContext == null) return;
    await Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: <Widget>[
          SliverAppBar(
            pinned: true,
            expandedHeight: 244,
            backgroundColor: const Color(0xFF1E3A66),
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
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            flexibleSpace: const FlexibleSpaceBar(
              titlePadding: EdgeInsetsDirectional.only(
                start: 64,
                end: 20,
                bottom: 16,
              ),
              title: Text(
                'Employee Responsibilities',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              background: _ResponsibilitiesHero(),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Reveal(
                        child: Container(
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
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2E5FA8)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Icon(
                                      Icons.handshake_rounded,
                                      color: Color(0xFF2E5FA8),
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Rights and responsibilities work together',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'A fair workplace needs both informed employees and responsible employers. '
                                'These five sections explain what employees are expected to do at work, '
                                'using examples from employment agreements and everyday workplace policies.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontSize: 12.5, height: 1.6),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: p.surfaceAlt,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 15,
                                      color: p.gold,
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        '${kEmployeeResponsibilitySections.length} sections · '
                                        '${kEmployeeResponsibilitySections.fold<int>(0, (int sum, EmployeeResponsibilitySection s) => sum + s.obligations.length)} practical responsibilities',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Jump to a section',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        child: Row(
                          children: <Widget>[
                            for (int i = 0;
                                i < kEmployeeResponsibilitySections.length;
                                i++) ...<Widget>[
                              InkWell(
                                borderRadius: BorderRadius.circular(100),
                                onTap: () => _jumpTo(i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.surface,
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: kEmployeeResponsibilitySections[i]
                                          .accent
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        kEmployeeResponsibilitySections[i].icon,
                                        size: 14,
                                        color: kEmployeeResponsibilitySections[i]
                                            .accent,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        kEmployeeResponsibilitySections[i]
                                            .title
                                            .split(' ')[0],
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (i !=
                                  kEmployeeResponsibilitySections.length - 1)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      for (int i = 0;
                          i < kEmployeeResponsibilitySections.length;
                          i++) ...<Widget>[
                        Reveal(
                          key: _sectionKeys[i],
                          delay: Duration(milliseconds: 40 * (i % 5)),
                          child: _ResponsibilityCard(
                            section: kEmployeeResponsibilitySections[i],
                            index: i + 1,
                          ),
                        ),
                        if (i != kEmployeeResponsibilitySections.length - 1)
                          const SizedBox(height: 18),
                      ],
                      const SizedBox(height: 8),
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
                                'These examples are for general learning. Your actual duties come from your appointment letter, '
                                'company policies and applicable law. When in doubt, ask HR or your reporting manager in writing.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontSize: 11.5, height: 1.55),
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

class _ResponsibilitiesHero extends StatelessWidget {
  const _ResponsibilitiesHero();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                Color(0xFF0B1E3A),
                Color(0xFF1E3A66),
                Color(0xFF2E5FA8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          right: -50,
          top: -60,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1.4,
              ),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 28,
          child: Icon(
            Icons.handshake_rounded,
            size: 126,
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        Positioned(
          left: 22,
          right: 110,
          bottom: 56,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: const Text(
                  'EDUCATIONAL SECTION',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AppColors.goldBright,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your responsibilities at work',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 26,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Agreements, policies, time, performance and safety explained with practical examples.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResponsibilityCard extends StatelessWidget {
  const _ResponsibilityCard({required this.section, required this.index});

  final EmployeeResponsibilitySection section;
  final int index;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color accent = section.accent;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: p.shadow,
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  accent.withValues(alpha: 0.18),
                  accent.withValues(alpha: 0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(section.icon, size: 23, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'SECTION $index · ${section.eyebrow.toUpperCase()}',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: accent,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            section.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  section.summary,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                        color: p.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Why this matters',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 7),
                Text(
                  section.overview,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        height: 1.65,
                      ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Icon(Icons.checklist_rounded, size: 16, color: accent),
                    const SizedBox(width: 7),
                    Text(
                      'Your responsibilities',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < section.obligations.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == section.obligations.length - 1 ? 0 : 9,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(top: 1),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.13),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            section.obligations[i],
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 12, height: 1.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                _ExamplePanel(
                  icon: Icons.description_rounded,
                  title: 'Agreement example',
                  text: section.agreementExample,
                  tint: p.goldSoft,
                  border: AppColors.gold.withValues(alpha: 0.3),
                  iconColor: p.gold,
                ),
                const SizedBox(height: 10),
                _ExamplePanel(
                  icon: Icons.policy_rounded,
                  title: 'Workplace policy example',
                  text: section.policyExample,
                  tint: p.surfaceAlt,
                  border: p.border,
                  iconColor: accent,
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.tips_and_updates_rounded,
                      size: 16,
                      color: p.gold,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Put it into practice',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (int i = 0; i < section.actionSteps.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == section.actionSteps.length - 1 ? 0 : 7,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 20,
                          child: Text(
                            '${i + 1}.',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            section.actionSteps[i],
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 12, height: 1.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ActionChip(
                      avatar: Icon(Icons.school_rounded, size: 16, color: accent),
                      label: const Text('Read full guide'),
                      onPressed: () =>
                          AppNavigator.toGuide(context, section.relatedGuideId),
                    ),
                    for (final String termId in section.relatedTermIds)
                      if (termById(termId) != null)
                        ActionChip(
                          label: Text(termById(termId)!.term),
                          onPressed: () => AppNavigator.toTerm(context, termId),
                        ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamplePanel extends StatelessWidget {
  const _ExamplePanel({
    required this.icon,
    required this.title,
    required this.text,
    required this.tint,
    required this.border,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String text;
  final Color tint;
  final Color border;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 7),
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: iconColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  height: 1.6,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ],
      ),
    );
  }
}
