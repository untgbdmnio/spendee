import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spendee/core/service/database_service.dart';
import '../../screens/auth/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/dashboard/stats_screen.dart';
import '../../screens/dashboard/accounts_screen.dart';
import '../../screens/dashboard/profile_screen.dart';
import '../../screens/transaction/all_transactions_screen.dart';
import '../../screens/daily_reports/daily_report_screen.dart';
import '../../screens/analitics/analysis_screen.dart';
import '../../screens/category_transaction/category_transaction_screen.dart';

class AppRouter {
  static CustomTransitionPage _buildPageWithTransition<T>({
    required BuildContext context,
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    );
  }

  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: SplashScreen(authService: DatabaseService.auth),
        ),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const DashboardScreen(),
        ),
      ),
      GoRoute(
        path: '/stats',
        name: 'stats',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const StatsScreen(),
        ),
      ),
      GoRoute(
        path: '/accounts',
        name: 'accounts',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AccountsScreen(),
        ),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/all-transactions',
        name: 'all_transactions',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AllTransactionsScreen(),
        ),
      ),
      GoRoute(
        path: '/daily-report',
        name: 'daily_report',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const DailyReportScreen(),
        ),
      ),
      GoRoute(
        path: '/analysis',
        name: 'analysis',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AnalysisScreen(),
        ),
      ),
      GoRoute(
        path: '/category-transaction',
        name: 'category_transaction',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const CategoryTransactionScreen(),
        ),
      ),
    ],
  );
}
