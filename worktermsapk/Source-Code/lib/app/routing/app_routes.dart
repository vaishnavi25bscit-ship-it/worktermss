import 'package:flutter/material.dart';

import 'package:workterms/features/awareness/presentation/rights_awareness_screen.dart';
import 'package:workterms/features/auth/presentation/login_screen.dart';
import 'package:workterms/features/responsibilities/presentation/employee_responsibilities_screen.dart';
import 'package:workterms/features/auth/presentation/register_screen.dart';
import 'package:workterms/features/glossary/presentation/category_terms_screen.dart';
import 'package:workterms/features/glossary/presentation/term_detail_screen.dart';
import 'package:workterms/features/home/presentation/main_shell.dart';
import 'package:workterms/features/learn/presentation/clause_detail_screen.dart';
import 'package:workterms/features/learn/presentation/guide_detail_screen.dart';
import 'package:workterms/features/learn/presentation/scenario_detail_screen.dart';
import 'package:workterms/features/onboarding/presentation/onboarding_screen.dart';
import 'package:workterms/features/practice/presentation/glossary_practice_screen.dart';
import 'package:workterms/features/quiz/presentation/quiz_screen.dart';
import 'package:workterms/features/splash/presentation/splash_screen.dart';

/// Named routes used across WORKTERMS.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String term = '/term';
  static const String category = '/category';
  static const String quiz = '/quiz';
  static const String practice = '/practice';
  static const String guide = '/guide';
  static const String clause = '/clause';
  static const String scenario = '/scenario';
  static const String awareness = '/awareness';
  static const String responsibilities = '/responsibilities';
}

/// Builds every route with a consistent, light-weight fade + slide transition.
/// Type-safe navigation helpers so screens never hard-code route names.
class AppNavigator {
  AppNavigator._();

  static void toOnboarding(BuildContext context) {
    Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
  }

  static void toLogin(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.login);
  }

  static void toRegister(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.register);
  }

  static void toHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (Route<dynamic> route) => false,
    );
  }

  static void replaceWithHome(BuildContext context) {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  static void toTerm(BuildContext context, String termId) {
    Navigator.of(context).pushNamed(AppRoutes.term, arguments: termId);
  }

  static void toCategory(BuildContext context, String categoryId) {
    Navigator.of(context).pushNamed(AppRoutes.category, arguments: categoryId);
  }

  static void toQuiz(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.quiz);
  }

  static void toPractice(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.practice);
  }

  static void toGuide(BuildContext context, String guideId) {
    Navigator.of(context).pushNamed(AppRoutes.guide, arguments: guideId);
  }

  static void toClause(BuildContext context, String clauseId) {
    Navigator.of(context).pushNamed(AppRoutes.clause, arguments: clauseId);
  }

  static void toScenario(BuildContext context, String scenarioId) {
    Navigator.of(context).pushNamed(AppRoutes.scenario, arguments: scenarioId);
  }

  static void toAwareness(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.awareness);
  }

  static void toResponsibilities(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.responsibilities);
  }

  static void back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final String? arg = settings.arguments is String
        ? settings.arguments as String
        : null;

    switch (settings.name) {
      case AppRoutes.splash:
        return _build(const SplashScreen(), settings, fadeOnly: true);
      case AppRoutes.onboarding:
        return _build(const OnboardingScreen(), settings, fadeOnly: true);
      case AppRoutes.login:
        return _build(const LoginScreen(), settings);
      case AppRoutes.register:
        return _build(const RegisterScreen(), settings);
      case AppRoutes.home:
        return _build(const MainShell(), settings, fadeOnly: true);
      case AppRoutes.term:
        return _build(
          TermDetailScreen(termId: arg ?? ''),
          settings,
          fadeOnly: true,
        );
      case AppRoutes.category:
        return _build(
          CategoryTermsScreen(categoryId: arg ?? 'contracts'),
          settings,
        );
      case AppRoutes.quiz:
        return _build(const QuizScreen(), settings);
      case AppRoutes.practice:
        return _build(const GlossaryPracticeScreen(), settings);
      case AppRoutes.guide:
        return _build(GuideDetailScreen(guideId: arg ?? ''), settings);
      case AppRoutes.clause:
        return _build(ClauseDetailScreen(clauseId: arg ?? ''), settings);
      case AppRoutes.scenario:
        return _build(ScenarioDetailScreen(scenarioId: arg ?? ''), settings);
      case AppRoutes.awareness:
        return _build(const RightsAwarenessScreen(), settings);
      case AppRoutes.responsibilities:
        return _build(const EmployeeResponsibilitiesScreen(), settings);
      default:
        return _build(const SplashScreen(), settings, fadeOnly: true);
    }
  }

  static PageRouteBuilder<dynamic> _build(
    Widget page,
    RouteSettings settings, {
    bool fadeOnly = false,
  }) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (BuildContext context, Animation<double> animation,
              Animation<double> secondaryAnimation) =>
          page,
      transitionsBuilder: (BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) {
        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final Widget faded = FadeTransition(opacity: curved, child: child);
        if (fadeOnly) return faded;
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(curved),
          child: faded,
        );
      },
    );
  }
}
