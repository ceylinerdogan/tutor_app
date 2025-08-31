import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/tutors/presentation/pages/tutors_page.dart';
import '../../features/tutors/presentation/pages/tutor_detail_page.dart';
import '../../features/lesson_requests/presentation/pages/lesson_requests_page.dart';
import '../../features/lesson_requests/presentation/pages/create_lesson_request_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.read(authProvider.notifier);
  
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final isLoggedIn = await authNotifier.isLoggedIn();
      final isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }
      if (isLoggedIn && isLoggingIn) {
        return '/';
      }
      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      
      // Main app routes
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/tutors',
        builder: (context, state) => const TutorsPage(),
      ),
      GoRoute(
        path: '/tutors/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return TutorDetailPage(tutorId: id);
        },
      ),
      GoRoute(
        path: '/lesson-requests',
        builder: (context, state) => const LessonRequestsPage(),
      ),
      GoRoute(
        path: '/lesson-requests/create',
        builder: (context, state) {
          final tutorId = state.uri.queryParameters['tutorId'];
          final subjectId = state.uri.queryParameters['subjectId'];
          return CreateLessonRequestPage(
            tutorId: tutorId != null ? int.parse(tutorId) : null,
            subjectId: subjectId != null ? int.parse(subjectId) : null,
          );
        },
      ),
    ],
  );
});
