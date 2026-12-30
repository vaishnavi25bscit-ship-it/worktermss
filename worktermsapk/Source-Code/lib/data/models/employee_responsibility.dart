import 'package:flutter/material.dart';

/// One topic in the employee-responsibilities educational section.
class EmployeeResponsibilitySection {
  const EmployeeResponsibilitySection({
    required this.id,
    required this.title,
    required this.eyebrow,
    required this.summary,
    required this.icon,
    required this.accent,
    required this.overview,
    required this.obligations,
    required this.agreementExample,
    required this.policyExample,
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
  final List<String> obligations;
  final String agreementExample;
  final String policyExample;
  final List<String> actionSteps;
  final String relatedGuideId;
  final List<String> relatedTermIds;
}
