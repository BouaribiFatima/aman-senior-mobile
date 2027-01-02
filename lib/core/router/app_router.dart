import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/welcome_page.dart';
import '../../features/checkins/presentation/checkin_page.dart';
import '../../features/home/presentation/caregiver_home_page.dart';
import '../../features/home/presentation/senior_home_page.dart';
import '../../features/links/presentation/enter_code_page.dart';
import '../../features/links/presentation/invite_page.dart';
import '../../features/links/presentation/link_detail_page.dart';
import '../../features/links/presentation/links_page.dart';
import '../../features/medications/presentation/medications_today_page.dart';
import '../session/session.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (previous, next) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final loc = state.matchedLocation;
      final isPublic =
          loc == '/welcome' || loc == '/login' || loc == '/register';
      if (session == null) return isPublic ? null : '/welcome';
      final home = session.role == UserRole.senior ? '/senior' : '/caregiver';
      if (isPublic) return home;
      if (loc.startsWith('/senior') && session.role != UserRole.senior) {
        return home;
      }
      if (loc.startsWith('/caregiver') && session.role != UserRole.caregiver) {
        return home;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (c, s) => const WelcomePage()),
      GoRoute(path: '/login', builder: (c, s) => const LoginPage()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterPage()),
      GoRoute(
        path: '/senior',
        builder: (c, s) => const SeniorHomePage(),
        routes: [
          GoRoute(path: 'checkin', builder: (c, s) => const CheckinPage()),
          GoRoute(
            path: 'medications',
            builder: (c, s) => const MedicationsTodayPage(),
          ),
          GoRoute(
            path: 'links',
            builder: (c, s) => const LinksPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (c, s) =>
                    LinkDetailPage(linkId: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(path: 'invite', builder: (c, s) => const InvitePage()),
        ],
      ),
      GoRoute(
        path: '/caregiver',
        builder: (c, s) => const CaregiverHomePage(),
        routes: [
          GoRoute(path: 'add', builder: (c, s) => const EnterCodePage()),
          GoRoute(
            path: 'seniors/:id',
            builder: (c, s) => DashboardPage(seniorId: s.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
});
