import 'package:flutter_test/flutter_test.dart';
import 'package:workterms/data/content/category_data.dart';
import 'package:workterms/data/content/clause_data.dart';
import 'package:workterms/data/content/glossary_data.dart';
import 'package:workterms/data/content/glossary_practice_data.dart';
import 'package:workterms/data/models/glossary_practice_question.dart';
import 'package:workterms/data/content/guide_data.dart';
import 'package:workterms/data/content/rights_awareness_data.dart';
import 'package:workterms/data/content/employee_responsibilities_data.dart';
import 'package:workterms/data/models/employee_responsibility.dart';
import 'package:workterms/data/models/glossary_term.dart';
import 'package:workterms/data/models/rights_awareness.dart';
import 'package:workterms/data/models/work_scenario.dart';
import 'package:workterms/data/content/quiz_data.dart';
import 'package:workterms/data/content/scenario_data.dart';

void main() {
  group('Glossary data', () {
    test('contains at least 100 uniquely identified terms', () {
      expect(kGlossaryTerms.length, greaterThanOrEqualTo(100));
      final Set<String> ids = kGlossaryTerms.map((GlossaryTerm t) => t.id).toSet();
      expect(ids.length, kGlossaryTerms.length);
    });

    test('every term has complete learning content and a valid category', () {
      final Set<String> categoryIds =
          kCategories.map((GlossaryCategory c) => c.id).toSet();
      for (final GlossaryTerm term in kGlossaryTerms) {
        expect(term.term.trim(), isNotEmpty, reason: term.id);
        expect(categoryIds.contains(term.categoryId), isTrue, reason: term.id);
        expect(term.simpleExplanation.trim(), isNotEmpty, reason: term.id);
        expect(term.definition.trim(), isNotEmpty, reason: term.id);
        expect(term.example.trim(), isNotEmpty, reason: term.id);
        expect(term.importanceNote.trim(), isNotEmpty, reason: term.id);
        expect(term.keyPoints, isNotEmpty, reason: term.id);
      }
    });

    test('every related term reference resolves to an existing term', () {
      for (final GlossaryTerm term in kGlossaryTerms) {
        for (final String related in term.relatedTerms) {
          expect(
            termById(related),
            isNotNull,
            reason: '${term.id} references missing related term "$related"',
          );
          expect(related, isNot(term.id), reason: '${term.id} self-reference');
        }
      }
    });

    test('includes the core required employment terms', () {
      final String all = kGlossaryTerms
          .map((GlossaryTerm t) => t.term.toLowerCase())
          .join(' | ');
      for (final String required in <String>[
        'salary',
        'probation',
        'overtime',
        'notice period',
        'termination',
        'employment contract',
      ]) {
        expect(all, contains(required));
      }
    });

    test('search ranks exact and title matches and handles empty/no results', () {
      expect(searchGlossary('').isEmpty, isTrue);
      expect(searchGlossary('zzzzqqqq').isEmpty, isTrue);

      final List<GlossaryTerm> ctc = searchGlossary('ctc');
      expect(ctc, isNotEmpty);
      expect(ctc.first.id, 'ctc');

      final List<GlossaryTerm> probation = searchGlossary('probation');
      expect(probation, isNotEmpty);
      expect(probation.first.term.toLowerCase(), contains('probation'));

      final List<GlossaryTerm> notice = searchGlossary('notice period');
      expect(notice, isNotEmpty);
      expect(
        notice.any((GlossaryTerm t) => t.id == 'notice-period'),
        isTrue,
      );

      expect(searchGlossary('overtime').isNotEmpty, isTrue);
      expect(searchGlossary('salary', limit: 3).length, lessThanOrEqualTo(3));
    });

    test('suggestions respond to prefixes and respect limits', () {
      expect(searchSuggestions('').isEmpty, isTrue);
      final List<String> suggestions = searchSuggestions('pro', limit: 4);
      expect(suggestions.length, lessThanOrEqualTo(4));
      expect(suggestions, isNotEmpty);
      expect(
        suggestions.any((String s) => s.toLowerCase().startsWith('pro')),
        isTrue,
      );
    });

    test('term of the day is deterministic and featured', () {
      final DateTime date = DateTime(2026, 3, 14);
      final GlossaryTerm first = termOfTheDay(date);
      final GlossaryTerm second = termOfTheDay(DateTime(2026, 3, 14, 22));
      expect(first.id, second.id);
      expect(first.featured, isTrue);
    });

    test('includes organized salary, leave, termination and policy categories', () {
      final Set<String> ids =
          kCategories.map((GlossaryCategory c) => c.id).toSet();
      for (final String required in <String>[
        'salary',
        'leave',
        'termination',
        'policies',
      ]) {
        expect(ids, contains(required));
        expect(termsInCategory(required), isNotEmpty, reason: required);
      }
      for (final String leaveId in <String>[
        'casual-leave',
        'sick-leave',
        'earned-leave',
        'maternity-leave',
        'leave-without-pay',
      ]) {
        expect(termById(leaveId)?.categoryId, 'leave', reason: leaveId);
      }
      expect(searchGlossary('casual leave').first.id, 'casual-leave');
      expect(
        searchGlossary('maternity', categoryId: 'leave'),
        isNotEmpty,
      );
    });

    test('category helpers agree with the glossary', () {
      int total = 0;
      for (final GlossaryCategory category in kCategories) {
        final List<GlossaryTerm> terms = termsInCategory(category.id);
        expect(terms, isNotEmpty);
        expect(categoryTermCount(category.id), terms.length);
        expect(categoryById(category.id).id, category.id);
        total += terms.length;
      }
      expect(total, kGlossaryTerms.length);
    });
  });

  group('Interactive glossary practice data', () {
    test('provides balanced questions across all six categories', () {
      expect(kGlossaryPracticeQuestions.length, 18);
      final Set<String> ids = kGlossaryPracticeQuestions
          .map((GlossaryPracticeQuestion q) => q.id)
          .toSet();
      expect(ids.length, kGlossaryPracticeQuestions.length);

      final Set<String> categoryIds =
          kCategories.map((GlossaryCategory c) => c.id).toSet();
      for (final String categoryId in categoryIds) {
        final List<GlossaryPracticeQuestion> questions =
            glossaryPracticeQuestionsForCategory(categoryId);
        expect(questions.length, 3, reason: categoryId);
        for (final GlossaryPracticeQuestion question in questions) {
          expect(question.categoryId, categoryId);
        }
      }
    });

    test('every question has options, a valid answer and explanation', () {
      for (final GlossaryPracticeQuestion question
          in kGlossaryPracticeQuestions) {
        expect(question.question.trim(), isNotEmpty, reason: question.id);
        expect(question.options.length, greaterThanOrEqualTo(4),
            reason: question.id);
        expect(question.options.toSet().length, question.options.length,
            reason: '${question.id} has duplicate options');
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1),
            reason: question.id);
        expect(question.correctOption.trim(), isNotEmpty, reason: question.id);
        expect(question.explanation.trim(), isNotEmpty, reason: question.id);
        expect(question.explanation.length, greaterThan(40),
            reason: '${question.id} needs a useful explanation');
        expect(termById(question.termId), isNotNull,
            reason: '${question.id} links to missing term ${question.termId}');
        expect(glossaryPracticeQuestionById(question.id)?.id, question.id);
      }
      expect(glossaryPracticeQuestionById('missing'), isNull);
    });
  });

  group('Employee rights awareness data', () {
    test('covers salary, leave, working hours, safety and protection', () {
      final Set<String> ids =
          kRightsAwarenessSections.map((RightsAwarenessSection s) => s.id).toSet();
      expect(ids.length, kRightsAwarenessSections.length);
      expect(kRightsAwarenessSections.length, 5);

      final String all = kRightsAwarenessSections
          .map((RightsAwarenessSection s) => '${s.title} ${s.summary}')
          .join(' | ')
          .toLowerCase();
      for (final String topic in <String>[
        'salary',
        'leave',
        'working hours',
        'safety',
        'protection',
      ]) {
        expect(all, contains(topic));
      }
    });

    test('every awareness section has complete content and working links', () {
      final Set<String> guideIds =
          kAllGuides.map((GuideTopic g) => g.id).toSet();
      for (final RightsAwarenessSection section in kRightsAwarenessSections) {
        expect(section.title.trim(), isNotEmpty, reason: section.id);
        expect(section.eyebrow.trim(), isNotEmpty, reason: section.id);
        expect(section.summary.trim(), isNotEmpty, reason: section.id);
        expect(section.overview.trim(), isNotEmpty, reason: section.id);
        expect(section.example.trim(), isNotEmpty, reason: section.id);
        expect(section.employerDuty.trim(), isNotEmpty, reason: section.id);
        expect(section.rights.length, greaterThanOrEqualTo(4), reason: section.id);
        expect(section.actionSteps.length, greaterThanOrEqualTo(3),
            reason: section.id);
        expect(guideIds, contains(section.relatedGuideId), reason: section.id);
        expect(section.relatedTermIds, isNotEmpty, reason: section.id);
        for (final String termId in section.relatedTermIds) {
          expect(termById(termId), isNotNull,
              reason: '${section.id} links to missing term $termId');
        }
        expect(rightsAwarenessById(section.id)?.id, section.id);
      }
      expect(rightsAwarenessById('missing'), isNull);
    });
  });

  group('Employee responsibilities data', () {
    test('covers agreements, policies, time, performance and safety', () {
      expect(kEmployeeResponsibilitySections.length, 5);
      final Set<String> ids = kEmployeeResponsibilitySections
          .map((EmployeeResponsibilitySection s) => s.id)
          .toSet();
      expect(ids.length, kEmployeeResponsibilitySections.length);
      final String all = kEmployeeResponsibilitySections
          .map((EmployeeResponsibilitySection s) => '${s.title} ${s.summary}')
          .join(' | ')
          .toLowerCase();
      for (final String topic in <String>[
        'agreement',
        'policies',
        'attendance',
        'performance',
        'safety',
      ]) {
        expect(all, contains(topic));
      }
    });

    test('every responsibility section has examples and valid links', () {
      final Set<String> guideIds =
          kAllGuides.map((GuideTopic g) => g.id).toSet();
      for (final EmployeeResponsibilitySection section
          in kEmployeeResponsibilitySections) {
        expect(section.overview.trim(), isNotEmpty, reason: section.id);
        expect(section.obligations.length, greaterThanOrEqualTo(4),
            reason: section.id);
        expect(section.agreementExample.trim(), isNotEmpty, reason: section.id);
        expect(section.policyExample.trim(), isNotEmpty, reason: section.id);
        expect(section.actionSteps.length, greaterThanOrEqualTo(3),
            reason: section.id);
        expect(guideIds, contains(section.relatedGuideId), reason: section.id);
        for (final String termId in section.relatedTermIds) {
          expect(termById(termId), isNotNull,
              reason: '${section.id} links to missing term $termId');
        }
        expect(employeeResponsibilityById(section.id)?.id, section.id);
      }
      expect(employeeResponsibilityById('missing'), isNull);
    });
  });

  group('Learning content data', () {
    test('rights, responsibilities, clauses and scenarios are complete', () {
      expect(kEmployeeRights.length, 5);
      expect(kEmployerResponsibilities.length, 5);
      expect(kAllGuides.length, 10);
      expect(kAgreementClauses.length, 10);
      expect(kWorkScenarios.length, 10);

      final Set<String> guideIds = <String>{};
      for (final GuideTopic guide in kAllGuides) {
        expect(guideIds.add(guide.id), isTrue, reason: guide.id);
        expect(guide.points, isNotEmpty);
        expect(guide.summary.trim(), isNotEmpty);
        expect(guide.example.trim(), isNotEmpty);
        expect(guideById(guide.id)?.id, guide.id);
      }

      final Set<String> clauseIds = <String>{};
      for (final dynamic clause in kAgreementClauses) {
        final String id = clause.id as String;
        expect(clauseIds.add(id), isTrue, reason: id);
        expect(clauseById(id)?.id, id);
        expect(termById(clause.termId as String), isNotNull,
            reason: '${clause.id} links to missing term ${clause.termId}');
        expect((clause.keyPoints as List<String>), isNotEmpty);
      }

      final Set<String> scenarioIds = <String>{};
      for (final WorkScenario scenario in kWorkScenarios) {
        expect(scenarioIds.add(scenario.id), isTrue, reason: scenario.id);
        expect(scenarioById(scenario.id)?.id, scenario.id);
        expect(scenario.choices.length, greaterThanOrEqualTo(2));
        expect(scenario.bestChoiceIndex, inInclusiveRange(0, scenario.choices.length - 1));
        expect(scenario.explanation.trim(), isNotEmpty);
        for (final String termId in scenario.relatedTerms) {
          expect(termById(termId), isNotNull,
              reason: '${scenario.id} references missing term $termId');
        }
      }
    });

    test('quiz has 20 valid questions with explanations', () {
      expect(kQuizQuestions.length, 20);
      final Set<String> ids = <String>{};
      for (final dynamic question in kQuizQuestions) {
        final String id = question.id as String;
        expect(ids.add(id), isTrue);
        expect((question.options as List<String>).length, greaterThanOrEqualTo(2));
        expect(question.correctIndex as int,
            inInclusiveRange(0, (question.options as List<String>).length - 1));
        expect((question.explanation as String).trim(), isNotEmpty);
        if (question.termId != null) {
          expect(termById(question.termId as String), isNotNull,
              reason: '${question.id} links to missing term ${question.termId}');
        }
      }
    });
  });
}
