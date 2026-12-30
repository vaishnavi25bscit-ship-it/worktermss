import 'package:flutter/material.dart';

/// One readable topic in the employee-rights awareness section.
///
/// Each section explains a group of workplace rights in plain educational
/// language, with a practical example, the employer's duty and steps an
/// employee can take if a right is not respected.
class RightsAwarenessSection {
  const RightsAwarenessSection({
    required this.id,
    required this.title,
    required this.eyebrow,
    required this.summary,
    required this.icon,
    required this.accent,
    required this.overview,
    required this.rights,
    required this.example,
    required this.employerDuty,
    required this.actionSteps,
    required this.relatedGuideId,
    required this.relatedTermIds,
  });

  final String id;
  final String title;
  final String eyebrow;
  final String summary;
  final IconData icon;
  final Color accent;
  final String overview;
  final List<String> rights;
  final String example;
  final String employerDuty;
  final List<String> actionSteps;
  final String relatedGuideId;
  final List<String> relatedTermIds;

  String get searchText =>
      '$title $eyebrow $summary $overview ${rights.join(' ')} '
              '$example $employerDuty ${actionSteps.join(' ')}'
          .toLowerCase();
}
