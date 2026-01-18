import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rozcare/screens/routines/add_rountine_screen.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/home/daily_summary_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/groups/create_group_screen.dart';
import 'screens/groups/join_group_screen.dart';
import 'screens/groups/group_settings_screen.dart';
import 'screens/routines/routine_detail_screen.dart';
import 'screens/routines/mark_completion_screen.dart';
import 'theme.dart';

// Shell wrapper for BottomNavBar
class MainWrapper extends StatelessWidget {
  final Widget child;
  const MainWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: (int idx) => _onItemTapped(idx, context),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Summary'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/summary')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/summary');
        break;
      case 2:
        context.go('/profile');
        break;
    }
  }
}

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter? _cachedRouter;

  static GoRouter router(AuthProvider authProvider) {
    // Create router only once and cache it
    _cachedRouter ??= GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      refreshListenable: authProvider, // Listen to auth changes
      redirect: (context, state) {
        final loggedIn = authProvider.isAuthenticated;
        final loggingIn = state.uri.toString() == '/login' ||
            state.uri.toString() == '/signup';

        if (!loggedIn && !loggingIn) return '/login';
        if (loggedIn && loggingIn) return '/';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainWrapper(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/summary',
              builder: (context, state) => const DailySummaryScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
        // Standalone routes
        GoRoute(
          path: '/create-group',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const CreateGroupScreen(),
        ),
        GoRoute(
          path: '/join-group',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const JoinGroupScreen(),
        ),
        GoRoute(
          path: '/group-settings',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const GroupSettingsScreen(),
        ),
        GoRoute(
          path: '/add-routine',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const AddRoutineScreen(),
        ),
        GoRoute(
          path: '/routine/:id',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => RoutineDetailScreen(
            routineId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/mark-routine/:id',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => MarkCompletionScreen(
            routineId: state.pathParameters['id']!,
          ),
        ),
      ],
    );

    return _cachedRouter!;
  }
}
