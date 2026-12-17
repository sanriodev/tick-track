import 'package:ticktrack/screens/activity/activity_screen.dart';
import 'package:ticktrack/screens/calendar/calendar_event_edit_screen.dart';
import 'package:ticktrack/screens/calendar/calendar_screen.dart';
import 'package:ticktrack/screens/groups/group_add_screen.dart';
import 'package:ticktrack/screens/groups/group_details_screen.dart';
import 'package:ticktrack/screens/groups/group_onboarding_screen.dart';
import 'package:ticktrack/screens/groups/join_group_screen.dart';
import 'package:ticktrack/screens/expenses/expenses_screen.dart';
import 'package:ticktrack/screens/search/search_screen.dart';
import 'package:ticktrack/screens/home/home_screen.dart';
import 'package:ticktrack/screens/login/forgot_password/forgot_password_screen.dart';
import 'package:ticktrack/screens/login/login_screen.dart';
import 'package:ticktrack/screens/login/mfa_challenge_screen.dart';
import 'package:ticktrack/screens/login/onboarding/onboarding_screen.dart';
import 'package:ticktrack/screens/profile/mfa_screen.dart';
import 'package:ticktrack/screens/notes/notes_edit_screen.dart';
import 'package:ticktrack/screens/notes/notes_screen.dart';
import 'package:ticktrack/screens/profile/profile_screen.dart';
import 'package:ticktrack/screens/splash/splash_screen.dart';
import 'package:ticktrack/screens/task-lists/task_list_screen.dart';
import 'package:ticktrack/screens/task-lists/tasks_screen.dart';
import 'package:blvckleg_dart_core/models/auth/mfa_challenge_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter() {
  const int transitionDuration = 350;

  return GoRouter(
    initialLocation: '/splashscreen',
    routes: [
      GoRoute(
        name: 'splashscreen',
        path: '/splashscreen',
        pageBuilder: (context, state) => NoTransitionPage(
          child: SplashScreen(),
          key: state.pageKey,
          name: 'splashscreen',
        ),
      ),
      GoRoute(
        name: 'home',
        path: '/',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'home',
          child: HomeScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'join',
        path: '/join/:code',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          name: 'join',
          child: JoinGroupScreen(joinCode: state.pathParameters['code'] ?? ''),
        ),
      ),
      GoRoute(
        name: 'expenses',
        path: '/expenses',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'expenses',
          child: const ExpensesScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'search',
        path: '/search',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'search',
          child: const SearchScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'activity',
        path: '/activity',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'activity',
          child: const ActivityScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'login',
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'login',
          child: const LoginScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'onboarding',
        path: '/onboarding',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'onboarding',
          // set when the login found an account that was never confirmed
          child: OnboardingScreen(
            pending: state.extra as PendingConfirmation?,
          ),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'forgot-password',
        path: '/forgot-password',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'forgot-password',
          child: const ForgotPasswordScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'mfa-challenge',
        path: '/mfa-challenge',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'mfa-challenge',
          child: MfaChallengeScreen(
            challenge: state.extra as MfaChallenge?,
          ),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'mfa',
        path: '/mfa',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'mfa',
          child: const MfaScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'group-onboarding',
        path: '/group-onboarding',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'group-onboarding',
          child: const GroupOnboardingScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'group-details',
        path: '/group-details',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'group-details',
          child: const GroupDetailsScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'profile',
        path: '/profile',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'profile',
          child: const ProfileScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'group-add',
        path: '/group-add',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          name: 'group-add',
          child: const GroupAddScreen(),
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        name: 'notes',
        path: '/notes',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const NotesScreen(),
          key: state.pageKey,
          name: 'notes',
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
        routes: [
          GoRoute(
            name: 'notes-edit',
            path: 'notes-edit',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const NotesEditScreen(),
              key: state.pageKey,
              name: 'notes-edit',
              transitionDuration:
                  const Duration(milliseconds: transitionDuration),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: CurveTween(curve: Curves.easeIn).animate(animation),
                  child: child,
                );
              },
            ),
          ),
        ],
      ),
      GoRoute(
        name: 'calendar',
        path: '/calendar',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const CalendarScreen(),
          key: state.pageKey,
          name: 'calendar',
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
        routes: [
          GoRoute(
            name: 'calendar-event-edit',
            path: 'calendar-event-edit',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const CalendarEventEditScreen(),
              key: state.pageKey,
              name: 'calendar-event-edit',
              transitionDuration:
                  const Duration(milliseconds: transitionDuration),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: CurveTween(curve: Curves.easeIn).animate(animation),
                  child: child,
                );
              },
            ),
          ),
        ],
      ),
      GoRoute(
        name: 'task-lists',
        path: '/task-lists',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const TaskListScreen(),
          key: state.pageKey,
          name: 'task-lists',
          transitionDuration: const Duration(milliseconds: transitionDuration),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            );
          },
        ),
        routes: [
          GoRoute(
            name: 'tasks',
            path: 'tasks',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const TasksScreen(),
              key: state.pageKey,
              name: 'tasks',
              transitionDuration:
                  const Duration(milliseconds: transitionDuration),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: CurveTween(curve: Curves.easeIn).animate(animation),
                  child: child,
                );
              },
            ),
          ),
        ],
      ),
    ],
  );
}
