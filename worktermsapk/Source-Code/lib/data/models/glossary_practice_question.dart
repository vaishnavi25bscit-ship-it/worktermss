/// One multiple-choice question in the interactive glossary practice activity.
///
/// Each question is tied to a real glossary term so learners can jump from the
/// answer explanation straight to the full definition.
class GlossaryPracticeQuestion {
  const GlossaryPracticeQuestion({
    required this.id,
    required this.categoryId,
    required this.termId,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String categoryId;
  final String termId;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get correctOption => options[correctIndex];
}
